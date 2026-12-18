<script lang="ts">
	import { KATEGORI, addDays, kg, todayJakarta } from '#lib/gaslah.ts';
	import type { WeekRow } from '#lib/gaslah-menu.ts';

	// Batang bertumpuk per minggu untuk menu Gaslah. Lebar mengikuti layar (skala 1:1, rapi di HP);
	// total ditulis di atas batang dan angka lengkap ada di tabel <details>.
	let { weeks }: { weeks: WeekRow[] } = $props();

	let w = $state(0);
	const H = 200;
	const TOP = 22;
	const BOTTOM = 36;
	const totals = $derived(weeks.map((r) => KATEGORI.reduce((s, k) => s + r[k.key], 0)));
	const max = $derived(Math.max(1, ...totals));
	const slot = $derived(w / Math.max(weeks.length, 1));
	const bw = $derived(Math.min(64, slot * 0.62));
	const y = (v: number) => (v / max) * (H - TOP - BOTTOM);
	const today = todayJakarta();
	const fmt = new Intl.DateTimeFormat('id-ID', { day: 'numeric', month: 'short', timeZone: 'UTC' });
	const label = (iso: string) => fmt.format(new Date(`${iso}T00:00:00Z`));
	const running = (iso: string) => addDays(iso, 6) >= today;
	const num = new Intl.NumberFormat('id-ID', { maximumFractionDigits: 1 });
</script>

<div class="legend">
	{#each KATEGORI as k (k.key)}<span><i style="background:{k.color}"></i>{k.label}</span>{/each}
</div>
<div class="draw" bind:clientWidth={w}>
	{#if w}
		<svg width={w} height={H} viewBox="0 0 {w} {H}" role="img" aria-label="Berat sampah per minggu, {weeks.map((r, i) => `minggu ${label(r.week)} ${kg(totals[i])}`).join(', ')}">
			<line x1="0" x2={w} y1={H - BOTTOM} y2={H - BOTTOM} class="base" />
			{#each weeks as r, i (r.week)}
				{@const x = i * slot + (slot - bw) / 2}
				<g>
					<title>Minggu {label(r.week)}: {KATEGORI.map((k) => `${k.label} ${kg(r[k.key])}`).join(', ')}</title>
					{#each KATEGORI as k, j (k.key)}
						{@const below = KATEGORI.slice(0, j).reduce((s, kk) => s + r[kk.key], 0)}
						{#if r[k.key] > 0}
							<rect {x} y={H - BOTTOM - y(below + r[k.key])} width={bw} height={y(r[k.key])} fill={k.color} />
						{/if}
					{/each}
					<text x={x + bw / 2} y={H - BOTTOM - y(totals[i]) - 6} text-anchor="middle" class="tot">{num.format(totals[i])}</text>
					<text x={x + bw / 2} y={H - BOTTOM + 15} text-anchor="middle" class="axis">{label(r.week)}</text>
					{#if running(r.week)}<text x={x + bw / 2} y={H - BOTTOM + 29} text-anchor="middle" class="axis">berjalan</text>{/if}
				</g>
			{/each}
		</svg>
	{/if}
</div>
<details>
	<summary class="small">Lihat angka</summary>
	<div class="table-wrap">
		<table>
			<thead><tr><th>Minggu</th>{#each KATEGORI as k (k.key)}<th>{k.label}</th>{/each}<th>Total</th></tr></thead>
			<tbody>
				{#each weeks as r, i (r.week)}
					<tr><td class="nowrap">{label(r.week)}</td>{#each KATEGORI as k (k.key)}<td>{kg(r[k.key])}</td>{/each}<td><strong>{kg(totals[i])}</strong></td></tr>
				{/each}
			</tbody>
		</table>
	</div>
</details>

<style>
	.legend { display: flex; flex-wrap: wrap; gap: 0.3rem 0.8rem; font-size: 0.85rem; margin: 0.6rem 0 0.4rem; }
	.legend i { display: inline-block; width: 0.75rem; height: 0.75rem; border-radius: 2px; margin-right: 0.3rem; vertical-align: -1px; }
	.draw { width: 100%; }
	svg { display: block; }
	.base { stroke: var(--garis); }
	.tot { font-size: 12px; font-weight: 700; fill: var(--teks); }
	.axis { font-size: 11px; fill: var(--teks-lembut); }
	details { margin-top: 0.4rem; }
	summary { cursor: pointer; color: var(--hijau-800); }
</style>
