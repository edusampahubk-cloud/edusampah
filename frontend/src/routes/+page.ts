import { pb } from '#lib/pb.ts';

const cardFields = 'id,collectionId,title,slug,summary,category,difficulty,duration,cover';

export async function load() {
	const [methods, ecoEnzyme, articles] = await Promise.all([
		pb.collection('methods').getList(1, 6, { sort: 'order,title', fields: cardFields }).then((r) => r.items).catch(() => []),
		pb.collection('methods').getFirstListItem('slug = "eco-enzyme"', { expand: 'guide' }).catch(() => null),
		pb
			.collection('articles')
			.getList(1, 3, { sort: '-created', fields: 'id,collectionId,title,slug,excerpt,category,cover' })
			.then((r) => r.items)
			.catch(() => [])
	]);
	return { methods, ecoEnzyme, articles };
}
