<script lang="ts">
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { data } = $props();
</script>

<svelte:head><title>Panduan Praktis · EduSampah</title></svelte:head>

<main class="container">
	<h1>Panduan praktis</h1>
	<p class="muted">Langkah demi langkah mengelola sampah di rumah, lengkap dengan daftar alat dan bahan.</p>
	{#if data.guides.length}
		<div class="grid">
			{#each data.guides as g (g.id)}
				<a class="card" href="/panduan/{g.slug}">
					{#if g.cover}<img class="card-img" src={fileUrl(g, g.cover, '600x0')} alt="" loading="lazy" />{/if}
					<div class="card-body">
						<span><span class="badge badge-{g.category}">{label('category', g.category)}</span></span>
						<h3>{g.title}</h3>
						<p class="muted">{g.summary}</p>
					</div>
				</a>
			{/each}
		</div>
	{:else}
		<p class="empty">Belum ada panduan.</p>
	{/if}
</main>
