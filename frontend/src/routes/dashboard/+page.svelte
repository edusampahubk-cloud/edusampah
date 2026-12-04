<script lang="ts">
	let { data } = $props();
</script>

<svelte:head><title>Dashboard · EduSampah</title></svelte:head>

<h1>Ringkasan</h1>
<p class="muted">Kelola konten edukasi EduSampah. Konten yang belum diterbitkan tidak terlihat oleh pengunjung.</p>
<div class="grid">
	{#each data.counts as c (c.key)}
		<a class="card" href="/dashboard/{c.key}">
			<div class="card-body">
				<h3>{c.title}</h3>
				<p class="num">{c.total}</p>
				<p class="muted">{c.published} terbit · {c.total - c.published} disembunyikan</p>
			</div>
		</a>
	{/each}
</div>
<p class="note">⚠ Konten awal ditulis otomatis sebagai contoh. Tinjau isinya, terutama takaran, waktu, dan catatan keamanan, sebelum situs dibuka ke publik.</p>

<style>
	.num { font-size: 2.2rem; font-weight: 800; color: var(--hijau-800); }
	.note { margin-top: 1.5rem; background: #fff8e1; border-left: 4px solid var(--peringatan); padding: 0.75rem 1rem; border-radius: 8px; }
</style>
