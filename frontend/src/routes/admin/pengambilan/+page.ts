import { sb, paged, range } from '#lib/supabase.ts';
import { pageParam } from '#lib/url.ts';
import { addDays, photoUrls, todayJakarta } from '#lib/gaslah.ts';

const PER_PAGE = 30;

export async function load({ url, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const today = todayJakarta();
	const f = {
		dari: url.searchParams.get('dari') || addDays(today, -6),
		sampai: url.searchParams.get('sampai') || today,
		rt: url.searchParams.get('rt') ?? '',
		petugas: url.searchParams.get('petugas') ?? ''
	};
	const page = pageParam(url);
	let q = sb
		.from('pickups')
		.select(
			'*, household:profiles!pickups_household_id_fkey(name, address), petugas:profiles!pickups_petugas_id_fkey(name), rt:rts(rt, rw, kelurahan)',
			{ count: 'exact' }
		)
		.gte('pickup_date', f.dari)
		.lte('pickup_date', f.sampai);
	if (f.rt) q = q.eq('rt_id', f.rt);
	if (f.petugas) q = q.eq('petugas_id', f.petugas);
	const [res, rts, petugas] = await Promise.all([
		q.order('pickup_date', { ascending: false }).order('created_at', { ascending: false }).range(...range(page, PER_PAGE)),
		sb.from('rts').select('id, rt, rw, kelurahan').order('kelurahan').order('rw').order('rt'),
		sb.from('profiles').select('id, name').eq('role', 'petugas').order('name')
	]);
	const list = paged(res.data, res.count, page, PER_PAGE);
	return { list, photos: await photoUrls(list.items.map((p) => p.photo_path)), f, rts: rts.data ?? [], petugas: petugas.data ?? [] };
}
