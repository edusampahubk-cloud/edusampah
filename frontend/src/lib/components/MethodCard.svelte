<script lang="ts">
	import type { RecordModel } from 'pocketbase';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { m }: { m: RecordModel } = $props();
</script>

<a class="card" href="/pengolahan/{m.slug}">
	{#if m.cover}<img class="card-img" src={fileUrl(m, m.cover, '600x0')} alt="" loading="lazy" />{/if}
	<div class="card-body">
		<div class="badges">
			<span class="badge badge-{m.category}">{label('category', m.category)}</span>
			{#if m.difficulty}<span class="badge badge-residu">{label('difficulty', m.difficulty)}</span>{/if}
		</div>
		<h3>{m.title}</h3>
		<p class="muted">{m.summary}</p>
		{#if m.duration}<p class="muted small">⏱ {m.duration}</p>{/if}
	</div>
</a>

<style>
	.small { font-size: 0.9rem; }
</style>
