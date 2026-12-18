import { defineEnvVars } from '@sveltejs/kit/env';

// Diisi dari .env.local (lokal) atau Environment Variables Vercel (produksi). Keduanya aman di browser:
// akses data dijaga Row Level Security di Supabase.
export const variables = defineEnvVars({
	PUBLIC_SUPABASE_URL: { public: true, static: true, description: 'URL project Supabase, contoh https://<ref>.supabase.co' },
	PUBLIC_SUPABASE_ANON_KEY: { public: true, static: true, description: 'Publishable key Supabase (sb_publishable_…)' }
});
