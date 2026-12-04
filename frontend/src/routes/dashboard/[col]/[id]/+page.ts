import { error } from '@sveltejs/kit';
import type { RecordModel } from 'pocketbase';
import { pb } from '#lib/pb.ts';
import { sections } from '#lib/admin.ts';

export async function load({ params }) {
	const section = sections[params.col];
	if (!section) error(404, 'Bagian tidak ditemukan');
	const isNew = params.id === 'baru';
	const record: RecordModel | null = isNew
		? null
		: await pb.collection(section.collection).getOne(params.id).catch(() => error(404, 'Data tidak ditemukan'));
	const guides = section.fields.some((f) => f.kind === 'guide')
		? await pb.collection('guides').getFullList({ sort: 'title', fields: 'id,title' })
		: [];
	const questions =
		section.collection === 'quizzes' && record
			? await pb.collection('quiz_questions').getFullList({ filter: pb.filter('quiz = {:id}', { id: record.id }), sort: 'order' })
			: [];
	return { key: params.col, section, record, guides, questions };
}
