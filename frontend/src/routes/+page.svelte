<script lang="ts">
	import HeroScene from '#lib/components/HeroScene.svelte';
	import EcoJar from '#lib/components/EcoJar.svelte';
	import SortGame from '#lib/components/SortGame.svelte';
	import MethodCard from '#lib/components/MethodCard.svelte';
	import { imageUrl } from '#lib/supabase.ts';
	import { label } from '#lib/labels.ts';
	import { reveal } from '#lib/reveal.ts';

	let { data } = $props();
	const eco = $derived(data.ecoEnzyme);

	const facts = [
		['🍊', 'Kulit jeruk yang biasa dibuang bisa jadi cairan pembersih lewat eco-enzyme.'],
		['🪱', 'Larva maggot BSF bisa melahap sisa makanan dengan sangat cepat.'],
		['🥤', 'Botol plastik bersih bisa ditabung di bank sampah dan jadi uang.'],
		['🌱', 'Sisa sayur dan daun bisa menjadi kompos subur dalam beberapa minggu.'],
		['🔥', 'Membakar sampah menghasilkan asap berbahaya bagi paru-paru.'],
		['🕳️', 'Lubang biopori membantu air hujan meresap sekaligus mengolah sampah organik.']
	];
	let factIndex = $state(0);
	$effect(() => {
		const t = setInterval(() => (factIndex = (factIndex + 1) % facts.length), 4500);
		return () => clearInterval(t);
	});

	const types = [
		{ code: 'organik', title: 'Organik', icon: '🍃', desc: 'Mudah membusuk. Bisa jadi kompos, eco-enzyme, atau pakan maggot.', eg: 'sisa sayur, kulit buah, daun' },
		{ code: 'anorganik', title: 'Anorganik', icon: '♻️', desc: 'Sulit terurai, tetapi banyak yang bisa didaur ulang atau ditabung.', eg: 'botol plastik, kardus, kaleng' },
		{ code: 'b3', title: 'B3', icon: '⚠️', desc: 'Berbahaya dan beracun. Simpan terpisah, serahkan ke fasilitas khusus.', eg: 'baterai, lampu, obat kedaluwarsa' },
		{ code: 'residu', title: 'Residu', icon: '🗑️', desc: 'Sisa yang tidak bisa diolah lagi. Kurangi sebisa mungkin.', eg: 'popok, puntung rokok, tisu kotor' }
	];

	const ecoSteps = [
		['🍍', 'Kumpulkan kulit buah segar'],
		['🫙', 'Campur gula & air, tutup rapat'],
		['⏳', 'Tunggu sekitar 3 bulan'],
		['✨', 'Saring, encerkan, pakai']
	];
</script>

