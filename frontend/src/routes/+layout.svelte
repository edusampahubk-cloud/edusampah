<script lang="ts">
	import '../app.css';
	import { page } from '$app/state';
	import { onMount } from 'svelte';
	import { sb } from '#lib/supabase.ts';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();
	let menuOpen = $state(false);

	const nav = [
		['/materi', 'Materi'],
		['/pengolahan', 'Pengolahan'],
		['/panduan', 'Panduan'],
		['/kuis', 'Kuis'],
		['/tantangan', 'Tantangan'],
		['/gaslah', 'Gaslah']
	];
	// Area aplikasi (admin, petugas, warga) memakai header ringkas tanpa menu edukasi dan footer.
	const isApp = $derived(/^\/(admin|petugas|warga)(\/|$)/.test(page.url.pathname));
	let loggedIn = $state(false);
	onMount(() => {
		sb.auth.getSession().then(({ data }) => (loggedIn = !!data.session));
		const { data } = sb.auth.onAuthStateChange((_e, session) => (loggedIn = !!session));
		return () => data.subscription.unsubscribe();
	});

	$effect(() => {
		page.url.pathname;
		menuOpen = false;
	});
</script>

<svelte:head>
	<link rel="icon" href="/favicon.svg" />
	<title>EduSampah — Edukasi Pengelolaan Sampah</title>
	<meta name="description" content="Belajar memilah dan mengolah sampah rumah tangga: kompos, eco-enzyme, maggot BSF, bank sampah, dan lainnya. Lengkap dengan panduan, kuis, dan tantangan aksi." />
</svelte:head>

<a class="sr-only" href="#isi">Langsung ke isi</a>

<header class="site-header">
	<div class="container bar">
		<a class="brand" href="/" aria-label="EduSampah, beranda">
			<svg width="28" height="28" viewBox="0 0 24 24" aria-hidden="true">
				<path fill="var(--hijau-500)" d="M20 3C10 3 4 8 4 15c0 2 .6 3.6 1.4 5l1.4-1.4C9 15 12 12 16 10c-3.3 2.2-6 5.2-7.8 9 1 .6 2.3 1 3.8 1 7 0 9-8 8-17z" />
			</svg>
			<span>Edu<strong>Sampah</strong></span>
		</a>

		{#if !isApp}
			<button class="menu-btn" aria-expanded={menuOpen} aria-controls="nav-utama" onclick={() => (menuOpen = !menuOpen)}>
				<span class="sr-only">Menu</span>
				<svg width="24" height="24" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h18M3 12h18M3 18h18" stroke="currentColor" stroke-width="2" /></svg>
			</button>
			<nav id="nav-utama" class:open={menuOpen} aria-label="Navigasi utama">
				{#each nav as [href, text] (href)}
					<a {href} aria-current={page.url.pathname.startsWith(href) ? 'page' : undefined}>{text}</a>
				{/each}
				<a class="login" href="/masuk" aria-current={page.url.pathname === '/masuk' ? 'page' : undefined}>{loggedIn ? 'Dashboard saya' : 'Masuk'}</a>
			</nav>
			<div class="partners-top">
				<img src="/logo/ubk.jpg" alt="Universitas Bhakti Kencana" height="40" width="51" />
				<img src="/logo/lldikti4.webp" alt="LLDIKTI Wilayah IV" height="40" width="88" />
			</div>
		{/if}
	</div>
</header>

<div id="isi">
	{@render children()}
</div>

{#if !isApp}
	<footer class="site-footer">
		<div class="container foot">
			<div>
				<strong>EduSampah</strong>
				<p class="muted">Belajar memilah dan mengolah sampah rumah tangga, dari dapur sendiri.</p>
				<p><a href="/tentang">Tentang program</a> · <a href="/daftar">Daftar layanan Gaslah</a> · <a href="/masuk">Masuk</a></p>
			</div>
			<div class="partners">
				<span class="muted">Didukung oleh</span>
				<div class="logos">
					<img src="/logo/ubk.jpg" alt="Universitas Bhakti Kencana" height="40" width="51" />
					<img src="/logo/lldikti4.webp" alt="LLDIKTI Wilayah IV" height="40" width="88" />
				</div>
			</div>
		</div>
	</footer>
{/if}

<style>
	.site-header { background: #fff; border-bottom: 3px solid var(--hijau-500); position: sticky; top: 0; z-index: 1000; }
	.bar { display: flex; align-items: center; gap: 1rem; min-height: 64px; flex-wrap: wrap; }
	.brand { display: flex; align-items: center; gap: 0.4rem; font-size: 1.35rem; text-decoration: none; color: var(--teks); }
	.brand strong { color: var(--hijau-800); }
	.menu-btn { margin-left: auto; background: none; border: 0; padding: 0.5rem; cursor: pointer; color: var(--teks); }
	nav { display: none; width: 100%; flex-direction: column; padding-bottom: 0.75rem; }
	nav.open { display: flex; }
	nav a { padding: 0.6rem 0.25rem; text-decoration: none; color: var(--teks); font-weight: 600; border-radius: 8px; }
	nav a.login { border: 2px solid var(--hijau-500); border-radius: 999px; text-align: center; margin-top: 0.3rem; }
	nav a[aria-current='page'] { color: var(--hijau-800); text-decoration: underline; text-underline-offset: 6px; text-decoration-thickness: 3px; }
	.partners-top { display: none; }
	.partners-top img, .logos img { height: 40px; width: auto; }

	@media (min-width: 900px) {
		.menu-btn { display: none; }
		nav { display: flex; flex-direction: row; width: auto; padding: 0; gap: 0.25rem; margin-left: 1rem; }
		nav a { padding: 0.4rem 0.6rem; }
		nav a.login { margin: 0 0 0 0.4rem; padding: 0.3rem 0.9rem; }
		.partners-top { display: flex; gap: 0.75rem; margin-left: auto; }
	}

	.site-footer { background: #fff; border-top: 3px solid var(--hijau-500); margin-top: 2rem; }
	.foot { display: flex; flex-wrap: wrap; gap: 1.5rem; justify-content: space-between; padding: 2rem 1rem; }
	.foot > div:first-child { max-width: 480px; }
	.partners { display: flex; flex-direction: column; gap: 0.5rem; }
	.logos { display: flex; gap: 1rem; align-items: center; }
</style>
