<script lang="ts">
	import { goto, invalidateAll } from '$app/navigation';
	import { untrack } from 'svelte';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { HARI, hariList, jam } from '#lib/gaslah.ts';
	import RtForm, { blankRt } from '#lib/components/gaslah/RtForm.svelte';

	let { data } = $props();
	let show = $state(false);
	let form = $state(blankRt());
	let msg = $state('');
	let busy = $state(false);
	const label = (r: { rt: string; rw: string; kelurahan: string }) => `RT ${r.rt.padStart(2, '0')} / RW ${r.rw.padStart(2, '0')}, ${r.kelurahan}`;

	// Jadwal timbang & setor ke bank sampah (semua RW), tampil di menu Gaslah.
	let setorDays = $state<number[]>(untrack(() => data.setor?.setor_days ?? []));
	let setorTime = $state(untrack(() => (data.setor?.setor_time ?? '08:00').slice(0, 5)));
	let setorNote = $state(untrack(() => data.setor?.setor_note ?? 'Timbang dan setor ke bank sampah'));
	let setorMsg = $state('');
	async function saveSetor(e: SubmitEvent) {
		e.preventDefault();
		try {
			must(await sb.from('settings').update({ setor_days: setorDays, setor_time: setorTime, setor_note: setorNote.trim() }).eq('id', true).select('id'));
			setorMsg = 'Jadwal setor tersimpan.';
			await invalidateAll();
		} catch (err) {
			setorMsg = errorText(err);
		}
	}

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

<h2 id="setor">Jadwal timbang & setor ke bank sampah</h2>
<p class="muted">Berlaku untuk semua RW dan tampil di menu <a href="/gaslah/jadwal">Gaslah → Jadwal</a>. Kosongkan semua hari jika tidak ada jadwal tetap.</p>
<form class="box" onsubmit={saveSetor}>
	<fieldset class="days">
		<legend>Hari</legend>
		{#each HARI as h, i (h)}
			<label><input type="checkbox" value={i + 1} bind:group={setorDays} /> {h}</label>
		{/each}
	</fieldset>
	<div class="setor-row">
		<label>Jam <input type="time" required bind:value={setorTime} /></label>
		<label class="grow">Keterangan <input maxlength="200" bind:value={setorNote} /></label>
	</div>
	{#if setorMsg}<p class="small" role="status">{setorMsg}</p>{/if}
	<button class="btn">Simpan jadwal setor</button>
</form>

<style>
	h2#setor { margin-top: 2rem; }
	.days { display: flex; flex-wrap: wrap; gap: 0.4rem 1rem; border: 0; padding: 0; margin: 0; }
	.days legend { font-weight: 600; margin-bottom: 0.3rem; }
	.days label { display: flex; gap: 0.3rem; align-items: center; }
	.days input { width: auto; }
	.setor-row { display: flex; flex-wrap: wrap; gap: 0.6rem; }
	.setor-row label { display: flex; flex-direction: column; gap: 0.2rem; }
	.setor-row .grow { flex: 1; min-width: 220px; }
	.box { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; margin-bottom: 1rem; display: flex; flex-direction: column; gap: 0.6rem; }
	.box .btn { align-self: flex-start; }
</style>
