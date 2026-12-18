import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params }) {
	const { data: guide } = await sb.from('guides').select('*').eq('slug', params.slug).maybeSingle();
	if (!guide) error(404, 'Panduan tidak ditemukan');
	return { guide };
}
