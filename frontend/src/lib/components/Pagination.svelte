<script lang="ts">
	import { page } from '$app/state';

	let { current, total }: { current: number; total: number } = $props();

	function href(p: number) {
		const q = new URLSearchParams(page.url.searchParams.toString());
		q.set('hal', String(p));
		return `?${q}`;
	}
</script>

{#if total > 1}
	<nav class="pager" aria-label="Halaman">
		{#if current > 1}<a class="btn btn-outline" href={href(current - 1)}>← Sebelumnya</a>{/if}
		<span class="muted">Halaman {current} dari {total}</span>
		{#if current < total}<a class="btn btn-outline" href={href(current + 1)}>Berikutnya →</a>{/if}
	</nav>
{/if}

<style>
	.pager { display: flex; gap: 1rem; align-items: center; justify-content: center; margin-top: 2rem; flex-wrap: wrap; }
</style>
