# EduSampah v6: Supabase (backend) + Vercel (frontend). Lihat docs/SETUP-AKUN.md untuk akun cloud.
.PHONY: db dev functions test build reset

db: ## Supabase lokal (Docker): API :54321, Studio :54323, Mailpit :54324
	npx supabase start

dev: ## frontend :5173 (butuh `make db` dan frontend/.env.local)
	cd frontend && npm run dev

functions: ## Edge Functions lokal (butuh supabase/functions/.env)
	npx supabase functions serve --env-file supabase/functions/.env

test: ## pgTAP + cek label + svelte-check
	npm test
	cd frontend && npm run check

build: ## situs statis di frontend/build
	cd frontend && npm run build

reset: ## ulang migrasi + seed demo lokal
	npx supabase db reset
