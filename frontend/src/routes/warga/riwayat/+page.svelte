<script lang="ts">
	import Pagination from '#lib/components/Pagination.svelte';
	import PickupList from '#lib/components/gaslah/PickupList.svelte';

	let { data } = $props();
</script>

<svelte:head><title>Riwayat pengambilan · Gaslah</title></svelte:head>

<h1>Riwayat pengambilan</h1>
<p class="muted">Setiap pengambilan dicatat petugas beserta foto bukti. Foto disimpan terbatas, lalu dihapus otomatis; data beratnya tetap ada.</p>

{#if data.list.items.length}
	<PickupList items={data.list.items} photos={data.photos} />
	<Pagination current={data.list.page} total={data.list.totalPages} />
{:else}
	<p class="empty">Belum ada catatan pengambilan.</p>
{/if}
