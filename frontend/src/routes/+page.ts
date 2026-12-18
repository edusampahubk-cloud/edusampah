import { sb } from '#lib/supabase.ts';

const cardFields = 'id,title,slug,summary,category,difficulty,duration,cover';

export async function load() {
	const [methods, ecoEnzyme, articles] = await Promise.all([
		sb.from('methods').select(cardFields).order('sort_order').order('title').limit(6),
		sb.from('methods').select('*, guide:guides(slug, title)').eq('slug', 'eco-enzyme').maybeSingle(),
		sb.from('articles').select('id,title,slug,excerpt,category,cover').order('created_at', { ascending: false }).limit(3)
	]);
	return { methods: methods.data ?? [], ecoEnzyme: ecoEnzyme.data, articles: articles.data ?? [] };
}
