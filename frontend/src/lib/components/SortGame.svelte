<script lang="ts">
	// Mini game: tap the right bin for each item. Teaches the 4 waste types in under a minute.
	type Bin = 'organik' | 'anorganik' | 'b3' | 'residu';
	const pool: { e: string; n: string; bin: Bin; why: string }[] = [
		{ e: '🍌', n: 'Kulit pisang', bin: 'organik', why: 'Mudah membusuk, bisa jadi kompos atau eco-enzyme.' },
		{ e: '🥬', n: 'Sisa sayur', bin: 'organik', why: 'Bisa jadi kompos atau pakan maggot.' },
		{ e: '🥚', n: 'Cangkang telur', bin: 'organik', why: 'Bisa dihancurkan untuk campuran kompos.' },
		{ e: '🥤', n: 'Gelas plastik', bin: 'anorganik', why: 'Cuci bersih, lalu tabung di bank sampah.' },
		{ e: '📦', n: 'Kardus', bin: 'anorganik', why: 'Kertas dan kardus kering laku didaur ulang.' },
		{ e: '🥫', n: 'Kaleng minuman', bin: 'anorganik', why: 'Logam bisa didaur ulang berkali-kali.' },
		{ e: '🔋', n: 'Baterai bekas', bin: 'b3', why: 'Mengandung bahan berbahaya. Simpan terpisah.' },
		{ e: '💡', n: 'Lampu bekas', bin: 'b3', why: 'Bisa mengandung zat berbahaya. Jangan dipecah.' },
		{ e: '💊', n: 'Obat kedaluwarsa', bin: 'b3', why: 'Jangan dibuang sembarangan. Serahkan ke fasilitas khusus.' },
		{ e: '🧻', n: 'Tisu bekas', bin: 'residu', why: 'Kotor dan tidak bisa diolah lagi.' },
		{ e: '🚬', n: 'Puntung rokok', bin: 'residu', why: 'Tidak bisa didaur ulang. Kurangi sebisa mungkin.' },
		{ e: '🩹', n: 'Plester bekas', bin: 'residu', why: 'Sekali pakai dan kotor, masuk residu.' }
	];
	const bins: { code: Bin; label: string }[] = [
		{ code: 'organik', label: 'Organik' },
		{ code: 'anorganik', label: 'Anorganik' },
		{ code: 'b3', label: 'B3' },
		{ code: 'residu', label: 'Residu' }
	];
	const ROUNDS = 5;

	function shuffle<T>(xs: T[]): T[] {
		const a = [...xs];
		for (let i = a.length - 1; i > 0; i--) {
			const j = Math.floor(Math.random() * (i + 1));
			[a[i], a[j]] = [a[j], a[i]];
		}
		return a;
	}

	let items = $state(shuffle(pool).slice(0, ROUNDS));
	let round = $state(0);
	let score = $state(0);
	let answer = $state<Bin | null>(null);
	const item = $derived(items[round]);
	const done = $derived(round >= ROUNDS);

	function pick(b: Bin) {
		if (answer) return;
		answer = b;
		if (b === item.bin) score++;
	}
	function next() {
		answer = null;
		round++;
	}
	function restart() {
		items = shuffle(pool).slice(0, ROUNDS);
		round = 0;
		score = 0;
		answer = null;
	}
</script>

