import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';
import { sections } from '#lib/admin.ts';

export async function load({ params, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const section = sections[params.col];
	if (!section) error(404, 'Halaman tidak ditemukan');
	const cols = 'id,title,slug,published,updated_at' + (section.listExtra ? `,${section.listExtra}` : '');
	const { data } = await sb.from(section.collection).select(cols).order('updated_at', { ascending: false });
	return { key: params.col, section, items: (data ?? []) as unknown as Record<string, any>[] };
}
