import { sb, must } from '#lib/supabase.ts';
import { todayJakarta } from '#lib/gaslah.ts';

export type RouteRow = {
	rt_id: string;
	rt_label: string;
	start_time: string;
	end_time: string;
	rt_note: string;
	household_id: string;
	name: string;
	address: string | null;
	phone: string | null;
	pickup_order: number;
	pickup_eta: string | null;
	pickup_id: string | null;
	pickup_status: string | null;
	total_kg: number | null;
};

export async function load({ parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const today = todayJakarta();
	const rows = must(await sb.rpc('route_for', { p_date: today })) as RouteRow[];
	// Kelompokkan per RT, urutan dari database (jam RT, lalu estimasi jam jemput).
	const groups: { rt_id: string; rt_label: string; start_time: string; end_time: string; note: string; rows: RouteRow[] }[] = [];
	for (const r of rows) {
		let g = groups.find((x) => x.rt_id === r.rt_id);
		if (!g) groups.push((g = { rt_id: r.rt_id, rt_label: r.rt_label, start_time: r.start_time, end_time: r.end_time, note: r.rt_note, rows: [] }));
		g.rows.push(r);
	}
	return { today, groups, done: rows.filter((r) => r.pickup_id).length, total: rows.length };
}
