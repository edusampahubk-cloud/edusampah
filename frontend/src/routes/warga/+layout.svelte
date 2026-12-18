<script lang="ts">
	import AppShell from '#lib/components/gaslah/AppShell.svelte';

	let { data, children } = $props();
</script>

<AppShell me={data.me} links={[['/warga', 'Dashboard'], ['/warga/riwayat', 'Riwayat'], ['/materi', 'Materi memilah']]}>
	{@render children()}
</AppShell>
