<script lang="ts">
	import { imageUrl } from '#lib/supabase.ts';
	import { label } from '#lib/labels.ts';

	let { data } = $props();
	const a = $derived(data.article);
</script>

<svelte:head>
	<title>{a.title} · EduSampah</title>
	<meta name="description" content={a.excerpt} />
</svelte:head>

<main class="container">
	<article class="prose">
		<p><a href="/materi">← Semua materi</a></p>
		<span class="badge badge-{a.category}">{label('category', a.category)}</span>
		<h1>{a.title}</h1>
		{#if a.excerpt}<p class="lead muted">{a.excerpt}</p>{/if}
		{#if a.cover}<img src={imageUrl(a.cover)} alt="" />{/if}
		<!-- Body is rich text written by admins in the dashboard editor (trusted). -->
		{@html a.body}
	</article>

	{#if data.related.length}
		<aside class="section">
			<h2>Materi terkait</h2>
			<ul>
				{#each data.related as r (r.id)}<li><a href="/materi/{r.slug}">{r.title}</a></li>{/each}
			</ul>
		</aside>
	{/if}
</main>

<style>
	.lead { font-size: 1.1rem; }
</style>
