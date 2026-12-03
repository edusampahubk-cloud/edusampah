<script lang="ts">
	import InnovationCard from '#lib/components/InnovationCard.svelte';
	import Pagination from '#lib/components/Pagination.svelte';
	import { labels } from '#lib/labels.ts';
	import { setQuery } from '#lib/url.ts';

	let { data } = $props();
	const f = $derived(data.f);
	const active = $derived(Object.values(f).some(Boolean));
</script>

<svelte:head><title>Direktori Inovasi · EduSampah</title></svelte:head>

<main class="container">
	<h1>Direktori inovasi</h1>
	<p class="muted">Inovasi pengelolaan sampah hasil KKN Tematik Sampah Tuntas 2026 bersama warga Bandung Raya. <a href="/peta">Lihat di peta →</a></p>

	<div class="filters">
		<input type="search" placeholder="Cari judul inovasi…" aria-label="Cari judul inovasi" value={f.q} oninput={(e) => setQuery({ q: e.currentTarget.value })} />
		<select aria-label="Jenis inovasi" value={f.jenis} onchange={(e) => setQuery({ jenis: e.currentTarget.value })}>
			<option value="">Semua jenis</option>
			{#each Object.entries(labels.types) as [code, text] (code)}<option value={code}>{text}</option>{/each}
		</select>
		<select aria-label="Aspek pengelolaan" value={f.aspek} onchange={(e) => setQuery({ aspek: e.currentTarget.value })}>
			<option value="">Semua aspek</option>
			{#each Object.entries(labels.aspects) as [code, text] (code)}<option value={code}>{text}</option>{/each}
		</select>
		<select aria-label="Kabupaten/Kota" value={f.wilayah} onchange={(e) => setQuery({ wilayah: e.currentTarget.value, kecamatan: '' })}>
			<option value="">Semua kab/kota</option>
			{#each Object.keys(labels.regency) as r (r)}<option value={r}>{r}</option>{/each}
		</select>
		<select aria-label="Kecamatan" value={f.kecamatan} onchange={(e) => setQuery({ kecamatan: e.currentTarget.value })}>
			<option value="">Semua kecamatan</option>
			{#each data.districts as d (d)}<option value={d}>{d}</option>{/each}
		</select>
		<select aria-label="Perguruan tinggi" value={f.pts} onchange={(e) => setQuery({ pts: e.currentTarget.value })}>
			<option value="">Semua PTS</option>
			{#each data.institutions as n (n)}<option value={n}>{n}</option>{/each}
		</select>
		<label class="check">
			<input type="checkbox" checked={!!f.pemenang} onchange={(e) => setQuery({ pemenang: e.currentTarget.checked ? '1' : '' })} />
			🏆 Hanya pemenang
		</label>
	</div>

	<p class="muted" aria-live="polite">
		{data.list.totalItems} inovasi ditemukan
		{#if active}· <a href="/inovasi">hapus filter</a>{/if}
	</p>

	{#if data.list.items.length}
		<div class="grid">
			{#each data.list.items as item (item.id)}<InnovationCard {item} />{/each}
		</div>
		<Pagination current={data.list.page} total={data.list.totalPages} />
	{:else}
		<p class="empty">Belum ada inovasi yang cocok dengan filter ini.</p>
	{/if}
</main>

<style>
	.check { display: flex; align-items: center; gap: 0.5rem; font-weight: 600; }
	.check input { width: 1.2rem; height: 1.2rem; accent-color: var(--hijau-800); }
</style>
