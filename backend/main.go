package main

import (
	"log"
	"net/http"

	_ "edusampah/migrations"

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

	register(app)
	if err := app.Start(); err != nil {
		log.Fatal(err)
	}
}

// register binds hooks and custom routes. Tests call it on a test app.
func register(app core.App) {
	registerHooks(app)
	app.OnServe().BindFunc(func(se *core.ServeEvent) error {
		se.Router.GET("/api/edusampah/health", func(e *core.RequestEvent) error {
			return e.JSON(http.StatusOK, map[string]bool{"ok": true})
		})
		return se.Next()
	})
}
