<script lang="ts">
	import { HABIT, rtNo, type Habit, type RtPublic } from '#lib/gaslah-menu.ts';

	// Satu panel RW. Digambar dengan skala 1:1 terhadap lebar layar: di HP rumah dibungkus ke baris
	// berikutnya, bukan diperkecil, supaya label dan rumah tetap terbaca.
	let { title, sub = '', rts, dow }: { title: string; sub?: string; rts: RtPublic[]; dow: number } = $props();

	const X0 = 50; // ruang label "RT 01"
	const STEP = 30; // jarak antarrumah
	const LINE_H = 40;
	let w = $state(0);
	const perLine = $derived(Math.max(4, Math.floor((w - X0 - 40) / STEP)));

	const lines = (r: RtPublic) => Math.max(1, Math.ceil(r.houses.length / perLine));
	const rowH = (r: RtPublic) => lines(r) * LINE_H + 10;
	const rows = $derived.by(() => {
		let y = 6;
		return rts.map((r) => {
			const top = y;
			y += rowH(r);
			return { r, top };
		});
	});
	const height = $derived(rts.reduce((s, r) => s + rowH(r), 10));
	const count = (r: RtPublic, h: Habit) => r.houses.filter((x) => x === h).length;
	const describe = (r: RtPublic) =>
		`RT ${rtNo(r)}: ${r.houses.length} rumah, ` +
		(Object.keys(HABIT) as Habit[]).filter((h) => count(r, h)).map((h) => `${count(r, h)} ${HABIT[h].label.toLowerCase()}`).join(', ') +
		(r.days.includes(dow) ? '. Hari ini jadwal angkut.' : '.');
</script>

<section class="panel">
	<h3>{title}{#if sub}<span class="muted small"> · {sub}</span>{/if}</h3>
	<div class="draw" bind:clientWidth={w}>
		{#if w}
			<svg width={w} {height} viewBox="0 0 {w} {height}" role="img" aria-label="{title}. {rts.map(describe).join(' ')}">
				{#each rows as { r, top } (r.id)}
					<text x="2" y={top + 24} class="rt">RT {rtNo(r)}</text>
					{#each Array(lines(r)) as _, li (li)}
						{@const base = top + 32 + li * LINE_H}
						{@const n = Math.min(perLine, r.houses.length - li * perLine)}
						<line x1={X0 - 4} x2={w - 4} y1={base + 2} y2={base + 2} class="road" />
						{#each r.houses.slice(li * perLine, li * perLine + perLine) as h, i (i)}
							{@const x = X0 + i * STEP}
							<g>
								<title>RT {rtNo(r)}, rumah ke-{li * perLine + i + 1}: {HABIT[h].label}</title>
								<rect x={x + 3} y={base - 15} width="20" height="15" class="body" />
								<polygon points="{x},{base - 14} {x + 13},{base - 27} {x + 26},{base - 14}" fill={HABIT[h].color} />
								<rect x={x + 11} y={base - 8} width="5" height="8" class="door" />
							</g>
						{/each}
						{#if li === lines(r) - 1}
							{#if r.days.includes(dow)}
								<g transform="translate({X0 + n * STEP + 2}, {base - 22})">
									<title>RT {rtNo(r)} dijadwalkan angkut hari ini</title>
									<polygon points="0,6 26,6 22,16 4,16" class="cart" />
									<ellipse cx="9" cy="5" rx="5" ry="4" class="load" /><ellipse cx="17" cy="5" rx="5" ry="4" class="load" />
									<line x1="24" y1="8" x2="34" y2="2" class="handle" />
									<circle cx="13" cy="20" r="4" class="wheel" />
								</g>
							{:else if X0 + n * STEP + 24 < w}
								<circle cx={X0 + n * STEP + 14} cy={base - 9} r="8" class="tree" />
							{/if}
						{/if}
					{/each}
				{/each}
			</svg>
		{/if}
	</div>
</section>

<style>
	.panel { background: #d4e8c8; border-radius: 10px; padding: 0.5rem 0.6rem; min-width: 0; }
	h3 { margin: 0 0 0.2rem; font-size: 1rem; }
	.draw { width: 100%; min-height: 40px; }
	svg { display: block; }
	.rt { font-size: 12px; font-weight: 700; fill: var(--teks); }
	.road { stroke: #f3f0e6; stroke-width: 5; stroke-linecap: round; }
	.body { fill: #fff; stroke: #c5d3bc; }
	.door { fill: #8d6e63; }
	.tree { fill: #66a54a; }
	.cart { fill: #43a047; }
	.load { fill: #a5d6a7; }
	.handle { stroke: #37474f; stroke-width: 2; }
	.wheel { fill: #37474f; }
</style>
