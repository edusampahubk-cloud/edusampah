# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

Pre-implementation. The repo holds only `docs/`: `prompt.md` (original brief), `SPEC.md` (v4, source of truth), `PLAN.md` (task list `BE-x` / `FE-x` / `OPS-x` with acceptance criteria and checkpoints C1–C4). Read the relevant SPEC section before building a task, and tick its checkbox in PLAN.md when done. All docs and UI text are in Indonesian.

Deadlines: Google Form closes 2026-12-10 (public pages + CSV import ready before then); winners announced 2026-12-16 (dashboard + `award` badge ready before then).

## Progress log

Rule: after finishing or pausing any task, update this section before ending the turn. Overwrite "Last" and "Next"; do not append history (git log has that). When the user asks "terakhir kerjain sampai mana", answer from this section first, then check `git log -5` and `git status` to confirm.

- **Last (2026-12-04):** Backend BE-1 to BE-8 done. Frontend FE-1 to FE-9 done (all public pages). Checkpoint C2 reached: verified with `svelte-check` (0 errors), headless screenshots at 390 px and 1280 px, and a Playwright run of the quiz/challenge/filter flows against the dev seed.
- **In progress:** none.
- **Next:** C2 review with the user, then FE-10 (login + dashboard guard) to FE-15.
- **Blocked on user data (needed before the real CSV import):**
  - `backend/migrations/data/pts.json` is empty. It needs the 87 PTS names exactly as in the Google Form dropdown. After filling it, add a migration that calls `migrations.SeedInstitutions(app)` (the first migration only runs once per DB).
  - Option texts in `backend/labels.json` for `types`, `aspects` and `stakeholders` are drafts (only the `organik` aspect text is from the SPEC). Replace them with the exact form texts, or checkbox answers land in `*_other`.
