import { sb } from '#lib/supabase.ts';

export async function load() {
	const { data } = await sb.from('challenges').select('id,title,slug,description,duration_days,badge_name').order('duration_days');
	return { challenges: data ?? [] };
}
