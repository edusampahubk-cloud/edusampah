import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params }) {
	const { data: article } = await sb.from('articles').select('*').eq('slug', params.slug).maybeSingle();
	if (!article) error(404, 'Materi tidak ditemukan');
	const { data: related } = await sb
		.from('articles')
		.select('id,title,slug')
		.eq('category', article.category)
		.neq('id', article.id)
		.limit(3);
	return { article, related: related ?? [] };
}
