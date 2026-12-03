import { pb } from '#lib/pb.ts';

export async function load() {
	const challenges = await pb.collection('challenges').getFullList({ sort: 'duration_days', fields: 'id,title,slug,description,duration_days,badge_name' });
	return { challenges };
}
