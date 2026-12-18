<script lang="ts">
	import type { Snippet } from 'svelte';
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { logout, ROLE_LABEL, type Profile } from '#lib/auth.ts';

	let { me, links, children }: { me: Profile; links: [string, string][]; children: Snippet } = $props();
	const root = $derived(links[0][0]);

	async function out() {
		await logout();
		goto('/');
	}
	const active = (href: string) => (href === root ? page.url.pathname === href : page.url.pathname.startsWith(href));
</script>

<div class="shell">
	<aside>
		<nav aria-label="Menu {ROLE_LABEL[me.role]}">
			{#each links as [href, text] (href)}
				<a {href} aria-current={active(href) ? 'page' : undefined}>{text}</a>
			{/each}
		</nav>
		<div class="me">
			<span class="muted small">{ROLE_LABEL[me.role]}</span>
			<strong>{me.name || me.email}</strong>
			<span class="row"><a href="/akun">Akun saya</a> · <button class="link-btn" onclick={out}>Keluar</button></span>
		</div>
	</aside>
	<main>{@render children()}</main>
</div>

<style>
	.shell { display: grid; min-height: calc(100vh - 67px); }
	@media (min-width: 860px) { .shell { grid-template-columns: 230px 1fr; } }
	aside { background: var(--hijau-50); padding: 0.75rem 1rem; display: flex; flex-direction: column; gap: 0.75rem; border-right: 1px solid var(--garis); }
	nav { display: flex; gap: 0.25rem; overflow-x: auto; }
	@media (min-width: 860px) { nav { flex-direction: column; overflow: visible; } aside { padding: 1rem; } }
	nav a { padding: 0.5rem 0.75rem; border-radius: 8px; text-decoration: none; color: var(--teks); font-weight: 600; white-space: nowrap; }
	nav a:hover { background: var(--hijau-100); }
	nav a[aria-current='page'] { background: var(--hijau-500); color: var(--hijau-900); }
	.me { display: flex; flex-direction: column; gap: 0.1rem; }
	@media (min-width: 860px) { .me { margin-top: auto; } }
	.row { font-size: 0.9rem; }
	main { padding: 1.25rem 1rem 3rem; min-width: 0; }
	@media (min-width: 860px) { main { padding: 1.25rem 1.5rem 3rem; } }
	main :global(h1) { margin-top: 0; }
</style>
