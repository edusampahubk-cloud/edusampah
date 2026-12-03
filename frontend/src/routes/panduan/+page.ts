import { pb } from '#lib/pb.ts';

export async function load() {
	const guides = await pb.collection('guides').getFullList({ sort: 'created', fields: 'id,collectionId,title,slug,summary,category,cover' });
	return { guides };
}
