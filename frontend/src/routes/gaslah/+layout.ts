import { currentProfile } from '#lib/auth.ts';
import { loadGaslah } from '#lib/gaslah-menu.ts';

// Menu Gaslah terbuka untuk publik (angka gabungan, tanpa nama). Admin dan petugas aktif
// mendapat tab tambahan; datanya tetap dibatasi RLS (household_habits).
export async function load() {
	const [me, gaslah] = await Promise.all([currentProfile(), loadGaslah()]);
	const staff = me?.status === 'aktif' && (me.role === 'admin' || me.role === 'petugas') ? me.role : null;
	return { gaslah, staff };
}
