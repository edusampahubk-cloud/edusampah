import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const guide = await pb
		.collection('guides')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }))
		.catch(() => error(404, 'Panduan tidak ditemukan'));
	return { guide };
}
