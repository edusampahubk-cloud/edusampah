<script lang="ts">
	import { jam, kg } from '#lib/gaslah.ts';
	import {
		weekSummary, rwGroups, rwLabel, rtNo, rwNo, manyKelurahan, upcoming, nextPickup, reportText,
		hariTanggal, tanggalPanjang, pct
	} from '#lib/gaslah-menu.ts';
	import VillageMap from '#lib/components/gaslah/VillageMap.svelte';
	import WeekBars from '#lib/components/gaslah/WeekBars.svelte';

	let { data } = $props();
	const d = $derived(data.gaslah);
	const s = $derived(weekSummary(d));
	const many = $derived(manyKelurahan(d.rts));
	const groups = $derived(rwGroups(d.rts).map((g) => ({ ...g, pct: pct(g.sorted, g.pickups) })));
	const best = $derived(groups.filter((g) => g.pickups).sort((a, b) => b.pct - a.pct)[0]);
	const perlu = $derived(d.rts.reduce((n, r) => n + r.houses.filter((h) => h === 'belum').length, 0));
	const next = $derived(nextPickup(upcoming(d, 14)));
	const perluList = $derived(data.habits.filter((h) => h.habit === 'belum'));
	const report = $derived(reportText(d, perlu, next));
	const rtTag = (r: { rt: string; rw: string }) => `${rtNo(r)}/${rwNo(r)}`;

	const trend = $derived.by(() => {
		const [a, b] = s.full;
		if (!a || !b) return 'Sampah terkumpul per minggu';
		const dir = b > a ? 'naik' : b < a ? 'turun' : 'tetap';
		return dir === 'tetap' ? `Sampah terpilah tetap ${kg(b)} per minggu` : `Sampah terpilah ${dir} dari ${kg(a)} ke ${kg(b)} per minggu`;
	});

	let copied = $state(false);
	async function copy() {
		await navigator.clipboard.writeText(report);
		copied = true;
		setTimeout(() => (copied = false), 2500);
	}
</script>

<svelte:head><title>Gaslah · EduSampah</title></svelte:head>

