<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { untrack } from 'svelte';
	import { sb, imageUrl, errorText, must } from '#lib/supabase.ts';
	import { compressImage, GAMBAR_KONTEN } from '#lib/image.ts';
	import type { Field } from '#lib/admin.ts';
	import RichText from '#lib/components/admin/RichText.svelte';
	import ListInput from '#lib/components/admin/ListInput.svelte';
	import StepsEditor from '#lib/components/admin/StepsEditor.svelte';
	import QuestionsEditor, { type Q } from '#lib/components/admin/QuestionsEditor.svelte';

	type Row = Record<string, any>;
	let { data }: { data: any } = $props();
	const s = $derived(data.section);

	// Local, editable copy of the record, read once. The page wraps this component in {#key} per record.
	const { record: init, questions: initQuestions, section: initSection } = untrack(() => data);
	let record = $state<Row | null>(init);
	let values = $state<Record<string, any>>(blank(initSection.fields, init));
	let published = $state<boolean>(init?.published ?? false);
	let questions = $state<Q[]>(initQuestions.map((q: Row) => ({ id: q.id, question: q.question, options: q.options, answer: q.answer, explanation: q.explanation })));
	const originalQuestionIds: string[] = initQuestions.map((q: Row) => q.id);
	let newImages = $state<Record<string, File | null>>({});
	let removeImages = $state<Record<string, boolean>>({});
	let busy = $state(false);
	// Setelah record baru dibuat, halaman pindah ke URL record (?baru=1) dan editor dibuat ulang.
	let msg = $state(page.url.searchParams.has('baru') ? 'Tersimpan.' : '');
	let ok = $state(page.url.searchParams.has('baru'));

	function blank(fields: Field[], r: Row | null) {
		const v: Record<string, any> = {};
		for (const f of fields) {
			if (f.kind === 'image') continue;
			const cur = r?.[f.name];
			v[f.name] = f.kind === 'list' || f.kind === 'steps' ? structuredClone(cur ?? []) : (cur ?? (f.kind === 'number' ? 0 : ''));
		}
		return v;
	}

	let compressing = $state(0);
	async function pickImage(name: string, input: HTMLInputElement) {
		const f = input.files?.[0];
		compressing++;
		try {
			newImages[name] = f ? await compressImage(f, GAMBAR_KONTEN) : null;
			removeImages[name] = false;
		} catch {
			newImages[name] = null;
			input.value = '';
			msg = 'Gambar tidak bisa dibaca. Pilih file JPG, PNG, atau WebP lain.';
		} finally {
			compressing--;
		}
	}

	async function saveQuestions(quizId: string) {
		const keep = new Set<string>();
		for (const [i, q] of questions.entries()) {
			const body = { quiz_id: quizId, sort_order: i + 1, question: q.question, options: q.options.filter((o) => o.trim()), answer: q.answer, explanation: q.explanation };
			if (q.id) {
				must(await sb.from('quiz_questions').update(body).eq('id', q.id));
				keep.add(q.id);
			} else {
				q.id = must(await sb.from('quiz_questions').insert(body).select('id').single()).id;
			}
		}
		const gone = originalQuestionIds.filter((id) => !keep.has(id));
		if (gone.length) must(await sb.from('quiz_questions').delete().in('id', gone));
	}

	async function save(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		msg = '';
		ok = false;
		try {
			const body: Record<string, any> = { ...$state.snapshot(values), published };
			const oldFiles: string[] = [];
			for (const f of s.fields as Field[]) {
				if (f.kind === 'list') body[f.name] = (body[f.name] as string[]).map((x) => x.trim()).filter(Boolean);
				if (f.kind === 'number') body[f.name] = Number(body[f.name]) || 0;
				if ((f.kind === 'select' || f.kind === 'guide') && body[f.name] === '') body[f.name] = null;
				if (f.kind === 'image' && removeImages[f.name] && record?.[f.name]) {
					body[f.name] = null;
					oldFiles.push(record[f.name]);
				}
			}
			const table = sb.from(s.collection);
			let saved: Row = record
				? must(await table.update(body).eq('id', record.id).select().single())
				: must(await table.insert(body).select().single());
			// Gambar diunggah setelah baris punya id: konten/<tabel>/<id>/<acak>.webp
			const covers: Record<string, string> = {};
			for (const [name, file] of Object.entries(newImages)) {
				if (!file) continue;
				const path = `${s.collection}/${saved.id}/${crypto.randomUUID().slice(0, 8)}.webp`;
				must(await sb.storage.from('konten').upload(path, file, { contentType: 'image/webp' }));
				if (saved[name]) oldFiles.push(saved[name]);
				covers[name] = path;
			}
			if (Object.keys(covers).length) saved = must(await sb.from(s.collection).update(covers).eq('id', saved.id).select().single());
			if (s.collection === 'guides' && record) {
				const after = new Set((saved.steps ?? []).map((x: Row) => x.image));
				for (const st of record.steps ?? []) if (st.image && !after.has(st.image)) oldFiles.push(st.image);
			}
			if (oldFiles.length) await sb.storage.from('konten').remove(oldFiles);
			if (s.collection === 'quizzes') await saveQuestions(saved.id);
			newImages = {};
			removeImages = {};
			msg = 'Tersimpan.';
			ok = true;
			if (!record) {
				goto(`/admin/${data.key}/${saved.id}?baru=1`, { replace: true });
				return;
			}
			record = saved;
		} catch (err) {
			msg = errorText(err);
		} finally {
			busy = false;
		}
	}
