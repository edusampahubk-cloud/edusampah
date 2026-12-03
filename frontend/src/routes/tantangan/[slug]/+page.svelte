<script lang="ts">
	import { load as loadProgress, save, dayOf, todayISO, type ChallengeProgress } from '#lib/progress.ts';

	let { data } = $props();
	const c = $derived(data.challenge);
	const tasks = $derived((c.daily_tasks ?? []) as string[]);
	const days = $derived(Array.from({ length: c.duration_days }, (_, i) => i + 1));

	let mine = $state<ChallengeProgress | undefined>();
	$effect.pre(() => {
		mine = loadProgress().challenge[c.slug];
	});
	const today = $derived(mine ? dayOf(mine.start) : 0);
	const complete = $derived(!!mine && mine.done.length >= c.duration_days);

	function persist() {
		const p = loadProgress();
		if (mine) p.challenge[c.slug] = $state.snapshot(mine);
		else delete p.challenge[c.slug];
		save(p);
	}

	function start() {
		mine = { start: todayISO(), done: [] };
		persist();
	}

	function toggle(day: number) {
		if (!mine || day > today) return; // a future day cannot be ticked yet
		mine.done = mine.done.includes(day) ? mine.done.filter((d) => d !== day) : [...mine.done, day].sort((a, b) => a - b);
		persist();
	}

	function reset() {
		if (!confirm('Hapus progres tantangan ini dan mulai dari awal?')) return;
		mine = undefined;
		persist();
	}
</script>

<svelte:head><title>{c.title} · Tantangan EduSampah</title></svelte:head>

<main class="container wrap">
	<p><a href="/tantangan">← Semua tantangan</a></p>
	<span class="badge">{c.duration_days} hari</span>
	<h1>{c.title}</h1>
	<p>{c.description}</p>

	{#if tasks.length}
		<section class="tasks">
			<h2>Tugas setiap hari</h2>
			<ul>{#each tasks as t, i (i)}<li>{t}</li>{/each}</ul>
		</section>
	{/if}

	{#if !mine}
		<button class="btn" onclick={start}>Mulai tantangan hari ini</button>
	{:else}
		{#if complete}
			<div class="done" aria-live="polite">
				<p class="medal">🏅</p>
				<h2>Selamat! Badge “{c.badge_name || 'Tantangan Selesai'}” kamu raih.</h2>
				<p>Kamu menyelesaikan {c.duration_days} hari tantangan. Ajak keluarga dan tetangga untuk ikut!</p>
			</div>
		{:else}
			<p>
				Dimulai {new Date(mine.start).toLocaleDateString('id-ID', { dateStyle: 'long' })} ·
				<strong>{mine.done.length}/{c.duration_days}</strong> hari selesai
				{#if today > c.duration_days}· waktu tantangan sudah lewat, kamu masih bisa melengkapi hari yang terlewat{/if}
			</p>
		{/if}

		<h2>Checklist harian</h2>
		<p class="muted">Centang hari yang sudah kamu jalankan. Hari berikutnya bisa dicentang saat tanggalnya tiba.</p>
		<div class="days">
			{#each days as d (d)}
				<button
					class="day"
					class:checked={mine.done.includes(d)}
					class:today={d === today}
					disabled={d > today}
					aria-pressed={mine.done.includes(d)}
					onclick={() => toggle(d)}
				>
					<span class="num">Hari {d}</span>
					<span aria-hidden="true">{mine.done.includes(d) ? '✓' : d > today ? '🔒' : '○'}</span>
				</button>
			{/each}
		</div>
		<button class="btn btn-bahaya reset" onclick={reset}>Ulang dari awal</button>
	{/if}
</main>

<style>
	.wrap { max-width: 820px; }
	.tasks { background: var(--hijau-50); border-radius: var(--radius); padding: 0.5rem 1.25rem; margin-bottom: 1.5rem; }
	.days { display: grid; grid-template-columns: repeat(auto-fill, minmax(90px, 1fr)); gap: 0.5rem; margin: 1rem 0 1.5rem; }
	.day {
		display: flex; flex-direction: column; align-items: center; gap: 0.2rem; padding: 0.6rem; font: inherit;
		border: 2px solid var(--garis); border-radius: 10px; background: #fff; cursor: pointer; color: var(--teks);
	}
	.day:disabled { opacity: 0.55; cursor: not-allowed; }
	.day.today { border-color: var(--hijau-500); }
	.day.checked { background: var(--hijau-500); border-color: var(--hijau-500); color: var(--hijau-900); font-weight: 700; }
	.num { font-size: 0.85rem; }
	.done { text-align: center; background: var(--hijau-50); border: 2px solid var(--hijau-300); border-radius: var(--radius); padding: 1rem; }
	.medal { font-size: 3.5rem; margin: 0; }
	.reset { margin-top: 0.5rem; }
</style>