<section class="hero">
	<div class="headline">
		{#if s.now.households}
			<h1>Minggu ini, {s.pct}% rumah sudah memilah sampahnya</h1>
			<p>
				{#if s.delta === null}Belum ada pembanding minggu lalu.{:else if s.delta > 0}Naik {s.delta} poin dari minggu sebelumnya.{:else if s.delta < 0}Turun {-s.delta} poin dari minggu sebelumnya.{:else}Sama dengan minggu sebelumnya.{/if}
				Dihitung dari {s.now.pickups} kali angkut di {s.now.households} rumah sejak {hariTanggal(d.week_start)}.
			</p>
		{:else}
			<h1>Minggu ini belum ada angkutan yang tercatat</h1>
			<p>Angka minggu ini muncul setelah petugas mencatat angkutan pertama sejak {hariTanggal(d.week_start)}.</p>
		{/if}
		<p class="small muted">Rumah dihitung "sudah memilah" jika semua angkutannya minggu ini tanpa sampah campur.</p>
	</div>
	<dl class="nums">
		<div>
			<dt>{kg(s.terpilah)}</dt>
			<dd>terpilah, organik {kg(s.now.organik)} dan anorganik {kg(s.now.anorganik)}{s.now.b3 + s.now.residu ? `, B3 & residu ${kg(s.now.b3 + s.now.residu)}` : ''}</dd>
		</div>
		<div><dt>{kg(s.now.campur)}</dt><dd>belum terpilah (campur)</dd></div>
		<div class:warn={perlu > 0}><dt>{perlu}</dt><dd>rumah belum memilah dan perlu didampingi (4 minggu)</dd></div>
		<div>
			<dt>{next ? jam(next.start) : '—'}</dt>
			<dd>{next ? `angkut berikutnya, ${hariTanggal(next.date)}, ${next.where}` : 'belum ada jadwal angkut'}</dd>
		</div>
	</dl>
</section>

<VillageMap rts={d.rts} />

<div class="grid2">
	<section class="box">
		<h2>{trend}</h2>
		<p class="small muted">Total berat hasil timbang, kilogram per minggu (Senin–Minggu). </p>
		<WeekBars weeks={d.weeks} />
	</section>

	<section class="box">
		{#if best}
			<h2>{groups.length > 1 ? `${rwLabel(best, many)} paling rajin memilah, ${best.pct}%` : `${rwLabel(best, many)}: ${best.pct}% angkutan terpilah`}</h2>
		{:else}
			<h2>Persentase memilah per RW</h2>
		{/if}
		<p class="small muted">Bagian angkutan yang sudah dipilah dalam 4 minggu terakhir.</p>
		{#each groups as g (g.key)}
			<div class="meter">
				<span>{rwLabel(g, many)}</span>
				<span class="track"><span class="fill" style="width:{g.pct}%"></span></span>
				<strong>{g.pickups ? `${g.pct}%` : '—'}</strong>
			</div>
			<p class="sub small muted">{kg(g.terpilah_kg)} terpilah, {g.perlu} rumah perlu didampingi</p>
		{/each}
		<h3>Per RT</h3>
		{#each d.rts as r (r.id)}
			<div class="meter">
				<span>RT {rtTag(r)}</span>
				<span class="track"><span class="fill" style="width:{pct(r.sorted, r.pickups)}%"></span></span>
				<strong>{r.pickups ? `${pct(r.sorted, r.pickups)}%` : '—'}</strong>
			</div>
		{/each}
	</section>
</div>

{#if data.staff}
	<div class="grid2">
		<section class="box">
			<h2>Rumah yang perlu didampingi</h2>
			<p class="small muted">Separuh atau lebih angkutannya masih campur dalam 4 minggu terakhir.{data.staff === 'petugas' ? ' Hanya RT yang Anda pegang.' : ''}</p>
			{#if perluList.length}
				<ul class="perlu">
					<li class="head small muted" aria-hidden="true"><span>Rumah</span><span>RT/RW</span><span>Belum dipilah</span><span>Terakhir</span></li>
					{#each perluList as h (h.household_id)}
						<li>
							<span><a href="/gaslah/warga#r-{h.household_id}"><strong>{h.name}</strong></a><br /><span class="small muted">{h.address ?? '-'}</span></span>
							<span><span class="lbl">RT/RW </span>{rtTag(h)}</span>
							<span><span class="lbl">Belum dipilah </span>{h.campur} dari {h.total}</span>
							<span class="nowrap"><span class="lbl">Terakhir </span><span class="dot" class:red={h.last_campur}></span>{h.last_date ? tanggalPanjang(h.last_date) : '-'}</span>
						</li>
					{/each}
				</ul>
				<p class="small"><a href="/gaslah/warga">Lihat kebiasaan semua rumah →</a></p>
			{:else}
				<p class="empty">Tidak ada rumah yang perlu didampingi. 🎉</p>
			{/if}
		</section>

		<section class="box">
			<h2>Laporan untuk grup warga</h2>
			<p class="small muted">Ringkasan siap tempel ke grup WhatsApp RW.</p>
			<pre class="report">{report}</pre>
			<div class="btn-row">
				<button class="btn" onclick={copy}>{copied ? '✔ Tersalin' : 'Salin laporan'}</button>
				<a class="btn btn-wa" href="https://wa.me/?text={encodeURIComponent(report)}" target="_blank" rel="noopener">Kirim lewat WhatsApp</a>
			</div>
		</section>
	</div>
{/if}

<style>
	.hero { display: grid; gap: 1rem 2rem; margin-bottom: 1.2rem; }
	@media (min-width: 900px) { .hero { grid-template-columns: 1fr 1.3fr; align-items: start; } }
	h1 { font-size: clamp(1.6rem, 3.5vw, 2.2rem); line-height: 1.2; margin: 0 0 0.5rem; }
	.headline p { margin: 0 0 0.4rem; }
	.nums { display: grid; grid-template-columns: repeat(2, 1fr); gap: 1rem; margin: 0; }
	@media (min-width: 700px) { .nums { grid-template-columns: repeat(4, 1fr); } }
	.nums div { border-top: 2px solid var(--garis); padding-top: 0.5rem; }
	.nums dt { font-size: 1.6rem; font-weight: 800; color: var(--teks); }
	.nums dd { margin: 0; font-size: 0.85rem; color: var(--teks-lembut); }
	.nums .warn dt { color: var(--bahaya); }
	.grid2 { display: grid; gap: 1rem; margin-top: 1rem; }
	@media (min-width: 900px) { .grid2 { grid-template-columns: 1fr 1fr; } }
	.box { background: #f5f7f3; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; min-width: 0; }
	.box h2 { font-size: 1.15rem; margin: 0 0 0.2rem; }
	.box h3 { font-size: 1rem; margin: 1rem 0 0.4rem; padding-top: 0.8rem; border-top: 1px solid var(--garis); }
	.meter { display: grid; grid-template-columns: 7.5rem 1fr 3rem; align-items: center; gap: 0.6rem; margin: 0.45rem 0 0; font-size: 0.9rem; }
	.meter strong { text-align: right; }
	.track { height: 10px; background: #e0e5dc; border-radius: 999px; overflow: hidden; }
	.fill { display: block; height: 100%; background: #4a8c4e; border-radius: 999px; }
	.sub { margin: 0.1rem 0 0 8.1rem; }
	.perlu { list-style: none; padding: 0; margin: 0.6rem 0; background: #fff; border: 1px solid var(--garis); border-radius: 10px; }
	.perlu li { display: grid; grid-template-columns: 1fr auto; gap: 0.2rem 0.8rem; padding: 0.6rem 0.8rem; border-top: 1px solid var(--garis); font-size: 0.9rem; }
	.perlu li:first-child { border-top: 0; }
	.perlu li > span:first-child { grid-column: 1 / -1; }
	.perlu .head { display: none; }
	@media (min-width: 560px) {
		.perlu li { grid-template-columns: 1.6fr 0.6fr 0.9fr 0.8fr; align-items: center; }
		.perlu li > span:first-child { grid-column: auto; }
		.perlu .head { display: grid; }
		.perlu .lbl { display: none; }
	}
	.lbl { color: var(--teks-lembut); font-size: 0.8rem; margin-right: 0.3rem; }
	.dot { display: inline-block; width: 0.55rem; height: 0.55rem; border-radius: 50%; background: var(--peringatan); margin-right: 0.35rem; }
	.dot.red { background: var(--bahaya); }
	.report { white-space: pre-wrap; background: #fff; border: 1px solid var(--garis); border-radius: 10px; padding: 0.8rem; font-family: inherit; font-size: 0.9rem; margin: 0.6rem 0; }
</style>