</script>

<svelte:head><title>{record ? 'Ubah' : 'Tambah'} {s.singular} · Admin</title></svelte:head>

<p><a href="/admin/{data.key}">← {s.title}</a></p>
<h1>{record ? `Ubah ${s.singular}` : `Tambah ${s.singular}`}</h1>

<form onsubmit={save}>
	{#each s.fields as f (f.name)}
		<div class="field">
			<label for="f-{f.name}">{f.label}{#if f.required}<span class="req" aria-hidden="true"> *</span>{/if}</label>
			{#if f.kind === 'text'}
				<input id="f-{f.name}" required={f.required} bind:value={values[f.name]} />
			{:else if f.kind === 'textarea'}
				<textarea id="f-{f.name}" rows="3" bind:value={values[f.name]}></textarea>
			{:else if f.kind === 'number'}
				<input id="f-{f.name}" type="number" required={f.required} bind:value={values[f.name]} />
			{:else if f.kind === 'select'}
				<select id="f-{f.name}" required={f.required} bind:value={values[f.name]}>
					<option value="">— pilih —</option>
					{#each Object.entries(f.options ?? {}) as [code, text] (code)}<option value={code}>{text}</option>{/each}
				</select>
			{:else if f.kind === 'guide'}
				<select id="f-{f.name}" bind:value={values[f.name]}>
					<option value="">— tidak ada —</option>
					{#each data.guides as g (g.id)}<option value={g.id}>{g.title}</option>{/each}
				</select>
			{:else if f.kind === 'list'}
				<ListInput id="f-{f.name}" bind:value={values[f.name]} />
			{:else if f.kind === 'rich'}
				<RichText id="f-{f.name}" bind:value={values[f.name]} />
			{:else if f.kind === 'steps'}
				<StepsEditor bind:value={values[f.name]} bind:record />
			{:else if f.kind === 'image'}
				{#if record?.[f.name] && !removeImages[f.name] && !newImages[f.name]}
					<div class="img">
						<img src={imageUrl(record[f.name])} alt="Gambar saat ini" />
						<button type="button" class="link danger" onclick={() => (removeImages[f.name] = true)}>Hapus gambar</button>
					</div>
				{/if}
				<input id="f-{f.name}" type="file" accept="image/*" onchange={(e) => pickImage(f.name, e.currentTarget)} />
				{#if removeImages[f.name]}<p class="muted small">Gambar akan dihapus saat disimpan.</p>{/if}
			{/if}
			{#if f.help}<p class="muted small">{f.help}</p>{/if}
		</div>
	{/each}

	{#if s.collection === 'quizzes'}
		<div class="field">
			<span class="label">Soal ({questions.length})</span>
			<QuestionsEditor bind:value={questions} />
		</div>
	{/if}

	<label class="check"><input type="checkbox" bind:checked={published} /> Terbitkan (tampil untuk pengunjung)</label>

	<div class="savebar">
		<button class="btn" disabled={busy || compressing > 0}>{busy ? 'Menyimpan…' : compressing ? 'Mengecilkan gambar…' : 'Simpan'}</button>
		{#if record?.published}<a href="{s.publicPath}/{record.slug}" target="_blank" rel="noopener">Lihat di situs ↗</a>{/if}
		{#if msg}<span class:error={!ok} class:ok role="status">{msg}</span>{/if}
	</div>
</form>

<style>
	form { max-width: 820px; display: flex; flex-direction: column; gap: 1.1rem; }
	.field { display: flex; flex-direction: column; gap: 0.35rem; }
	.label { font-weight: 600; }
	.req { color: var(--bahaya); }
	.small { font-size: 0.85rem; margin: 0; }
	.img { display: flex; gap: 1rem; align-items: center; }
	.img img { width: 200px; border-radius: 8px; }
	.check { display: flex; gap: 0.5rem; align-items: center; }
	.check input { width: 1.2rem; height: 1.2rem; accent-color: var(--hijau-800); }
	.savebar { position: sticky; bottom: 0; background: #fff; border-top: 1px solid var(--garis); padding: 0.75rem 0; display: flex; gap: 1rem; align-items: center; flex-wrap: wrap; }
	.ok { color: var(--hijau-800); font-weight: 600; }
	.link { background: none; border: 0; text-decoration: underline; cursor: pointer; font: inherit; }
	.danger { color: var(--bahaya); }
</style>
