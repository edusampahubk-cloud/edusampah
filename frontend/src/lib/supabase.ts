import { createClient } from '@supabase/supabase-js';
import { PUBLIC_SUPABASE_ANON_KEY, PUBLIC_SUPABASE_URL } from '$app/env/public';

// Satu klien untuk seluruh aplikasi. Sesi login disimpan di localStorage oleh supabase-js.
export const sb = createClient(PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY, {
	auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true, flowType: 'pkce' }
});

/** URL publik gambar di bucket `konten` (sampul, gambar langkah). */
export function imageUrl(path: string | null | undefined): string {
	return path ? sb.storage.from('konten').getPublicUrl(path).data.publicUrl : '';
}

export type Paged<T> = { items: T[]; page: number; perPage: number; totalItems: number; totalPages: number };

/** Rentang baris untuk halaman ke-`page` (mulai 1). */
export function range(page: number, perPage: number): [number, number] {
	const from = (page - 1) * perPage;
	return [from, from + perPage - 1];
}

export function paged<T>(items: T[] | null, count: number | null, page: number, perPage: number): Paged<T> {
	const totalItems = count ?? 0;
	return { items: items ?? [], page, perPage, totalItems, totalPages: Math.max(1, Math.ceil(totalItems / perPage)) };
}

/** Pesan error Supabase/Postgres dalam bahasa Indonesia. */
export function errorText(err: unknown): string {
	const e = err as { code?: string; message?: string; status?: number; name?: string } | null;
	const m = e?.message ?? '';
	if (e?.name === 'TypeError' || /fetch|network/i.test(m)) return 'Tidak bisa terhubung ke server. Periksa koneksi internet.';
	if (e?.code === '42501' || e?.status === 401 || e?.status === 403) return 'Akses ditolak. Sesi mungkin berakhir; silakan masuk lagi.';
	if (e?.code === '23505') return 'Data yang sama sudah ada (misalnya slug, RT, atau catatan hari ini).';
	if (e?.code === '23514') return m && !/violates check constraint/.test(m) ? m : 'Isian tidak sesuai aturan. Periksa kembali.';
	if (e?.code === '23503') return 'Data masih dipakai di tempat lain, jadi tidak bisa dihapus.';
	if (e?.code === '22P02' || e?.code === '22007') return 'Format isian tidak valid.';
	return m ? `Gagal: ${m}` : 'Terjadi kesalahan. Coba lagi.';
}

/** Lempar error Supabase supaya bisa ditangkap `try/catch` di komponen. */
export function must<T>(res: { data: T; error: unknown }): NonNullable<T> {
	if (res.error) throw res.error;
	return res.data as NonNullable<T>;
}
