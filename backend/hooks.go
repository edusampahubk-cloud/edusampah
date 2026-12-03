package main

import (
	"fmt"
	"regexp"
	"strings"
	"unicode/utf8"

	"github.com/pocketbase/pocketbase/core"
)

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
func uniqueSlug(app core.App, collection, base, selfID string) string {
	slug := base
	for i := 2; ; i++ {
		r, err := app.FindFirstRecordByData(collection, "slug", slug)
		if err != nil || r.Id == selfID {
			return slug
		}
		slug = fmt.Sprintf("%s-%d", base, i)
	}
}

func truncateRunes(s string, n int) string {
	s = strings.TrimSpace(s)
	if utf8.RuneCountInString(s) <= n {
		return s
	}
	return strings.TrimSpace(string([]rune(s)[:n-1])) + "…"
}

// isAdmin reports whether the request comes from a superuser or an active admin user.
func isAdmin(e *core.RequestEvent) bool {
	if e.HasSuperuserAuth() {
		return true
	}
	return e.Auth != nil && e.Auth.GetString("role") == "admin" && e.Auth.GetBool("active")
}

func registerHooks(app core.App) {
	// Model hooks: run for API, import and seed saves alike.
	app.OnRecordCreate("articles", "guides", "quizzes", "challenges", "innovations").BindFunc(func(e *core.RecordEvent) error {
		if e.Record.GetString("slug") == "" {
			e.Record.Set("slug", uniqueSlug(e.App, e.Record.Collection().Name, slugify(e.Record.GetString("title")), ""))
		}
		return e.Next()
	})
	app.OnRecordCreate("innovations").BindFunc(func(e *core.RecordEvent) error {
		if e.Record.GetString("summary") == "" {
			e.Record.Set("summary", truncateRunes(e.Record.GetString("description"), 300))
		}
		if e.Record.GetInt("year") == 0 {
			e.Record.Set("year", 2026)
		}
		return e.Next()
	})
	// Request hooks: operator writes. API rules already limit which records an operator can touch;
	// these hooks stop an operator from setting fields reserved for admin.
	forceOperator := func(e *core.RecordRequestEvent) {
		r := e.Record
		r.Set("institution", e.Auth.GetString("institution"))
		r.Set("status", "menunggu")
		r.Set("source", "dashboard")
		orig := r.Original()
		for _, f := range []string{"featured", "award", "review_note"} {
			r.Set(f, orig.Get(f)) // zero value on create, unchanged on update
		}
		if !r.IsNew() {
			r.Set("source", orig.Get("source"))
		}
	}
	app.OnRecordCreateRequest("innovations").BindFunc(func(e *core.RecordRequestEvent) error {
		if !isAdmin(e.RequestEvent) {
			forceOperator(e)
		} else if e.Record.GetString("source") == "" {
			e.Record.Set("source", "dashboard")
		}
		if e.Record.GetString("status") == "" {
			e.Record.Set("status", "draf")
		}
		return e.Next()
	})
	app.OnRecordUpdateRequest("innovations").BindFunc(func(e *core.RecordRequestEvent) error {
		if !isAdmin(e.RequestEvent) {
			forceOperator(e)
		}
		return e.Next()
	})
}
