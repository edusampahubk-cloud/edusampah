# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

EduSampah is a website, in Indonesian, about household waste management. It has an education part (articles, processing methods, guides, quizzes, challenges) and **Gaslah**, a pickup service for sorted waste with three roles: admin, petugas and warga. `docs/SPEC.md` (v6) is the source of truth. `docs/PLAN.md` is the task list (`SB-x` / `FE-x` / `OPS-x`, checkpoints C5–C8). Read the relevant SPEC section before building a task, and tick its checkbox in PLAN.md when done. All docs and UI text are in Indonesian. `docs/SETUP-AKUN.md` explains the cloud accounts (Gmail SMTP, Supabase, Vercel); `docs/DEPLOY.md` is the release checklist (steps 1–8).

History:
- v5 (2026-12-04, user decision) removed the innovation directory and map. Do not bring them back unless the user asks.
- v6 (2026-12-18) moved from Go + PocketBase on a Raspberry Pi to Supabase + Vercel. The last v5 code is tagged `v5-pocketbase`.

## Progress log

Rule: after finishing or pausing any task, update this section before ending the turn. Overwrite "Last" and "Next"; do not append history (git log has that). When the user asks "terakhir kerjain sampai mana", answer from this section first, then check `git log -5` and `git status` to confirm.

- **Last (2026-12-18):**
  - SB-1..SB-8, FE-13..FE-19 and OPS-8 are done and merged to `main`.
  - Menu Gaslah (SPEC v6.1 §3.6, from `docs/edukasi sampah.pdf` p. 21–27; SB-9, FE-20) merged to `main` and live: migration `20261219100000_gaslah_pilah.sql`, `/gaslah`, `/gaslah/jadwal`, `/gaslah/warga`, `campur` category. 83/83 pgTAP, `svelte-check` 0 errors, checked at 390 px and desktop.
  - The Supabase GitHub integration did **not** apply that migration after the merge; it was applied with `npx supabase db push --remote --yes`. After each merge with a migration, check `npx supabase migration list --remote`.
  - Production test data deleted at the user's request: all petugas/warga accounts, pickups, proof photos and RTs. Only admin `edusampah.ubk@gmail.com` remains; education content untouched.
- **Deploy (2026-12-18):**
  - Live at `https://edusampah.zipzip.my.id` (Cloudflare CNAME `edusampah` → Vercel, DNS only; Vercel shows "DNS Change Recommended" because it prefers a project-specific CNAME target, the generic one still works). `https://edusampah.vercel.app` still works as a fallback. Vercel root `frontend`; env `PUBLIC_SUPABASE_URL` / `PUBLIC_SUPABASE_ANON_KEY` set for Production only, so Preview builds fail until the env is also added for Preview.
  - Supabase project ref `ezwymuzwzfjyekktsocd` (ap-southeast-1, Singapore; recreated there on the same day, the old eu-west-1 project was deleted). DB password is in `~/.config/edusampah/supabase-db-password` (outside the repo). Migrations pushed, both Edge Functions deployed, secrets set (`CRON_SECRET`, `APP_URL`, `SMTP_HOST`, `SMTP_PORT`), Vault + cron done.
  - Auth Site URL (`edusampah.zipzip.my.id`), redirects (both domains) and password rules come from `remotes.production` in `config.jsonc`, applied with `config push`. Secret `APP_URL` = new domain.
  - The v5 site on the Pi no longer has a public URL (its tunnel hostname was replaced by the user); the Pi containers were not touched.
  - The Supabase CLI targets the local DB by default: use `--remote` / `--project-ref` plus `--yes` for cloud commands.
