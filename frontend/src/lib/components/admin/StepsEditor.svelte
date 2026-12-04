<script lang="ts">
	import type { RecordModel } from 'pocketbase';
	import { pb, fileUrl } from '#lib/pb.ts';
	import { resizeImage, errorText } from '#lib/admin.ts';

	type Step = { title: string; body: string; image?: string };
	let { value = $bindable([]), record = $bindable(null) }: { value: Step[]; record: RecordModel | null } = $props();
	let msg = $state('');

	function move(i: number, d: number) {
		const j = i + d;
		if (j < 0 || j >= value.length) return;
		const a = [...value];
		[a[i], a[j]] = [a[j], a[i]];
		value = a;
	}

	// Step images live in the guide's `step_images` file field; a step stores the file name.
	async function upload(i: number, input: HTMLInputElement) {
		const file = input.files?.[0];
		if (!file || !record) return;
		msg = 'Mengunggah gambar…';
		try {
			const before = new Set<string>(record.step_images ?? []);
			const updated = await pb.collection('guides').update(record.id, { 'step_images+': await resizeImage(file) });
			const name = (updated.step_images as string[]).find((n) => !before.has(n));
			if (value[i].image) await pb.collection('guides').update(record.id, { 'step_images-': [value[i].image] });
			record = await pb.collection('guides').getOne(record.id);
			value[i].image = name ?? '';
			msg = 'Gambar diunggah. Jangan lupa klik Simpan.';
		} catch (e) {
			msg = errorText(e);
		}
		input.value = '';
	}
	async function removeImage(i: number) {
		if (!record || !value[i].image) return;
		try {
			await pb.collection('guides').update(record.id, { 'step_images-': [value[i].image] });
			record = await pb.collection('guides').getOne(record.id);
			value[i].image = '';
		} catch (e) {
			msg = errorText(e);
		}
	}
</script>

<div class="steps">
	{#each value as step, i (i)}
		<fieldset>
			<legend>Langkah {i + 1}</legend>
			<input aria-label="Judul langkah {i + 1}" placeholder="Judul langkah" bind:value={step.title} />
			<textarea aria-label="Isi langkah {i + 1}" rows="3" placeholder="Penjelasan langkah" bind:value={step.body}></textarea>
			<div class="img">
				{#if step.image && record}
					<img src={fileUrl(record, step.image, '600x0')} alt="Gambar langkah {i + 1}" />
					<button type="button" class="link danger" onclick={() => removeImage(i)}>Hapus gambar</button>
				{/if}
				{#if record}
					<label class="file">Pilih gambar <input type="file" accept="image/*" onchange={(e) => upload(i, e.currentTarget)} /></label>
				{:else}
					<span class="muted small">Simpan panduan dulu untuk menambah gambar langkah.</span>
				{/if}
			</div>
			<div class="tools">
				<button type="button" onclick={() => move(i, -1)} disabled={i === 0}>↑ Naik</button>
				<button type="button" onclick={() => move(i, 1)} disabled={i === value.length - 1}>↓ Turun</button>
				<button type="button" class="danger" onclick={() => (value = value.filter((_, k) => k !== i))}>Hapus langkah</button>
			</div>
		</fieldset>
	{/each}
	<button type="button" class="add" onclick={() => (value = [...value, { title: '', body: '' }])}>+ Tambah langkah</button>
	{#if msg}<p class="muted" aria-live="polite">{msg}</p>{/if}
</div>

<style>
	.steps { display: flex; flex-direction: column; gap: 0.75rem; }
	fieldset { border: 1px solid var(--garis); border-radius: 10px; display: flex; flex-direction: column; gap: 0.4rem; background: #fff; }
	legend { font-weight: 700; padding: 0 0.3rem; }
	.img { display: flex; gap: 0.75rem; align-items: center; flex-wrap: wrap; }
	.img img { width: 120px; border-radius: 8px; }
	.file { font-weight: 600; font-size: 0.9rem; }
	.file input { width: auto; }
	.tools { display: flex; gap: 0.4rem; }
	.tools button, .add { font: inherit; font-size: 0.85rem; border: 1px solid var(--garis); background: #fff; border-radius: 6px; cursor: pointer; padding: 0.25rem 0.6rem; }
	.add { align-self: flex-start; color: var(--hijau-800); font-weight: 600; }
	.danger { color: var(--bahaya); }
	.link { background: none; border: 0; text-decoration: underline; cursor: pointer; font: inherit; }
	.small { font-size: 0.85rem; }
</style>
