<script lang="ts">
	import AppShell from '#lib/components/gaslah/AppShell.svelte';

	let { data, children } = $props();
</script>

<AppShell
	me={data.me}
	links={[
		['/petugas', 'Hari ini'],
		['/petugas/jadwal', 'Jadwal saya'],
		['/petugas/ringkasan', 'Ringkasan']
	]}
>
	{@render children()}
</AppShell>
