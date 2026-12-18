import { sb } from '#lib/supabase.ts';

export async function load({ url }) {
	const category = url.searchParams.get('kategori') ?? '';
	let query = sb.from('methods').select('id,title,slug,summary,category,difficulty,duration,cover');
	if (category) query = query.eq('category', category);
	const { data } = await query.order('sort_order').order('title');
	return { methods: data ?? [], category };
}
