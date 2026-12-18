import { redirect } from '@sveltejs/kit';
import { loadHabits } from '#lib/gaslah-menu.ts';

// Hanya admin dan petugas: berisi nama rumah. Data tetap dibatasi RLS di household_habits().
export async function load({ parent, url }) {
	const { staff } = await parent();
	if (!staff) redirect(307, `/masuk?lanjut=${encodeURIComponent(url.pathname)}`);
	return { habits: await loadHabits() };
}
