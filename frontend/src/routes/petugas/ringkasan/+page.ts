import { loadStats, periodRange } from '#lib/gaslah.ts';

export async function load({ url, parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const periode = url.searchParams.get('periode');
	return { stats: await loadStats(periodRange(periode)), periode };
}
