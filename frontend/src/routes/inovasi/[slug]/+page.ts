import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const item = await pb
		.collection('innovations')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }), { expand: 'institution' })
		.catch(() => error(404, 'Inovasi tidak ditemukan'));
	return { item };
}
