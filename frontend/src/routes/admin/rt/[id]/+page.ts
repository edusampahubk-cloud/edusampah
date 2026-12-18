import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export async function load({ params, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const { data: rt } = await sb.from('rts').select('*').eq('id', params.id).maybeSingle();
	if (!rt) error(404, 'RT tidak ditemukan');
	const [houses, petugas] = await Promise.all([
		sb
			.from('profiles')
			.select('id, name, address, phone, status, pickup_order, pickup_eta')
			.eq('rt_id', rt.id)
			.eq('role', 'warga')
			.order('pickup_order')
			.order('name'),
		sb.from('profiles').select('id, name').eq('role', 'petugas').eq('status', 'aktif').order('name')
	]);
	return { rt, houses: houses.data ?? [], petugas: petugas.data ?? [] };
}
