<script lang="ts">
	import type { RecordModel } from 'pocketbase';
	import { fileUrl } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';

	let { m }: { m: RecordModel } = $props();

	// Illustration used when a method has no cover photo yet.
	const icons: Record<string, string> = {
		'eco-enzyme': '🍊',
		'kompos-takakura': '🌱',
		'budidaya-maggot-bsf': '🪱',
		'lubang-resapan-biopori': '🕳️',
		'pupuk-organik-cair-poc-dari-sisa-dapur': '🧪',
		'bank-sampah': '🏦',
		ecobrick: '🧱',
		'kerajinan-daur-ulang-dari-kemasan-bekas': '✂️'
	};
	const fallback: Record<string, string> = { organik: '🍃', anorganik: '♻️', b3: '⚠️', residu: '🗑️', umum: '🌍' };
	const icon = $derived(icons[m.slug] ?? fallback[m.category] ?? '♻️');
</script>

<a class="card" href="/pengolahan/{m.slug}">
	{#if m.cover}
		<img class="card-img" src={fileUrl(m, m.cover, '600x0')} alt="" loading="lazy" />
	{:else}
		<div class="art art-{m.category}" aria-hidden="true"><span>{icon}</span></div>
	{/if}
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
	.art { height: 120px; display: grid; place-items: center; position: relative; overflow: hidden; }
	.art::before, .art::after { content: ''; position: absolute; border-radius: 50%; background: rgb(255 255 255 / 0.35); }
	.art::before { width: 140px; height: 140px; top: -50px; left: -30px; }
	.art::after { width: 90px; height: 90px; bottom: -40px; right: 20px; }
	.art span { font-size: 3.4rem; position: relative; transition: transform 0.3s ease; }
	:global(a.card:hover) .art span { transform: scale(1.18) rotate(-8deg); }
	.art-organik { background: linear-gradient(135deg, #dcedc8, #aed581); }
	.art-anorganik { background: linear-gradient(135deg, #e3f2fd, #90caf9); }
	.art-b3 { background: linear-gradient(135deg, #ffebee, #ef9a9a); }
	.art-residu { background: linear-gradient(135deg, #f5f5f5, #bdbdbd); }
	.art-umum { background: linear-gradient(135deg, #fff8e1, #ffe082); }
</style>