<section class="hero">
	<div class="container hero-grid">
		<div class="hero-text">
			<p class="eyebrow">🌿 Edukasi pengelolaan sampah rumah tangga</p>
			<h1>Sampah dari rumahmu bisa jadi <span class="hl">sesuatu yang berguna</span>.</h1>
			<p class="lead">Kenali jenis sampah, lihat cara mengolahnya, dari kompos hingga eco-enzyme, lalu praktikkan lewat panduan, kuis, dan tantangan.</p>
			<div class="btn-row">
				<a class="btn btn-lg" href="#main-game">🎮 Main tebak sampah</a>
				<a class="btn btn-outline btn-lg" href="/pengolahan">Lihat cara mengolah</a>
			</div>
		</div>
		<div class="hero-art"><HeroScene /></div>
	</div>
	<div class="container">
		<div class="ticker" aria-live="polite">
			<span class="ticker-label">Tahukah kamu?</span>
			{#key factIndex}
				<span class="fact"><span aria-hidden="true">{facts[factIndex][0]}</span> {facts[factIndex][1]}</span>
			{/key}
		</div>
	</div>
</section>

<section class="section" id="main-game">
	<div class="container game-grid">
		<div use:reveal>
			<span class="badge">Coba 1 menit</span>
			<h2>Kamu tahu buang ke mana?</h2>
			<p>Setiap hari kita membuang sampah tanpa berpikir panjang. Coba tebak, sampah berikut masuk ke tempat sampah yang mana? Hasilnya mungkin bikin kaget.</p>
			<p class="muted">Tidak perlu daftar, langsung main.</p>
		</div>
		<div use:reveal={150}><SortGame /></div>
	</div>
</section>

<section class="section section-hijau">
	<div class="container">
		<h2 use:reveal>Kenali 4 jenis sampah</h2>
		<p class="muted" use:reveal>Langkah pertama mengolah sampah adalah memilahnya sejak dari rumah.</p>
		<div class="types">
			{#each types as t, i (t.code)}
				<a class="type type-{t.code}" href="/materi?kategori={t.code}" use:reveal={i * 100}>
					<span class="type-icon" aria-hidden="true">{t.icon}</span>
					<strong>{t.title}</strong>
					<span>{t.desc}</span>
					<span class="muted small">Contoh: {t.eg}</span>
					<span class="more">Pelajari →</span>
				</a>
			{/each}
		</div>
	</div>
</section>

{#if eco}
	<section class="section eco-section">
		<div class="container eco-grid">
			<div class="eco-art" use:reveal><EcoJar /></div>
			<div use:reveal={150}>
				<span class="badge badge-organik">⭐ Sorotan</span>
				<h2>Eco-enzyme: kulit buah jadi cairan serbaguna</h2>
				<p>{eco.summary}</p>
				<div class="ratio" aria-label="Perbandingan bahan eco-enzyme: 1 gula, 3 kulit buah atau sayur, 10 air">
					<div style="flex: 1"><strong>1</strong><span>gula merah</span></div>
					<div style="flex: 3"><strong>3</strong><span>kulit buah & sayur</span></div>
					<div style="flex: 10"><strong>10</strong><span>air</span></div>
				</div>
				<ol class="steps">
					{#each ecoSteps as [icon, text], i (i)}
						<li style="animation-delay: {i * 0.6}s"><span aria-hidden="true">{icon}</span>{text}</li>
					{/each}
				</ol>
				<div class="btn-row">
					<a class="btn" href="/pengolahan/{eco.slug}">Pelajari eco-enzyme</a>
					{#if eco.guide}<a class="btn btn-outline" href="/panduan/{eco.guide.slug}">Panduan membuat</a>{/if}
					<a class="btn btn-outline" href="/kuis/mengenal-eco-enzyme">Kuis eco-enzyme</a>
				</div>
			</div>
		</div>
	</section>
{/if}

{#if data.methods.length}
	<section class="section section-hijau">
		<div class="container">
			<h2 use:reveal>Sampahmu bisa diolah jadi apa?</h2>
			<p class="muted" use:reveal>Pilih cara yang cocok untuk rumahmu, dari yang paling mudah.</p>
			<div class="grid">
				{#each data.methods as m, i (m.id)}<div use:reveal={(i % 3) * 100}><MethodCard {m} /></div>{/each}
			</div>
			<p><a href="/pengolahan">Lihat semua contoh pengolahan →</a></p>
		</div>
	</section>
{/if}

{#if data.articles.length}
	<section class="section">
		<div class="container">
			<h2 use:reveal>Materi terbaru</h2>
			<div class="grid">
				{#each data.articles as a, i (a.id)}
					<a class="card" href="/materi/{a.slug}" use:reveal={i * 100}>
						{#if a.cover}<img class="card-img" src={imageUrl(a.cover)} alt="" loading="lazy" />{/if}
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

<section class="section gaslah-band">
	<div class="container gaslah" use:reveal>
		<div>
			<h2>🚛 Layanan angkut Gaslah</h2>
			<p>
				Sudah memilah sampah di rumah? Petugas Gaslah menjemputnya sesuai jadwal RT, menimbang per jenis, dan mencatatnya. Lihat jadwal,
				estimasi jam jemput, dan berapa kilogram sampah yang sudah kamu kumpulkan.
			</p>
		</div>
		<div class="btn-row">
			<a class="btn btn-lg" href="/daftar">Daftar rumah</a>
			<a class="btn btn-outline btn-lg" href="/masuk">Masuk</a>
		</div>
	</div>
</section>

<section class="cta-band">
	<div class="container cta" use:reveal>
		<div>
			<h2>Siap beraksi? 🏅</h2>
			<p>Mulai dari langkah kecil: pilah sampah dapur selama 7 hari dan raih badge pertamamu.</p>
		</div>
		<div class="btn-row">
			<a class="btn btn-lg" href="/tantangan">Ikut tantangan</a>
			<a class="btn btn-outline btn-lg" href="/kuis">Main kuis</a>
		</div>
	</div>
</section>

<style>
	.gaslah-band { background: #fff; border-top: 1px solid var(--garis); }
	.gaslah { display: flex; flex-wrap: wrap; gap: 1rem 2rem; align-items: center; justify-content: space-between; }
	.gaslah > div:first-child { max-width: 640px; }
	.gaslah h2 { margin: 0 0 0.4rem; }
	.gaslah p { margin: 0; }
	.hero { background: radial-gradient(circle at 85% 20%, #fff9c4 0, transparent 35%), linear-gradient(160deg, var(--hijau-50), var(--hijau-100)); padding: 2.5rem 0 1.5rem; overflow: hidden; }
	.hero-grid { display: grid; gap: 1.5rem; align-items: center; }
	@media (min-width: 860px) { .hero-grid { grid-template-columns: 1.1fr 1fr; } }
	.hero-text { animation: rise-in 0.8s ease both; }
	.hero-art { animation: rise-in 0.8s 0.2s ease both; }
	.eyebrow { font-weight: 600; color: var(--hijau-800); margin: 0; }
	h1 { font-size: clamp(1.9rem, 5vw, 3rem); margin: 0.5rem 0; }
	.hl { background: linear-gradient(transparent 60%, #ffe082 60%); }
	.lead { font-size: 1.1rem; max-width: 600px; }
	:global(.btn-lg) { padding: 0.8rem 1.4rem; font-size: 1.05rem; }

	.ticker { display: flex; flex-wrap: wrap; gap: 0.4rem 0.75rem; align-items: center; background: #fff; border-radius: 18px; padding: 0.6rem 1rem; margin-top: 1.5rem; box-shadow: var(--bayangan); min-height: 52px; overflow: hidden; }
	.ticker-label { flex: none; font-weight: 800; color: var(--hijau-900); background: var(--hijau-500); border-radius: 999px; padding: 0.2rem 0.75rem; font-size: 0.85rem; }
	.fact { animation: slide-in 0.6s ease; }

	.game-grid { display: grid; gap: 1.5rem; align-items: center; }
	@media (min-width: 860px) { .game-grid { grid-template-columns: 1fr 1.1fr; } }

	.small { font-size: 0.9rem; }
	.types { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 1rem; }
	.type {
		display: flex; flex-direction: column; gap: 0.35rem; padding: 1.1rem; border-radius: var(--radius);
		border: 1px solid var(--garis); border-top: 6px solid; text-decoration: none; color: var(--teks); background: #fff; box-shadow: var(--bayangan);
		transition: transform 0.2s ease, box-shadow 0.2s ease;
	}
	.type:hover { transform: translateY(-6px); box-shadow: 0 12px 28px rgb(0 0 0 / 0.12); color: var(--teks); }
	.type-icon { font-size: 2.4rem; transition: transform 0.3s; }
	.type:hover .type-icon { transform: scale(1.2) rotate(-10deg); }
	.type strong { font-size: 1.2rem; }
	.more { margin-top: auto; font-weight: 700; color: var(--hijau-800); }
	.type-organik { border-top-color: var(--hijau-500); }
	.type-anorganik { border-top-color: var(--biru); }
	.type-b3 { border-top-color: var(--bahaya); }
	.type-residu { border-top-color: var(--abu); }

	.eco-section { background: linear-gradient(160deg, #fff8e1, #fff3e0); }
	.eco-grid { display: grid; gap: 1.5rem; align-items: center; }
	@media (min-width: 860px) { .eco-grid { grid-template-columns: 1fr 1.6fr; } }
	.ratio { display: flex; gap: 4px; margin: 1rem 0; min-height: 72px; }
	.ratio div {
		display: flex; flex-direction: column; justify-content: center; padding: 0.4rem 0.5rem; border-radius: 8px; min-width: 0;
		border: 2px solid; font-size: 0.8rem; line-height: 1.2;
	}
	.ratio div:nth-child(1) { background: #f3e0c7; border-color: #d7b48a; min-width: 96px; }
	.ratio div:nth-child(2) { background: #fff3cd; border-color: var(--peringatan); }
	.ratio div:nth-child(3) { background: #e3f2fd; border-color: #90caf9; }
	.ratio strong { font-size: 1.4rem; }
	.steps { list-style: none; padding: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(130px, 1fr)); gap: 0.5rem; margin: 0 0 1.25rem; counter-reset: s; }
	.steps li {
		counter-increment: s; background: #fff; border-radius: 12px; padding: 0.6rem; font-size: 0.9rem; font-weight: 600;
		display: flex; flex-direction: column; gap: 0.2rem; box-shadow: var(--bayangan); animation: glow 2.4s ease-in-out infinite;
	}
	.steps li::before { content: 'Langkah ' counter(s); font-size: 0.75rem; color: var(--teks-lembut); font-weight: 600; }
	.steps li span { font-size: 1.6rem; }

	.cta-band { background: linear-gradient(135deg, var(--hijau-500), var(--hijau-300)); padding: 2.5rem 0; color: var(--hijau-900); }
	.cta-band h2 { color: var(--hijau-900); margin-top: 0; }
	.cta { display: flex; flex-wrap: wrap; gap: 1rem; align-items: center; justify-content: space-between; }
	.cta-band .btn { background: #fff; border-color: #fff; }
	.cta-band .btn-outline { background: transparent; border-color: var(--hijau-900); color: var(--hijau-900); }

	@keyframes rise-in { from { opacity: 0; transform: translateY(24px); } }
	@keyframes slide-in { from { opacity: 0; transform: translateY(14px); } }
	@keyframes glow { 0%, 100% { transform: none; } 12% { transform: translateY(-4px); box-shadow: 0 8px 18px rgb(191 108 30 / 0.25); } 24% { transform: none; } }
</style>
