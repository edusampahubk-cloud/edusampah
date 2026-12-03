import { pb } from '#lib/pb.ts';
import { pageParam } from '#lib/url.ts';

export async function load({ url }) {
	const category = url.searchParams.get('kategori') ?? '';
	const q = url.searchParams.get('q') ?? '';
	const parts = [];
	if (category) parts.push(pb.filter('category = {:c}', { c: category }));
	if (q) parts.push(pb.filter('title ~ {:q}', { q }));
	const list = await pb.collection('articles').getList(pageParam(url), 12, {
		filter: parts.join(' && '),
		sort: '-created',
		fields: 'id,collectionId,title,slug,excerpt,category,cover'
	});
	return { list, category, q };
}
