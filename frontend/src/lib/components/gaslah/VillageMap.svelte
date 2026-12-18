<script lang="ts">
	import { HABIT, rwGroups, rwLabel, manyKelurahan, type RtPublic } from '#lib/gaslah-menu.ts';
	import { isoDow, todayJakarta } from '#lib/gaslah.ts';
	import VillagePanel from './VillagePanel.svelte';

	// Ilustrasi desa: tiap RW satu panel, tiap RT satu baris rumah (urut jemput), warna atap = kebiasaan memilah
	// 4 minggu terakhir. Gerobak tampil di RT yang dijadwalkan hari ini. Tanpa nama rumah (data publik).
	let { rts }: { rts: RtPublic[] } = $props();

	const groups = $derived(rwGroups(rts));
	const many = $derived(manyKelurahan(rts));
	const dow = isoDow(todayJakarta());
	let w = $state(0);
	// Jalan bawah juga skala 1:1: truk dan bank sampah menempel di kanan, pohon mengisi sisa kiri.
	const truckX = $derived(Math.max(6, w - 230));
	const trees = $derived(Array.from({ length: Math.min(6, Math.max(0, Math.floor((truckX - 40) / 70))) }, (_, i) => 24 + i * 70));
</script>

<div class="map">
	<div class="panels">
		{#each groups as g (g.key)}
			<VillagePanel title={rwLabel(g, many)} sub={many ? '' : g.kelurahan} rts={g.rts} {dow} />
		{:else}
			<p class="empty">Belum ada RT yang dilayani.</p>
		{/each}
	</div>

	<div class="street" bind:clientWidth={w} aria-hidden="true">
		{#if w}
			<svg width={w} height="76" viewBox="0 0 {w} 76">
				<rect x="0" y="16" width={w} height="26" fill="#e7ece3" />
				<line x1="0" x2={w} y1="29" y2="29" stroke="#fff" stroke-width="2" stroke-dasharray="14 10" />
				<g transform="translate({truckX}, 6)">
					<rect x="0" y="4" width="58" height="22" rx="3" fill="#2e7d32" />
					<text x="29" y="19" text-anchor="middle" fill="#fff" font-size="10" font-weight="700">GASLAH</text>
					<path d="M58 10 h14 l8 9 v7 h-22z" fill="#e3f2fd" stroke="#2e7d32" stroke-width="1.5" />
					<circle cx="14" cy="28" r="5" fill="#263238" /><circle cx="68" cy="28" r="5" fill="#263238" />
				</g>
				<g transform="translate({w - 100}, 22)">
					<polygon points="0,16 48,0 96,16" fill="#33691e" />
					<rect x="6" y="16" width="84" height="34" fill="#fff" stroke="#33691e" />
					<text x="48" y="38" text-anchor="middle" font-size="11" font-weight="700" fill="#1b3d0f">Bank sampah</text>
				</g>
				{#each trees as x (x)}<circle cx={x} cy="60" r="8" fill="#7cb342" />{/each}
			</svg>
		{/if}
	</div>

	<ul class="legend" aria-label="Arti warna atap rumah">
		{#each Object.entries(HABIT) as [k, h] (k)}<li><i style="background:{h.color}"></i>{h.label}</li>{/each}
		<li>🛒 Gerobak: jadwal angkut hari ini</li>
	</ul>
</div>

<style>
	.map { background: #e8f2e1; border-radius: var(--radius); padding: 0.7rem; }
	.panels { display: grid; gap: 0.7rem; }
	@media (min-width: 900px) { .panels { grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); } }
	.street { margin-top: 0.4rem; }
	.street svg { display: block; }
	.legend { list-style: none; padding: 0; margin: 0.5rem 0 0; display: flex; flex-wrap: wrap; gap: 0.35rem 1rem; font-size: 0.85rem; }
	.legend i { display: inline-block; width: 0.8rem; height: 0.8rem; border-radius: 2px; margin-right: 0.3rem; vertical-align: -1px; }
</style>
