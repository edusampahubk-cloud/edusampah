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

// Kecamatan is one district centroid from data/kecamatan.json.
type Kecamatan struct {
	Name    string  `json:"name"`
	Regency string  `json:"regency"`
	Lat     float64 `json:"lat"`
	Lng     float64 `json:"lng"`
}

func LoadKecamatan() ([]Kecamatan, error) {
	var out []Kecamatan
	return out, readJSON("data/kecamatan.json", &out)
}

func readJSON(path string, v any) error {
	b, err := Data.ReadFile(path)
	if err != nil {
		return err
	}
	if err := json.Unmarshal(b, v); err != nil {
		return fmt.Errorf("%s: %w", path, err)
	}
	return nil
}

// SeedInstitutions inserts every name in data/pts.json that is not in the DB yet.
// Safe to call again from a later migration when the list grows.
func SeedInstitutions(app core.App) error {
	var names []string
	if err := readJSON("data/pts.json", &names); err != nil {
		return err
	}
	col, err := app.FindCollectionByNameOrId("institutions")
	if err != nil {
		return err
	}
	for _, n := range names {
		if _, err := app.FindFirstRecordByData(col, "name", n); err == nil {
			continue
		}
		r := core.NewRecord(col)
		r.Set("name", n)
		if err := app.Save(r); err != nil {
			return fmt.Errorf("institution %q: %w", n, err)
		}
	}
	return nil
}

// seedCollection inserts rows from data/seed/<file> as published records, only when the collection is empty.
// each() may adjust a record and returns follow-up work run after the record is saved.
func seedCollection(app core.App, name, file string, each func(r *core.Record, row map[string]any) func() error) error {
	n, err := app.CountRecords(name)
	if err != nil || n > 0 {
		return err
	}
	var rows []map[string]any
	if err := readJSON("data/seed/"+file, &rows); err != nil {
		return err
	}
	col, err := app.FindCollectionByNameOrId(name)
	if err != nil {
		return err
	}
	for _, row := range rows {
		r := core.NewRecord(col)
		var after func() error
		if each != nil {
			after = each(r, row)
		}
		r.Load(row)
		r.Set("published", true)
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
		if err := SeedInstitutions(app); err != nil {
			return err
		}
		if err := seedCollection(app, "articles", "articles.json", nil); err != nil {
			return err
		}
		if err := seedCollection(app, "guides", "guides.json", nil); err != nil {
			return err
		}
		if err := seedCollection(app, "challenges", "challenges.json", nil); err != nil {
			return err
		}
		qcol, err := app.FindCollectionByNameOrId("quiz_questions")
		if err != nil {
			return err
		}
		return seedCollection(app, "quizzes", "quizzes.json", func(quiz *core.Record, row map[string]any) func() error {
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
			}
		})
	}, nil)
}
