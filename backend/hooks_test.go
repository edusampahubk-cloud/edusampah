package main

import (
	"encoding/json"
	"net/http"
	"reflect"
	"sort"
	"strings"
	"testing"

	"edusampah/migrations"

	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/tests"
)

// newTestApp returns a fresh app with our migrations (including seed), hooks,
// an active admin, an inactive admin, and one unpublished article.
func newTestApp(t testing.TB) *tests.TestApp {
	t.Helper()
	app, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	register(app)
	for email, active := range map[string]bool{"admin@test.id": true, "off@test.id": false} {
		r := core.NewRecord(mustCol(t, app, "users"))
		r.Set("email", email)
		r.Set("name", email)
		r.Set("active", active)
		r.SetPassword("rahasia123")
		mustSave(t, app, r)
	}
	r := core.NewRecord(mustCol(t, app, "articles"))
	r.Set("title", "Draf Rahasia")
	r.Set("category", "umum")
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

func jsonBody(v any) *strings.Reader {
	b, _ := json.Marshal(v)
	return strings.NewReader(string(b))
}

func TestAccessRules(t *testing.T) {
	// Scenarios need tokens from the app they run in, so they share one app.
	app := newTestApp(t)
	defer app.Cleanup()
	shared := func(testing.TB) *tests.TestApp { return app }
	admin := token(t, app, "admin@test.id")
	off := token(t, app, "off@test.id")
	newArticle := map[string]any{"title": "Artikel Baru", "category": "organik", "published": true}

	scenarios := []tests.ApiScenario{
		{
			Name: "public does not see unpublished article", Method: http.MethodGet,
			URL:                "/api/collections/articles/records?perPage=100",
			ExpectedStatus:     200,
			ExpectedContent:    []string{`"totalItems":5`},
			NotExpectedContent: []string{"Draf Rahasia"},
		},
		{
			Name: "public cannot create content", Method: http.MethodPost,
			URL: "/api/collections/methods/records", Body: jsonBody(map[string]any{"title": "x", "category": "umum"}),
			ExpectedStatus: 400, ExpectedContent: []string{`"status":400`},
		},
		{
			Name: "public cannot sign up", Method: http.MethodPost,
			URL:            "/api/collections/users/records",
			Body:           jsonBody(map[string]any{"email": "x@test.id", "password": "rahasia123", "passwordConfirm": "rahasia123"}),
			ExpectedStatus: 400, ExpectedContent: []string{`"status":400`},
		},
		{
			Name: "inactive user cannot write even with an old token", Method: http.MethodPost,
			URL: "/api/collections/articles/records", Headers: map[string]string{"Authorization": off}, Body: jsonBody(newArticle),
			// PocketBase answers a failed create rule with 400; the same body succeeds for the active admin below.
			ExpectedStatus: 400, ExpectedContent: []string{"Failed to create record."},
		},
		{
			Name: "admin sees unpublished article", Method: http.MethodGet,
			URL: "/api/collections/articles/records?perPage=100", Headers: map[string]string{"Authorization": admin},
			ExpectedStatus: 200, ExpectedContent: []string{"Draf Rahasia"},
		},
		{
			Name: "admin creates article, slug generated", Method: http.MethodPost,
			URL: "/api/collections/articles/records", Headers: map[string]string{"Authorization": admin}, Body: jsonBody(newArticle),
			ExpectedStatus: 200, ExpectedContent: []string{`"slug":"artikel-baru"`},
		},
		{
			Name: "inactive user cannot log in", Method: http.MethodPost,
			URL:            "/api/collections/users/auth-with-password",
			Body:           jsonBody(map[string]string{"identity": "off@test.id", "password": "rahasia123"}),
			ExpectedStatus: 403, ExpectedContent: []string{`"status":403`},
		},
		{
			Name: "active admin can log in", Method: http.MethodPost,
			URL:            "/api/collections/users/auth-with-password",
			Body:           jsonBody(map[string]string{"identity": "admin@test.id", "password": "rahasia123"}),
			ExpectedStatus: 200, ExpectedContent: []string{`"token"`},
		},
		{
			Name: "public reads published method with its guide", Method: http.MethodGet,
			URL:            "/api/collections/methods/records?filter=" + "slug%3D%22eco-enzyme%22&expand=guide",
			ExpectedStatus: 200, ExpectedContent: []string{`"totalItems":1`, `"membuat-eco-enzyme-dari-kulit-buah"`},
		},
	}
	for _, s := range scenarios {
		s.TestAppFactory = shared
		s.DisableTestAppCleanup = true
		s.Test(t)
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
	base := "mengenal-4-jenis-sampah-organik-anorganik-b3-dan-residu"
	if slugs[0] != base+"-2" || slugs[1] != base+"-3" {
		t.Fatalf("slugs: %v", slugs)
	}
}

func TestSeed(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	// +1 article from the test fixture
	for col, want := range map[string]int{"articles": 6, "guides": 4, "quizzes": 4, "challenges": 3, "methods": 8} {
		if n, _ := app.CountRecords(col); int(n) != want {
			t.Errorf("%s seeded %d, want %d", col, n, want)
		}
	}
	if n, _ := app.CountRecords("quiz_questions"); n < 32 {
		t.Errorf("quiz_questions seeded %d, want >= 32", n)
	}
}

// labels.json is the single source of display text; its codes must match the schema's select values.
func TestLabelsMatchSchema(t *testing.T) {
	labels, err := loadLabels()
	if err != nil {
		t.Fatal(err)
	}
	for group, codes := range map[string][]string{"category": migrations.Categories, "difficulty": migrations.Difficulties} {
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

func TestSettings(t *testing.T) {
	app := newTestApp(t)
	defer app.Cleanup()
	s := app.Settings()
	if s.Backups.Cron == "" || s.Backups.CronMaxKeep != 7 || !s.RateLimits.Enabled {
		t.Fatalf("backups %q keep %d, rate limits %v", s.Backups.Cron, s.Backups.CronMaxKeep, s.RateLimits.Enabled)
	}
}
