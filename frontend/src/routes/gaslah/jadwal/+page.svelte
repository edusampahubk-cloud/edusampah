<script lang="ts">
	import { isoDow, jam, todayJakarta } from '#lib/gaslah.ts';
	import { weekly, upcoming, nextPickup, hariTanggal, hariTanggalPendek } from '#lib/gaslah-menu.ts';

	let { data } = $props();
	const d = $derived(data.gaslah);
	const list = $derived(upcoming(d, 14));
	const next = $derived(nextPickup(list));
	const days = $derived(weekly(d).filter((w) => w.items.length));
	const today = todayJakarta();
	const dowToday = isoDow(today);
	const waktu = (a: { start: string; end: string | null }) => (a.end ? `${jam(a.start)}–${jam(a.end)}` : jam(a.start));
</script>

<svelte:head><title>Jadwal angkut · Gaslah</title></svelte:head>

<div class="page-head">
	<div>
		<h1>Jadwal angkut</h1>
		<p class="muted">Sampah diangkut sesuai hari tiap RW, lalu ditimbang dan disetor ke bank sampah.</p>
	</div>
	{#if data.staff === 'admin'}<a class="btn" href="/admin/rt">Ubah jadwal</a>{/if}
</div>

{#if next}
	<div class="next">
		<span class="big">{jam(next.start)}</span>
		<div>
			<strong>{hariTanggal(next.date)}{next.date === today ? ' (hari ini)' : ''}: {next.title}</strong>
			<p>{next.where}{next.end ? `, sampai pukul ${jam(next.end)}` : ''}</p>
		</div>
	</div>
{/if}

{#if !d.rts.length}
	<p class="empty">Belum ada jadwal angkut.</p>
{:else}
	<div class="cols">
		<section>
			<h2>Jadwal mingguan</h2>
			{#each days as w (w.dow)}
				<h3 class:today={w.dow === dowToday}>{w.hari}{w.dow === dowToday ? ' (hari ini)' : ''}</h3>
				{#each w.items as a (a.kind + a.where)}
					<div class="item" class:setor={a.kind === 'setor'}>
						<div class="time"><strong>{jam(a.start)}</strong>{#if a.end}<span class="small muted">s.d. {jam(a.end)}</span>{/if}</div>
						<div><strong>{a.title}</strong><br /><span class="small muted">{a.where}</span></div>
					</div>
				{/each}
			{/each}
		</section>

		<section class="box">
			<h2>14 hari ke depan</h2>
			<table>
				<tbody>
					{#each list as a, i (i)}
						<tr class:today={a.date === today}>
							<th scope="row">{hariTanggalPendek(a.date)}</th>
							<td>{waktu(a)}, {a.title}, {a.where}</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</section>
	</div>
{/if}

<style>
	.page-head p { margin: 0.2rem 0 0; }
	.next { display: flex; align-items: center; gap: 1.2rem; background: #e8f2e6; border: 1px solid #cfe2cb; border-radius: var(--radius); padding: 1rem 1.3rem; margin-bottom: 1.5rem; }
	.next .big { font-size: clamp(2.2rem, 6vw, 3rem); font-weight: 800; color: #2e5e3a; line-height: 1; }
	.next p { margin: 0.2rem 0 0; color: var(--teks-lembut); }
	.cols { display: grid; gap: 1.5rem; }
	@media (min-width: 900px) { .cols { grid-template-columns: 1fr 1fr; align-items: start; } }
	h2 { font-size: 1.2rem; margin: 0 0 0.6rem; }
	h3 { font-size: 1rem; margin: 1rem 0 0; padding-bottom: 0.3rem; border-bottom: 1px solid var(--garis); }
	h3.today { color: #2e5e3a; border-bottom: 2px solid #2e5e3a; }
	.item { display: grid; grid-template-columns: 5rem 1fr; gap: 0.8rem; padding: 0.6rem 0; border-bottom: 1px solid var(--garis); }
	.item.setor .time strong { color: var(--hijau-800); }
	.time { display: flex; flex-direction: column; }
	.time strong { font-size: 1.2rem; }
	.box { background: #f5f7f3; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; }
	table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
	th, td { text-align: left; padding: 0.5rem 0.3rem; border-bottom: 1px solid var(--garis); vertical-align: top; }
	th { white-space: nowrap; width: 8rem; }
	tr.today th { color: #2e5e3a; }
</style>
