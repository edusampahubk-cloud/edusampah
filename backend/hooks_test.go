package main

import (
	"encoding/json"
	"net/http"
	"strings"
	"testing"

	"edusampah/migrations"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// newTestApp returns a fresh app with our migrations, hooks, two institutions,
// an admin, operators for each institution, an inactive operator, and one draft innovation of institution B.
func newTestApp(t testing.TB) *tests.TestApp {
	t.Helper()
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	if err := register(app); err != nil {
		t.Fatal(err)
	}
	inst := map[string]string{}
	for _, n := range []string{"Universitas Satu", "Universitas Dua"} {
		r := core.NewRecord(mustCol(t, app, "institutions"))
		r.Set("name", n)
		mustSave(t, app, r)
		inst[n] = r.Id
	}
	users := []struct {
		email, role, inst string
		active            bool
	}{
		{"admin@test.id", "admin", "", true},
		{"opa@test.id", "operator", inst["Universitas Satu"], true},
		{"opb@test.id", "operator", inst["Universitas Dua"], true},
		{"off@test.id", "operator", inst["Universitas Satu"], false},
	}
	for _, u := range users {
		r := core.NewRecord(mustCol(t, app, "users"))
		r.Set("email", u.email)
		r.Set("name", u.email)
		r.Set("role", u.role)
		r.Set("institution", u.inst)
		r.Set("active", u.active)
		r.SetPassword("rahasia123")
		mustSave(t, app, r)
	}
	r := core.NewRecord(mustCol(t, app, "innovations"))
	r.Load(innovationBody(inst["Universitas Dua"]))
	r.Set("title", "Draf PT Dua")
	r.Set("status", "draf")
	mustSave(t, app, r)
	return app
}

func mustCol(t testing.TB, app core.App, name string) *core.Collection {
	c, err := app.FindCollectionByNameOrId(name)
	if err != nil {
		t.Fatal(err)
	}
	return c
}

func mustSave(t testing.TB, app core.App, r *core.Record) {
	if err := app.Save(r); err != nil {
		t.Fatalf("save %s: %v", r.Collection().Name, err)
	}
}

func innovationBody(institution string) map[string]any {
	return map[string]any{
		"institution": institution, "regency": "Kota Bandung", "district": "Coblong", "village": "Dago", "rw": "RW 01",
		"title": "Inovasi Uji", "types": []string{"sosial"}, "aspects": []string{"edukasi"}, "stakeholders": []string{"mahasiswa"},
		"description": "Deskripsi.", "roles": "Peran.", "before": "Sebelum.", "after": "Sesudah.", "sustainability": "Lanjut.",
	}
}

func token(t testing.TB, app core.App, email string) string {
	u, err := app.FindAuthRecordByEmail("users", email)
	if err != nil {
		t.Fatal(err)
	}
	tok, err := u.NewAuthToken()
	if err != nil {
		t.Fatal(err)
	}
	return tok
}

func instID(t testing.TB, app core.App, name string) string {
	r, err := app.FindFirstRecordByData("institutions", "name", name)
	if err != nil {
		t.Fatal(err)
	}
	return r.Id
}

func draftID(t testing.TB, app core.App) string {
	r, err := app.FindFirstRecordByData("innovations", "title", "Draf PT Dua")
	if err != nil {
		t.Fatal(err)
	}
	return r.Id
}

func jsonBody(v any) *strings.Reader {
	b, _ := json.Marshal(v)
	return strings.NewReader(string(b))
}

func TestOperatorRules(t *testing.T) {
	// Scenarios need IDs and tokens from the app they run in, so they share one app.
	app := newTestApp(t)
	defer app.Cleanup()
	shared := func(testing.TB) *tests.TestApp { return app }

	opA := token(t, app, "opa@test.id")
	admin := token(t, app, "admin@test.id")
	draft := draftID(t, app)
	satu, dua := instID(t, app, "Universitas Satu"), instID(t, app, "Universitas Dua")

	createBody := innovationBody(dua) // operator A tries to file under institution B
	createBody["title"] = "Inovasi Operator A"
	createBody["status"] = "terbit"
	createBody["award"] = "Juara 1"
	createBody["featured"] = true
	createBody["review_note"] = "catatan palsu"

	scenarios := []tests.ApiScenario{
		{
			Name: "public does not see draft", Method: http.MethodGet,
			URL:                "/api/collections/innovations/records",
			ExpectedStatus:     200,
			ExpectedContent:    []string{`"totalItems":0`},
			NotExpectedContent: []string{"Draf PT Dua"},
		},
		{
			Name: "operator A cannot read draft of B", Method: http.MethodGet,
			URL:            "/api/collections/innovations/records/" + draft,
			Headers:        map[string]string{"Authorization": opA},
			ExpectedStatus: 404, ExpectedContent: []string{`"status":404`},
		},
		{
			Name: "operator A cannot update draft of B", Method: http.MethodPatch,
			URL:            "/api/collections/innovations/records/" + draft,
			Headers:        map[string]string{"Authorization": opA},
			Body:           jsonBody(map[string]any{"title": "Dibajak"}),
			ExpectedStatus: 404, ExpectedContent: []string{`"status":404`},
		},
		{
			Name: "operator create is forced to own institution, menunggu, no admin fields", Method: http.MethodPost,
			URL:            "/api/collections/innovations/records",
			Headers:        map[string]string{"Authorization": opA},
			Body:           jsonBody(createBody),
			ExpectedStatus: 200,
			ExpectedContent: []string{
				`"institution":"` + satu + `"`, `"status":"menunggu"`, `"award":""`, `"featured":false`,
				`"review_note":""`, `"source":"dashboard"`, `"slug":"inovasi-operator-a"`,
			},
		},
		{
			Name: "admin sees draft", Method: http.MethodGet,
			URL:             "/api/collections/innovations/records/" + draft,
			Headers:         map[string]string{"Authorization": admin},
			ExpectedStatus:  200,
			ExpectedContent: []string{"Draf PT Dua"},
		},
		{
			Name: "inactive user cannot log in", Method: http.MethodPost,
			URL:            "/api/collections/users/auth-with-password",
			Body:           jsonBody(map[string]string{"identity": "off@test.id", "password": "rahasia123"}),
			ExpectedStatus: 403, ExpectedContent: []string{`"status":403`},
		},
		{
			Name: "active operator can log in", Method: http.MethodPost,
			URL:             "/api/collections/users/auth-with-password",
			Body:            jsonBody(map[string]string{"identity": "opa@test.id", "password": "rahasia123"}),
			ExpectedStatus:  200,
			ExpectedContent: []string{`"token"`},
		},
		{
			Name: "operator cannot import CSV", Method: http.MethodPost,
			URL:            "/api/edusampah/import-innovations",
			Headers:        map[string]string{"Authorization": opA},
			ExpectedStatus: 403, ExpectedContent: []string{"Hanya admin"},
		},
	}
	for _, s := range scenarios {
		s.TestAppFactory = shared
		s.DisableTestAppCleanup = true
		s.Test(t)
	}
}

func TestOperatorUpdateKeepsAdminFields(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()

	// A published innovation of institution A, awarded by admin.
	r := core.NewRecord(mustCol(t, app, "innovations"))
	r.Load(innovationBody(instID(t, app, "Universitas Satu")))
	r.Set("title", "Terbit PT Satu")
	r.Set("status", "terbit")
	r.Set("award", "Juara 2")
	mustSave(t, app, r)

	(&tests.ApiScenario{
		Method: http.MethodPatch, URL: "/api/collections/innovations/records/" + r.Id,
		Headers:               map[string]string{"Authorization": token(t, app, "opa@test.id")},
		Body:                  jsonBody(map[string]any{"title": "Terbit PT Satu (revisi)", "award": "", "status": "terbit"}),
		ExpectedStatus:        200,
		ExpectedContent:       []string{`"status":"menunggu"`, `"award":"Juara 2"`},
		TestAppFactory:        func(testing.TB) *tests.TestApp { return app },
		DisableTestAppCleanup: true,
	}).Test(t)

	// Operator cannot delete a published innovation.
	r.Set("status", "terbit")
	mustSave(t, app, r)
	(&tests.ApiScenario{
		Method: http.MethodDelete, URL: "/api/collections/innovations/records/" + r.Id,
		Headers:               map[string]string{"Authorization": token(t, app, "opa@test.id")},
		ExpectedStatus:        404,
		ExpectedContent:       []string{`"status":404`},
		TestAppFactory:        func(testing.TB) *tests.TestApp { return app },
		DisableTestAppCleanup: true,
	}).Test(t)
}

func TestMapAndStats(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	kec, err := migrations.LoadKecamatan()
	if err != nil {
		t.Fatal(err)
	}

	r := core.NewRecord(mustCol(t, app, "innovations"))
	r.Load(innovationBody(instID(t, app, "Universitas Satu")))
	r.Set("title", "Tanpa Koordinat")
	r.Set("status", "terbit")
	r.Set("households", 10)
	r.Set("volume_before", 20)
	r.Set("volume_after", 5)
	mustSave(t, app, r)

	pts, err := mapPoints(app, kec)
	if err != nil {
		t.Fatal(err)
	}
	if len(pts) != 1 { // the "menunggu"/"draf" fixture must not appear
		t.Fatalf("want 1 published point, got %d", len(pts))
	}
	k, _ := findKecamatan(kec, "Coblong", "Kota Bandung")
	if pts[0].Lat != k.Lat || pts[0].Lng != k.Lng || pts[0].Institution != "Universitas Satu" {
		t.Fatalf("want Coblong centroid and institution name, got %+v", pts[0])
	}

	s, err := loadStats(app)
	if err != nil {
		t.Fatal(err)
	}
	if s != (stats{Innovations: 1, Institutions: 1, Districts: 1, Households: 10, ReducedKg: 15}) {
		t.Fatalf("stats: %+v", s)
	}
}

func TestSlugIsUnique(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	var slugs []string
	for i := 0; i < 2; i++ {
		r := core.NewRecord(mustCol(t, app, "articles"))
		r.Set("title", "Mengenal 4 Jenis Sampah: Organik, Anorganik, B3, dan Residu") // also in seed
		r.Set("category", "umum")
		mustSave(t, app, r)
		slugs = append(slugs, r.GetString("slug"))
	}
	if slugs[0] != "mengenal-4-jenis-sampah-organik-anorganik-b3-dan-residu-2" || slugs[1] != "mengenal-4-jenis-sampah-organik-anorganik-b3-dan-residu-3" {
		t.Fatalf("slugs: %v", slugs)
	}
}
