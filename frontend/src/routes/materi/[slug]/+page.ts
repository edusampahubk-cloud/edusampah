import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const article = await pb
		.collection('articles')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }))
		.catch(() => error(404, 'Materi tidak ditemukan'));
	const related = await pb
		.collection('articles')
		.getList(1, 3, {
			filter: pb.filter('category = {:c} && id != {:id}', { c: article.category, id: article.id }),
			fields: 'id,title,slug'
		})
		.then((r) => r.items)
		.catch(() => []);
	return { article, related };
}
