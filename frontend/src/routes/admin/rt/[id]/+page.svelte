<script lang="ts">
	import { goto, invalidateAll } from '$app/navigation';
	import { untrack } from 'svelte';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { STATUS_LABEL } from '#lib/auth.ts';
	import { jam } from '#lib/gaslah.ts';
	import RtForm, { type RtValue } from '#lib/components/gaslah/RtForm.svelte';

	let { data } = $props();
	const init = untrack(() => data.rt);
	let form = $state<RtValue>({
		rt: init.rt,
		rw: init.rw,
		kelurahan: init.kelurahan,
		kecamatan: init.kecamatan,
		days: init.days,
		start_time: init.start_time.slice(0, 5),
		end_time: init.end_time.slice(0, 5),
		petugas_id: init.petugas_id ?? '',
		active: init.active,
		note: init.note
	});
	let msg = $state('');
	let ok = $state(false);
	let busy = $state(false);
	const say = (m: string, good = false) => ((msg = m), (ok = good));

	const active = $derived(data.houses.filter((h) => h.status === 'aktif'));
	const others = $derived(data.houses.filter((h) => h.status !== 'aktif'));
	// Urutan & estimasi jam yang sedang diedit (diisi dari data; disimpan sekaligus).
	let edits = $state<Record<string, { order: number; eta: string }>>({});
	$effect.pre(() => {
		edits = Object.fromEntries(data.houses.map((h) => [h.id, { order: h.pickup_order, eta: h.pickup_eta?.slice(0, 5) ?? '' }]));
	});
	const dirty = $derived(active.some((h) => edits[h.id] && (edits[h.id].order !== h.pickup_order || edits[h.id].eta !== (h.pickup_eta?.slice(0, 5) ?? ''))));

	async function saveRt(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		try {
			must(await sb.from('rts').update({ ...form, petugas_id: form.petugas_id || null }).eq('id', data.rt.id));
			say('RT tersimpan.', true);
			await invalidateAll();
		} catch (err) {
			say(errorText(err));
		} finally {
			busy = false;
		}
	}

	async function remove() {
		if (!confirm('Hapus RT ini? Warga di RT ini akan kehilangan jadwalnya. RT yang sudah punya catatan pengambilan tidak bisa dihapus; nonaktifkan saja.')) return;
		try {
			must(await sb.from('rts').delete().eq('id', data.rt.id));
			goto('/admin/rt');
		} catch (err) {
			say(errorText(err));
		}
	}

	function move(i: number, d: number) {
		const list = [...active].sort((a, b) => edits[a.id].order - edits[b.id].order);
		const j = i + d;
		if (j < 0 || j >= list.length) return;
		[list[i], list[j]] = [list[j], list[i]];
		list.forEach((h, k) => (edits[h.id].order = k + 1));
	}
	const sorted = $derived([...active].sort((a, b) => (edits[a.id]?.order ?? 0) - (edits[b.id]?.order ?? 0)));

	async function saveOrder() {
		busy = true;
		try {
			for (const h of active) {
				const e = edits[h.id];
				if (e.order !== h.pickup_order || e.eta !== (h.pickup_eta?.slice(0, 5) ?? ''))
					must(await sb.rpc('admin_update_user', { p_id: h.id, p_changes: { pickup_order: e.order, pickup_eta: e.eta || null } }));
			}
			say('Urutan dan estimasi jam tersimpan.', true);
			await invalidateAll();
		} catch (err) {
			say(errorText(err));
		} finally {
			busy = false;
		}
	}

	async function fillEta() {
		if (dirty) await saveOrder();
		busy = true;
		try {
			const n = must(await sb.rpc('admin_fill_eta', { p_rt_id: data.rt.id }));
			say(`Estimasi jam ${n} rumah dibagi rata antara ${jam(data.rt.start_time)} dan ${jam(data.rt.end_time)}.`, true);
			await invalidateAll();
		} catch (err) {
			say(errorText(err));
		} finally {
			busy = false;
		}
	}
</script>

<svelte:head><title>RT {data.rt.rt}/{data.rt.rw} · Admin</title></svelte:head>

<p><a href="/admin/rt">← RT & jadwal</a></p>
<h1>RT {data.rt.rt.padStart(2, '0')} / RW {data.rt.rw.padStart(2, '0')}, {data.rt.kelurahan}</h1>
{#if msg}<p class:error={!ok} class:alert={ok} role="status">{msg}</p>{/if}

<section>
	<h2>Rumah & estimasi jam jemput ({active.length})</h2>
	{#if active.length}
		<p class="muted small">Urutkan rumah sesuai rute petugas, lalu klik <strong>Isi otomatis</strong> untuk membagi jam {jam(data.rt.start_time)}–{jam(data.rt.end_time)} secara merata. Estimasi bisa diubah per rumah.</p>
		<div class="table-wrap">
			<table>
				<thead><tr><th>Urutan</th><th>Rumah</th><th>Estimasi jam</th></tr></thead>
				<tbody>
					{#each sorted as h, i (h.id)}
						<tr>
							<td class="nowrap">
								<strong>{i + 1}</strong>
								<button class="mini" type="button" aria-label="Naikkan {h.name}" disabled={i === 0} onclick={() => move(i, -1)}>↑</button>
								<button class="mini" type="button" aria-label="Turunkan {h.name}" disabled={i === sorted.length - 1} onclick={() => move(i, 1)}>↓</button>
							</td>
							<td><strong>{h.name}</strong><br /><span class="small muted">{h.address ?? '-'}</span></td>
							<td><input type="time" aria-label="Estimasi jam {h.name}" bind:value={edits[h.id].eta} /></td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
		<div class="btn-row" style="margin-top:0.6rem">
			<button class="btn" disabled={busy || !dirty} onclick={saveOrder}>Simpan urutan & jam</button>
			<button class="btn btn-outline" disabled={busy} onclick={fillEta}>Isi otomatis</button>
		</div>
	{:else}
		<p class="empty">Belum ada rumah aktif di RT ini. Warga memilih RT saat mendaftar; admin juga bisa memindahkan warga di halaman <a href="/admin/warga">Warga</a>.</p>
	{/if}
	{#if others.length}
		<p class="small muted">Belum aktif: {others.map((h) => `${h.name} (${STATUS_LABEL[h.status as keyof typeof STATUS_LABEL]})`).join(', ')}. <a href="/admin/warga">Kelola</a></p>
	{/if}
</section>

<section>
	<h2>Data RT & jadwal</h2>
	<form class="box" onsubmit={saveRt}>
		<RtForm bind:value={form} petugas={data.petugas} />
		<div class="btn-row">
			<button class="btn" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan RT'}</button>
			<button type="button" class="btn btn-bahaya" onclick={remove}>Hapus RT</button>
		</div>
	</form>
</section>

<style>
	section { margin-bottom: 2rem; }
	.box { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; display: flex; flex-direction: column; gap: 0.6rem; }
	.mini { font: inherit; border: 1px solid var(--garis); background: #fff; border-radius: 6px; cursor: pointer; padding: 0 0.4rem; margin-left: 0.2rem; }
	td input[type='time'] { width: auto; }
</style>
