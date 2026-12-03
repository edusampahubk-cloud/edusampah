package migrations

import (
	"fmt"

	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
	"github.com/pocketbase/pocketbase/tools/types"
)

// Select codes. Display labels live in backend/labels.json; TestLabelsMatchSchema keeps both in sync.
var (
	Regencies    = []string{"Kota Bandung", "Kabupaten Bandung", "Kabupaten Bandung Barat", "Kota Cimahi", "Kabupaten Sumedang"}
	Categories   = []string{"organik", "anorganik", "b3", "residu", "umum"}
	Types        = []string{"sosial", "teknologi", "digital", "produk", "kelembagaan"}
	Aspects      = []string{"pemilahan", "pengurangan", "organik", "anorganik", "pengumpulan", "edukasi"}
	Stakeholders = []string{"mahasiswa", "dpl", "rt_rw", "desa", "kecamatan", "dlh", "pkk", "karang_taruna", "bank_sampah", "sekolah", "tokoh", "csr"}
	Statuses     = []string{"draf", "menunggu", "terbit", "ditolak"}
)

// Rule fragments. @request.auth is re-read on every request, so deactivating a user cuts access at once.
const (
	RuleAdmin    = `(@request.auth.role = "admin" && @request.auth.active = true)`
	RuleOperator = `(@request.auth.role = "operator" && @request.auth.active = true)`
)

const imageMax = 2 << 20 // 2 MB

var imageMimes = []string{"image/jpeg", "image/png", "image/webp"}

func f64(v float64) *float64 { return &v }

func autodates(c *core.Collection) {
	c.Fields.Add(
		&core.AutodateField{Name: "created", OnCreate: true},
		&core.AutodateField{Name: "updated", OnCreate: true, OnUpdate: true},
	)
}

func slugIndex(c *core.Collection) {
	c.AddIndex("idx_"+c.Name+"_slug", true, "slug", "")
}

// publishedContent builds a collection readable publicly when published, writable by admin only.
func publishedContent(name string, fields ...core.Field) *core.Collection {
	c := core.NewBaseCollection(name)
	c.Fields.Add(
		&core.TextField{Name: "title", Required: true, Max: 200, Presentable: true},
		&core.TextField{Name: "slug", Max: 220},
	)
	c.Fields.Add(fields...)
	c.Fields.Add(&core.BoolField{Name: "published"})
	autodates(c)
	slugIndex(c)
	c.ListRule = types.Pointer("published = true || " + RuleAdmin)
	c.ViewRule = c.ListRule
	c.CreateRule = types.Pointer(RuleAdmin)
	c.UpdateRule = c.CreateRule
	c.DeleteRule = c.CreateRule
	return c
}

