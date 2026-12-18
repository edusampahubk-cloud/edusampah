import { sb } from '#lib/supabase.ts';

export async function load({ parent }) {
	const { me } = await parent();
	const { data } = await sb
		.from('rts')
		.select('id, rt, rw, kelurahan, kecamatan, days, start_time, end_time, note, active, warga:profiles!profiles_rt_id_fkey(count)')
		.eq('petugas_id', me.id)
		.order('start_time');
	return { rts: data ?? [] };
}
