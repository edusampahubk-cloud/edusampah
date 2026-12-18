import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params }) {
	const { data: challenge } = await sb.from('challenges').select('*').eq('slug', params.slug).maybeSingle();
	if (!challenge) error(404, 'Tantangan tidak ditemukan');
	return { challenge };
}
