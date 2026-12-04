package migrations

import (
	"fmt"

	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
	"github.com/pocketbase/pocketbase/tools/types"
)

// Select codes. Display labels live in backend/labels.json; TestLabelsMatchSchema keeps both in sync.
var (
	Categories   = []string{"organik", "anorganik", "b3", "residu", "umum"}
	Difficulties = []string{"mudah", "sedang", "sulit"}
)

// RuleAdmin: every dashboard user is an admin (no visitor sign-up; accounts are made by an admin).
// @request.auth is re-read on every request, so deactivating a user cuts access at once.
const RuleAdmin = `(@request.auth.collectionName = "users" && @request.auth.active = true)`

const imageMax = 2 << 20 // 2 MB

var imageMimes = []string{"image/jpeg", "image/png", "image/webp"}

func f64(v float64) *float64 { return &v }

func autodates(c *core.Collection) {
	c.Fields.Add(
		&core.AutodateField{Name: "created", OnCreate: true},
		&core.AutodateField{Name: "updated", OnCreate: true, OnUpdate: true},
	)
}

func adminWrite(c *core.Collection) {
	c.CreateRule = types.Pointer(RuleAdmin)
	c.UpdateRule = c.CreateRule
	c.DeleteRule = c.CreateRule
}

// publishedContent builds a collection readable publicly when published, writable by admins only.
func publishedContent(name string, fields ...core.Field) *core.Collection {
	c := core.NewBaseCollection(name)
	c.Fields.Add(
		&core.TextField{Name: "title", Required: true, Max: 200, Presentable: true},
		&core.TextField{Name: "slug", Max: 220},
	)
	c.Fields.Add(fields...)
	c.Fields.Add(&core.BoolField{Name: "published"})
	autodates(c)
	c.AddIndex("idx_"+name+"_slug", true, "slug", "")
	c.ListRule = types.Pointer("published = true || " + RuleAdmin)
	c.ViewRule = c.ListRule
	adminWrite(c)
	return c
}

func cover() *core.FileField {
	return &core.FileField{Name: "cover", MaxSelect: 1, MaxSize: imageMax, MimeTypes: imageMimes, Thumbs: []string{"600x0"}}
}

func category() *core.SelectField {
	return &core.SelectField{Name: "category", Values: Categories, MaxSelect: 1, Required: true}
}

func init() {
	m.Register(func(app core.App) error {
		users, err := app.FindCollectionByNameOrId("users")
		if err != nil {
			return fmt.Errorf("users: %w", err)
		}
		users.Fields.Add(&core.BoolField{Name: "active"})
		users.ListRule = types.Pointer("id = @request.auth.id || " + RuleAdmin)
		users.ViewRule = users.ListRule
		adminWrite(users)
		users.AuthRule = types.Pointer("active = true") // inactive users cannot log in
		users.ManageRule = types.Pointer(RuleAdmin)     // admins may reset passwords
		users.OAuth2.Enabled = false
		users.OTP.Enabled = false
		users.MFA.Enabled = false
		if err := app.Save(users); err != nil {
			return fmt.Errorf("users: %w", err)
		}

		articles := publishedContent("articles",
			&core.TextField{Name: "excerpt", Max: 300},
			&core.EditorField{Name: "body", MaxSize: 1 << 20},
			cover(),
			category(),
		)
		guides := publishedContent("guides",
			&core.TextField{Name: "summary", Max: 300},
			cover(),
			category(),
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

		// methods = "Contoh pengolahan sampah": one way to process waste (eco-enzyme, kompos, ecobrick, ...).
		methods := publishedContent("methods",
			&core.TextField{Name: "summary", Max: 300},
			cover(),
			category(),
			&core.JSONField{Name: "inputs", MaxSize: 20000},   // waste that can be processed
			&core.JSONField{Name: "outputs", MaxSize: 20000},  // what it produces
			&core.JSONField{Name: "benefits", MaxSize: 20000}, // why it helps
			&core.SelectField{Name: "difficulty", Values: Difficulties, MaxSelect: 1},
			&core.TextField{Name: "duration", Max: 100},
			&core.EditorField{Name: "body", MaxSize: 1 << 20},
			&core.RelationField{Name: "guide", CollectionId: guides.Id, MaxSelect: 1}, // step-by-step guide, optional
			&core.NumberField{Name: "order", OnlyInt: true},
		)
		if err := app.Save(methods); err != nil {
			return fmt.Errorf("methods: %w", err)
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
		adminWrite(questions)
		if err := app.Save(questions); err != nil {
			return fmt.Errorf("quiz_questions: %w", err)
		}
		return nil
	}, nil)
}
