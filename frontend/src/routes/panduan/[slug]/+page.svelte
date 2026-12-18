<script lang="ts">
	import { imageUrl } from '#lib/supabase.ts';
	import { label } from '#lib/labels.ts';

	type Step = { title: string; body: string; image?: string };
	let { data } = $props();
	const g = $derived(data.guide);
	const steps = $derived((g.steps ?? []) as Step[]);
	const materials = $derived((g.materials ?? []) as string[]);
</script>

<svelte:head>
	<title>{g.title} · EduSampah</title>
	<meta name="description" content={g.summary} />
</svelte:head>

<main class="container">
	<article class="prose">
		<p><a href="/panduan">← Semua panduan</a></p>
		<span class="badge badge-{g.category}">{label('category', g.category)}</span>
		<h1>{g.title}</h1>
		<p class="muted">{g.summary}</p>
		{#if g.cover}<img src={imageUrl(g.cover)} alt="" />{/if}

		{#if materials.length}
			<section class="materials">
				<h2>Alat dan bahan</h2>
				<p class="muted">Centang yang sudah kamu siapkan.</p>
				<ul>
					{#each materials as m, i (i)}
						<li><label><input type="checkbox" /> {m}</label></li>
					{/each}
				</ul>
			</section>
		{/if}

		<h2>Langkah-langkah</h2>
		<ol class="steps">
			{#each steps as s, i (i)}
				<li>
					<h3>{s.title}</h3>
					<p class="pre-line">{s.body}</p>
					{#if s.image}<img src={imageUrl(s.image)} alt="Langkah {i + 1}: {s.title}" loading="lazy" />{/if}
				</li>
			{/each}
		</ol>
	</article>
</main>

<style>
	.materials { background: var(--hijau-50); border-radius: var(--radius); padding: 0.5rem 1.25rem 1rem; margin: 1.5rem 0; }
	.materials ul { list-style: none; padding: 0; }
	.materials label { font-weight: 400; display: flex; gap: 0.6rem; align-items: center; padding: 0.25rem 0; }
	.materials input { width: 1.2rem; height: 1.2rem; accent-color: var(--hijau-800); }
	.steps { padding-left: 1.4rem; }
	.steps li { margin-bottom: 1.5rem; }
	.steps h3 { margin-bottom: 0.25rem; }
</style>
