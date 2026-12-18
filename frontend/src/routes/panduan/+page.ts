import { sb } from '#lib/supabase.ts';

export async function load() {
	const { data } = await sb.from('guides').select('id,title,slug,summary,category,cover').order('created_at');
	return { guides: data ?? [] };
}
