import { sb, must } from '#lib/supabase.ts';
import { loadStats, periodRange } from '#lib/gaslah.ts';

export type Overview = {
	warga_aktif: number;
	warga_menunggu: number;
	petugas_aktif: number;
	rt_aktif: number;
	hari_ini_terjadwal: number;
	hari_ini_tercatat: number;
	foto_akan_dihapus: number;
	foto_hapus_berikutnya: string | null;
	retensi_hari: number;
	peringatan_hari: number;
};

export async function load({ url, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const periode = url.searchParams.get('periode');
	const rt = url.searchParams.get('rt') ?? '';
	const range = periodRange(periode);
	const [overview, stats, rts, petugas] = await Promise.all([
		sb.rpc('admin_overview').then((r) => must(r) as Overview),
		loadStats(range, { rt }),
		sb.from('rts').select('id, rt, rw, kelurahan').order('kelurahan').order('rw').order('rt').then((r) => r.data ?? []),
		sb.from('profiles').select('id, name').eq('role', 'petugas').eq('status', 'aktif').order('name').then((r) => r.data ?? [])
	]);
	// Rekap per petugas: satu panggilan pickup_stats per petugas (jumlah petugas kecil).
	const perPetugas = await Promise.all(
		petugas.map(async (p) => {
			const s = await loadStats({ ...range, bucket: 'month' }, { petugas: p.id, rt });
			return { ...p, total: s.totals.total, pickups: s.totals.pickups };
		})
	);
	return { overview, stats, rts, perPetugas, periode, rt };
}
