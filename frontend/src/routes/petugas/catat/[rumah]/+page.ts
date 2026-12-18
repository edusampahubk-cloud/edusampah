import { error } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';
import { photoUrls, todayJakarta } from '#lib/gaslah.ts';

export async function load({ params, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const today = todayJakarta();
	const { data: house } = await sb.from('profiles').select('id, name, address, phone, rt_id, pickup_eta').eq('id', params.rumah).maybeSingle();
	if (!house) error(404, 'Rumah tidak ditemukan atau bukan di RT Anda');
	const { data: pickup } = await sb.from('pickups').select('*').eq('household_id', house.id).eq('pickup_date', today).maybeSingle();
	const photos = await photoUrls(pickup?.photo_path ? [pickup.photo_path] : []);
	return { house, pickup, today, photoUrl: pickup?.photo_path ? (photos[pickup.photo_path] ?? '') : '' };
}
