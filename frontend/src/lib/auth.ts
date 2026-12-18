// Sesi dan profil user yang login, serta guard per peran untuk +layout.ts.
// Guard ini hanya untuk kenyamanan; keamanan sebenarnya ada di RLS database.
import { redirect } from '@sveltejs/kit';
import { sb } from '#lib/supabase.ts';

export type Role = 'admin' | 'petugas' | 'warga';
export type Status = 'menunggu' | 'aktif' | 'ditolak' | 'nonaktif';
export type Profile = {
	id: string;
	role: Role;
	status: Status;
	name: string;
	phone: string | null;
	address: string | null;
	rt_id: string | null;
	pickup_order: number;
	pickup_eta: string | null;
	email: string;
};

export const HOME: Record<Role, string> = { admin: '/admin', petugas: '/petugas', warga: '/warga' };
export const ROLE_LABEL: Record<Role, string> = { admin: 'Admin', petugas: 'Petugas Gaslah', warga: 'Warga' };
export const STATUS_LABEL: Record<Status, string> = {
	menunggu: 'Menunggu verifikasi',
	aktif: 'Aktif',
	ditolak: 'Ditolak',
	nonaktif: 'Nonaktif'
};

/** Profil user yang login, atau null jika belum login / sesi tidak berlaku. */
export async function currentProfile(): Promise<Profile | null> {
	const { data: s } = await sb.auth.getSession();
	if (!s.session) return null;
	const { data, error } = await sb.from('profiles').select('*').eq('id', s.session.user.id).maybeSingle();
	if (error || !data) return null;
	return { ...(data as Omit<Profile, 'email'>), email: s.session.user.email ?? '' };
}

/** Untuk +layout.ts grup /admin, /petugas, /warga. */
export async function requireRole(role: Role, url: URL): Promise<Profile> {
	const me = await currentProfile();
	if (!me) redirect(307, `/masuk?lanjut=${encodeURIComponent(url.pathname + url.search)}`);
	if (me.status !== 'aktif') redirect(307, '/akun/menunggu');
	if (me.role !== role) redirect(307, HOME[me.role]);
	return me;
}

/** Halaman tujuan setelah masuk. */
export function homeFor(me: Profile, next?: string | null): string {
	if (me.status !== 'aktif') return '/akun/menunggu';
	if (next && next.startsWith(HOME[me.role])) return next;
	return HOME[me.role];
}

export async function logout() {
	await sb.auth.signOut();
}

/** 08xx / +62 / 62 → 62xx; kosong jika tidak bisa dibaca. Sama dengan normalize_phone() di SQL. */
export function normalizePhone(p: string): string {
	const d = p.replace(/\D/g, '');
	if (!d) return '';
	if (d.startsWith('0')) return '62' + d.slice(1);
	if (d.startsWith('8')) return '62' + d;
	return d;
}

export function validPhone(p: string): boolean {
	return /^62[0-9]{8,13}$/.test(normalizePhone(p));
}

/** Tautan WhatsApp untuk nomor 62…. */
export function waLink(phone: string | null | undefined, text?: string): string {
	if (!phone) return '';
	return `https://wa.me/${phone}${text ? `?text=${encodeURIComponent(text)}` : ''}`;
}

/** 6281234567890 → 0812-3456-7890 */
export function formatPhone(phone: string | null | undefined): string {
	if (!phone) return '-';
	const local = phone.startsWith('62') ? '0' + phone.slice(2) : phone;
	return local.replace(/^(\d{4})(\d{4})(\d+)$/, '$1-$2-$3');
}

/** URL redirect untuk email (undangan, reset password) di environment yang sedang dipakai. */
export function authRedirect(path: string): string {
	return `${location.origin}${path}`;
}

/** Pesan error Auth dalam bahasa Indonesia. */
export function authErrorText(err: unknown): string {
	const e = err as { code?: string; message?: string; status?: number } | null;
	const code = e?.code ?? '';
	const m = e?.message ?? '';
	if (code === 'invalid_credentials' || /invalid login/i.test(m)) return 'Email atau kata sandi salah.';
	if (code === 'email_not_confirmed' || /not confirmed/i.test(m)) return 'Email belum dikonfirmasi. Buka tautan konfirmasi di kotak masuk email Anda.';
	if (code === 'user_already_exists' || /already registered/i.test(m)) return 'Email ini sudah terdaftar. Silakan masuk atau pakai "Lupa kata sandi".';
	if (code === 'weak_password' || /password/i.test(m)) return 'Kata sandi minimal 8 karakter dan harus berisi huruf dan angka.';
	if (code === 'over_email_send_rate_limit' || code === 'over_request_rate_limit' || e?.status === 429)
		return 'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.';
	if (/fetch|network/i.test(m)) return 'Tidak bisa terhubung ke server. Periksa koneksi internet.';
	return m ? `Gagal: ${m}` : 'Terjadi kesalahan. Coba lagi.';
}