<div class="game">
	{#if !done}
		<p class="muted small">Sampah {round + 1} dari {ROUNDS} · Skor {score}</p>
		{#key round}
			<div class="item" class:shake={answer && answer !== item.bin} class:pop={answer === item.bin}>
				<span class="emoji" aria-hidden="true">{item.e}</span>
				<strong>{item.n}</strong>
			</div>
		{/key}
		<p class="q">Buang ke tempat sampah mana?</p>
		<div class="bins">
			{#each bins as b (b.code)}
				<button
					class="bin bin-{b.code}"
					class:right={answer && b.code === item.bin}
					class:wrong={answer === b.code && b.code !== item.bin}
					disabled={!!answer}
					onclick={() => pick(b.code)}
				>
					<svg viewBox="0 0 40 44" aria-hidden="true"><path d="M6 12h28l-3 30H9z" /><rect x="3" y="6" width="34" height="6" rx="2" /><rect x="15" y="2" width="10" height="5" rx="2" /></svg>
					{b.label}
				</button>
			{/each}
		</div>
		{#if answer}
			<div class="feedback" class:ok={answer === item.bin} aria-live="polite">
				<strong>{answer === item.bin ? '✓ Tepat!' : `✗ Seharusnya ${bins.find((b) => b.code === item.bin)?.label}.`}</strong>
				{item.why}
				<button class="btn" onclick={next}>{round + 1 < ROUNDS ? 'Lanjut →' : 'Lihat hasil'}</button>
			</div>
		{/if}
	{:else}
		<div class="result" aria-live="polite">
			<p class="big">{score}/{ROUNDS}</p>
			<p>{score === ROUNDS ? 'Sempurna! Kamu jago memilah.' : score >= 3 ? 'Bagus! Sedikit lagi jadi ahli memilah.' : 'Tidak apa-apa, ayo belajar lagi!'}</p>
			<div class="btn-row">
				<button class="btn" onclick={restart}>Main lagi</button>
				<a class="btn btn-outline" href="/kuis">Coba kuis lengkap</a>
			</div>
		</div>
	{/if}
</div>

<style>
	.game { background: #fff; border-radius: 20px; box-shadow: var(--bayangan); padding: 1.25rem; border: 1px solid var(--garis); text-align: center; }
	.small { font-size: 0.85rem; margin: 0; }
	.item { display: inline-flex; flex-direction: column; align-items: center; gap: 0.2rem; margin: 0.75rem 0 0; animation: enter 0.45s cubic-bezier(0.2, 1.4, 0.5, 1); }
	.emoji { font-size: 4rem; line-height: 1; display: inline-block; animation: wobble 2.4s ease-in-out infinite; }
	.q { font-weight: 600; margin: 0.6rem 0; }
	.bins { display: grid; grid-template-columns: repeat(4, 1fr); gap: 0.5rem; }
	.bin {
		display: flex; flex-direction: column; align-items: center; gap: 0.25rem; padding: 0.6rem 0.25rem; font: inherit; font-size: 0.85rem; font-weight: 700;
		border: 2px solid var(--garis); border-radius: 12px; background: #fff; cursor: pointer; color: var(--teks); transition: transform 0.15s;
	}
	.bin:hover:not(:disabled) { transform: translateY(-3px); }
	.bin svg { width: 34px; height: 36px; }
	.bin-organik svg { fill: #7cb342; }
	.bin-anorganik svg { fill: var(--biru); }
	.bin-b3 svg { fill: #e53935; }
	.bin-residu svg { fill: #9e9e9e; }
	.bin:disabled { cursor: default; opacity: 0.6; }
	.bin.right { opacity: 1; border-color: var(--hijau-800); background: var(--hijau-50); }
	.bin.wrong { opacity: 1; border-color: var(--bahaya); background: #fdecea; }
	.feedback { margin-top: 0.75rem; padding: 0.75rem; border-radius: 12px; background: #fdecea; display: flex; flex-direction: column; gap: 0.4rem; align-items: center; }
	.feedback.ok { background: var(--hijau-50); }
	.pop .emoji { animation: pop 0.5s ease; }
	.shake { animation: shake 0.45s ease; }
	.result .big { font-size: 3rem; font-weight: 800; color: var(--hijau-800); margin: 0.25rem 0; }
	.result .btn-row { justify-content: center; }
	@keyframes enter { from { transform: translateY(-30px) scale(0.6); opacity: 0; } }
	@keyframes wobble { 0%, 100% { transform: rotate(-6deg); } 50% { transform: rotate(6deg); } }
	@keyframes pop { 50% { transform: scale(1.35); } }
	@keyframes shake { 20%, 60% { transform: translateX(-8px); } 40%, 80% { transform: translateX(8px); } }
</style>
