package main

import (
	"log"
	"net/http"
	"os"

	"edusampah/migrations"

	"github.com/pocketbase/pocketbase"
	"github.com/pocketbase/pocketbase/core"
	"github.com/pocketbase/pocketbase/plugins/migratecmd"
	"github.com/pocketbase/pocketbase/tools/osutils"
)

func main() {
	app := pocketbase.New()

	// Automigrate only during `go run` (dev); production applies committed migrations.
	migratecmd.MustRegister(app, app.RootCmd, migratecmd.Config{
		Automigrate: osutils.IsProbablyGoRun(),
	})

	if err := register(app); err != nil {
		log.Fatal(err)
	}
	if err := app.Start(); err != nil {
		log.Fatal(err)
	}
}

// register binds hooks and custom routes. Tests call it on a test app.
func register(app core.App) error {
	labels, err := loadLabels()
	if err != nil {
		return err
	}
	kec, err := migrations.LoadKecamatan()
	if err != nil {
		return err
	}
	registerHooks(app)
	app.OnServe().BindFunc(func(se *core.ServeEvent) error {
		if os.Getenv("EDUSAMPAH_DEV") == "1" {
			if err := seedDevInnovations(se.App); err != nil {
				return err
			}
		}
		se.Router.GET("/api/edusampah/health", func(e *core.RequestEvent) error {
			return e.JSON(http.StatusOK, map[string]bool{"ok": true})
		})
		registerStatsRoutes(se, kec)
		registerImportRoute(se, labels, kec)
		return se.Next()
	})
	return nil
}
