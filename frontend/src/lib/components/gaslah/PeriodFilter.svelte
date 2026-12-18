<script lang="ts">
	import { page } from '$app/state';
	import { setQuery } from '#lib/url.ts';
	import { PERIODE, periode } from '#lib/gaslah.ts';

	// Periode disimpan di URL (?periode=minggu|bulan|tahun) supaya bisa dibagikan dan bertahan saat dimuat ulang.
	const current = $derived(periode(page.url.searchParams.get('periode')).key);
</script>

<div class="period" role="group" aria-label="Periode">
	{#each PERIODE as p (p.key)}
		<button type="button" aria-pressed={current === p.key} onclick={() => setQuery({ periode: p.key === 'minggu' ? '' : p.key })}>
			{p.label}
		</button>
	{/each}
</div>

<style>
	.period { display: inline-flex; border: 2px solid var(--hijau-500); border-radius: 999px; overflow: hidden; }
	button { font: inherit; font-weight: 600; padding: 0.4rem 0.9rem; border: 0; background: #fff; color: var(--hijau-800); cursor: pointer; }
	button + button { border-left: 2px solid var(--hijau-500); }
	button[aria-pressed='true'] { background: var(--hijau-500); color: var(--hijau-900); }
</style>
