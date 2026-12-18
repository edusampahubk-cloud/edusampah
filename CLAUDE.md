# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

EduSampah is an education-only website about household waste management, in Indonesian. `docs/SPEC.md` (v6) is the source of truth, and `docs/PLAN.md` is the task list (`BE-x` / `FE-x` / `OPS-x`, checkpoints C5–C8). Read the relevant SPEC section before building a task, and tick its checkbox in PLAN.md when done. All docs and UI text are in Indonesian.

v5 (2026-12-04, user decision): the innovation directory, map, Google Form CSV import, operator accounts and PTS/kecamatan data were removed. They were replaced by "Contoh Pengolahan Sampah" (collection `methods`), with eco-enzyme as the highlight. The old code is in git history (commits `0941792`, `01b5df6`). Do not bring innovation features back unless the user asks.

## Progress log

Rule: after finishing or pausing any task, update this section before ending the turn. Overwrite "Last" and "Next"; do not append history (git log has that). When the user asks "terakhir kerjain sampai mana", answer from this section first, then check `git log -5` and `git status` to confirm.

- **Last (2026-12-04):** Deployed to the Pi, release `e5cf70e` (`~/docker/edusampah/.env` holds the tag). End-to-end trace passed locally and read-only on the Pi; rollback tested. `3_settings.go` sets daily backup, `CF-Connecting-IP` trusted proxy and rate limits.
- **In progress (2026-12-18):** v6 on branch `supabase` (from `backend` @ `aa3dfc4`): backend PocketBase/Go → Supabase, frontend hosting → Vercel, new feature **Gaslah** (waste pickup; roles admin / petugas / warga). User approved the switch and `@supabase/supabase-js`. `docs/SPEC.md` and `docs/PLAN.md` rewritten to v6 (draft, uncommitted). The Architecture section below still describes v5 until OPS-8.
- **Next:** SB-1, SB-2 done (`npm test` at root = pgTAP + label check). Next SB-3 (seed content migration from `backend/migrations/data/seed/*.json`). Repo `origin` = `edusampahubk-cloud/edusampah` via SSH alias `github.com-edusampah` (repo-local `core.sshCommand`). User linked the repo to Supabase (GitHub integration: merges to the production branch, probably `main`, apply migrations to prod; do not merge to `main` until the user confirms) and to Vercel (root dir must be `frontend`). User still has to create the Gmail SMTP account (`docs/SETUP-AKUN.md`).
- **Dev tip:** `vite preview` dies when `npm run build` replaces `build/`. Stop the preview, build, then start it again.

## SvelteKit 3 notes

The frontend uses SvelteKit 3 (newer than most training data):
- Kit config lives in `vite.config.ts` (`sveltekit({ adapter, ... })`); there is no `svelte.config.js`.
- `$lib` is replaced by package subpath imports: `import { pb } from '#lib/pb.ts'` (the `.ts` extension is required).
- `goto(url, { replace: true, reset: false })` replaces the old `replaceState` / `noScroll` / `keepFocus` options.
- `labels.json` is imported by relative path in `src/lib/labels.ts`; `server.fs.allow` lets Vite read it.
- PocketBase filter on a multi-select field: `field:each ?= "x"` (exact element match). `field ?= "x"` does not match.

## Commands

`make test` (go test + svelte-check), `make build` (arm64 images, tag = git short SHA), `make ship deploy` (to the Pi), `make local` (amd64 compose test on :8092, data in /tmp/edusampah-data). Raw commands:

```bash
cd backend && go run . serve --http=127.0.0.1:8095 --dir=./pb_data   # backend (dev; migrations + seed run on first start)
cd frontend && npm run dev                                           # frontend; Vite proxies /api -> :8095
cd backend && go test ./...                                          # backend tests
cd backend && go test -run TestAccessRules ./...                     # single Go test
cd frontend && npm run check                                         # svelte-check
cd frontend && npm run build                                         # static site in frontend/build
docker buildx build --platform linux/arm64 -t edusampah-backend:TAG --load backend/
```

