<script lang="ts">
	import MethodCard from '#lib/components/MethodCard.svelte';
	import { labels } from '#lib/labels.ts';
	import { setQuery } from '#lib/url.ts';

	let { data } = $props();
</script>

<svelte:head><title>Contoh Pengolahan Sampah · EduSampah</title></svelte:head>

<main class="container">
	<h1>Contoh pengolahan sampah</h1>
	<p class="muted">
		Sampah yang sudah dipilah bisa diolah menjadi sesuatu yang berguna. Kenali caranya, bahan yang bisa dipakai, hasilnya, dan tingkat
		kesulitannya, lalu pilih yang paling cocok untuk rumahmu.
	</p>

	<div class="filters">
		<select aria-label="Jenis sampah" value={data.category} onchange={(e) => setQuery({ kategori: e.currentTarget.value })}>
			<option value="">Semua jenis sampah</option>
			{#each Object.entries(labels.category) as [code, text] (code)}<option value={code}>{text}</option>{/each}
		</select>
	</div>

	{#if data.methods.length}
		<div class="grid">
			{#each data.methods as m (m.id)}<MethodCard {m} />{/each}
		</div>
	{:else}
		<p class="empty">Belum ada contoh pengolahan untuk jenis sampah ini.</p>
	{/if}
</main>
