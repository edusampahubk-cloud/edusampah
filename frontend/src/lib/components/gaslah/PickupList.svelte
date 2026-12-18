<script lang="ts">
	import type { Snippet } from 'svelte';
	import { KATEGORI, kg, tanggal } from '#lib/gaslah.ts';

	type Pickup = Record<string, any>;
	let {
		items,
		photos,
		showHousehold = false,
		showPetugas = false,
		actions
	}: { items: Pickup[]; photos: Record<string, string>; showHousehold?: boolean; showPetugas?: boolean; actions?: Snippet<[Pickup]> } = $props();

	const total = (p: Pickup) => KATEGORI.reduce((s, k) => s + Number(p[`${k.key}_kg`]), 0);
	const rtLabel = (rt: { rt: string; rw: string; kelurahan: string } | null) =>
		rt ? `RT ${rt.rt.padStart(2, '0')}/RW ${rt.rw.padStart(2, '0')} ${rt.kelurahan}` : '';
</script>

<ul class="list">
	{#each items as p (p.id)}
		<li>
			<div class="foto">
				{#if p.photo_path && photos[p.photo_path]}
					<a href={photos[p.photo_path]} target="_blank" rel="noopener"><img src={photos[p.photo_path]} alt="Foto bukti {tanggal(p.pickup_date)}" loading="lazy" /></a>
				{:else if p.photo_path}
					<span class="nofoto">Foto tidak tersedia</span>
				{:else if p.photo_deleted_at}
					<span class="nofoto">Foto sudah dihapus (lewat masa simpan)</span>
				{:else}
					<span class="nofoto">Tanpa foto</span>
				{/if}
			</div>
			<div class="info">
				<p class="top">
					<strong>{tanggal(p.pickup_date)}</strong>
					{#if p.status === 'tidak_ada'}<span class="badge badge-residu">Tidak ada sampah</span>{:else}<span class="badge">{kg(total(p))}</span>{/if}
				</p>
				{#if showHousehold && p.household}<p class="small"><strong>{p.household.name}</strong> · {p.household.address ?? ''}</p>{/if}
				{#if p.rt}<p class="small muted">{rtLabel(p.rt)}</p>{/if}
				{#if p.status === 'diambil'}
					<p class="kats small">
						{#each KATEGORI as k (k.key)}<span style="--c:{k.color}"><i></i>{k.label} {kg(p[`${k.key}_kg`])}</span>{/each}
					</p>
				{/if}
				{#if showPetugas && p.petugas}<p class="small muted">Petugas: {p.petugas.name}</p>{/if}
				{#if p.note}<p class="small">Catatan: {p.note}</p>{/if}
				{#if actions}<div class="act">{@render actions(p)}</div>{/if}
			</div>
		</li>
	{/each}
</ul>

<style>
	.list { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 0.6rem; }
	li { display: grid; grid-template-columns: 96px 1fr; gap: 0.8rem; background: #fff; border: 1px solid var(--garis); border-radius: 10px; padding: 0.6rem; }
	.foto img { width: 96px; height: 96px; object-fit: cover; border-radius: 8px; }
	.nofoto { display: flex; align-items: center; justify-content: center; text-align: center; width: 96px; height: 96px; border-radius: 8px; background: var(--hijau-50); font-size: 0.75rem; color: var(--teks-lembut); padding: 0.3rem; }
	.info p { margin: 0 0 0.2rem; }
	.top { display: flex; gap: 0.5rem; align-items: center; flex-wrap: wrap; }
	.kats { display: flex; flex-wrap: wrap; gap: 0.3rem 0.8rem; }
	.kats i { display: inline-block; width: 0.6rem; height: 0.6rem; border-radius: 50%; background: var(--c); margin-right: 0.25rem; }
	.act { display: flex; gap: 0.8rem; margin-top: 0.3rem; }
</style>
