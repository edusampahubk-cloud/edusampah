import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';
import { sections } from '#lib/admin.ts';

export async function load({ params, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const section = sections[params.col];
	if (!section) error(404, 'Halaman tidak ditemukan');
	const isNew = params.id === 'baru';
	let record: Record<string, any> | null = null;
	if (!isNew) {
		const { data } = await sb.from(section.collection).select('*').eq('id', params.id).maybeSingle();
		if (!data) error(404, 'Data tidak ditemukan');
		record = data;
	}
	const guides = section.fields.some((f) => f.kind === 'guide') ? ((await sb.from('guides').select('id,title').order('title')).data ?? []) : [];
	const questions =
		section.collection === 'quizzes' && record
			? ((await sb.from('quiz_questions').select('*').eq('quiz_id', record.id).order('sort_order')).data ?? [])
			: [];
	return { key: params.col, section, record, guides, questions };
}
