<script lang="ts">
	import { goto } from '$app/navigation';
	import { untrack } from 'svelte';
	import { sb, errorText } from '#lib/supabase.ts';
	import { compressImage, FOTO_BUKTI, kb } from '#lib/image.ts';
	import { KATEGORI, kg, tanggal, jam } from '#lib/gaslah.ts';

	let { data } = $props();
	const { house, pickup, today } = untrack(() => data);

	let status = $state<'diambil' | 'tidak_ada'>(pickup?.status ?? 'diambil');
	let berat = $state<Record<string, string>>(
		Object.fromEntries(KATEGORI.map((k) => [k.key, pickup && Number(pickup[`${k.key}_kg`]) ? String(Number(pickup[`${k.key}_kg`])) : '']))
	);
	let note = $state(pickup?.note ?? '');
	let photo = $state<File | null>(null);
	let preview = $state(untrack(() => data.photoUrl));
	let photoInfo = $state('');
	let busy = $state(false);
	let msg = $state('');

	const num = (v: string) => {
		const n = Number(String(v).replace(',', '.'));
		return Number.isFinite(n) && n >= 0 ? Math.round(n * 100) / 100 : NaN;
	};
	const total = $derived(KATEGORI.reduce((s, k) => s + (num(berat[k.key] || '0') || 0), 0));

	async function pick(input: HTMLInputElement) {
		const f = input.files?.[0];
		if (!f) return;
		msg = '';
		photoInfo = 'Mengompres foto…';
		try {
			photo = await compressImage(f, FOTO_BUKTI);
			if (preview.startsWith('blob:')) URL.revokeObjectURL(preview);
			preview = URL.createObjectURL(photo);
			photoInfo = `Foto siap (${kb(f.size)} → ${kb(photo.size)})`;
		} catch (e) {
			photoInfo = '';
			msg = (e as Error).message;
		}
		input.value = '';
	}

	async function save(e: SubmitEvent) {
		e.preventDefault();
		msg = '';
		const values = Object.fromEntries(KATEGORI.map((k) => [`${k.key}_kg`, status === 'diambil' ? num(berat[k.key] || '0') : 0]));
		if (Object.values(values).some((v) => Number.isNaN(v) || v > 9999)) return (msg = 'Berat harus angka 0–9999, misalnya 1,5.');
		if (status === 'diambil' && total <= 0) return (msg = 'Isi berat minimal satu kategori, atau pilih "Tidak ada sampah".');
		if (status === 'diambil' && !photo && !pickup?.photo_path) return (msg = 'Ambil foto bukti dulu.');

		busy = true;
		let uploaded: string | null = null;
		try {
			let photo_path: string | null = status === 'diambil' ? (pickup?.photo_path ?? null) : null;
			if (status === 'diambil' && photo) {
				uploaded = `${house.id}/${today}-${crypto.randomUUID().slice(0, 8)}.webp`;
				const { error: upErr } = await sb.storage.from('bukti-angkut').upload(uploaded, photo, { contentType: 'image/webp' });
				if (upErr) throw upErr;
				photo_path = uploaded;
			}
			const body = { status, ...values, photo_path, note: note.trim() };
			const res = pickup
				? await sb.from('pickups').update(body).eq('id', pickup.id)
				: await sb.from('pickups').insert({ household_id: house.id, ...body });
			if (res.error) throw res.error;
			// Foto lama diganti atau tidak dipakai lagi: hapus filenya.
			if (pickup?.photo_path && pickup.photo_path !== photo_path) await sb.storage.from('bukti-angkut').remove([pickup.photo_path]);
			goto('/petugas', { invalidateAll: true });
		} catch (err) {
			if (uploaded) await sb.storage.from('bukti-angkut').remove([uploaded]);
			msg = errorText(err) + ' Data di form tidak hilang; coba simpan lagi.';
			busy = false;
		}
	}
</script>

<svelte:head><title>Catat {house.name} · Gaslah</title></svelte:head>