- **Deviations from SPEC:**
  - `kecamatan.json` has all 106 districts of the 5 regencies (a superset of the form's 56), with centroids from OSM/Nominatim. The Jatinunggal point uses its village Cimanintin.
  - The import keeps `description` as plain text (follows §4, not "newline → `<p>`" in §6).
  - An inactive user is blocked by the `users` auth rule `active = true` instead of a Go hook. Every rule also checks `@request.auth.active`.
  - Multi-selects (`types`, `aspects`, `stakeholders`) and `docs_url` are not required in the schema: a "Lainnya"-only answer or an invalid link from the form must still import. The importer rejects a row with neither codes nor other text.
  - Operators may delete their own innovations unless `terbit` (PLAN BE-3), not "admin only" (SPEC §4 table).
  - Number fields cannot be null in PocketBase: `volume_*` = 0 means "not filled".

## SvelteKit 3 notes

The frontend uses SvelteKit 3 (newer than most training data):
- Kit config lives in `vite.config.ts` (`sveltekit({ adapter, ... })`); there is no `svelte.config.js`.
- `$lib` is replaced by package subpath imports: `import { pb } from '#lib/pb.ts'` (the `.ts` extension is required).
- `goto(url, { replace: true, reset: false })` replaces the old `replaceState` / `noScroll` / `keepFocus` options.
- `labels.json` is imported by relative path in `src/lib/labels.ts`; `server.fs.allow` lets Vite read it.
- PocketBase filter on a multi-select field: `types:each ?= "x"` (exact element match). `types ?= "x"` does not match.

## Commands (planned, SPEC §8 — Makefile not written yet)

```bash
make dev     # backend: cd backend && go run . serve --http=127.0.0.1:8095 --dir=./pb_data
             # frontend: cd frontend && npm run dev   (Vite proxies /api -> :8095)
make test    # cd backend && go test ./... ; cd frontend && npm run check
cd backend && go test -run TestName ./...   # single Go test
make build TAG=$(git rev-parse --short HEAD)   # arm64 images, built on the laptop
make ship TAG=...    # docker save | gzip | ssh myrpi@192.168.1.222 'gunzip | docker load'
make deploy TAG=...  # scp compose file, then docker compose up -d on the Pi
```

`EDUSAMPAH_DEV=1` loads the three "[Contoh]" sample innovations; never in production.

## Architecture

- **backend/** — Go module `edusampah`, PocketBase used as a library (single binary, SQLite). No repository/service layers on top of PocketBase. Collections are defined in Go migrations (`backend/migrations/`), with reference data in `migrations/data/` (`pts.json` = 87 PTS, `kecamatan.json` = 56 districts with centroid lat/lng, `seed/*.json` = sample content). Custom routes live under `/api/edusampah/*` (`health`, `stats`, `map`, `import-innovations`).
- **frontend/** — SvelteKit with `adapter-static`, SPA mode (`fallback: 'index.html'`, `ssr = false`). Talks to PocketBase via the `pocketbase` JS SDK at the same origin (`new PocketBase('/')`). Quiz and challenge progress is stored only in `localStorage` (`src/lib/progress.ts`); there are no visitor accounts.
- **Production** — nginx (`web` container) serves static files and proxies `/api/` to the `backend` container; `/_/` (PocketBase admin) returns 404 publicly and is reached only via SSH tunnel to port 8093. Runs on a Raspberry Pi 4 behind Cloudflare Tunnel (`edusampah.zipzip.my.id` → `localhost:8092`).

### Cross-cutting points

- **`backend/labels.json` is the single source of select labels.** Go embeds it (`//go:embed`) for CSV mapping; the frontend imports it via the Vite alias `$labels`. It sits in `backend/` because `go:embed` cannot reach outside the module, so the frontend image is built with the repo root as context: `docker buildx build -f frontend/Dockerfile .`. Label text must match the Google Form options exactly.
- **Authorization is enforced server-side** by both PocketBase API rules and Go hooks (SPEC §4). For an operator create/update on `innovations`, the hook forces `status = "menunggu"`, `institution = auth.institution` and `source = "dashboard"`, and ignores `featured`, `award` and `review_note`. Login is refused when `active = false`. Operators cannot delete `terbit` innovations. The public sees only `status = "terbit"` and `published = true`.
- **CSV import (SPEC §6)** maps columns by header (trimmed, lowercased). Checkbox cells are **not** split on commas, because option text contains commas. The parser finds each known option text from `labels.json`, and leftover text goes to `*_other`. The duplicate key is `lower(title) + institution + district`, so re-importing is safe. The whole import runs in one transaction. `dry_run` writes nothing. `Email Address` is ignored and never stored.
- **Map** — innovations without `lat/lng` fall back to the district centroid from `kecamatan.json`. No runtime geocoding, no Leaflet cluster plugin (group per district by hand).

## Constraints

- Ask before adding any dependency beyond PocketBase, SvelteKit, the `pocketbase` JS SDK and Leaflet. No CSS framework: plain per-component CSS plus global CSS variables in `frontend/src/app.css`.
- Ask before changing the collection schema once production data exists.
- Never build images or run `npm`/`go` on the Pi. Deploy touches only `~/docker/edusampah/` and `/mnt/ssd/edusampah/`. Do not touch other compose stacks, `shared-postgres` or `cloudflared` on the Pi.
- Never commit `pb_data/`, `.env`, or real form-response CSVs (they contain respondent contact data). Only `backend/testdata/form.csv` (fabricated rows) is allowed.
- Text on `--hijau-500` (`#8BC34A`) must use `--hijau-900`, not white (white fails WCAG AA). Logo areas (header and footer) need a white background because the UBK logo is not transparent.
- Go: `gofmt`, wrap errors with `fmt.Errorf("...: %w", err)`. Svelte: TypeScript, local state first, Indonesian text inline (no i18n).
- Tests: `importcsv_test.go` and `hooks_test.go` (using `tests.NewTestApp`) cover the cases listed in SPEC §13. Frontend is checked with `svelte-check` only; there is no E2E framework.
