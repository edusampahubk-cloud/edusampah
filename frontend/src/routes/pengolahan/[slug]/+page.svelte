<script lang="ts">
	import MethodCard from '#lib/components/MethodCard.svelte';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { data } = $props();
	const m = $derived(data.method);
	const guide = $derived(m.expand?.guide);
	const lists = $derived(
		[
			['♻ Sampah yang bisa diolah', m.inputs],
			['🌱 Hasilnya', m.outputs],
			['👍 Manfaat', m.benefits]
		].filter(([, xs]) => Array.isArray(xs) && xs.length) as [string, string[]][]
	);
</script>

<svelte:head>
	<title>{m.title} · Pengolahan Sampah · EduSampah</title>
	<meta name="description" content={m.summary} />
</svelte:head>

<main class="container">
	<p><a href="/pengolahan">← Semua contoh pengolahan</a></p>
	<div class="badges">
		<span class="badge badge-{m.category}">Sampah {label('category', m.category)}</span>
		{#if m.difficulty}<span class="badge badge-residu">Tingkat: {label('difficulty', m.difficulty)}</span>{/if}
		{#if m.duration}<span class="badge badge-umum">⏱ {m.duration}</span>{/if}
	</div>
	<h1>{m.title}</h1>
	<p class="lead">{m.summary}</p>

	{#if m.cover}<img class="cover" src={fileUrl(m, m.cover)} alt="" />{/if}

	{#if lists.length}
		<section class="facts">
			{#each lists as [title, xs] (title)}
				<div>
					<h2>{title}</h2>
					<ul>{#each xs as x, i (i)}<li>{x}</li>{/each}</ul>
				</div>
			{/each}
		</section>
	{/if}

	{#if guide?.published}
		<aside class="guide">
			<div>
				<strong>Mau langsung praktik?</strong>
				<p>Ikuti panduan langkah demi langkah lengkap dengan daftar alat dan bahan.</p>
			</div>
			<a class="btn" href="/panduan/{guide.slug}">Buka panduan: {guide.title}</a>
		</aside>
	{/if}

	<article class="prose">
		<!-- Body is rich text written by admins in the dashboard editor (trusted). -->
		{@html m.body}
	</article>

	{#if data.others.length}
		<section class="section">
			<h2>Contoh pengolahan lainnya</h2>
			<div class="grid">
				{#each data.others as o (o.id)}<MethodCard m={o} />{/each}
			</div>
		</section>
	{/if}
</main>

<style>
	.lead { font-size: 1.1rem; max-width: 720px; }
	.cover { border-radius: var(--radius); max-height: 420px; width: 100%; object-fit: cover; margin-bottom: 1.5rem; }
	.facts { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1rem; margin: 1.5rem 0; }
	.facts > div { background: var(--hijau-50); border-radius: var(--radius); padding: 0.25rem 1.25rem 0.75rem; }
	.facts h2 { font-size: 1.05rem; }
	.facts ul { padding-left: 1.1rem; margin: 0; }
	.guide {
		display: flex; flex-wrap: wrap; gap: 1rem; align-items: center; justify-content: space-between;
		border: 2px solid var(--hijau-300); border-radius: var(--radius); padding: 1rem 1.25rem; margin-bottom: 1.5rem;
	}
	.guide p { margin: 0.2rem 0 0; }
</style>
