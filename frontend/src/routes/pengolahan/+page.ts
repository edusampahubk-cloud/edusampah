import { pb } from '#lib/pb.ts';

export async function load({ url }) {
	const category = url.searchParams.get('kategori') ?? '';
	const methods = await pb.collection('methods').getFullList({
		filter: category ? pb.filter('category = {:c}', { c: category }) : '',
		sort: 'order,title',
		fields: 'id,collectionId,title,slug,summary,category,difficulty,duration,cover'
	});
	return { methods, category };
}
