<script lang="ts">
	import { load as loadProgress } from '#lib/progress.ts';

	let { data } = $props();
	const best = loadProgress().quiz;
</script>

<svelte:head><title>Kuis · EduSampah</title></svelte:head>

<main class="container">
	<h1>Kuis interaktif</h1>
	<p class="muted">Uji pemahamanmu. Setiap jawaban langsung disertai pembahasan.</p>
	{#if data.quizzes.length}
		<div class="grid">
			{#each data.quizzes as q (q.id)}
				<a class="card" href="/kuis/{q.slug}">
					<div class="card-body">
						<h3>{q.title}</h3>
						<p class="muted">{q.description}</p>
						{#if best[q.slug] !== undefined}
							<span><span class="badge">Skor terbaik: {best[q.slug]}</span></span>
						{/if}
						<span class="btn btn-outline start">Mulai kuis</span>
					</div>
				</a>
			{/each}
		</div>
	{:else}
		<p class="empty">Belum ada kuis.</p>
	{/if}
</main>

<style>
	.start { align-self: flex-start; margin-top: auto; }
</style>