<p><a href="/petugas">← Rute hari ini</a></p>
<h1>{house.name}</h1>
<p class="muted">{house.address ?? '-'} · estimasi {jam(house.pickup_eta)} · {tanggal(today)}</p>
{#if pickup}<p class="alert">Rumah ini sudah dicatat hari ini. Anda bisa mengubahnya sampai akhir hari.</p>{/if}

<form onsubmit={save}>
	<fieldset class="status">
		<legend>Status</legend>
		<label class:on={status === 'diambil'}><input type="radio" name="status" value="diambil" bind:group={status} /> Sampah diambil</label>
		<label class:on={status === 'tidak_ada'}><input type="radio" name="status" value="tidak_ada" bind:group={status} /> Tidak ada sampah</label>
	</fieldset>

	{#if status === 'diambil'}
		<fieldset>
			<legend>Berat (kg)</legend>
			<div class="kgs">
				{#each KATEGORI as k (k.key)}
					<label style="--c:{k.color}" class:wide={k.key === 'campur'}>
						<span><i></i>{k.label}</span>
						<input type="text" inputmode="decimal" placeholder="0" autocomplete="off" bind:value={berat[k.key]} aria-label="Berat {k.label} dalam kg" />
					</label>
				{/each}
			</div>
			<p class="hint">Sampah yang masih tercampur ditimbang sekaligus dan diisi di <strong>Belum terpilah (campur)</strong>. Angkutan dengan berat campur dihitung "belum memilah".</p>
			<p class="total">Total: <strong>{kg(total)}</strong></p>
		</fieldset>

		<fieldset>
			<legend>Foto bukti</legend>
			{#if preview}<img class="preview" src={preview} alt="Pratinjau foto bukti" />{/if}
			<label class="btn btn-outline camera">
				{preview ? 'Ganti foto' : '📷 Ambil foto'}
				<input type="file" accept="image/*" capture="environment" onchange={(e) => pick(e.currentTarget)} />
			</label>
			{#if photoInfo}<p class="hint" aria-live="polite">{photoInfo}</p>{/if}
		</fieldset>
	{/if}

	<div class="field">
		<label for="note">Catatan (opsional)</label>
		<input id="note" maxlength="500" placeholder="Misalnya: sampah belum dipilah" bind:value={note} />
	</div>

	{#if msg}<p class="error" role="alert">{msg}</p>{/if}
	<button class="btn big" disabled={busy || photoInfo === 'Mengompres foto…'}>{busy ? 'Menyimpan…' : 'Simpan'}</button>
</form>

<style>
	form { max-width: 520px; display: flex; flex-direction: column; gap: 1rem; }
	fieldset { border: 1px solid var(--garis); border-radius: 10px; padding: 0.75rem; background: #fff; margin: 0; }
	legend { font-weight: 700; padding: 0 0.3rem; }
	.status { display: grid; grid-template-columns: 1fr 1fr; gap: 0.5rem; }
	.status label { display: flex; gap: 0.4rem; align-items: center; border: 2px solid var(--garis); border-radius: 10px; padding: 0.7rem; min-height: 48px; cursor: pointer; }
	.status label.on { border-color: var(--hijau-500); background: var(--hijau-50); }
	.status input { width: auto; accent-color: var(--hijau-800); }
	.kgs { display: grid; grid-template-columns: 1fr 1fr; gap: 0.6rem; }
	.kgs .wide { grid-column: 1 / -1; }
	.kgs label { display: flex; flex-direction: column; gap: 0.2rem; }
	.kgs i { display: inline-block; width: 0.7rem; height: 0.7rem; border-radius: 50%; background: var(--c); margin-right: 0.3rem; }
	.kgs input { font-size: 1.3rem; min-height: 48px; text-align: right; }
	.total { margin: 0.6rem 0 0; }
	.preview { max-height: 260px; border-radius: 8px; margin-bottom: 0.5rem; }
	.camera { position: relative; min-height: 48px; }
	.camera input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
	.big { min-height: 52px; font-size: 1.1rem; }
</style>