- **Keep-alive:** `.github/workflows/keep-alive.yml` pings Supabase every 3 days and re-enables itself through the GitHub API (the repo is public, so scheduled workflows would otherwise be disabled after 60 days). The first manual run was green. If the Supabase project changes, update the URL and key in that file.
- **Next:** admin adds the real RTs and petugas, invites/approves warga, and sets the setor schedule in `/admin/rt`. Release steps: see `docs/DEPLOY.md`.
  - SMTP Gmail (`edusampah.ubk@gmail.com`) and the Indonesian templates are live, and all `SMTP_*` secrets are set.
  - The Gmail App Password is in `~/.config/edusampah/gmail-app-password`, outside the repo. Never write it into repo files.
  - First admin `edusampah.ubk@gmail.com` was invited and set to admin/aktif. Remaining: the user sets a password from the invite email; live check (step 8), admin review of the seed content, then stop the Pi stack (only with the user's approval).
- **Repo:** `origin` = `edusampahubk-cloud/edusampah` via SSH alias `github.com-edusampah` (repo-local `core.sshCommand`).
- **Dev tip:** `vite preview` dies when `npm run build` replaces `build/`. Stop the preview, build, then start it again.

## SvelteKit 3 notes

The frontend uses SvelteKit 3 (newer than most training data):
- Kit config lives in `vite.config.ts` (`sveltekit({ adapter, ... })`); there is no `svelte.config.js`.
- `$lib` is replaced by package subpath imports: `import { sb } from '#lib/supabase.ts'` (the `.ts` extension is required).
- Env vars are declared in `src/env.ts` with `defineEnvVars` and imported from `$app/env/public`. `$env/static/public` is deprecated and has no types.
- `goto(url, { replace: true, reset: false })` replaces the old `replaceState` / `noScroll` / `keepFocus` options.
- A component's `<script>` cannot export types. Put shared types in a `.ts` file or in `<script module>`.

## Commands

```bash
npx supabase start                 # local Supabase (Docker): API :54321, Studio :54323, Mailpit :54324 (make db)
npx supabase db reset              # re-run migrations + supabase/seed.sql (demo users, password edusampah123)
npm test                           # at root: pgTAP (supabase/tests) + label check
npx supabase test db               # pgTAP only
npx supabase functions serve --env-file supabase/functions/.env   # Edge Functions locally
cd frontend && npm run dev         # frontend :5173 (needs frontend/.env.local, see .env.example)
cd frontend && npm run check       # svelte-check
cd frontend && npm run build       # static site in frontend/build
```

Demo accounts after `db reset`, all `@edusampah.local`:
- `admin@`
- `petugas1@`, `petugas2@`
- `warga1@`..`warga6@` (active), `warga7@` (waiting for approval), `warga8@` (rejected)

## Architecture

- **supabase/** — Postgres schema, RLS, RPC and storage in SQL migrations (`migrations/*.sql`):
  - `base`: `profiles`, `app_role()`.
  - `content`: education tables, `set_slug()`, bucket `konten`.
  - `seed_content`: initial content, inserted only into empty tables.
  - `gaslah`: `rts`, `pickups`, `settings`, bucket `bukti-angkut`, RPCs.
  - `retention`: `pg_cron` job that calls the `cleanup-photos` function.
  - `gaslah_pilah`: `pickups.campur_kg`, setor schedule in `settings`, `gaslah_public()` (anon, no identities), `household_habits()`.
  - pgTAP tests are in `tests/`. Edge Functions (Deno) are in `functions/`: `admin-users` (invite by email; checks the caller is an admin) and `cleanup-photos` (photo retention plus weekly warning email to admins via nodemailer/SMTP; requires the `x-cron-secret` header).
- **frontend/** — SvelteKit 3 with `adapter-static`, SPA mode (`fallback: 'index.html'`, `ssr = false`), hosted on Vercel (`vercel.json`: rewrite to `/index.html`, headers). Each route loads data in `+page.ts` with `sb` from `#lib/supabase.ts`.
  - Route groups: public pages, account pages (`/masuk`, `/daftar`, `/akun/...`), `/warga`, `/petugas` and `/admin`. Each app group has a `+layout.ts` guard, `requireRole()` in `#lib/auth.ts`; page loaders `await parent()` first.
  - Quiz and challenge progress is stored only in `localStorage`.

### Cross-cutting points

- **Authorization lives in RLS and security definer functions.** `app_role()` returns a role only when the profile `status = 'aktif'`, so waiting, rejected and deactivated users lose access, including with old tokens.
  - Self sign-up always creates warga/menunggu (trigger `handle_new_user`). Roles and status change only through `admin_update_user`.
  - Petugas see only active warga in their own RTs and may edit only today's records.
  - Every new function needs `revoke execute ... from public, anon`, because Supabase grants it by default.
- **Service key never leaves Edge Functions.** The frontend uses only the publishable key.
- **`frontend/src/lib/labels.json` is the single source of select labels** (`category`, `difficulty`). `scripts/check-labels.mjs` (part of `npm test`) checks that it matches the SQL domains.
- **Images are compressed in the browser** (`#lib/image.ts`, WebP) before upload: proof photos ≤ 60 KB, content images ≤ 250 KB. Proof photos are private (signed URLs via `photoUrls`); content images are public.
- **Admin content editor is config-driven:** `sections` in `#lib/admin.ts` maps `/admin/<key>` to a table and its form fields. To add a field, add it to a migration and to `sections`. The editor sits in `{#key pathname}` so its state resets per record.
- **PostgREST embeds:** `rts` and `profiles` are linked by two FKs, so name the one you mean (`profiles!profiles_rt_id_fkey`, `profiles!rts_petugas_id_fkey`).
- **Rich text** (`body` of articles and methods) is rendered with `{@html}`: it is written by trusted admins only.
- **Illustrations are inline SVG/emoji drawn in code**; no external images, so no licensing issue.

## Constraints

- Ask before adding dependencies. Already approved: SvelteKit, `@supabase/supabase-js`, the Supabase CLI, and nodemailer (Edge Function only). No CSS framework: plain per-component CSS plus global CSS variables in `frontend/src/app.css`.
- Schema changes go in new migration files once production has data. Do not edit already-applied migrations.
- Never put the Supabase service/secret key in the frontend or the repo. Never commit `.env`, `.env.local`, `supabase/functions/.env` or `supabase/.temp/`.
- Merges to `main` deploy: the Supabase GitHub integration applies migrations, and Vercel builds the frontend.
- Pi (v5, still live until the user approves stopping it): do not touch other compose stacks, `shared-postgres` or `cloudflared`.
- Text on `--hijau-500` (`#8BC34A`) must use `--hijau-900`, not white (white fails WCAG AA). Logo areas need a white background because the UBK logo is not transparent.
- Seed content (especially eco-enzyme ratios, fermentation time and safety claims) must be reviewed by an admin before public release.
- Svelte: TypeScript, Svelte 5 runes, local state first, Indonesian text inline (no i18n). SQL: RLS on every table, explicit grants.
- Tests: pgTAP in `supabase/tests/` covers RLS per role, triggers, RPCs and seed counts. The frontend is checked with `svelte-check`; flows are checked ad hoc with Playwright, and there is no E2E framework in the repo.
