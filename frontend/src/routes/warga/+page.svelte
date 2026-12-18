<script lang="ts">
	import { formatPhone, waLink } from '#lib/auth.ts';
	import { HARI, hariList, isoDow, jam, kg, periode, todayJakarta, addDays } from '#lib/gaslah.ts';
	import PeriodFilter from '#lib/components/gaslah/PeriodFilter.svelte';
	import StatCards from '#lib/components/gaslah/StatCards.svelte';
	import StackedBars from '#lib/components/gaslah/StackedBars.svelte';

	let { data } = $props();
	const g = $derived(data.gaslah);
	const today = todayJakarta();
	const isPickupDay = $derived(!!g && g.days.includes(isoDow(today)));
	// Hari angkut berikutnya (hari ini dihitung jika belum lewat).
	const next = $derived.by(() => {
		if (!g?.days.length) return null;
		for (let i = 0; i < 8; i++) {
			const d = addDays(today, i);
			if (g.days.includes(isoDow(d))) return { d, i };
		}
		return null;
	});
	const waText = $derived(`Halo ${g?.petugas_name ?? 'Petugas Gaslah'}, saya ${data.me.name} (${data.me.address ?? ''}, ${g?.rt_label ?? ''}).`);
</script>

<svelte:head><title>Dashboard warga · Gaslah</title></svelte:head>

<h1>Halo, {data.me.name}</h1>

{#if !g}
	<p class="alert alert-warn">
		Rumah Anda belum dimasukkan ke RT yang dilayani Gaslah, jadi jadwal belum tersedia. Hubungi admin atau ubah data di <a href="/akun">akun saya</a>.
	</p>
{:else}
	<section class="cards">
		<div class="card jadwal">
			<div class="card-body">
				<h2>Jadwal angkut</h2>
				<p class="muted">{g.rt_label}</p>
				<p><strong>{hariList(g.days)}</strong></p>
				<p>Rentang jam RT: {jam(g.start_time)}–{jam(g.end_time)} WIB</p>
				<p class="eta">Estimasi dijemput: <strong>{g.pickup_eta ? `±${jam(g.pickup_eta)} WIB` : 'belum diatur admin'}</strong></p>
				{#if next}
					<p class="small">Angkut berikutnya: <strong>{next.i === 0 ? 'hari ini' : next.i === 1 ? 'besok' : HARI[isoDow(next.d) - 1]}</strong></p>
				{/if}
				{#if g.note}<p class="small muted">Catatan: {g.note}</p>{/if}
			</div>
		</div>

		<div class="card">
			<div class="card-body">
				<h2>Petugas Gaslah</h2>
				{#if g.petugas_name}
					<p><strong>{g.petugas_name}</strong></p>
					<p class="muted">{formatPhone(g.petugas_phone)}</p>
					{#if g.petugas_phone}
						<a class="btn btn-wa" href={waLink(g.petugas_phone, waText)} target="_blank" rel="noopener">Chat WhatsApp petugas</a>
					{/if}
				{:else}
					<p class="muted">Petugas untuk RT Anda belum ditentukan.</p>
				{/if}
			</div>
		</div>

		<div class="card">
			<div class="card-body">
				<h2>Hari ini</h2>
				{#if data.today}
					{#if data.today.status === 'diambil'}
						<p class="ok">✔ Sudah dijemput</p>
						<p>{kg(Number(data.today.organik_kg) + Number(data.today.anorganik_kg) + Number(data.today.b3_kg) + Number(data.today.residu_kg))} terkumpul</p>
					{:else}
						<p>Petugas datang, tetapi tidak ada sampah yang diambil.</p>
					{/if}
					<a href="/warga/riwayat">Lihat rincian →</a>
				{:else if isPickupDay}
					<p>Belum dijemput. Siapkan sampah yang sudah dipilah sebelum <strong>{jam(g.pickup_eta ?? g.start_time)}</strong>.</p>
				{:else}
					<p class="muted">Hari ini bukan jadwal angkut RT Anda.</p>
				{/if}
			</div>
		</div>
	</section>
{/if}

<div class="page-head stats-head">
	<h2>Sampah terkumpul dari rumah Anda</h2>
	<PeriodFilter />
</div>
<StatCards totals={data.stats.totals} note={periode(data.periode).label + ' terakhir'} />
<StackedBars rows={data.stats.rows} bucket={data.stats.bucket} />

<p class="alert">Sampah yang dipilah rapi memudahkan petugas dan bisa diolah lagi. <a href="/materi?kategori=organik">Pelajari cara memilah</a> atau coba <a href="/pengolahan/eco-enzyme">membuat eco-enzyme</a>.</p>

<style>
	.cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 0.8rem; margin-bottom: 1.5rem; }
	.cards h2 { font-size: 1.1rem; margin: 0 0 0.3rem; }
	.jadwal { border-top: 4px solid var(--hijau-500); }
	.eta { font-size: 1.05rem; }
	.stats-head h2 { margin: 0; font-size: 1.25rem; }
	.card .btn { align-self: flex-start; margin-top: 0.4rem; }
</style>
