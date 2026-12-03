<script lang="ts">
	import InnovationCard from '#lib/components/InnovationCard.svelte';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { data } = $props();
	const fmt = new Intl.NumberFormat('id-ID', { maximumFractionDigits: 1 });
	const stats = $derived(
		data.stats
			? [
					[data.stats.innovations, 'inovasi'],
					[data.stats.institutions, 'perguruan tinggi'],
					[data.stats.districts, 'kecamatan'],
					[data.stats.households, 'KK penerima manfaat'],
					[data.stats.reduced_kg_per_week, 'kg/minggu sampah ke TPS berkurang']
				]
			: []
	);
</script>

<section class="hero">
	<div class="container">
		<p class="eyebrow">KKN Tematik Sampah Tuntas 2026 · Bandung Raya</p>
		<h1>Pilah sampah dari rumah, mulai hari ini.</h1>
		<p class="lead">Pelajari cara memilah dan mengolah sampah, uji pemahamanmu lewat kuis, ikuti tantangan aksi, dan temukan inovasi warga bersama mahasiswa KKN.</p>
		<div class="btn-row">
			<a class="btn" href="/kuis">Main kuis</a>
			<a class="btn btn-outline" href="/tantangan">Ikut tantangan</a>
			<a class="btn btn-outline" href="/inovasi">Jelajah inovasi</a>
		</div>
	</div>
</section>

{#if stats.length}
	<section class="container stats" aria-label="Ringkasan angka">
		{#each stats as [n, text] (text)}
			<div class="stat"><strong>{fmt.format(Number(n))}</strong><span>{text}</span></div>
		{/each}
	</section>
{/if}

{#if data.winners.length}
	<section class="section">
		<div class="container">
			<h2>🏆 Inovasi Pemenang</h2>
			<div class="grid">
				{#each data.winners as item (item.id)}<InnovationCard {item} />{/each}
			</div>
		</div>
	</section>
{/if}

{#if data.featured.length}
	<section class="section section-hijau">
		<div class="container">
			<h2>Inovasi unggulan</h2>
			<div class="grid">
				{#each data.featured as item (item.id)}<InnovationCard {item} />{/each}
			</div>
			<p><a href="/inovasi">Lihat semua inovasi →</a></p>
		</div>
	</section>
{/if}

<section class="section">
	<div class="container">
		<h2>Materi terbaru</h2>
		<div class="grid">
			{#each data.articles as a (a.id)}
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
		<p><a href="/materi">Semua materi →</a></p>
	</div>
</section>

<section class="section section-hijau">
	<div class="container cta">
		<div>
			<h2>Siap beraksi?</h2>
			<p>Mulai dari langkah kecil: pilah sampah dapur selama 7 hari dan raih badge pertamamu.</p>
		</div>
		<div class="btn-row">
			<a class="btn" href="/tantangan">Lihat tantangan</a>
			<a class="btn btn-outline" href="/panduan">Baca panduan</a>
		</div>
	</div>
</section>

<style>
	.hero { background: linear-gradient(160deg, var(--hijau-50), var(--hijau-100)); padding: 3rem 0; }
	.eyebrow { font-weight: 600; color: var(--hijau-800); margin: 0; }
	.lead { font-size: 1.1rem; max-width: 640px; }
	.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 0.75rem; margin-top: -1.5rem; }
	.stat { background: #fff; border-radius: var(--radius); box-shadow: var(--bayangan); padding: 1rem; display: flex; flex-direction: column; border-top: 4px solid var(--hijau-500); }
	.stat strong { font-size: 1.7rem; color: var(--hijau-800); }
	.cta { display: flex; flex-wrap: wrap; gap: 1rem; align-items: center; justify-content: space-between; }
</style>
