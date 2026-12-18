// Menu Gaslah (SPEC §3.6): olah data RPC gaslah_public() menjadi angka ringkasan, kelompok RW,
// jadwal 14 hari, dan teks laporan WhatsApp. Data publik ini tanpa nama warga.
import { sb, must } from '#lib/supabase.ts';
import { HARI, addDays, isoDow, jam, kg, todayJakarta } from '#lib/gaslah.ts';

export type Habit = 'rutin' | 'kadang' | 'belum' | 'kosong';
export const HABIT: Record<Habit, { label: string; color: string }> = {
	rutin: { label: 'Rutin memilah', color: '#7cb342' },
	kadang: { label: 'Kadang memilah', color: '#f9a825' },
	belum: { label: 'Belum memilah, perlu didampingi', color: '#c62828' },
	kosong: { label: 'Belum ada angkutan (4 minggu)', color: '#bdbdbd' }
};

export type WeekRow = {
	week: string;
	organik: number;
	anorganik: number;
	b3: number;
	residu: number;
	campur: number;
	pickups: number;
	households: number;
	households_sorted: number;
};
export type RtPublic = {
	id: string;
	rt: string;
	rw: string;
	kelurahan: string;
	kecamatan: string;
	days: number[];
	start_time: string;
	end_time: string;
	note: string;
	pickups: number;
	sorted: number;
	terpilah_kg: number;
	houses: Habit[];
};
export type GaslahPublic = {
	today: string;
	week_start: string;
	weeks: WeekRow[];
	rts: RtPublic[];
	setor: { days: number[]; time: string; note: string };
};

export async function loadGaslah(): Promise<GaslahPublic> {
	const d = must(await sb.rpc('gaslah_public')) as GaslahPublic;
	return {
		...d,
		weeks: d.weeks.map((w) => ({ ...w, ...nums(w, ['organik', 'anorganik', 'b3', 'residu', 'campur']) })),
		rts: d.rts.map((r) => ({ ...r, terpilah_kg: Number(r.terpilah_kg) }))
	};
}
function nums<T extends Record<string, unknown>>(o: T, keys: string[]) {
	return Object.fromEntries(keys.map((k) => [k, Number(o[k] ?? 0)]));
}

export const terpilah = (w: Pick<WeekRow, 'organik' | 'anorganik' | 'b3' | 'residu'>) => w.organik + w.anorganik + w.b3 + w.residu;
export const pct = (part: number, whole: number) => (whole ? Math.round((part / whole) * 100) : 0);

export const rtNo = (r: { rt: string }) => r.rt.padStart(2, '0');
export const rwNo = (r: { rw: string }) => r.rw.padStart(2, '0');

/** Minggu berjalan, minggu lalu, dan dua minggu penuh terakhir (untuk judul grafik). */
export function weekSummary(d: GaslahPublic) {
	const w = d.weeks;
	const now = w[w.length - 1];
	const prev = w[w.length - 2];
	const nowPct = pct(now.households_sorted, now.households);
	const prevPct = pct(prev.households_sorted, prev.households);
	return {
		now,
		prev,
		pct: nowPct,
		delta: now.households && prev.households ? nowPct - prevPct : null,
		terpilah: terpilah(now),
		full: [w[w.length - 3], w[w.length - 2]].map(terpilah)
	};
}

export type RwGroup = { key: string; rw: string; kelurahan: string; rts: RtPublic[]; pickups: number; sorted: number; terpilah_kg: number; perlu: number };

/** RT dikelompokkan per RW (dan kelurahan, karena nomor RW bisa sama di kelurahan berbeda). */
export function rwGroups(rts: RtPublic[]): RwGroup[] {
	const map = new Map<string, RwGroup>();
	for (const r of rts) {
		const key = `${r.kelurahan}|${r.rw}`;
		const g = map.get(key) ?? { key, rw: r.rw, kelurahan: r.kelurahan, rts: [], pickups: 0, sorted: 0, terpilah_kg: 0, perlu: 0 };
		g.rts.push(r);
		g.pickups += r.pickups;
		g.sorted += r.sorted;
		g.terpilah_kg += r.terpilah_kg;
		g.perlu += r.houses.filter((h) => h === 'belum').length;
		map.set(key, g);
	}
	return [...map.values()];
}

export const rwLabel = (g: { rw: string; kelurahan: string }, many: boolean) => `RW ${rwNo(g)}${many ? ` ${g.kelurahan}` : ''}`;
/** Nama kelurahan hanya perlu ditulis jika RT yang dilayani ada di lebih dari satu kelurahan. */
export const manyKelurahan = (rts: RtPublic[]) => new Set(rts.map((r) => r.kelurahan)).size > 1;

export type Agenda = { date: string; start: string; end: string | null; kind: 'angkut' | 'setor'; title: string; where: string };

