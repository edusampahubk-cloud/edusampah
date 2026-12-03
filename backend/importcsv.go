package main

import (
	_ "embed"
	"encoding/csv"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"time"

	"edusampah/migrations"

	"github.com/pocketbase/pocketbase/apis"
	"github.com/pocketbase/pocketbase/core"
)

//go:embed labels.json
var labelsJSON []byte

// Labels maps group -> code -> display text (the exact Google Form option text).
type Labels map[string]map[string]string

func loadLabels() (Labels, error) {
	var l Labels
	return l, json.Unmarshal(labelsJSON, &l)
}

// CSV header (trimmed, lowercased) -> field key used by importRow.
var csvHeaders = map[string]string{
	"timestamp":                             "timestamp",
	"nama pts":                              "institution",
	"kabupaten/kota":                        "regency",
	"kecamatan":                             "district",
	"kelurahan/desa":                        "village",
	"rw":                                    "rw",
	"nama/judul inovasi":                    "title",
	"jenis inovasi":                         "types",
	"aspek pengelolaan sampah yang disasar": "aspects",
	"deskripsi inovasi":                     "description",
	"pihak yang terlibat":                   "stakeholders",
	"uraian peran masing-masing pihak":      "roles",
	"jumlah warga/kk yang terlibat atau menerima manfaat":        "households",
	"kondisi sebelum inovasi":                                    "before",
	"kondisi sesudah inovasi":                                    "after",
	"perkiraan volume sampah ke tps sebelum inovasi (kg/minggu)": "volume_before",
	"perkiraan volume sampah ke tps sesudah inovasi (kg/minggu)": "volume_after",
	"rencana keberlanjutan inovasi":                              "sustainability",
	"link folder dokumentasi (foto sebelum & sesudah)":           "docs_url",
	"link video / unggahan media sosial":                         "media_url",
	"pernyataan":                                                 "", // ignored: every respondent ticks it
	"email address":                                              "", // ignored: respondent personal data
}

type rowIssue struct {
	Row    int    `json:"row"`
	Reason string `json:"reason"`
}

type importResult struct {
	Valid     int        `json:"valid"`
	Duplicate int        `json:"duplicate"`
	Created   int        `json:"created"`
	Errors    []rowIssue `json:"errors"`
	Warnings  []rowIssue `json:"warnings"`
}

var (
	firstNumber = regexp.MustCompile(`\d+(?:[.,]\d+)*`)
	thousandDot = regexp.MustCompile(`\.(\d{3})(?:\D|$)`)
	wib         = time.FixedZone("WIB", 7*3600)
)

// parseNumber takes the first number in free text: "±60 KK" -> 60, "12,5" -> 12.5, "1.500" -> 1500.
// ponytail: a dot followed by exactly 3 digits is read as a thousands separator (Indonesian style), so "1.500" is never 1.5.
func parseNumber(s string) (float64, bool) {
	m := firstNumber.FindString(s)
	if m == "" {
		return 0, false
	}
	for thousandDot.MatchString(m) {
		m = thousandDot.ReplaceAllStringFunc(m, func(x string) string { return x[1:] })
	}
	m = strings.ReplaceAll(m, ",", ".")
	if i := strings.Index(m, "."); i >= 0 {
		m = m[:i] + "." + strings.ReplaceAll(m[i+1:], ".", "")
	}
	v, err := strconv.ParseFloat(m, 64)
	return v, err == nil
}

// parseTimestamp reads Google Sheets' Indonesian-locale timestamp, with or without zero padding.
func parseTimestamp(s string) (time.Time, error) {
	s = strings.TrimSpace(s)
	for _, layout := range []string{"2/1/2006 15:04:05", "2/1/2006 15.04.05", "2006-01-02 15:04:05"} {
		if t, err := time.ParseInLocation(layout, s, wib); err == nil {
			return t, nil
		}
	}
	return time.Time{}, fmt.Errorf("format Timestamp tidak dikenali: %q", s)
}

// parseCheckboxes finds every known option text inside a cell. Option texts contain commas,
// so the cell is never split on ", ". Whatever remains is the "Lainnya" free text.
func parseCheckboxes(cell string, options map[string]string) (codes []string, other string) {
	type opt struct{ code, text string }
	opts := make([]opt, 0, len(options))
	for c, t := range options {
		opts = append(opts, opt{c, t})
	}
	sort.Slice(opts, func(i, j int) bool { return len(opts[i].text) > len(opts[j].text) }) // longest first
	rest := cell
	for _, o := range opts {
		i := strings.Index(strings.ToLower(rest), strings.ToLower(o.text))
		if i < 0 {
			continue
		}
		codes = append(codes, o.code)
		rest = rest[:i] + rest[i+len(o.text):]
	}
	sort.Strings(codes)
	var keep []string
	for _, p := range strings.Split(rest, ",") {
		if p = strings.TrimSpace(p); p != "" {
			keep = append(keep, p)
		}
	}
	return codes, strings.Join(keep, ", ")
}

