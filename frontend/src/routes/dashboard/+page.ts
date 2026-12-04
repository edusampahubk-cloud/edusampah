import { pb } from '#lib/pb.ts';
import { sections } from '#lib/admin.ts';

export async function load() {
	const counts = await Promise.all(
		Object.entries(sections).map(async ([key, s]) => {
			const [all, pub] = await Promise.all([
				pb.collection(s.collection).getList(1, 1, { fields: 'id' }),
				pb.collection(s.collection).getList(1, 1, { filter: 'published = true', fields: 'id' })
			]);
			return { key, title: s.title, total: all.totalItems, published: pub.totalItems };
		})
	);
	return { counts };
}
