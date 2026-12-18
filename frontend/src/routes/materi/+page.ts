import { error } from '@sveltejs/kit';
import { sb, paged, range } from '#lib/supabase.ts';
import { pageParam } from '#lib/url.ts';

const PER_PAGE = 12;

export async function load({ url }) {
	const category = url.searchParams.get('kategori') ?? '';
	const q = url.searchParams.get('q') ?? '';
	const page = pageParam(url);
	let query = sb.from('articles').select('id,title,slug,excerpt,category,cover', { count: 'exact' });
	if (category) query = query.eq('category', category);
	if (q) query = query.ilike('title', `%${q.replace(/[%_,()]/g, ' ')}%`);
	const { data, count, error: err } = await query.order('created_at', { ascending: false }).range(...range(page, PER_PAGE));
	if (err && err.code !== 'PGRST103') error(500, 'Gagal memuat materi');
	return { list: paged(data, count, page, PER_PAGE), category, q };
}
