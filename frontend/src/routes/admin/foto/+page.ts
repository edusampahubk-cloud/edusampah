import { sb, must } from '#lib/supabase.ts';
import { photoUrls } from '#lib/gaslah.ts';

type Expiring = { pickup_id: string; pickup_date: string; delete_on: string; photo_path: string; household_name: string; rt_label: string };

export async function load({ parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const [settings, expiring] = await Promise.all([
		sb.from('settings').select('*').single().then((r) => must(r)),
		sb.rpc('photos_expiring').then((r) => must(r) as Expiring[])
	]);
	// Signed URL hanya untuk 100 foto pertama supaya halaman tetap ringan.
	const photos = await photoUrls(expiring.slice(0, 100).map((e) => e.photo_path));
	return { settings, expiring, photos };
}
