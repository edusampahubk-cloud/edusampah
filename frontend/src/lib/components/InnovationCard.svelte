<script lang="ts">
	import type { RecordModel } from 'pocketbase';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { item }: { item: RecordModel } = $props();
	const photo = $derived(item.photos?.[0] ? fileUrl(item, item.photos[0], '600x400') : '');
</script>

<a class="card" href="/inovasi/{item.slug}">
	{#if photo}
		<img class="card-img" src={photo} alt="" loading="lazy" />
	{:else}
		<div class="card-img placeholder" aria-hidden="true">♻</div>
	{/if}
	<div class="card-body">
		{#if item.award}<span><span class="badge badge-award">🏆 {item.award}</span></span>{/if}
		<h3>{item.title}</h3>
		<p class="muted small">{item.expand?.institution?.name ?? ''}</p>
		<p class="muted small">Kec. {item.district}, {item.regency}</p>
		<div class="badges">
			{#each item.types ?? [] as t (t)}<span class="badge">{label('types', t)}</span>{/each}
		</div>
	</div>
</a>

<style>
	.placeholder { display: grid; place-items: center; font-size: 3rem; color: var(--hijau-500); }
	.small { font-size: 0.9rem; }
</style>