func init() {
	m.Register(func(app core.App) error {
		institutions := core.NewBaseCollection("institutions")
		institutions.Fields.Add(
			&core.TextField{Name: "name", Required: true, Max: 200, Presentable: true},
			&core.TextField{Name: "short_name", Max: 30},
			&core.FileField{Name: "logo", MaxSelect: 1, MaxSize: imageMax, MimeTypes: imageMimes},
		)
		autodates(institutions)
		institutions.AddIndex("idx_institutions_name", true, "name", "")
		institutions.ListRule = types.Pointer("")
		institutions.ViewRule = types.Pointer("")
		institutions.CreateRule = types.Pointer(RuleAdmin)
		institutions.UpdateRule = institutions.CreateRule
		institutions.DeleteRule = institutions.CreateRule
		if err := app.Save(institutions); err != nil {
			return fmt.Errorf("institutions: %w", err)
		}

		users, err := app.FindCollectionByNameOrId("users")
		if err != nil {
			return fmt.Errorf("users: %w", err)
		}
		users.Fields.Add(
			&core.SelectField{Name: "role", Values: []string{"admin", "operator"}, MaxSelect: 1, Required: true},
			&core.RelationField{Name: "institution", CollectionId: institutions.Id, MaxSelect: 1},
			&core.BoolField{Name: "active"},
		)
		users.ListRule = types.Pointer("id = @request.auth.id || " + RuleAdmin)
		users.ViewRule = users.ListRule
		users.CreateRule = types.Pointer(RuleAdmin)
		users.UpdateRule = users.CreateRule
		users.DeleteRule = users.CreateRule
		users.AuthRule = types.Pointer("active = true") // inactive users cannot log in
		users.ManageRule = types.Pointer(RuleAdmin)     // admin may reset operator passwords
		users.PasswordAuth.Enabled = true
		users.OAuth2.Enabled = false
		users.OTP.Enabled = false
		users.MFA.Enabled = false
		if err := app.Save(users); err != nil {
			return fmt.Errorf("users: %w", err)
		}

		articles := publishedContent("articles",
			&core.TextField{Name: "excerpt", Max: 300},
			&core.EditorField{Name: "body", MaxSize: 1 << 20},
			&core.FileField{Name: "cover", MaxSelect: 1, MaxSize: imageMax, MimeTypes: imageMimes, Thumbs: []string{"600x0"}},
			&core.SelectField{Name: "category", Values: Categories, MaxSelect: 1, Required: true},
		)
		guides := publishedContent("guides",
			&core.TextField{Name: "summary", Max: 300},
			&core.FileField{Name: "cover", MaxSelect: 1, MaxSize: imageMax, MimeTypes: imageMimes, Thumbs: []string{"600x0"}},
			&core.SelectField{Name: "category", Values: Categories, MaxSelect: 1, Required: true},
			&core.JSONField{Name: "materials", MaxSize: 20000},
			&core.JSONField{Name: "steps", MaxSize: 200000},
			&core.FileField{Name: "step_images", MaxSelect: 20, MaxSize: imageMax, MimeTypes: imageMimes},
		)
		quizzes := publishedContent("quizzes",
			&core.TextField{Name: "description", Max: 500},
		)
		challenges := publishedContent("challenges",
			&core.TextField{Name: "description", Max: 1000},
			&core.NumberField{Name: "duration_days", Min: f64(1), Max: f64(30), OnlyInt: true, Required: true},
			&core.JSONField{Name: "daily_tasks", MaxSize: 20000},
			&core.TextField{Name: "badge_name", Max: 100},
		)
		for _, c := range []*core.Collection{articles, guides, quizzes, challenges} {
			if err := app.Save(c); err != nil {
				return fmt.Errorf("%s: %w", c.Name, err)
			}
		}

		questions := core.NewBaseCollection("quiz_questions")
		questions.Fields.Add(
			&core.RelationField{Name: "quiz", CollectionId: quizzes.Id, MaxSelect: 1, Required: true, CascadeDelete: true},
			&core.NumberField{Name: "order", OnlyInt: true},
			&core.TextField{Name: "question", Required: true, Max: 1000},
			&core.JSONField{Name: "options", MaxSize: 10000, Required: true},
			&core.NumberField{Name: "answer", Min: f64(0), Max: f64(4), OnlyInt: true},
			&core.TextField{Name: "explanation", Max: 2000},
		)
		autodates(questions)
		questions.ListRule = types.Pointer("quiz.published = true || " + RuleAdmin)
		questions.ViewRule = questions.ListRule
		questions.CreateRule = types.Pointer(RuleAdmin)
		questions.UpdateRule = questions.CreateRule
		questions.DeleteRule = questions.CreateRule
		if err := app.Save(questions); err != nil {
			return fmt.Errorf("quiz_questions: %w", err)
		}

		inv := core.NewBaseCollection("innovations")
		inv.Fields.Add(
			// A. Identitas & B. Wilayah
			&core.RelationField{Name: "institution", CollectionId: institutions.Id, MaxSelect: 1, Required: true},
			&core.SelectField{Name: "regency", Values: Regencies, MaxSelect: 1, Required: true},
			&core.TextField{Name: "district", Required: true, Max: 100},
			&core.TextField{Name: "village", Required: true, Max: 100},
			&core.TextField{Name: "rw", Required: true, Max: 100},
			&core.NumberField{Name: "lat", Min: f64(-90), Max: f64(90)},
			&core.NumberField{Name: "lng", Min: f64(-180), Max: f64(180)},
			// C. Inovasi. Multi-selects are not Required: an answer may be "Lainnya" only (*_other).
			&core.TextField{Name: "title", Required: true, Max: 300, Presentable: true},
			&core.TextField{Name: "slug", Max: 320},
			&core.SelectField{Name: "types", Values: Types, MaxSelect: len(Types)},
			&core.TextField{Name: "types_other", Max: 500},
			&core.SelectField{Name: "aspects", Values: Aspects, MaxSelect: len(Aspects)},
			&core.TextField{Name: "aspects_other", Max: 500},
			&core.TextField{Name: "description", Required: true, Max: 10000},
			&core.TextField{Name: "summary", Max: 300},
			// D. Pihak terlibat
			&core.SelectField{Name: "stakeholders", Values: Stakeholders, MaxSelect: len(Stakeholders)},
			&core.TextField{Name: "stakeholders_other", Max: 500},
			&core.TextField{Name: "roles", Required: true, Max: 10000},
			&core.NumberField{Name: "households", Min: f64(0), OnlyInt: true},
			// E. Dampak. Volumes: 0 means "not filled" (PocketBase numbers are never null).
			&core.TextField{Name: "before", Required: true, Max: 10000},
			&core.TextField{Name: "after", Required: true, Max: 10000},
			&core.NumberField{Name: "volume_before", Min: f64(0)},
			&core.NumberField{Name: "volume_after", Min: f64(0)},
			&core.TextField{Name: "sustainability", Required: true, Max: 10000},
			// F. Dokumentasi. docs_url not Required: an invalid link from the CSV goes to review_note instead.
			&core.URLField{Name: "docs_url"},
			&core.URLField{Name: "media_url"},
			&core.FileField{Name: "photos", MaxSelect: 6, MaxSize: imageMax, MimeTypes: imageMimes, Thumbs: []string{"600x400", "1200x0"}},
			// Sistem
			&core.NumberField{Name: "year", OnlyInt: true},
			&core.SelectField{Name: "status", Values: Statuses, MaxSelect: 1, Required: true},
			&core.TextField{Name: "review_note", Max: 2000},
			&core.SelectField{Name: "source", Values: []string{"form", "dashboard"}, MaxSelect: 1},
			&core.BoolField{Name: "featured"},
			&core.TextField{Name: "award", Max: 100},
			&core.DateField{Name: "form_submitted_at"},
		)
		autodates(inv)
		slugIndex(inv)
		inv.AddIndex("idx_innovations_dupe", true, "lower(title), institution, district", "")
		inv.AddIndex("idx_innovations_status", false, "status", "")
		own := RuleOperator + " && institution = @request.auth.institution"
		inv.ListRule = types.Pointer(`status = "terbit" || ` + RuleAdmin + " || (" + own + ")")
		inv.ViewRule = inv.ListRule
		inv.CreateRule = types.Pointer(RuleAdmin + " || " + RuleOperator) // hook forces institution
		inv.UpdateRule = types.Pointer(RuleAdmin + " || (" + own + ")")
		inv.DeleteRule = types.Pointer(RuleAdmin + " || (" + own + ` && status != "terbit")`)
		if err := app.Save(inv); err != nil {
			return fmt.Errorf("innovations: %w", err)
		}
		return nil
	}, nil)
}