func titleCase(s string) string {
	words := strings.Fields(strings.ToLower(s))
	for i, w := range words {
		r := []rune(w)
		r[0] = []rune(strings.ToUpper(string(r[0])))[0]
		words[i] = string(r)
	}
	return strings.Join(words, " ")
}

func validURL(s string) bool {
	u, err := url.Parse(strings.TrimSpace(s))
	return err == nil && (u.Scheme == "http" || u.Scheme == "https") && u.Host != ""
}

func dupeKey(title, institutionID, district string) string {
	return strings.ToLower(strings.TrimSpace(title)) + "|" + institutionID + "|" + strings.ToLower(district)
}

type importer struct {
	app          core.App
	labels       Labels
	kec          []migrations.Kecamatan
	institutions map[string]string // lower(name) -> id
	seen         map[string]bool   // dupe keys already in DB or earlier in the file
}

func newImporter(app core.App, labels Labels, kec []migrations.Kecamatan) (*importer, error) {
	im := &importer{app: app, labels: labels, kec: kec, institutions: map[string]string{}, seen: map[string]bool{}}
	insts, err := app.FindAllRecords("institutions")
	if err != nil {
		return nil, fmt.Errorf("load institutions: %w", err)
	}
	for _, r := range insts {
		im.institutions[strings.ToLower(strings.TrimSpace(r.GetString("name")))] = r.Id
	}
	var rows []struct{ Title, Institution, District string }
	if err := app.DB().NewQuery("SELECT title, institution, district FROM innovations").All(&rows); err != nil {
		return nil, fmt.Errorf("load existing innovations: %w", err)
	}
	for _, r := range rows {
		im.seen[dupeKey(r.Title, r.Institution, r.District)] = true
	}
	return im, nil
}

// row converts one CSV row (field key -> raw value) into record data.
// It returns an error reason for a rejected row, and warnings for accepted rows.
func (im *importer) row(v map[string]string) (data map[string]any, warns []string, errReason string) {
	data = map[string]any{"status": "menunggu", "source": "form"}
	var errs []string

	if ts := v["timestamp"]; ts != "" {
		t, err := parseTimestamp(ts)
		if err != nil {
			warns = append(warns, err.Error())
		} else {
			data["form_submitted_at"] = t.UTC().Format("2006-01-02 15:04:05.000Z")
			data["year"] = t.Year()
		}
	}

	instID, ok := im.institutions[strings.ToLower(strings.TrimSpace(v["institution"]))]
	if !ok {
		errs = append(errs, fmt.Sprintf("Nama PTS tidak dikenal: %q", v["institution"]))
	}
	data["institution"] = instID

	regency := ""
	for _, r := range migrations.Regencies {
		if strings.EqualFold(strings.TrimSpace(v["regency"]), r) {
			regency = r
		}
	}
	if regency == "" {
		errs = append(errs, fmt.Sprintf("Kabupaten/Kota tidak dikenal: %q", v["regency"]))
	}
	data["regency"] = regency

	k, ok := findKecamatan(im.kec, v["district"], regency)
	if !ok {
		errs = append(errs, fmt.Sprintf("Kecamatan tidak dikenal: %q", v["district"]))
	} else if regency != "" && k.Regency != regency {
		warns = append(warns, fmt.Sprintf("Kecamatan %s berada di %s, bukan %s", k.Name, k.Regency, regency))
	}
	data["district"] = k.Name

	data["village"] = titleCase(v["village"])
	data["rw"] = strings.TrimSpace(v["rw"])
	data["title"] = strings.TrimSpace(v["title"])
	data["description"] = strings.TrimSpace(v["description"])
	data["roles"] = strings.TrimSpace(v["roles"])
	data["before"] = strings.TrimSpace(v["before"])
	data["after"] = strings.TrimSpace(v["after"])
	data["sustainability"] = strings.TrimSpace(v["sustainability"])
	for _, f := range []string{"village", "rw", "title", "description", "roles", "before", "after", "sustainability"} {
		if data[f] == "" {
			errs = append(errs, "Kolom wajib kosong: "+f)
		}
	}

	for _, f := range []string{"types", "aspects", "stakeholders"} {
		codes, other := parseCheckboxes(v[f], im.labels[f])
		data[f] = codes
		data[f+"_other"] = other
		if len(codes) == 0 && other == "" {
			errs = append(errs, "Kolom wajib kosong: "+f)
		}
	}

	if n, ok := parseNumber(v["households"]); ok {
		data["households"] = int(n)
	} else {
		data["households"] = 0
		warns = append(warns, fmt.Sprintf("Jumlah KK tidak berisi angka: %q, diisi 0", v["households"]))
	}
	for _, f := range []string{"volume_before", "volume_after"} {
		if n, ok := parseNumber(v[f]); ok {
			data[f] = n
		} else if strings.TrimSpace(v[f]) != "" {
			warns = append(warns, fmt.Sprintf("Volume tidak berisi angka: %q, dikosongkan", v[f]))
		}
	}

	var notes []string
	for _, f := range []string{"docs_url", "media_url"} {
		u := strings.TrimSpace(v[f])
		if u == "" {
			continue
		}
		if validURL(u) {
			data[f] = u
		} else {
			notes = append(notes, fmt.Sprintf("%s tidak valid dari form: %s", f, u))
			warns = append(warns, fmt.Sprintf("%s bukan URL http(s), disimpan di catatan review", f))
		}
	}
	if len(notes) > 0 {
		data["review_note"] = strings.Join(notes, "\n")
	}

	if len(errs) > 0 {
		return nil, warns, strings.Join(errs, "; ")
	}
	return data, warns, ""
}

