<script lang="ts">
	import AppShell from '#lib/components/gaslah/AppShell.svelte';
	import { sections } from '#lib/admin.ts';

	let { data, children } = $props();
	const links: [string, string][] = [
		['/admin', 'Ringkasan'],
		['/admin/rt', 'RT & jadwal'],
		['/admin/warga', 'Warga'],
		['/admin/petugas', 'Petugas'],
		['/admin/pengambilan', 'Pengambilan'],
		['/admin/foto', 'Retensi foto'],
		...Object.entries(sections).map(([k, s]): [string, string] => [`/admin/${k}`, s.title]),
		['/admin/akun', 'Akun admin']
	];
</script>

<AppShell me={data.me} {links}>
	{@render children()}
</AppShell>
