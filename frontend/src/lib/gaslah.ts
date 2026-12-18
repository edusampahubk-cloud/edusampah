// Helper Gaslah: periode dashboard, tanggal Asia/Jakarta, hari angkut, format kg, statistik.
import { sb, must } from '#lib/supabase.ts';
import type { Role, Status } from '#lib/auth.ts';

export const KATEGORI = [
	{ key: 'organik', label: 'Organik', color: '#7cb342' },
	{ key: 'anorganik', label: 'Anorganik', color: '#1e88e5' },
	{ key: 'b3', label: 'B3', color: '#c62828' },
	{ key: 'residu', label: 'Residu', color: '#757575' },
	{ key: 'campur', label: 'Belum terpilah (campur)', color: '#8d6e63' }
] as const;
export type KategoriKey = (typeof KATEGORI)[number]['key'];

export const PERIODE = [
	{ key: 'minggu', label: '1 minggu', days: 7, bucket: 'day' },
	{ key: 'bulan', label: '1 bulan', days: 30, bucket: 'week' },
	{ key: 'tahun', label: '1 tahun', days: 365, bucket: 'month' }
] as const;
export type PeriodeKey = (typeof PERIODE)[number]['key'];

export const HARI = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu']; // index = isodow - 1

/** Tanggal hari ini di Asia/Jakarta, format YYYY-MM-DD. */
export function todayJakarta(): string {
	return new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Jakarta' }).format(new Date());
}

export function addDays(iso: string, n: number): string {
	const d = new Date(`${iso}T00:00:00Z`);
	d.setUTCDate(d.getUTCDate() + n);
	return d.toISOString().slice(0, 10);
}

/** 1 = Senin … 7 = Minggu */
export function isoDow(iso: string): number {
	const d = new Date(`${iso}T00:00:00Z`).getUTCDay();
	return d === 0 ? 7 : d;
}

export function periode(key: string | null) {
	return PERIODE.find((p) => p.key === key) ?? PERIODE[0];
}

/** Rentang tanggal periode yang berakhir hari ini (termasuk hari ini). */
export function periodRange(key: string | null): { from: string; to: string; bucket: string } {
	const p = periode(key);
	const to = todayJakarta();
	return { from: addDays(to, -(p.days - 1)), to, bucket: p.bucket };
}

export function hariList(days: number[] | null | undefined): string {
	return (days ?? []).slice().sort((a, b) => a - b).map((d) => HARI[d - 1]).join(', ');
}

/** "07:30:00" → "07.30" */
export function jam(t: string | null | undefined): string {
	return t ? t.slice(0, 5).replace(':', '.') : '-';
}

const kgFmt = new Intl.NumberFormat('id-ID', { maximumFractionDigits: 2 });
export function kg(n: number | string | null | undefined): string {
	return `${kgFmt.format(Number(n ?? 0))} kg`;
}

const tglFmt = new Intl.DateTimeFormat('id-ID', { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' });
const tglPendek = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'short', timeZone: 'UTC' });
const blnFmt = new Intl.DateTimeFormat('id-ID', { month: 'short', year: '2-digit', timeZone: 'UTC' });
export function tanggal(iso: string): string {
	return tglFmt.format(new Date(`${iso}T00:00:00Z`));
}
export function bucketLabel(iso: string, bucket: string): string {
	const d = new Date(`${iso}T00:00:00Z`);
	if (bucket === 'month') return blnFmt.format(d);
	if (bucket === 'week') return `mg ${tglPendek.format(d)}`;
	return tglPendek.format(d);
}

export type StatRow = { bucket: string; organik: number; anorganik: number; b3: number; residu: number; campur: number; pickups: number; households: number };
export type Totals = Record<KategoriKey, number> & { total: number; pickups: number };

export async function loadStats(range: { from: string; to: string; bucket: string }, filter: { rt?: string; petugas?: string } = {}) {
	const rows = must(
		await sb.rpc('pickup_stats', {
			p_from: range.from,
			p_to: range.to,
			p_bucket: range.bucket,
			p_rt: filter.rt || null,
			p_petugas: filter.petugas || null
		})
	) as StatRow[];
	const clean = rows.map((r) => ({
		...r,
		organik: Number(r.organik),
		anorganik: Number(r.anorganik),
		b3: Number(r.b3),
		residu: Number(r.residu),
		campur: Number(r.campur)
	}));
	const totals: Totals = { organik: 0, anorganik: 0, b3: 0, residu: 0, campur: 0, total: 0, pickups: 0 };
	for (const r of clean) {
		for (const k of KATEGORI) totals[k.key] += r[k.key];
		totals.pickups += r.pickups;
	}
	totals.total = KATEGORI.reduce((sum, k) => sum + totals[k.key], 0);
	return { rows: fillBuckets(clean, range), totals, bucket: range.bucket };
}

/** Isi bucket kosong supaya grafik tidak melompati hari/minggu/bulan tanpa data. */
function fillBuckets(rows: StatRow[], range: { from: string; to: string; bucket: string }): StatRow[] {
	const map = new Map(rows.map((r) => [r.bucket, r]));
	const out: StatRow[] = [];
	let cur = startOfBucket(range.from, range.bucket);
	for (let i = 0; cur <= range.to && i < 400; i++) {
		out.push(map.get(cur) ?? { bucket: cur, organik: 0, anorganik: 0, b3: 0, residu: 0, campur: 0, pickups: 0, households: 0 });
		cur = nextBucket(cur, range.bucket);
	}
	return out;
}

function startOfBucket(iso: string, bucket: string): string {
	if (bucket === 'month') return iso.slice(0, 8) + '01';
	if (bucket === 'week') return addDays(iso, -(isoDow(iso) - 1));
	return iso;
}

function nextBucket(iso: string, bucket: string): string {
	if (bucket === 'month') {
		const d = new Date(`${iso}T00:00:00Z`);
		d.setUTCMonth(d.getUTCMonth() + 1);
		return d.toISOString().slice(0, 10);
	}
	return addDays(iso, bucket === 'week' ? 7 : 1);
}

/** Signed URL foto bukti (bucket privat), berlaku 1 jam. */
export async function photoUrls(paths: string[]): Promise<Record<string, string>> {
	const list = paths.filter(Boolean);
	if (!list.length) return {};
	const { data } = await sb.storage.from('bukti-angkut').createSignedUrls(list, 3600);
	const out: Record<string, string> = {};
	for (const d of data ?? []) if (d.path && d.signedUrl) out[d.path] = d.signedUrl;
	return out;
}

/** Baris dari RPC admin_list_users. */
export type AdminUser = {
	id: string;
	email: string;
	email_confirmed: boolean;
	role: Role;
	status: Status;
	name: string;
	phone: string | null;
	address: string | null;
	rt_id: string | null;
	rt_label: string | null;
	pickup_eta: string | null;
	created_at: string;
	last_sign_in_at: string | null;
};
