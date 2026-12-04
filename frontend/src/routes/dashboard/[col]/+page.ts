import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';
import { sections } from '#lib/admin.ts';

export async function load({ params }) {
	const section = sections[params.col];
	if (!section) error(404, 'Bagian tidak ditemukan');
	const items = await pb.collection(section.collection).getFullList({ sort: '-updated', fields: 'id,title,slug,published,updated,category' });
	return { key: params.col, section, items };
}