## Architecture

- **backend/** — Go module `edusampah`, PocketBase used as a library (single binary, SQLite). No repository/service layers on top of PocketBase. Collections and API rules are defined in Go migrations (`migrations/1_collections.go`). Seed content is loaded once by `migrations/2_seed.go` from `migrations/data/seed/*.json`, and only when a collection is empty. `methods.json` links a guide by `guide_slug`. The only custom route is `GET /api/edusampah/health`; everything else is the standard PocketBase REST API.
- **frontend/** — SvelteKit 3 with `adapter-static`, SPA mode (`fallback: 'index.html'`, `ssr = false`). Each route loads data in `+page.ts` via the `pocketbase` JS SDK at the same origin (`new PocketBase('/')`). Quiz and challenge progress is stored only in `localStorage` (`src/lib/progress.ts`); there are no visitor accounts.
- **Production** — nginx (`web` container) serves static files and proxies `/api/` to the `backend` container; `/_/` (PocketBase admin) returns 404 publicly and is reached only via SSH tunnel to port 8093. Runs on a Raspberry Pi 4 behind Cloudflare Tunnel (`edusampah.zipzip.my.id` → `localhost:8092`).

### Cross-cutting points

- **`backend/labels.json` is the single source of select labels** (`category`, `difficulty`). The frontend imports it by relative path. `TestLabelsMatchSchema` checks that its codes match the select values in the migration. Because the frontend reads a file outside its folder, the frontend image must be built with the repo root as context: `docker buildx build -f frontend/Dockerfile .`.
- **Authorization lives in PocketBase API rules** (`RuleAdmin` in `1_collections.go`). Every dashboard user is an admin; there is no public sign-up. The public sees only `published = true`. Inactive users are blocked by the auth rule `active = true`, and every rule also checks `@request.auth.active`, so old tokens stop working too.
- **Slugs** are generated by a model hook (`hooks.go`) when empty, with `-2`, `-3` suffixes on collision.
- **Illustrations are inline SVG/emoji drawn in code** (`HeroScene`, `EcoJar`, `MethodCard` fallback art); no external images, so no licensing issue. A method's uploaded `cover` replaces its emoji art.
- **Dashboard is config-driven:** `sections` in `frontend/src/lib/admin.ts` maps `/dashboard/<key>` to a collection and its form fields. To add a field, add it to the migration and to `sections`; the list and editor pages are generic. The editor sits in `{#key pathname}` so its state resets per record.
- **Rich text** (`body` of articles and methods) is rendered with `{@html}`: it is written by trusted admins only.

## Constraints

- Ask before adding any dependency beyond PocketBase, SvelteKit and the `pocketbase` JS SDK. No CSS framework: plain per-component CSS plus global CSS variables in `frontend/src/app.css`.
- Ask before changing the collection schema once production data exists. Before that, edit `1_collections.go` directly; there is no production DB yet.
- Never build images or run `npm`/`go` on the Pi. Deploy touches only `~/docker/edusampah/` and `/mnt/ssd/edusampah/`. Do not touch other compose stacks, `shared-postgres` or `cloudflared` on the Pi.
- Never commit `pb_data/` or `.env`.
- Text on `--hijau-500` (`#8BC34A`) must use `--hijau-900`, not white (white fails WCAG AA). Logo areas (header and footer) need a white background because the UBK logo is not transparent.
- Seed content (especially eco-enzyme ratios, fermentation time and safety claims) must be reviewed by an admin before public release.
- Go: `gofmt`, wrap errors with `fmt.Errorf("...: %w", err)`. Svelte: TypeScript, local state first, Indonesian text inline (no i18n).
- Tests: `backend/hooks_test.go` (using `tests.NewTestApp`) covers access rules, slugs, seed counts and labels. Frontend is checked with `svelte-check`; quiz/challenge flows are checked ad hoc with Playwright, and there is no E2E framework in the repo.
