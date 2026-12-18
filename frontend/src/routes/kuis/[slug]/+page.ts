import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params }) {
	const { data: quiz } = await sb.from('quizzes').select('*').eq('slug', params.slug).maybeSingle();
	if (!quiz) error(404, 'Kuis tidak ditemukan');
	const { data: questions } = await sb.from('quiz_questions').select('*').eq('quiz_id', quiz.id).order('sort_order');
	return { quiz, questions: questions ?? [] };
}