// run parses the CSV and, unless dryRun, saves all valid rows in one transaction.
func (im *importer) run(r io.Reader, dryRun bool) (importResult, error) {
	res := importResult{Errors: []rowIssue{}, Warnings: []rowIssue{}}
	cr := csv.NewReader(r)
	cr.FieldsPerRecord = -1
	cr.LazyQuotes = true
	header, err := cr.Read()
	if err != nil {
		return res, fmt.Errorf("baca header CSV: %w", err)
	}
	cols := make([]string, len(header))
	for i, h := range header {
		h = strings.ToLower(strings.TrimSpace(strings.TrimPrefix(h, "\ufeff")))
		key, known := csvHeaders[h]
		if !known {
			res.Warnings = append(res.Warnings, rowIssue{1, fmt.Sprintf("Kolom tidak dikenal diabaikan: %q", header[i])})
		}
		cols[i] = key
	}

	var valid []map[string]any
	for line := 2; ; line++ {
		rec, err := cr.Read()
		if err == io.EOF {
			break
		}
		if err != nil {
			return res, fmt.Errorf("baca CSV baris %d: %w", line, err)
		}
		v := map[string]string{}
		blank := true
		for i, cell := range rec {
			if i < len(cols) && cols[i] != "" {
				v[cols[i]] = cell
				blank = blank && strings.TrimSpace(cell) == ""
			}
		}
		if blank {
			continue
		}
		data, warns, reason := im.row(v)
		for _, w := range warns {
			res.Warnings = append(res.Warnings, rowIssue{line, w})
		}
		if reason != "" {
			res.Errors = append(res.Errors, rowIssue{line, reason})
			continue
		}
		key := dupeKey(data["title"].(string), data["institution"].(string), data["district"].(string))
		if im.seen[key] {
			res.Duplicate++
			continue
		}
		im.seen[key] = true
		valid = append(valid, data)
	}
	res.Valid = len(valid)
	if dryRun || len(valid) == 0 {
		return res, nil
	}

	err = im.app.RunInTransaction(func(tx core.App) error {
		col, err := tx.FindCollectionByNameOrId("innovations")
		if err != nil {
			return err
		}
		for _, d := range valid {
			rec := core.NewRecord(col)
			rec.Load(d)
			if err := tx.Save(rec); err != nil {
				return fmt.Errorf("simpan %q: %w", d["title"], err)
			}
		}
		return nil
	})
	if err != nil {
		return res, err
	}
	res.Created = len(valid)
	return res, nil
}

func registerImportRoute(se *core.ServeEvent, labels Labels, kec []migrations.Kecamatan) {
	se.Router.POST("/api/edusampah/import-innovations", func(e *core.RequestEvent) error {
		if !isAdmin(e) {
			return e.ForbiddenError("Hanya admin yang boleh import CSV.", nil)
		}
		f, _, err := e.Request.FormFile("file")
		if err != nil {
			return e.BadRequestError("File CSV wajib diunggah di field \"file\".", err)
		}
		defer f.Close()
		dry, _ := strconv.ParseBool(e.Request.FormValue("dry_run"))
		im, err := newImporter(e.App, labels, kec)
		if err != nil {
			return e.InternalServerError("Gagal menyiapkan import.", err)
		}
		res, err := im.run(f, dry)
		if err != nil {
			return e.BadRequestError("Import gagal, tidak ada data yang disimpan: "+err.Error(), err)
		}
		return e.JSON(http.StatusOK, res)
	}).Bind(apis.BodyLimit(10 << 20))
}
