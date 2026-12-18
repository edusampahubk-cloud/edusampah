import { createClient, type SupabaseClient } from '@supabase/supabase-js';

export const cors = {
	'Access-Control-Allow-Origin': '*',
	'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
	'Access-Control-Allow-Methods': 'POST, OPTIONS'
};

export function json(body: unknown, status = 200): Response {
	return new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
}

// Edge runtime menyediakan kunci lama (SUPABASE_*_KEY) dan/atau kunci baru (SUPABASE_*_KEYS, JSON).
function key(legacy: string, modern: string): string {
	const k = Deno.env.get(legacy);
	if (k) return k;
	const raw = Deno.env.get(modern);
	if (raw) {
		const parsed = JSON.parse(raw) as Record<string, string>;
		const first = parsed.default ?? Object.values(parsed)[0];
		if (first) return first;
	}
	throw new Error(`${legacy} / ${modern} tidak tersedia`);
}

const url = () => Deno.env.get('SUPABASE_URL')!;

/** Klien service role: melewati RLS. Hanya untuk operasi yang sudah diotorisasi. */
export function adminClient(): SupabaseClient {
	return createClient(url(), key('SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_SECRET_KEYS'), {
		auth: { persistSession: false, autoRefreshToken: false }
	});
}

/** Klien atas nama pemanggil (JWT dari header Authorization), tunduk pada RLS. */
export function callerClient(req: Request): SupabaseClient {
	return createClient(url(), key('SUPABASE_ANON_KEY', 'SUPABASE_PUBLISHABLE_KEYS'), {
		global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
		auth: { persistSession: false, autoRefreshToken: false }
	});
}
