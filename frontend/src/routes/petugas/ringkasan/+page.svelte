<script lang="ts">
	import { periode } from '#lib/gaslah.ts';
	import PeriodFilter from '#lib/components/gaslah/PeriodFilter.svelte';
	import StatCards from '#lib/components/gaslah/StatCards.svelte';
	import StackedBars from '#lib/components/gaslah/StackedBars.svelte';

	let { data } = $props();
</script>

<svelte:head><title>Ringkasan · Gaslah</title></svelte:head>

<div class="page-head">
	<h1>Ringkasan</h1>
	<PeriodFilter />
</div>
<p class="muted">Sampah yang terkumpul dari RT yang Anda pegang, {periode(data.periode).label} terakhir.</p>
<StatCards totals={data.stats.totals} />
<StackedBars rows={data.stats.rows} bucket={data.stats.bucket} />
