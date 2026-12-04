<script lang="ts" module>
	export type Q = { id?: string; question: string; options: string[]; answer: number; explanation: string };
</script>

<script lang="ts">
	let { value = $bindable([]) }: { value: Q[] } = $props();

	function move(i: number, d: number) {
		const j = i + d;
		if (j < 0 || j >= value.length) return;
		const a = [...value];
		[a[i], a[j]] = [a[j], a[i]];
		value = a;
	}
	function removeOption(q: Q, k: number) {
		q.options = q.options.filter((_, x) => x !== k);
		if (q.answer >= q.options.length) q.answer = 0;
		else if (q.answer > k) q.answer--;
	}
</script>

<div class="qs">
	{#each value as q, i (i)}
		<fieldset>
			<legend>Soal {i + 1}</legend>
			<textarea aria-label="Pertanyaan soal {i + 1}" rows="2" placeholder="Pertanyaan" bind:value={q.question}></textarea>
			<p class="muted small">Pilih bulatan di sebelah jawaban yang benar.</p>
			{#each q.options as _, k (k)}
				<div class="opt">
					<input type="radio" name="answer-{i}" aria-label="Jawaban benar: pilihan {k + 1}" checked={q.answer === k} onchange={() => (q.answer = k)} />
					<input aria-label="Pilihan {k + 1}" placeholder="Pilihan {String.fromCharCode(65 + k)}" bind:value={q.options[k]} />
					<button type="button" title="Hapus pilihan" disabled={q.options.length <= 2} onclick={() => removeOption(q, k)}>✕</button>
				</div>
			{/each}
			{#if q.options.length < 5}
				<button type="button" class="add small" onclick={() => (q.options = [...q.options, ''])}>+ Pilihan</button>
			{/if}
			<textarea aria-label="Pembahasan soal {i + 1}" rows="2" placeholder="Pembahasan (tampil setelah menjawab)" bind:value={q.explanation}></textarea>
			<div class="tools">
				<button type="button" onclick={() => move(i, -1)} disabled={i === 0}>↑ Naik</button>
				<button type="button" onclick={() => move(i, 1)} disabled={i === value.length - 1}>↓ Turun</button>
				<button type="button" class="danger" onclick={() => (value = value.filter((_, k) => k !== i))}>Hapus soal</button>
			</div>
		</fieldset>
	{/each}
	<button type="button" class="add" onclick={() => (value = [...value, { question: '', options: ['', '', '', ''], answer: 0, explanation: '' }])}>+ Tambah soal</button>
</div>

<style>
	.qs { display: flex; flex-direction: column; gap: 0.75rem; }
	fieldset { border: 1px solid var(--garis); border-radius: 10px; display: flex; flex-direction: column; gap: 0.4rem; background: #fff; }
	legend { font-weight: 700; padding: 0 0.3rem; }
	.opt { display: flex; gap: 0.4rem; align-items: center; }
	.opt input[type='radio'] { width: 1.2rem; height: 1.2rem; accent-color: var(--hijau-800); flex: none; }
	.opt button, .tools button, .add { font: inherit; font-size: 0.85rem; border: 1px solid var(--garis); background: #fff; border-radius: 6px; cursor: pointer; padding: 0.25rem 0.6rem; }
	.tools { display: flex; gap: 0.4rem; }
	.add { align-self: flex-start; color: var(--hijau-800); font-weight: 600; }
	.danger { color: var(--bahaya); }
	.small { font-size: 0.85rem; margin: 0; }
</style>
