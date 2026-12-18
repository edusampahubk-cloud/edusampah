import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params }) {
	const { data: method } = await sb.from('methods').select('*, guide:guides(slug, title, summary, published)').eq('slug', params.slug).maybeSingle();
	if (!method) error(404, 'Contoh pengolahan tidak ditemukan');
	const { data: others } = await sb
		.from('methods')
		.select('id,title,slug,summary,category,difficulty,duration,cover')
		.eq('category', method.category)
		.neq('id', method.id)
		.order('sort_order')
		.limit(3);
	return { method, others: others ?? [] };
}
