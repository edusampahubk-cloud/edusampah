<script lang="ts">
	import { KATEGORI, bucketLabel, kg, type StatRow } from '#lib/gaslah.ts';

	// Grafik batang bertumpuk per periode (SVG, tanpa library). Angka lengkap ada di tabel <details> untuk aksesibilitas.
	let { rows, bucket, title = 'Sampah terkumpul' }: { rows: StatRow[]; bucket: string; title?: string } = $props();

	const H = 180;
	const PAD_L = 40;
	const PAD_B = 24;
	const totals = $derived(rows.map((r) => KATEGORI.reduce((s, k) => s + r[k.key], 0)));
	const max = $derived(niceMax(Math.max(1, ...totals)));
	const bw = $derived(Math.max(6, Math.min(36, 560 / Math.max(rows.length, 1) - 4)));
	const W = $derived(PAD_L + rows.length * (bw + 4) + 8);
	const every = $derived(Math.ceil(rows.length / 10));

	function niceMax(v: number) {
		const p = 10 ** Math.floor(Math.log10(v));
		return Math.ceil(v / p) * p;
	}
	const y = (v: number) => (v / max) * (H - PAD_B - 8);
	let hover = $state<number | null>(null);
</script>

<figure>
	<figcaption><strong>{title}</strong> <span class="muted small">(kg)</span></figcaption>
	<div class="legend">
		{#each KATEGORI as k (k.key)}<span><i style="background:{k.color}"></i>{k.label}</span>{/each}
	</div>
	<div class="scroll">
		<svg viewBox="0 0 {W} {H}" width={W} height={H} role="img" aria-label="{title} per periode">
			{#each [0, 0.5, 1] as t (t)}
				<line x1={PAD_L} x2={W} y1={H - PAD_B - y(max * t)} y2={H - PAD_B - y(max * t)} class="grid" />
				<text x={PAD_L - 6} y={H - PAD_B - y(max * t) + 4} text-anchor="end" class="axis">{Math.round(max * t * 10) / 10}</text>
			{/each}
			{#each rows as r, i (r.bucket)}
				{@const x = PAD_L + 4 + i * (bw + 4)}
				<g
					role="presentation"
					onmouseenter={() => (hover = i)}
					onmouseleave={() => (hover = null)}
				>
					<rect {x} y={8} width={bw} height={H - PAD_B - 8} fill="transparent" />
					{#each KATEGORI as k, j (k.key)}
						{@const below = KATEGORI.slice(0, j).reduce((s, kk) => s + r[kk.key], 0)}
						{#if r[k.key] > 0}
							<rect {x} y={H - PAD_B - y(below + r[k.key])} width={bw} height={y(r[k.key])} fill={k.color} rx="2" />
						{/if}
					{/each}
					{#if i % every === 0}
						<text x={x + bw / 2} y={H - 6} text-anchor="middle" class="axis">{bucketLabel(r.bucket, bucket)}</text>
					{/if}
				</g>
			{/each}
		</svg>
	</div>
	{#if hover !== null}
		{@const r = rows[hover]}
		<p class="tip small" aria-live="polite">
			<strong>{bucketLabel(r.bucket, bucket)}:</strong>
			{#each KATEGORI as k (k.key)}{k.label} {kg(r[k.key])} · {/each}total {kg(totals[hover])}
		</p>
	{/if}
	<details>
		<summary class="small">Lihat angka</summary>
		<div class="table-wrap">
			<table>
				<thead><tr><th>Periode</th>{#each KATEGORI as k (k.key)}<th>{k.label}</th>{/each}<th>Total</th></tr></thead>
				<tbody>
					{#each rows as r, i (r.bucket)}
						{#if totals[i] > 0}
							<tr><td>{bucketLabel(r.bucket, bucket)}</td>{#each KATEGORI as k (k.key)}<td>{kg(r[k.key])}</td>{/each}<td><strong>{kg(totals[i])}</strong></td></tr>
						{/if}
					{/each}
				</tbody>
			</table>
		</div>
	</details>
</figure>

<style>
	figure { margin: 1rem 0; background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 0.9rem; }
	.legend { display: flex; flex-wrap: wrap; gap: 0.8rem; font-size: 0.85rem; margin: 0.3rem 0 0.5rem; }
	.legend i { display: inline-block; width: 0.75rem; height: 0.75rem; border-radius: 2px; margin-right: 0.3rem; vertical-align: -1px; }
	.scroll { overflow-x: auto; }
	svg { display: block; max-width: none; }
	.grid { stroke: var(--garis); }
	.axis { font-size: 10px; fill: var(--teks-lembut); }
	.tip { margin: 0.4rem 0 0; }
	details { margin-top: 0.5rem; }
	summary { cursor: pointer; color: var(--hijau-800); }
</style>
