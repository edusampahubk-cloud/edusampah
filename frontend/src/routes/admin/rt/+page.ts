import { sb } from '#lib/supabase.ts';

export async function load({ parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const [rts, petugas] = await Promise.all([
		sb
			.from('rts')
			.select('*, petugas:profiles!rts_petugas_id_fkey(id, name), warga:profiles!profiles_rt_id_fkey(count)')
			.order('kelurahan')
			.order('rw')
			.order('rt'),
		sb.from('profiles').select('id, name').eq('role', 'petugas').eq('status', 'aktif').order('name')
	]);
	return { rts: rts.data ?? [], petugas: petugas.data ?? [] };
}
