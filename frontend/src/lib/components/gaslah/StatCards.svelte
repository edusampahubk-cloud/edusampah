<script lang="ts">
	import { KATEGORI, kg, type Totals } from '#lib/gaslah.ts';

	let { totals, note = '' }: { totals: Totals; note?: string } = $props();
</script>

<div class="stats">
	<div class="stat total">
		<span class="lbl">Total terkumpul</span>
		<span class="num">{kg(totals.total)}</span>
		<span class="muted small">{totals.pickups} kali diambil{note ? ` · ${note}` : ''}</span>
	</div>
	{#each KATEGORI as k (k.key)}
		<div class="stat" style="--c: {k.color}">
			<span class="lbl"><span class="dot" aria-hidden="true"></span>{k.label}</span>
			<span class="num">{kg(totals[k.key])}</span>
			<span class="muted small">{totals.total ? Math.round((totals[k.key] / totals.total) * 100) : 0}%</span>
		</div>
	{/each}
</div>

<style>
	.stats { display: grid; grid-template-columns: repeat(2, 1fr); gap: 0.6rem; }
	@media (min-width: 700px) { .stats { grid-template-columns: 1.4fr repeat(4, 1fr); } }
	.stat { background: #fff; border: 1px solid var(--garis); border-left: 5px solid var(--c, var(--hijau-500)); border-radius: 10px; padding: 0.7rem 0.9rem; display: flex; flex-direction: column; }
	.total { grid-column: 1 / -1; background: var(--hijau-50); }
	@media (min-width: 700px) { .total { grid-column: auto; } }
	.lbl { font-weight: 600; font-size: 0.9rem; display: flex; align-items: center; gap: 0.35rem; }
	.dot { width: 0.7rem; height: 0.7rem; border-radius: 50%; background: var(--c); }
	.num { font-size: 1.4rem; font-weight: 800; color: var(--teks); }
	.total .num { color: var(--hijau-800); font-size: 1.7rem; }
</style>
