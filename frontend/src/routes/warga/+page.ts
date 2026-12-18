import { sb, must } from '#lib/supabase.ts';
import { loadStats, periodRange, todayJakarta } from '#lib/gaslah.ts';

export type Gaslah = {
	rt_id: string;
	rt_label: string;
	days: number[];
	start_time: string;
	end_time: string;
	note: string;
	pickup_eta: string | null;
	petugas_name: string | null;
	petugas_phone: string | null;
};

export async function load({ url, parent }) {
	const { me } = await parent();
	const periode = url.searchParams.get('periode');
	const [gaslah, stats, today] = await Promise.all([
		sb.rpc('my_gaslah').then((r) => (must(r) as Gaslah[])[0] ?? null),
		loadStats(periodRange(periode)),
		sb.from('pickups').select('*').eq('household_id', me.id).eq('pickup_date', todayJakarta()).maybeSingle().then((r) => r.data)
	]);
	return { gaslah, stats, today, periode };
}