/** Jadwal satu hari: angkut per RW (RT-RT-nya digabung) dan timbang & setor. */
export function agendaFor(d: GaslahPublic, dow: number, date = ''): Agenda[] {
	const many = manyKelurahan(d.rts);
	const out: Agenda[] = [];
	for (const g of rwGroups(d.rts.filter((r) => r.days.includes(dow)))) {
		const start = g.rts.map((r) => r.start_time).sort()[0];
		const end = g.rts.map((r) => r.end_time).sort().at(-1) ?? null;
		out.push({ date, start, end, kind: 'angkut', title: 'Angkut sampah terpilah', where: `${rwLabel(g, many)}, RT ${g.rts.map(rtNo).join(', ')}` });
	}
	if (d.setor.days.includes(dow)) out.push({ date, start: d.setor.time, end: null, kind: 'setor', title: d.setor.note || 'Timbang dan setor ke bank sampah', where: 'Semua RW' });
	return out.sort((a, b) => a.start.localeCompare(b.start));
}

export function weekly(d: GaslahPublic) {
	return HARI.map((h, i) => ({ hari: h, dow: i + 1, items: agendaFor(d, i + 1) }));
}

/** Jadwal mulai hari ini sampai `days` hari ke depan. */
export function upcoming(d: GaslahPublic, days = 14): Agenda[] {
	const today = todayJakarta();
	const out: Agenda[] = [];
	for (let i = 0; i < days; i++) {
		const date = addDays(today, i);
		out.push(...agendaFor(d, isoDow(date), date));
	}
	return out;
}

/** Jam sekarang di Asia/Jakarta, "HH:MM". */
function nowJakarta(): string {
	return new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Jakarta', hour: '2-digit', minute: '2-digit', hour12: false }).format(new Date());
}

/** Angkut berikutnya: hari ini yang belum selesai, atau hari berikutnya. */
export function nextPickup(list: Agenda[]): Agenda | null {
	const today = todayJakarta();
	const now = nowJakarta();
	return list.find((a) => a.kind === 'angkut' && (a.date > today || (a.end ?? a.start).slice(0, 5) > now)) ?? null;
}

const hariTgl = new Intl.DateTimeFormat('id-ID', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });
const hariTglPendek = new Intl.DateTimeFormat('id-ID', { weekday: 'short', day: 'numeric', month: 'short', timeZone: 'UTC' });
const tglPanjang = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'long', timeZone: 'UTC' });
const tglTahun = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' });
const d0 = (iso: string) => new Date(`${iso}T00:00:00Z`);
const kapital = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);

export const hariTanggal = (iso: string) => kapital(hariTgl.format(d0(iso)));
export const hariTanggalPendek = (iso: string) => kapital(hariTglPendek.format(d0(iso)));
export const tanggalPanjang = (iso: string) => tglPanjang.format(d0(iso));

/** Teks laporan mingguan untuk ditempel ke grup WhatsApp RW. */
export function reportText(d: GaslahPublic, perlu: number, next: Agenda | null): string {
	const s = weekSummary(d);
	const groups = rwGroups(d.rts);
	const many = manyKelurahan(d.rts);
	const end = addDays(d.week_start, 6);
	const lines = [
		`Laporan GASLAH, minggu ${tglPanjang.format(d0(d.week_start))} – ${tglTahun.format(d0(end))}`,
		groups.map((g) => rwLabel(g, many)).join(' & '),
		'',
		`• Sampah terpilah: ${kg(s.terpilah)} (organik ${kg(s.now.organik)}, anorganik ${kg(s.now.anorganik)}${s.now.b3 ? `, B3 ${kg(s.now.b3)}` : ''}${s.now.residu ? `, residu ${kg(s.now.residu)}` : ''})`,
		`• Belum terpilah: ${kg(s.now.campur)}`,
		`• Rumah sudah memilah: ${s.pct}%`,
		`• Rumah perlu didampingi: ${perlu}`,
		...groups.map((g) => `• ${rwLabel(g, many)}: ${pct(g.sorted, g.pickups)}% memilah (4 minggu)`)
	];
	if (next) lines.push('', `Angkut berikutnya: ${hariTanggal(next.date)}, ${jam(next.start)}, ${next.where}.`);
	lines.push('Yuk pisahkan sampah organik dan anorganik sebelum diangkut.');
	return lines.join('\n');
}

/** Baris RPC household_habits (admin & petugas; dibatasi RLS). */
export type HouseHabit = {
	household_id: string;
	name: string;
	address: string | null;
	phone: string | null;
	rt_id: string;
	rt: string;
	rw: string;
	kelurahan: string;
	pickup_order: number;
	total: number;
	campur: number;
	last_date: string | null;
	last_campur: boolean | null;
	habit: Habit;
};

export async function loadHabits(): Promise<HouseHabit[]> {
	return must(await sb.rpc('household_habits')) as HouseHabit[];
}
