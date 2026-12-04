import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const method = await pb
		.collection('methods')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }), { expand: 'guide' })
		.catch(() => error(404, 'Contoh pengolahan tidak ditemukan'));
	const others = await pb
		.collection('methods')
		.getList(1, 3, {
			filter: pb.filter('category = {:c} && id != {:id}', { c: method.category, id: method.id }),
			sort: 'order',
			fields: 'id,collectionId,title,slug,summary,category,difficulty,duration,cover'
		})
		.then((r) => r.items)
		.catch(() => []);
	return { method, others };
}
