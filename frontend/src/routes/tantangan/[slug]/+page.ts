import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const challenge = await pb
		.collection('challenges')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }))
		.catch(() => error(404, 'Tantangan tidak ditemukan'));
	return { challenge };
}
