package migrations

import (
	"embed"
	"encoding/json"
	"fmt"

	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

//go:embed data
var Data embed.FS

// seedCollection inserts rows from data/seed/<file> as published records, only when the collection is empty.
// each() may adjust a row before it is loaded and returns follow-up work run after the record is saved.
func seedCollection(app core.App, name, file string, each func(r *core.Record, row map[string]any) (func() error, error)) error {
	n, err := app.CountRecords(name)
	if err != nil || n > 0 {
		return err
	}
	b, err := Data.ReadFile("data/seed/" + file)
	if err != nil {
		return err
	}
	var rows []map[string]any
	if err := json.Unmarshal(b, &rows); err != nil {
		return fmt.Errorf("%s: %w", file, err)
	}
	col, err := app.FindCollectionByNameOrId(name)
	if err != nil {
		return err
	}
	for i, row := range rows {
		r := core.NewRecord(col)
		var after func() error
		if each != nil {
			if after, err = each(r, row); err != nil {
				return err
			}
		}
		r.Load(row)
		r.Set("published", true)
		if col.Fields.GetByName("order") != nil {
			r.Set("order", i+1)
		}
		if err := app.Save(r); err != nil {
			return fmt.Errorf("seed %s %v: %w", name, row["title"], err)
		}
		if after != nil {
			if err := after(); err != nil {
				return err
			}
		}
	}
	return nil
}

func init() {
	m.Register(func(app core.App) error {
		for name, file := range map[string]string{"articles": "articles.json", "guides": "guides.json", "challenges": "challenges.json"} {
			if err := seedCollection(app, name, file, nil); err != nil {
				return err
			}
		}

		// methods link to a guide by slug in the seed file.
		err := seedCollection(app, "methods", "methods.json", func(_ *core.Record, row map[string]any) (func() error, error) {
			slug, _ := row["guide_slug"].(string)
			delete(row, "guide_slug")
			if slug == "" {
				return nil, nil
			}
			g, err := app.FindFirstRecordByData("guides", "slug", slug)
			if err != nil {
				return nil, fmt.Errorf("method %v: guide %q: %w", row["title"], slug, err)
			}
			row["guide"] = g.Id
			return nil, nil
		})
		if err != nil {
			return err
		}

		qcol, err := app.FindCollectionByNameOrId("quiz_questions")
		if err != nil {
			return err
		}
		return seedCollection(app, "quizzes", "quizzes.json", func(quiz *core.Record, row map[string]any) (func() error, error) {
			qs, _ := row["questions"].([]any)
			delete(row, "questions")
			return func() error {
				for i, q := range qs {
					r := core.NewRecord(qcol)
					r.Load(q.(map[string]any))
					r.Set("quiz", quiz.Id)
					r.Set("order", i+1)
					if err := app.Save(r); err != nil {
						return fmt.Errorf("seed question %d of %s: %w", i+1, quiz.GetString("slug"), err)
					}
				}
				return nil
			}, nil
		})
	}, nil)
}
