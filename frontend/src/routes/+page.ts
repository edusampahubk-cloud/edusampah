import { pb } from '#lib/pb.ts';

export type Stats = {
	innovations: number;
	institutions: number;
	districts: number;
	households: number;
	reduced_kg_per_week: number;
};

export async function load({ fetch }) {
	const inv = pb.collection('innovations');
	const [stats, articles, featured, winners] = await Promise.all([
		fetch('/api/edusampah/stats').then((r) => (r.ok ? (r.json() as Promise<Stats>) : null)).catch(() => null),
		pb.collection('articles').getList(1, 3, { sort: '-created', fields: 'id,collectionId,title,slug,excerpt,category,cover' }).then((r) => r.items).catch(() => []),
		inv.getList(1, 3, { filter: 'featured = true', sort: '-updated', expand: 'institution' }).then((r) => r.items).catch(() => []),
		inv.getList(1, 6, { filter: 'award != ""', sort: 'award', expand: 'institution' }).then((r) => r.items).catch(() => [])
	]);
	return { stats, articles, featured, winners };
}
