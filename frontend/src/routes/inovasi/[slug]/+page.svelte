<script lang="ts">
	import { fileUrl } from '#lib/pb.ts';
	import { label, type LabelGroup } from '#lib/labels.ts';

	let { data } = $props();
	const it = $derived(data.item);
	const fmt = new Intl.NumberFormat('id-ID', { maximumFractionDigits: 1 });
	const reduction = $derived(
		it.volume_before > 0 ? Math.round(((it.volume_before - it.volume_after) / it.volume_before) * 100) : null
	);

	function list(group: LabelGroup, codes: string[] | undefined, other: string) {
		return [...(codes ?? []).map((c) => label(group, c)), ...(other ? [other] : [])];
	}
</script>

<svelte:head>
	<title>{it.title} · Inovasi EduSampah</title>
	<meta name="description" content={it.summary} />
</svelte:head>

<main class="container">
	<p><a href="/inovasi">← Direktori inovasi</a></p>
	<header class="head">
		{#if it.award}<span class="badge badge-award big">🏆 {it.award}</span>{/if}
		<h1>{it.title}</h1>
		<p class="muted">
			<strong>{it.expand?.institution?.name}</strong> · Desa/Kel. {it.village}, {it.rw}, Kec. {it.district}, {it.regency}
		</p>
		<div class="badges">
			{#each list('types', it.types, it.types_other) as t (t)}<span class="badge">{t}</span>{/each}
		</div>
	</header>

	{#if it.photos?.length}
		<div class="gallery">
			{#each it.photos as ph, i (ph)}
				<a href={fileUrl(it, ph)} target="_blank" rel="noopener">
					<img src={fileUrl(it, ph, '600x400')} alt="Foto {i + 1} {it.title}" loading="lazy" />
				</a>
			{/each}
		</div>
	{/if}

	<div class="layout">
		<div class="main">
			<section>
				<h2>Deskripsi</h2>
				<p class="pre-line">{it.description}</p>
			</section>

			<section class="compare">
				<div>
					<h3>Sebelum</h3>
					<p class="pre-line">{it.before}</p>
				</div>
				<div>
					<h3>Sesudah</h3>
					<p class="pre-line">{it.after}</p>
				</div>
			</section>

			<section>
				<h2>Pihak yang terlibat</h2>
				<div class="badges">
					{#each list('stakeholders', it.stakeholders, it.stakeholders_other) as s (s)}<span class="badge">{s}</span>{/each}
				</div>
				<p class="pre-line">{it.roles}</p>
			</section>

			<section>
				<h2>Rencana keberlanjutan</h2>
				<p class="pre-line">{it.sustainability}</p>
			</section>
		</div>

		<aside class="side">
			<div class="facts">
				<div><span class="muted">Warga/KK terlibat</span><strong>{fmt.format(it.households)} KK</strong></div>
				{#if it.volume_before > 0}
					<div>
						<span class="muted">Sampah ke TPS (kg/minggu)</span>
						<strong>{fmt.format(it.volume_before)} → {fmt.format(it.volume_after)}</strong>
						{#if reduction !== null && reduction > 0}<span class="badge">turun {reduction}%</span>{/if}
					</div>
				{/if}
				<div>
					<span class="muted">Aspek pengelolaan</span>
					<ul>{#each list('aspects', it.aspects, it.aspects_other) as a (a)}<li>{a}</li>{/each}</ul>
				</div>
			</div>
			<div class="btn-row">
				{#if it.docs_url}<a class="btn" href={it.docs_url} target="_blank" rel="noopener">Lihat dokumentasi</a>{/if}
				{#if it.media_url}<a class="btn btn-outline" href={it.media_url} target="_blank" rel="noopener">Lihat video</a>{/if}
				<a class="btn btn-outline" href="/peta?fokus={it.slug}">Lihat di peta</a>
			</div>
		</aside>
	</div>
</main>

<style>
	.head { margin-bottom: 1.5rem; }
	.big { font-size: 1rem; padding: 0.3rem 0.9rem; }
	.gallery { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 0.5rem; margin-bottom: 1.5rem; }
	.gallery img { border-radius: 10px; aspect-ratio: 3 / 2; object-fit: cover; width: 100%; }
	.layout { display: grid; gap: 2rem; }
	@media (min-width: 900px) { .layout { grid-template-columns: 2fr 1fr; } .side { position: sticky; top: 90px; align-self: start; } }
	.compare { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1rem; }
	.compare > div { background: var(--hijau-50); border-radius: var(--radius); padding: 0.25rem 1rem; }
	.compare > div:first-child { background: #f5f5f5; }
	.facts { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; display: grid; gap: 1rem; margin-bottom: 1rem; box-shadow: var(--bayangan); }
	.facts > div { display: flex; flex-direction: column; align-items: flex-start; gap: 0.2rem; }
	.facts strong { font-size: 1.3rem; color: var(--hijau-800); }
	.facts ul { margin: 0; padding-left: 1.1rem; }
</style>
