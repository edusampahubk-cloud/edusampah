<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import { setQuery } from '#lib/url.ts';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { KATEGORI, tanggal } from '#lib/gaslah.ts';
	import Pagination from '#lib/components/Pagination.svelte';
	import PickupList from '#lib/components/gaslah/PickupList.svelte';

	let { data } = $props();
	let msg = $state('');
	let editId = $state('');
	let ed = $state<Record<string, string>>({});
	const rtLabel = (r: { rt: string; rw: string; kelurahan: string }) => `RT ${r.rt.padStart(2, '0')}/RW ${r.rw.padStart(2, '0')} ${r.kelurahan}`;

	function startEdit(p: Record<string, any>) {
		editId = p.id;
		ed = Object.fromEntries([...KATEGORI.map((k) => [k.key, String(Number(p[`${k.key}_kg`]))]), ['note', p.note ?? '']]);
	}
	async function saveEdit(p: Record<string, any>) {
		try {
			const body: Record<string, any> = { note: ed.note };
			for (const k of KATEGORI) {
				const n = Number(String(ed[k.key]).replace(',', '.'));
				if (!Number.isFinite(n) || n < 0) throw new Error(`Berat ${k.label} tidak valid`);
				body[`${k.key}_kg`] = p.status === 'diambil' ? n : 0;
			}
			must(await sb.from('pickups').update(body).eq('id', p.id));
			editId = '';
			msg = '';
			await invalidateAll();
		} catch (e) {
			msg = (e as Error).message && !(e as { code?: string }).code ? (e as Error).message : errorText(e);
		}
	}
	async function remove(p: Record<string, any>) {
		if (!confirm(`Hapus catatan ${p.household?.name ?? ''} tanggal ${tanggal(p.pickup_date)}?`)) return;
		try {
			must(await sb.from('pickups').delete().eq('id', p.id));
			if (p.photo_path) await sb.storage.from('bukti-angkut').remove([p.photo_path]);
			await invalidateAll();
		} catch (e) {
			msg = errorText(e);
		}
	}
</script>

<svelte:head><title>Pengambilan · Admin</title></svelte:head>

<h1>Data pengambilan</h1>
<div class="filters">
	<div class="field"><label for="f-dari">Dari</label><input id="f-dari" type="date" value={data.f.dari} onchange={(e) => setQuery({ dari: e.currentTarget.value })} /></div>
	<div class="field"><label for="f-sampai">Sampai</label><input id="f-sampai" type="date" value={data.f.sampai} onchange={(e) => setQuery({ sampai: e.currentTarget.value })} /></div>
	<div class="field">
		<label for="f-rt">RT</label>
		<select id="f-rt" value={data.f.rt} onchange={(e) => setQuery({ rt: e.currentTarget.value })}>
			<option value="">Semua RT</option>
			{#each data.rts as r (r.id)}<option value={r.id}>{rtLabel(r)}</option>{/each}
		</select>
	</div>
	<div class="field">
		<label for="f-pt">Petugas</label>
		<select id="f-pt" value={data.f.petugas} onchange={(e) => setQuery({ petugas: e.currentTarget.value })}>
			<option value="">Semua petugas</option>
			{#each data.petugas as p (p.id)}<option value={p.id}>{p.name}</option>{/each}
		</select>
	</div>
</div>
<p class="muted small">{data.list.totalItems} catatan</p>
{#if msg}<p class="error" role="alert">{msg}</p>{/if}

{#if data.list.items.length}
	<PickupList items={data.list.items} photos={data.photos} showHousehold showPetugas>
		{#snippet actions(p)}
			{#if editId === p.id}
				<div class="edit">
					{#if p.status === 'diambil'}
						{#each KATEGORI as k (k.key)}<label class="small">{k.label}<input inputmode="decimal" bind:value={ed[k.key]} /></label>{/each}
					{/if}
					<label class="small wide">Catatan<input bind:value={ed.note} /></label>
					<button class="btn btn-sm" onclick={() => saveEdit(p)}>Simpan</button>
					<button class="link-btn" onclick={() => (editId = '')}>Batal</button>
				</div>
			{:else}
				<button class="link-btn" onclick={() => startEdit(p)}>Koreksi</button>
				<button class="link-btn danger" onclick={() => remove(p)}>Hapus</button>
			{/if}
		{/snippet}
	</PickupList>
	<Pagination current={data.list.page} total={data.list.totalPages} />
{:else}
	<p class="empty">Tidak ada catatan pada filter ini.</p>
{/if}

<style>
	.edit { display: flex; flex-wrap: wrap; gap: 0.4rem; align-items: flex-end; }
	.edit label { display: flex; flex-direction: column; width: 90px; }
	.edit .wide { width: 200px; }
</style>
