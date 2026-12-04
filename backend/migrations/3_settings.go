package migrations

import (
	"fmt"

	"github.com/pocketbase/pocketbase/core"
	m "github.com/pocketbase/pocketbase/migrations"
)

// Production settings that would otherwise be clicked in /_/: daily backups (kept 7, in pb_data/backups),
// the real visitor IP from Cloudflare, and PocketBase's default rate limits (login brute force).
func init() {
	m.Register(func(app core.App) error {
		s := app.Settings()
		s.Meta.AppName = "EduSampah"
		s.Backups.Cron = "0 3 * * *"
		s.Backups.CronMaxKeep = 7
		s.TrustedProxy.Headers = []string{"CF-Connecting-IP"}
		s.RateLimits.Enabled = true
		if err := app.Save(s); err != nil {
			return fmt.Errorf("settings: %w", err)
		}
		return nil
	}, nil)
}
