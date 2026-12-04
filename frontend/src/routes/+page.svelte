<script lang="ts">
	import MethodCard from '#lib/components/MethodCard.svelte';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { data } = $props();
	const eco = $derived(data.ecoEnzyme);

	const types = [
		{ code: 'organik', title: 'Organik', desc: 'Mudah membusuk. Bisa diolah jadi kompos, eco-enzyme, atau pakan maggot.', eg: 'sisa sayur, kulit buah, daun' },
		{ code: 'anorganik', title: 'Anorganik', desc: 'Sulit terurai, tetapi banyak yang bisa didaur ulang atau ditabung di bank sampah.', eg: 'botol plastik, kardus, kaleng' },
		{ code: 'b3', title: 'B3', desc: 'Bahan berbahaya dan beracun. Simpan terpisah dan serahkan ke fasilitas khusus.', eg: 'baterai, lampu, obat kedaluwarsa' },
		{ code: 'residu', title: 'Residu', desc: 'Sisa yang tidak bisa diolah lagi. Kurangi sebisa mungkin.', eg: 'popok, puntung rokok, tisu kotor' }
	];
</script>

<section class="hero">
	<div class="container">
		<p class="eyebrow">Edukasi pengelolaan sampah rumah tangga</p>
		<h1>Sampah dari rumahmu bisa jadi sesuatu yang berguna.</h1>
		<p class="lead">
			Kenali jenis sampah, pelajari cara memilah, lihat contoh pengolahannya, dari kompos hingga eco-enzyme, lalu praktikkan lewat panduan,
			kuis, dan tantangan aksi.
		</p>
		<div class="btn-row">
			<a class="btn" href="/pengolahan">Lihat contoh pengolahan</a>
			<a class="btn btn-outline" href="/kuis">Main kuis</a>
			<a class="btn btn-outline" href="/tantangan">Ikut tantangan</a>
		</div>
	</div>
</section>

<section class="section">
	<div class="container">
		<h2>Kenali 4 jenis sampah</h2>
		<p class="muted">Langkah pertama mengolah sampah adalah memilahnya sejak dari rumah.</p>
		<div class="types">
			{#each types as t (t.code)}
				<a class="type type-{t.code}" href="/materi?kategori={t.code}">
					<strong>{t.title}</strong>
					<span>{t.desc}</span>
					<span class="muted small">Contoh: {t.eg}</span>
				</a>
			{/each}
		</div>
	</div>
</section>

{#if eco}
	<section class="section section-hijau">
		<div class="container eco">
			<div>
				<span class="badge badge-organik">Sorotan</span>
				<h2>Eco-enzyme: kulit buah jadi cairan serbaguna</h2>
				<p>{eco.summary}</p>
				<div class="ratio" aria-label="Perbandingan bahan eco-enzyme 1 gula, 3 kulit buah atau sayur, 10 air">
					<div style="flex: 1"><strong>1</strong><span>gula merah / molase</span></div>
					<div style="flex: 3"><strong>3</strong><span>kulit buah & sayur segar</span></div>
					<div style="flex: 10"><strong>10</strong><span>air</span></div>
				</div>
				<p class="muted small">Difermentasi dalam wadah tertutup sekitar 3 bulan.</p>
				<div class="btn-row">
					<a class="btn" href="/pengolahan/{eco.slug}">Pelajari eco-enzyme</a>
					{#if eco.expand?.guide}<a class="btn btn-outline" href="/panduan/{eco.expand.guide.slug}">Panduan membuat</a>{/if}
					<a class="btn btn-outline" href="/kuis/mengenal-eco-enzyme">Kuis eco-enzyme</a>
				</div>
			</div>
		</div>
	</section>
{/if}

{#if data.methods.length}
	<section class="section">
		<div class="container">
			<h2>Contoh pengolahan sampah</h2>
			<div class="grid">
				{#each data.methods as m (m.id)}<MethodCard {m} />{/each}
			</div>
			<p><a href="/pengolahan">Lihat semua contoh pengolahan →</a></p>
		</div>
	</section>
{/if}

{#if data.articles.length}
	<section class="section section-hijau">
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
{/if}

<section class="section">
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
	.lead { font-size: 1.1rem; max-width: 680px; }
	.small { font-size: 0.9rem; }
	.types { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 1rem; }
	.type {
		display: flex; flex-direction: column; gap: 0.35rem; padding: 1rem; border-radius: var(--radius);
		border: 1px solid var(--garis); border-top: 6px solid; text-decoration: none; color: var(--teks); background: #fff; box-shadow: var(--bayangan);
	}
	.type strong { font-size: 1.15rem; }
	.type-organik { border-top-color: var(--hijau-500); }
	.type-anorganik { border-top-color: var(--biru); }
	.type-b3 { border-top-color: var(--bahaya); }
	.type-residu { border-top-color: var(--abu); }
	.eco { max-width: 820px; }
	.ratio { display: flex; gap: 4px; margin: 1rem 0 0.5rem; min-height: 72px; }
	.ratio div {
		display: flex; flex-direction: column; justify-content: center; padding: 0.4rem 0.5rem; border-radius: 8px; min-width: 0;
		background: #fff; border: 2px solid var(--hijau-300); font-size: 0.8rem; line-height: 1.2;
	}
	.ratio div:nth-child(1) { background: #f3e0c7; border-color: #d7b48a; min-width: 96px; }
	.ratio div:nth-child(2) { background: #fff3cd; border-color: var(--peringatan); }
	.ratio div:nth-child(3) { background: #e3f2fd; border-color: #90caf9; }
	.ratio strong { font-size: 1.4rem; }
	.cta { display: flex; flex-wrap: wrap; gap: 1rem; align-items: center; justify-content: space-between; }
</style>
