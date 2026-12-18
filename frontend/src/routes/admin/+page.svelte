<script lang="ts">
	import { page } from '$app/state';
	import { setQuery } from '#lib/url.ts';
	import { kg, periode, tanggal } from '#lib/gaslah.ts';
	import PeriodFilter from '#lib/components/gaslah/PeriodFilter.svelte';
	import StatCards from '#lib/components/gaslah/StatCards.svelte';
	import StackedBars from '#lib/components/gaslah/StackedBars.svelte';

	let { data } = $props();
	const o = $derived(data.overview);
	const rtLabel = (r: { rt: string; rw: string; kelurahan: string }) => `RT ${r.rt.padStart(2, '0')}/RW ${r.rw.padStart(2, '0')} ${r.kelurahan}`;
</script>

<svelte:head><title>Ringkasan · Admin</title></svelte:head>

<h1>Ringkasan</h1>

{#if o.foto_akan_dihapus}
	<p class="alert alert-warn">
		⚠ <strong>{o.foto_akan_dihapus} foto bukti</strong> akan dihapus otomatis dalam {o.peringatan_hari} hari ke depan
		{#if o.foto_hapus_berikutnya}(paling awal {tanggal(o.foto_hapus_berikutnya)}){/if} karena lewat masa simpan {o.retensi_hari} hari.
		<a href="/admin/foto">Lihat dan unduh foto</a>
	</p>
{/if}
{#if o.warga_menunggu}
	<p class="alert">🏠 <strong>{o.warga_menunggu} pendaftar</strong> menunggu verifikasi. <a href="/admin/warga">Verifikasi sekarang</a></p>
{/if}

<div class="nums">
	<a href="/admin/warga" class="num"><span>{o.warga_aktif}</span>rumah aktif</a>
	<a href="/admin/petugas" class="num"><span>{o.petugas_aktif}</span>petugas aktif</a>
	<a href="/admin/rt" class="num"><span>{o.rt_aktif}</span>RT dilayani</a>
	<a href="/admin/pengambilan" class="num"><span>{o.hari_ini_tercatat}/{o.hari_ini_terjadwal}</span>rumah tercatat hari ini</a>
</div>

<div class="page-head filters-row">
	<h2>Sampah terkumpul</h2>
	<div class="row">
		<select aria-label="Saring RT" value={data.rt} onchange={(e) => setQuery({ rt: e.currentTarget.value, periode: page.url.searchParams.get('periode') ?? '' })}>
			<option value="">Semua RT</option>
			{#each data.rts as r (r.id)}<option value={r.id}>{rtLabel(r)}</option>{/each}
		</select>
		<PeriodFilter />
	</div>
</div>
<StatCards totals={data.stats.totals} note={periode(data.periode).label + ' terakhir'} />
<StackedBars rows={data.stats.rows} bucket={data.stats.bucket} />

<h2>Rekap per petugas</h2>
{#if data.perPetugas.length}
	<div class="table-wrap">
		<table>
			<thead><tr><th>Petugas</th><th>Kali diambil</th><th>Total</th></tr></thead>
			<tbody>
				{#each data.perPetugas as p (p.id)}
					<tr><td>{p.name}</td><td>{p.pickups}</td><td>{kg(p.total)}</td></tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="empty">Belum ada petugas aktif. <a href="/admin/petugas">Undang petugas</a></p>
{/if}

<p class="alert alert-warn small" style="margin-top:1.5rem">Konten edukasi awal ditulis otomatis sebagai contoh. Tinjau isinya, terutama takaran, waktu, dan catatan keamanan, sebelum situs dibuka ke publik.</p>

<style>
	.nums { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 0.6rem; margin-bottom: 1.5rem; }
	.num { background: #fff; border: 1px solid var(--garis); border-radius: 10px; padding: 0.7rem 0.9rem; text-decoration: none; color: var(--teks-lembut); display: flex; flex-direction: column; }
	.num span { font-size: 1.7rem; font-weight: 800; color: var(--hijau-800); }
	.filters-row h2 { margin: 0; }
	.row { display: flex; gap: 0.6rem; flex-wrap: wrap; align-items: center; }
	.row select { width: auto; }
</style>
