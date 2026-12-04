<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { pb } from '#lib/pb.ts';
	import { sections } from '#lib/admin.ts';

	let { data, children } = $props();
	const links = [['/dashboard', 'Ringkasan'], ...Object.entries(sections).map(([k, s]) => [`/dashboard/${k}`, s.title]), ['/dashboard/admin', 'Akun admin']];

	function logout() {
		pb.authStore.clear();
		goto('/login');
	}
	const active = (href: string) => (href === '/dashboard' ? page.url.pathname === href : page.url.pathname.startsWith(href));
</script>

<div class="shell">
	<aside>
		<nav aria-label="Menu dashboard">
			{#each links as [href, text] (href)}
				<a {href} aria-current={active(href) ? 'page' : undefined}>{text}</a>
			{/each}
		</nav>
		<div class="me">
			<span class="muted small">Masuk sebagai</span>
			<strong>{data.me.name || data.me.email}</strong>
			<a href="/" target="_blank" rel="noopener">Lihat situs ↗</a>
			<button class="btn btn-outline" onclick={logout}>Keluar</button>
		</div>
	</aside>
	<main>{@render children()}</main>
</div>

<style>
	.shell { display: grid; min-height: calc(100vh - 67px); }
	@media (min-width: 860px) { .shell { grid-template-columns: 230px 1fr; } }
	aside { background: var(--hijau-50); padding: 1rem; display: flex; flex-direction: column; gap: 1rem; border-right: 1px solid var(--garis); }
	nav { display: flex; flex-wrap: wrap; gap: 0.25rem; }
	@media (min-width: 860px) { nav { flex-direction: column; } }
	nav a { padding: 0.5rem 0.75rem; border-radius: 8px; text-decoration: none; color: var(--teks); font-weight: 600; }
	nav a:hover { background: var(--hijau-100); }
	nav a[aria-current='page'] { background: var(--hijau-500); color: var(--hijau-900); }
	.me { display: flex; flex-direction: column; gap: 0.3rem; margin-top: auto; }
	.small { font-size: 0.8rem; }
	main { padding: 1.25rem; min-width: 0; }
	main :global(h1) { margin-top: 0; }
</style>
