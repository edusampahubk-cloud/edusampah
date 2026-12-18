<script lang="ts">
	import { goto } from '$app/navigation';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { hariList, jam } from '#lib/gaslah.ts';
	import RtForm, { blankRt } from '#lib/components/gaslah/RtForm.svelte';

	let { data } = $props();
	let show = $state(false);
	let form = $state(blankRt());
	let msg = $state('');
	let busy = $state(false);
	const label = (r: { rt: string; rw: string; kelurahan: string }) => `RT ${r.rt.padStart(2, '0')} / RW ${r.rw.padStart(2, '0')}, ${r.kelurahan}`;

	async function create(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		msg = '';
		try {
			const row = must(await sb.from('rts').insert({ ...form, petugas_id: form.petugas_id || null }).select('id').single());
			goto(`/admin/rt/${row.id}`);
		} catch (err) {
			msg = errorText(err);
			busy = false;
		}
	}
</script>

<svelte:head><title>RT & jadwal · Admin</title></svelte:head>

<div class="page-head">
	<h1>RT & jadwal angkut</h1>
	<button class="btn" onclick={() => (show = !show)}>{show ? 'Tutup' : '+ Tambah RT'}</button>
</div>
<p class="muted">Setiap RT punya hari angkut, rentang jam, dan satu petugas Gaslah. Buka RT untuk mengatur urutan dan estimasi jam jemput tiap rumah.</p>

{#if show}
	<form class="box" onsubmit={create}>
		<RtForm bind:value={form} petugas={data.petugas} />
		{#if msg}<p class="error" role="alert">{msg}</p>{/if}
		<button class="btn" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan RT'}</button>
	</form>
{/if}

{#if data.rts.length}
	<div class="table-wrap">
		<table>
			<thead><tr><th>RT</th><th>Hari angkut</th><th>Jam</th><th>Petugas</th><th>Rumah aktif</th><th>Status</th></tr></thead>
			<tbody>
				{#each data.rts as r (r.id)}
					<tr>
						<td><a href="/admin/rt/{r.id}"><strong>{label(r)}</strong></a>{#if r.kecamatan}<br /><span class="small muted">{r.kecamatan}</span>{/if}</td>
						<td class="small">{hariList(r.days)}</td>
						<td class="nowrap">{jam(r.start_time)}–{jam(r.end_time)}</td>
						<td>{r.petugas?.name ?? '—'}</td>
						<td>{r.warga?.[0]?.count ?? 0}</td>
						<td><span class="badge badge-{r.active ? 'aktif' : 'nonaktif'}">{r.active ? 'Aktif' : 'Nonaktif'}</span></td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="empty">Belum ada RT. Tambahkan RT pertama agar warga bisa mendaftar.</p>
{/if}

<style>
	.box { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; margin-bottom: 1rem; display: flex; flex-direction: column; gap: 0.6rem; }
	.box .btn { align-self: flex-start; }
</style>
