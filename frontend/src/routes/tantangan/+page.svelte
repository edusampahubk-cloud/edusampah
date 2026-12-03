<script lang="ts">
	import { load as loadProgress } from '#lib/progress.ts';

	let { data } = $props();
	const mine = loadProgress().challenge;
</script>

<svelte:head><title>Tantangan Aksi · EduSampah</title></svelte:head>

<main class="container">
	<h1>Tantangan aksi</h1>
	<p class="muted">Pilih satu tantangan, centang setiap hari, dan raih badge. Progres tersimpan di perangkat ini tanpa perlu daftar.</p>
	{#if data.challenges.length}
		<div class="grid">
			{#each data.challenges as c (c.id)}
				{@const p = mine[c.slug]}
				<a class="card" href="/tantangan/{c.slug}">
					<div class="card-body">
						<span><span class="badge">{c.duration_days} hari</span></span>
						<h3>{c.title}</h3>
						<p class="muted">{c.description}</p>
						{#if p}
							{#if p.done.length >= c.duration_days}
								<p><span class="badge badge-award">🏅 {c.badge_name || 'Selesai'}</span></p>
							{:else}
								<div class="bar" aria-label="Progres {p.done.length} dari {c.duration_days} hari">
									<div style="width: {(p.done.length / c.duration_days) * 100}%"></div>
								</div>
								<p class="muted small">Progres saya: {p.done.length}/{c.duration_days} hari</p>
							{/if}
						{/if}
					</div>
				</a>
			{/each}
		</div>
	{:else}
		<p class="empty">Belum ada tantangan.</p>
	{/if}
</main>

<style>
	.bar { height: 8px; background: var(--hijau-100); border-radius: 999px; overflow: hidden; }
	.bar div { height: 100%; background: var(--hijau-500); }
	.small { font-size: 0.9rem; }
</style>
