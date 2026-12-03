import { error } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load({ params }) {
	const quiz = await pb
		.collection('quizzes')
		.getFirstListItem(pb.filter('slug = {:s}', { s: params.slug }))
		.catch(() => error(404, 'Kuis tidak ditemukan'));
	const questions = await pb.collection('quiz_questions').getFullList({ filter: pb.filter('quiz = {:id}', { id: quiz.id }), sort: 'order' });
	return { quiz, questions };
}
