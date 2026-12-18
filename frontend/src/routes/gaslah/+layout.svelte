<script lang="ts">
	import { page } from '$app/state';
	import { rwGroups, rwLabel, manyKelurahan } from '#lib/gaslah-menu.ts';

	let { data, children } = $props();
	const rts = $derived(data.gaslah.rts);
	const area = $derived(rwGroups(rts).map((g) => rwLabel(g, manyKelurahan(rts))).join(' & '));
	const tabs = $derived([
		['/gaslah', 'Ringkasan'],
		['/gaslah/jadwal', 'Jadwal'],
		...(data.staff ? [['/gaslah/warga', 'Warga']] : []),
		...(data.staff === 'petugas' ? [['/petugas', 'Catat angkut']] : []),
		...(data.staff === 'admin' ? [['/admin', 'Dashboard admin']] : [])
	]);
</script>

<div class="gaslah-head">
	<div class="container bar">
		<a class="brand" href="/gaslah">
			<svg width="34" height="22" viewBox="0 0 34 22" aria-hidden="true">
				<rect x="0" y="3" width="21" height="13" rx="2" fill="#2e7d32" />
				<path d="M21 7h7l5 5v4H21z" fill="#a5d6a7" />
				<circle cx="7" cy="18" r="3" fill="#263238" /><circle cx="27" cy="18" r="3" fill="#263238" />
			</svg>
			<span><strong>GASLAH</strong><span class="small muted">Angkut sampah terpilah{area ? `, ${area}` : ''}</span></span>
		</a>
		<nav aria-label="Menu Gaslah">
			{#each tabs as [href, text] (href)}
				<a {href} aria-current={page.url.pathname === href ? 'page' : undefined}>{text}</a>
			{/each}
		</nav>
	</div>
</div>

<div class="container content">
	{@render children()}
	{#if !data.staff}
		<p class="alert small join">
			Ingin rumah Anda ikut diangkut Gaslah? <a href="/daftar">Daftar layanan Gaslah</a>. Sudah terdaftar? <a href="/masuk">Masuk</a> untuk melihat
			jadwal jemput dan riwayat rumah Anda.
		</p>
	{/if}
</div>

<style>
	.gaslah-head { background: #fff; border-bottom: 1px solid var(--garis); }
	.bar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 0.6rem 1rem; padding-top: 0.7rem; padding-bottom: 0.7rem; }
	.brand { display: flex; align-items: center; gap: 0.6rem; text-decoration: none; color: var(--teks); }
	.brand > span { display: flex; flex-direction: column; line-height: 1.2; }
	.brand strong { color: #2e7d32; font-size: 1.15rem; letter-spacing: 0.02em; }
	nav { display: flex; flex-wrap: wrap; gap: 0.25rem; }
	nav a { padding: 0.45rem 0.85rem; min-height: 40px; display: inline-flex; align-items: center; border-radius: 999px; text-decoration: none; color: var(--teks); font-weight: 600; white-space: nowrap; }
	nav a:hover { background: var(--hijau-50); }
	nav a[aria-current='page'] { background: #2e5e3a; color: #fff; }
	.content { padding-top: 1.25rem; }
	.join { margin-top: 2rem; }
</style>
