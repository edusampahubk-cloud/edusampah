<script lang="ts">
	import { goto } from '$app/navigation';
	import { untrack } from 'svelte';
	import type { RecordModel } from 'pocketbase';
	import { pb, fileUrl } from '#lib/pb.ts';
	import { resizeImage, errorText, type Field } from '#lib/admin.ts';
	import RichText from '#lib/components/admin/RichText.svelte';
	import ListInput from '#lib/components/admin/ListInput.svelte';
	import StepsEditor from '#lib/components/admin/StepsEditor.svelte';
	import QuestionsEditor, { type Q } from '#lib/components/admin/QuestionsEditor.svelte';

	let { data }: { data: any } = $props();
	const s = $derived(data.section);

	// Local, editable copy of the record, read once. The page wraps this component in {#key} per record.
	const { record: init, questions: initQuestions, section: initSection } = untrack(() => data);
	let record = $state<RecordModel | null>(init);
	let values = $state<Record<string, any>>(blank(initSection.fields, init));
	let published = $state<boolean>(init?.published ?? false);
	let questions = $state<Q[]>(initQuestions.map((q: RecordModel) => ({ id: q.id, question: q.question, options: q.options, answer: q.answer, explanation: q.explanation })));
	const originalQuestionIds: string[] = initQuestions.map((q: RecordModel) => q.id);
	let newImages = $state<Record<string, File | null>>({});
	let removeImages = $state<Record<string, boolean>>({});
	let busy = $state(false);
	let msg = $state('');
	let ok = $state(false);

	function blank(fields: Field[], r: RecordModel | null) {
		const v: Record<string, any> = {};
		for (const f of fields) {
			if (f.kind === 'image') continue;
			const cur = r?.[f.name];
			v[f.name] = f.kind === 'list' || f.kind === 'steps' ? structuredClone(cur ?? []) : (cur ?? (f.kind === 'number' ? 0 : ''));
		}
		return v;
	}

	async function pickImage(name: string, input: HTMLInputElement) {
		const f = input.files?.[0];
		newImages[name] = f ? await resizeImage(f) : null;
		removeImages[name] = false;
	}

	async function saveQuestions(quizId: string) {
		const col = pb.collection('quiz_questions');
		const keep = new Set<string>();
		for (const [i, q] of questions.entries()) {
			const body = { quiz: quizId, order: i + 1, question: q.question, options: q.options.filter((o) => o.trim()), answer: q.answer, explanation: q.explanation };
			if (q.id) {
				await col.update(q.id, body);
				keep.add(q.id);
			} else {
				q.id = (await col.create(body)).id;
			}
		}
		for (const id of originalQuestionIds) if (!keep.has(id)) await col.delete(id);
	}

	async function save(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		msg = '';
		ok = false;
		try {
			const body: Record<string, any> = { ...$state.snapshot(values), published };
			for (const f of s.fields as Field[]) {
				if (f.kind === 'list') body[f.name] = (body[f.name] as string[]).map((x) => x.trim()).filter(Boolean);
				if (f.kind === 'image') {
					if (newImages[f.name]) body[f.name] = newImages[f.name];
					else if (removeImages[f.name]) body[f.name] = null;
				}
			}
			const col = pb.collection(s.collection);
			const saved = record ? await col.update(record.id, body) : await col.create(body);
			if (s.collection === 'quizzes') await saveQuestions(saved.id);
			newImages = {};
			removeImages = {};
			msg = 'Tersimpan.';
			ok = true;
			if (!record) {
				goto(`/dashboard/${data.key}/${saved.id}`, { replace: true });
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

<svelte:head><title>{record ? 'Ubah' : 'Tambah'} {s.singular} · Dashboard</title></svelte:head>

<p><a href="/dashboard/{data.key}">← {s.title}</a></p>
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
						<img src={fileUrl(record, record[f.name], '600x0')} alt="Gambar saat ini" />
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
		<button class="btn" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan'}</button>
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
