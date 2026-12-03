import { pb } from '#lib/pb.ts';

export async function load() {
	const quizzes = await pb.collection('quizzes').getFullList({ sort: 'created', fields: 'id,title,slug,description' });
	return { quizzes };
}
