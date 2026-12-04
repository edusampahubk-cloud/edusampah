<script lang="ts">
	let { value = $bindable([]), id }: { value: string[]; id: string } = $props();

	function move(i: number, d: number) {
		const j = i + d;
		if (j < 0 || j >= value.length) return;
		const a = [...value];
		[a[i], a[j]] = [a[j], a[i]];
		value = a;
	}
</script>

<div class="list" {id}>
	{#each value as _, i (i)}
		<div class="row">
			<input aria-label="Butir {i + 1}" bind:value={value[i]} />
			<button type="button" title="Naikkan" onclick={() => move(i, -1)} disabled={i === 0}>↑</button>
			<button type="button" title="Turunkan" onclick={() => move(i, 1)} disabled={i === value.length - 1}>↓</button>
			<button type="button" title="Hapus butir" onclick={() => (value = value.filter((_, k) => k !== i))}>✕</button>
		</div>
	{/each}
	<button type="button" class="add" onclick={() => (value = [...value, ''])}>+ Tambah butir</button>
</div>

<style>
	.list { display: flex; flex-direction: column; gap: 0.35rem; }
	.row { display: flex; gap: 0.3rem; }
	.row button, .add { font: inherit; border: 1px solid var(--garis); background: #fff; border-radius: 6px; cursor: pointer; padding: 0 0.6rem; }
	.add { align-self: flex-start; padding: 0.35rem 0.8rem; color: var(--hijau-800); font-weight: 600; }
</style>
