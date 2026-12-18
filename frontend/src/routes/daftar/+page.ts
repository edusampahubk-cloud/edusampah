import { sb } from '#lib/supabase.ts';

export async function load() {
	const { data } = await sb.rpc('public_rts');
	return { rts: (data ?? []) as { id: string; label: string; kecamatan: string }[] };
}
