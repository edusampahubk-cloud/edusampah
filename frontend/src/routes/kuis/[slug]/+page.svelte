<script lang="ts">
	import { load as loadProgress, save } from '#lib/progress.ts';

	let { data } = $props();
	const total = $derived(data.questions.length);

	let index = $state(0);
	let picked = $state<number | null>(null);
	let correct = $state(0);
	let finished = $state(false);
	let best = $state<number | undefined>(undefined);

	const q = $derived(data.questions[index]);
	const score = $derived(total ? Math.round((correct / total) * 100) : 0);

	function pick(i: number) {
		if (picked !== null) return;
		picked = i;
		if (i === q.answer) correct++;
	}

	function next() {
		if (index + 1 < total) {
			index++;
			picked = null;
			return;
		}
		finished = true;
		const p = loadProgress();
		const prev = p.quiz[data.quiz.slug];
		if (prev === undefined || score > prev) {
			p.quiz[data.quiz.slug] = score;
			save(p);
		}
		best = p.quiz[data.quiz.slug];
	}

	function restart() {
		index = 0;
		picked = null;
		correct = 0;
		finished = false;
	}
</script>

<svelte:head><title>{data.quiz.title} · Kuis EduSampah</title></svelte:head>

<main class="container quiz">
	<p><a href="/kuis">← Semua kuis</a></p>
	<h1>{data.quiz.title}</h1>

	{#if !total}
		<p class="empty">Kuis ini belum punya soal.</p>
	{:else if finished}
		<section class="panel result" aria-live="polite">
			<p class="big">{score}</p>
			<p>Kamu menjawab benar <strong>{correct}</strong> dari <strong>{total}</strong> soal.</p>
			<p class="muted">Skor terbaikmu: {best}. Skor hanya disimpan di perangkat ini.</p>
			<p>{score >= 80 ? 'Hebat! Kamu sudah paham betul.' : score >= 50 ? 'Bagus! Baca materi terkait untuk jadi lebih paham.' : 'Ayo baca materi dulu, lalu coba lagi.'}</p>
			<div class="btn-row">
				<button class="btn" onclick={restart}>Ulangi kuis</button>
				<a class="btn btn-outline" href="/materi">Baca materi</a>
			</div>
		</section>
	{:else}
		<section class="panel">
			<div class="progress" role="progressbar" aria-valuemin="1" aria-valuemax={total} aria-valuenow={index + 1} aria-label="Soal {index + 1} dari {total}">
				<div style="width: {((index + 1) / total) * 100}%"></div>
			</div>
			<p class="muted">Soal {index + 1} dari {total}</p>
			<h2>{q.question}</h2>
			<div class="options">
				{#each q.options as opt, i (i)}
					<button
						class="option"
						class:benar={picked !== null && i === q.answer}
						class:salah={picked === i && i !== q.answer}
						disabled={picked !== null}
						onclick={() => pick(i)}
					>
						<span class="letter">{String.fromCharCode(65 + i)}</span>
						{opt}
						{#if picked !== null && i === q.answer}<span class="sr-only">(jawaban benar)</span>{/if}
					</button>
				{/each}
			</div>
			{#if picked !== null}
				<div class="feedback" class:ok={picked === q.answer} aria-live="polite">
					<strong>{picked === q.answer ? '✓ Benar!' : '✗ Kurang tepat.'}</strong>
					{#if q.explanation}<p>{q.explanation}</p>{/if}
				</div>
				<button class="btn" onclick={next}>{index + 1 < total ? 'Soal berikutnya →' : 'Lihat skor'}</button>
			{/if}
		</section>
	{/if}
</main>

<style>
	.quiz { max-width: 760px; }
	.panel { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); box-shadow: var(--bayangan); padding: 1.25rem; }
	.progress { height: 8px; background: var(--hijau-100); border-radius: 999px; overflow: hidden; }
	.progress div { height: 100%; background: var(--hijau-500); transition: width 0.3s; }
	.options { display: grid; gap: 0.6rem; margin: 1rem 0; }
	.option {
		display: flex; gap: 0.75rem; align-items: center; text-align: left; font: inherit; color: var(--teks);
		padding: 0.8rem 1rem; border: 2px solid var(--garis); border-radius: 10px; background: #fff; cursor: pointer;
	}
	.option:hover:not(:disabled) { border-color: var(--hijau-500); background: var(--hijau-50); }
	.option:disabled { cursor: default; }
	.letter { flex: none; width: 2rem; height: 2rem; display: grid; place-items: center; border-radius: 50%; background: var(--hijau-100); font-weight: 700; }
	.benar { border-color: var(--hijau-800); background: var(--hijau-50); }
	.salah { border-color: var(--bahaya); background: #fdecea; }
	.feedback { border-left: 4px solid var(--bahaya); background: #fdecea; padding: 0.75rem 1rem; border-radius: 8px; margin-bottom: 1rem; }
	.feedback.ok { border-color: var(--hijau-800); background: var(--hijau-50); }
	.feedback p { margin: 0.3rem 0 0; }
	.result { text-align: center; }
	.result .btn-row { justify-content: center; }
	.big { font-size: 4rem; font-weight: 800; color: var(--hijau-800); margin: 0; }
</style>
