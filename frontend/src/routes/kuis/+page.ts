import { sb } from '#lib/supabase.ts';

export async function load() {
	const { data } = await sb.from('quizzes').select('id,title,slug,description').order('created_at');
	return { quizzes: data ?? [] };
}
