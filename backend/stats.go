package main

import (
	"net/http"
	"strings"
	"sync"
	"time"

	"edusampah/migrations"

	"github.com/pocketbase/pocketbase/core"
)

type stats struct {
	Innovations  int     `db:"innovations" json:"innovations"`
	Institutions int     `db:"institutions" json:"institutions"`
	Districts    int     `db:"districts" json:"districts"`
	Households   int     `db:"households" json:"households"`
	ReducedKg    float64 `db:"reduced_kg" json:"reduced_kg_per_week"`
}

// ponytail: one global 5-minute cache; fine for a single-process app.
var statsCache struct {
	sync.Mutex
	at  time.Time
	val stats
}

func loadStats(app core.App) (stats, error) {
	var s stats
	// volume 0 means "not filled", so only rows with a before-volume count toward the reduction.
	err := app.DB().NewQuery(`
		SELECT COUNT(*) AS innovations,
		       COUNT(DISTINCT institution) AS institutions,
		       COUNT(DISTINCT district) AS districts,
		       COALESCE(SUM(households), 0) AS households,
		       COALESCE(SUM(CASE WHEN volume_before > volume_after THEN volume_before - volume_after ELSE 0 END), 0) AS reduced_kg
		FROM innovations WHERE status = 'terbit'`).One(&s)
	return s, err
}

type mapPoint struct {
	Slug        string  `json:"slug"`
	Title       string  `json:"title"`
	Institution string  `json:"institution"`
	Regency     string  `json:"regency"`
	District    string  `json:"district"`
	Lat         float64 `json:"lat"`
	Lng         float64 `json:"lng"`
	Award       string  `json:"award"`
}

// mapPoints lists published innovations; a missing lat/lng falls back to the district centroid.
func mapPoints(app core.App, kec []migrations.Kecamatan) ([]mapPoint, error) {
	recs, err := app.FindRecordsByFilter("innovations", `status = "terbit"`, "title", 0, 0)
	if err != nil {
		return nil, err
	}
	if errs := app.ExpandRecords(recs, []string{"institution"}, nil); len(errs) > 0 {
		for _, err := range errs {
			return nil, err
		}
	}
	out := make([]mapPoint, 0, len(recs))
	for _, r := range recs {
		p := mapPoint{
			Slug: r.GetString("slug"), Title: r.GetString("title"),
			Regency: r.GetString("regency"), District: r.GetString("district"),
			Lat: r.GetFloat("lat"), Lng: r.GetFloat("lng"), Award: r.GetString("award"),
		}
		if inst := r.ExpandedOne("institution"); inst != nil {
			p.Institution = inst.GetString("name")
		}
		if p.Lat == 0 && p.Lng == 0 {
			if k, ok := findKecamatan(kec, p.District, p.Regency); ok {
				p.Lat, p.Lng = k.Lat, k.Lng
			}
		}
		out = append(out, p)
	}
	return out, nil
}

// normName compares district names ignoring case, spaces and punctuation ("Buah Batu" == "Buahbatu").
func normName(s string) string {
	var b strings.Builder
	for _, r := range strings.ToLower(s) {
		if r >= 'a' && r <= 'z' || r >= '0' && r <= '9' {
			b.WriteRune(r)
		}
	}
	return b.String()
}

// findKecamatan prefers a match in the given regency, because names such as Cisarua repeat across regencies.
func findKecamatan(kec []migrations.Kecamatan, name, regency string) (migrations.Kecamatan, bool) {
	n := normName(name)
	var any *migrations.Kecamatan
	for i, k := range kec {
		if normName(k.Name) != n {
			continue
		}
		if k.Regency == regency {
			return k, true
		}
		if any == nil {
			any = &kec[i]
		}
	}
	if any != nil {
		return *any, true
	}
	return migrations.Kecamatan{}, false
}

func registerStatsRoutes(se *core.ServeEvent, kec []migrations.Kecamatan) {
	se.Router.GET("/api/edusampah/stats", func(e *core.RequestEvent) error {
		statsCache.Lock()
		defer statsCache.Unlock()
		if time.Since(statsCache.at) > 5*time.Minute {
			s, err := loadStats(e.App)
			if err != nil {
				return e.InternalServerError("Gagal memuat statistik.", err)
			}
			statsCache.val, statsCache.at = s, time.Now()
		}
		return e.JSON(http.StatusOK, statsCache.val)
	})
	se.Router.GET("/api/edusampah/map", func(e *core.RequestEvent) error {
		pts, err := mapPoints(e.App, kec)
		if err != nil {
			return e.InternalServerError("Gagal memuat data peta.", err)
		}
		return e.JSON(http.StatusOK, pts)
	})
}
