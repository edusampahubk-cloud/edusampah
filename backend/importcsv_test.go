package main

import (
	"encoding/json"
	"os"
	"reflect"
	"sort"
	"strings"
	"testing"

	"edusampah/migrations"
)

func TestParseNumber(t *testing.T) {
	cases := map[string]float64{"±60 KK": 60, "12,5": 12.5, "8": 8, "kurang lebih 50 kg": 50, "1.500 kg": 1500, "2.5": 2.5, "1.250.000": 1250000}
	for in, want := range cases {
		if got, ok := parseNumber(in); !ok || got != want {
			t.Errorf("parseNumber(%q) = %v, %v; want %v", in, got, ok, want)
		}
	}
	for _, in := range []string{"", "tidak tahu"} {
		if _, ok := parseNumber(in); ok {
			t.Errorf("parseNumber(%q) should fail", in)
		}
	}
}

func TestParseCheckboxes(t *testing.T) {
	labels, err := loadLabels()
	if err != nil {
		t.Fatal(err)
	}
	codes, other := parseCheckboxes("Pengolahan sampah organik (kompos, maggot BSF, eco-enzyme, dll.), Pemilahan sampah dari sumber", labels["aspects"])
	if !reflect.DeepEqual(codes, []string{"organik", "pemilahan"}) || other != "" {
		t.Fatalf("aspects: %v %q", codes, other)
	}
	codes, other = parseCheckboxes("Mahasiswa KKN, RT/RW, Ibu-ibu pengajian, Kecamatan", labels["stakeholders"])
	if !reflect.DeepEqual(codes, []string{"kecamatan", "mahasiswa", "rt_rw"}) || other != "Ibu-ibu pengajian" {
		t.Fatalf("stakeholders: %v %q", codes, other)
	}
}

func TestImportCSV(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	labels, _ := loadLabels()
	kec, _ := migrations.LoadKecamatan()

	run := func(dry bool) importResult {
		t.Helper()
		f, err := os.Open("testdata/form.csv")
		if err != nil {
			t.Fatal(err)
		}
		defer f.Close()
		im, err := newImporter(app, labels, kec)
		if err != nil {
			t.Fatal(err)
		}
		res, err := im.run(f, dry)
		if err != nil {
			t.Fatal(err)
		}
		return res
	}
	count := func() int {
		n, err := app.CountRecords("innovations")
		if err != nil {
			t.Fatal(err)
		}
		return int(n)
	}
	before := count()

	dry := run(true)
	if dry.Valid != 3 || dry.Duplicate != 1 || len(dry.Errors) != 2 || dry.Created != 0 {
		b, _ := json.MarshalIndent(dry, "", " ")
		t.Fatalf("dry run: %s", b)
	}
	if count() != before {
		t.Fatal("dry run wrote data")
	}
	if rows := []int{dry.Errors[0].Row, dry.Errors[1].Row}; rows[0] != 4 || rows[1] != 5 {
		t.Fatalf("error rows: %v", dry.Errors)
	}
	wantWarn := []string{"Kolom tidak dikenal", "Jumlah KK tidak berisi angka", "docs_url bukan URL", "Kecamatan Lembang berada di Kabupaten Bandung Barat"}
	all, _ := json.Marshal(dry.Warnings)
	for _, w := range wantWarn {
		if !strings.Contains(string(all), w) {
			t.Errorf("missing warning %q in %s", w, all)
		}
	}

	res := run(false)
	if res.Created != 3 || count() != before+3 {
		t.Fatalf("import: %+v", res)
	}
	again := run(false)
	if again.Created != 0 || again.Duplicate != 4 || count() != before+3 {
		t.Fatalf("re-import must add nothing: %+v", again)
	}

	r, err := app.FindFirstRecordByData("innovations", "title", "Kompos Warga Dago")
	if err != nil {
		t.Fatal(err)
	}
	checks := map[string]any{
		"status": "menunggu", "source": "form", "village": "Dago", "households": 60, "volume_before": 12.5, "volume_after": 8.0,
		"stakeholders_other": "Ibu-ibu pengajian", "types_other": "", "year": 2026, "slug": "kompos-warga-dago",
	}
	for f, want := range checks {
		var got any
		switch want.(type) {
		case int:
			got = r.GetInt(f)
		case float64:
			got = r.GetFloat(f)
		default:
			got = r.GetString(f)
		}
		if got != want {
			t.Errorf("%s = %v, want %v", f, got, want)
		}
	}
	if got := r.GetStringSlice("aspects"); !reflect.DeepEqual(got, []string{"organik", "pemilahan"}) {
		t.Errorf("aspects = %v", got)
	}
	if r.GetDateTime("form_submitted_at").IsZero() {
		t.Error("form_submitted_at empty")
	}

	cib, err := app.FindFirstRecordByData("innovations", "title", "Bank Sampah Cibeusi")
	if err != nil {
		t.Fatal(err)
	}
	if cib.GetString("docs_url") != "" || !strings.Contains(cib.GetString("review_note"), "folder di drive") || cib.GetInt("households") != 0 {
		t.Errorf("Cibeusi: docs_url=%q note=%q households=%d", cib.GetString("docs_url"), cib.GetString("review_note"), cib.GetInt("households"))
	}
}

func TestReferenceData(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()

	var pts []string
	b, _ := migrations.Data.ReadFile("data/pts.json")
	if err := json.Unmarshal(b, &pts); err != nil {
		t.Fatal(err)
	}
	n, _ := app.CountRecords("institutions")
	if int(n) != len(pts)+2 { // +2 from the test fixture
		t.Fatalf("institutions = %d, want %d", n, len(pts)+2)
	}

	kec, err := migrations.LoadKecamatan()
	if err != nil {
		t.Fatal(err)
	}
	if len(kec) != 106 {
		t.Fatalf("kecamatan = %d, want 106", len(kec))
	}
	for _, k := range kec {
		if k.Lat > -6.5 || k.Lat < -7.5 || k.Lng < 107.1 || k.Lng > 108.4 {
			t.Errorf("kecamatan %s outside Bandung Raya: %v,%v", k.Name, k.Lat, k.Lng)
		}
	}

	for col, want := range map[string]int{"articles": 5, "guides": 4, "quizzes": 3, "challenges": 3, "quiz_questions": 30} {
		n, _ := app.CountRecords(col)
		if int(n) == want {
			continue
		}
		t.Errorf("%s seeded %d, want %d", col, n, want)
	}
}

// labels.json is the single source of display text; its codes must match the schema's select values.
func TestLabelsMatchSchema(t *testing.T) {
	labels, err := loadLabels()
	if err != nil {
		t.Fatal(err)
	}
	for group, codes := range map[string][]string{
		"regency": migrations.Regencies, "category": migrations.Categories, "types": migrations.Types,
		"aspects": migrations.Aspects, "stakeholders": migrations.Stakeholders, "status": migrations.Statuses,
	} {
		var keys []string
		for k := range labels[group] {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		want := append([]string(nil), codes...)
		sort.Strings(want)
		if !reflect.DeepEqual(keys, want) {
			t.Errorf("labels.%s = %v, schema = %v", group, keys, want)
		}
	}
}
