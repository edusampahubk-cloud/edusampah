<script lang="ts">
	import { HARI, jam } from '#lib/gaslah.ts';

	let { data } = $props();
	const perHari = $derived(HARI.map((h, i) => ({ h, rts: data.rts.filter((r) => r.active && r.days.includes(i + 1)) })));
	const label = (r: { rt: string; rw: string; kelurahan: string }) => `RT ${r.rt.padStart(2, '0')} / RW ${r.rw.padStart(2, '0')}, ${r.kelurahan}`;
</script>

<svelte:head><title>Jadwal saya · Gaslah</title></svelte:head>

<h1>Jadwal saya</h1>
{#if !data.rts.length}
	<p class="empty">Anda belum ditugaskan ke RT mana pun. Hubungi admin.</p>
{:else}
	<div class="week">
		{#each perHari as d (d.h)}
			<section class:off={!d.rts.length}>
				<h2>{d.h}</h2>
				{#each d.rts as r (r.id)}
					<p><strong>{jam(r.start_time)}–{jam(r.end_time)}</strong> {label(r)}</p>
				{:else}
					<p class="muted small">Libur</p>
				{/each}
			</section>
		{/each}
	</div>
	<h2>RT yang saya pegang</h2>
	<ul>
		{#each data.rts as r (r.id)}
			<li>{label(r)}{r.kecamatan ? `, ${r.kecamatan}` : ''} · {r.warga?.[0]?.count ?? 0} rumah aktif{r.active ? '' : ' · nonaktif'}{r.note ? ` · ${r.note}` : ''}</li>
		{/each}
	</ul>
{/if}

<style>
	.week { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 0.6rem; margin-bottom: 1.5rem; }
	section { background: #fff; border: 1px solid var(--garis); border-radius: 10px; padding: 0.6rem 0.8rem; }
	section.off { background: #fafafa; }
	section h2 { font-size: 1rem; margin: 0 0 0.3rem; }
	section p { margin: 0 0 0.2rem; }
</style>
