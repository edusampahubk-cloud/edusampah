package main

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"regexp"
	"strings"

	"github.com/pocketbase/pocketbase/core"
)

//go:embed labels.json
var labelsJSON []byte

// loadLabels checks that labels.json parses; the frontend imports the same file.
func loadLabels() (map[string]map[string]string, error) {
	var l map[string]map[string]string
	return l, json.Unmarshal(labelsJSON, &l)
}

var nonSlug = regexp.MustCompile(`[^a-z0-9]+`)

func slugify(s string) string {
	s = strings.Trim(nonSlug.ReplaceAllString(strings.ToLower(s), "-"), "-")
	if len(s) > 80 {
		s = strings.TrimRight(s[:80], "-")
	}
	if s == "" {
		s = "item"
	}
	return s
}

// uniqueSlug returns base, or base-2, base-3, ... whichever is free in the collection.
func uniqueSlug(app core.App, collection, base string) string {
	slug := base
	for i := 2; ; i++ {
		r, err := app.FindFirstRecordByData(collection, "slug", slug)
		if err != nil || r == nil {
			return slug
		}
		slug = fmt.Sprintf("%s-%d", base, i)
	}
}

func registerHooks(app core.App) {
	// Model hook: runs for API and seed saves alike.
	app.OnRecordCreate("articles", "guides", "quizzes", "challenges", "methods").BindFunc(func(e *core.RecordEvent) error {
		if e.Record.GetString("slug") == "" {
			e.Record.Set("slug", uniqueSlug(e.App, e.Record.Collection().Name, slugify(e.Record.GetString("title"))))
		}
		return e.Next()
	})
}
