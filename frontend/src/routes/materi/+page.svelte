<script lang="ts">
	import Pagination from '#lib/components/Pagination.svelte';
	import { fileUrl } from '#lib/pb.ts';
	import { labels, label } from '#lib/labels.ts';
	import { setQuery } from '#lib/url.ts';

	let { data } = $props();
</script>

<svelte:head><title>Materi Edukasi · EduSampah</title></svelte:head>

<main class="container">
	<h1>Materi edukasi</h1>
	<p class="muted">Bacaan singkat seputar jenis sampah, cara memilah, dan pengelolaan sampah di rumah.</p>

	<div class="filters">
		<input type="search" placeholder="Cari judul materi…" aria-label="Cari judul materi" value={data.q} oninput={(e) => setQuery({ q: e.currentTarget.value })} />
		<select aria-label="Kategori sampah" value={data.category} onchange={(e) => setQuery({ kategori: e.currentTarget.value })}>
			<option value="">Semua kategori</option>
			{#each Object.entries(labels.category) as [code, text] (code)}<option value={code}>{text}</option>{/each}
		</select>
	</div>

	{#if data.list.items.length}
		<div class="grid">
			{#each data.list.items as a (a.id)}
				<a class="card" href="/materi/{a.slug}">
					{#if a.cover}<img class="card-img" src={fileUrl(a, a.cover, '600x0')} alt="" loading="lazy" />{/if}
					<div class="card-body">
						<span><span class="badge badge-{a.category}">{label('category', a.category)}</span></span>
						<h3>{a.title}</h3>
						<p class="muted">{a.excerpt}</p>
					</div>
				</a>
			{/each}
		</div>
		<Pagination current={data.list.page} total={data.list.totalPages} />
	{:else}
		<p class="empty">Belum ada materi yang cocok.</p>
	{/if}
</main>
