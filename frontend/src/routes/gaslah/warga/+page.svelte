<script lang="ts">
	import { sb } from '#lib/supabase.ts';
	import { waLink } from '#lib/auth.ts';
	import { KATEGORI, addDays, kg, todayJakarta } from '#lib/gaslah.ts';
	import { HABIT, rtNo, rwNo, hariTanggalPendek, type Habit, type HouseHabit } from '#lib/gaslah-menu.ts';

	let { data } = $props();
	let filter = $state<Habit | ''>('');
	const counts = $derived(Object.fromEntries((Object.keys(HABIT) as Habit[]).map((h) => [h, data.habits.filter((x) => x.habit === h).length])));
	const shown = $derived(data.habits.filter((h) => !filter || h.habit === filter));
	const groups = $derived.by(() => {
		const m = new Map<string, HouseHabit[]>();
		for (const h of shown) {
			const k = `RT ${rtNo(h)} / RW ${rwNo(h)}, ${h.kelurahan}`;
			m.set(k, [...(m.get(k) ?? []), h]);
		}
		return [...m.entries()];
	});

	type Row = { pickup_date: string; status: string } & Record<string, number | string>;
	let open = $state<string | null>(null);
	let history = $state<Record<string, Row[]>>({});
	async function toggle(id: string) {
		open = open === id ? null : id;
		if (open && !history[id]) {
			const { data: rows } = await sb
				.from('pickups')
				.select('pickup_date, status, organik_kg, anorganik_kg, b3_kg, residu_kg, campur_kg')
				.eq('household_id', id)
				.gt('pickup_date', addDays(todayJakarta(), -28))
				.order('pickup_date', { ascending: false });
			history[id] = (rows ?? []) as Row[];
		}
	}
	const total = (r: Row) => KATEGORI.reduce((s, k) => s + Number(r[`${k.key}_kg`]), 0);
</script>

<svelte:head><title>Kebiasaan warga · Gaslah</title></svelte:head>

<h1>Kebiasaan memilah warga</h1>
<p class="muted">Dari angkutan 4 minggu terakhir. Ketuk nama rumah untuk melihat riwayatnya.{data.staff === 'petugas' ? ' Hanya RT yang Anda pegang.' : ''}</p>

<div class="chips" role="group" aria-label="Saring kebiasaan">
	<button class:on={filter === ''} onclick={() => (filter = '')}>Semua ({data.habits.length})</button>
	{#each Object.entries(HABIT) as [k, h] (k)}
		<button class:on={filter === k} onclick={() => (filter = k as Habit)}><i style="background:{h.color}"></i>{h.label} ({counts[k]})</button>
	{/each}
</div>

{#each groups as [label, list] (label)}
	<h2>{label}</h2>
	<ul>
		{#each list as h (h.household_id)}
			<li id="r-{h.household_id}" style="--c:{HABIT[h.habit].color}">
				<div class="row">
					<button class="name" aria-expanded={open === h.household_id} onclick={() => toggle(h.household_id)}>
						<strong>{h.name}</strong><span class="small muted">{h.address ?? '-'}</span>
					</button>
					<span class="habit small">{HABIT[h.habit].label}<br /><span class="muted">{h.total ? `${h.campur} dari ${h.total} angkutan campur` : 'belum ada angkutan'}</span></span>
					{#if h.phone}<a class="btn btn-wa btn-sm" href={waLink(h.phone)} target="_blank" rel="noopener" aria-label="WhatsApp {h.name}">WA</a>{/if}
				</div>
				{#if open === h.household_id}
					<div class="hist">
						{#if !history[h.household_id]}
							<p class="small muted">Memuat…</p>
						{:else if !history[h.household_id].length}
							<p class="small muted">Belum ada catatan dalam 4 minggu terakhir.</p>
						{:else}
							<table class="small">
								<tbody>
									{#each history[h.household_id] as r (r.pickup_date)}
										<tr>
											<th scope="row">{hariTanggalPendek(r.pickup_date)}</th>
											<td>
												{#if r.status === 'tidak_ada'}Tidak ada sampah
												{:else if Number(r.campur_kg) > 0}<span class="tag bad">Campur</span> {kg(r.campur_kg)} dari {kg(total(r))}
												{:else}<span class="tag good">Terpilah</span> {kg(total(r))}{/if}
											</td>
										</tr>
									{/each}
								</tbody>
							</table>
						{/if}
					</div>
				{/if}
			</li>
		{/each}
	</ul>
{:else}
	<p class="empty">Tidak ada rumah untuk saringan ini.</p>
{/each}

<style>
	.chips { display: flex; flex-wrap: wrap; gap: 0.4rem; margin: 1rem 0; }
	.chips button { border: 1px solid var(--garis); background: #fff; border-radius: 999px; padding: 0.4rem 0.8rem; cursor: pointer; font: inherit; font-size: 0.85rem; min-height: 40px; }
	.chips button.on { border-color: #2e5e3a; background: #e8f2e6; font-weight: 700; }
	.chips i { display: inline-block; width: 0.7rem; height: 0.7rem; border-radius: 50%; margin-right: 0.3rem; vertical-align: -1px; }
	h2 { font-size: 1.05rem; margin: 1.2rem 0 0.4rem; }
	ul { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 0.4rem; }
	li { background: #fff; border: 1px solid var(--garis); border-left: 5px solid var(--c); border-radius: 10px; }
	.row { display: grid; grid-template-columns: 1fr auto auto; gap: 0.6rem; align-items: center; padding: 0.5rem 0.7rem; }
	@media (max-width: 560px) { .row { grid-template-columns: 1fr auto; } .habit { grid-column: 1 / -1; grid-row: 2; } }
	.name { display: flex; flex-direction: column; align-items: flex-start; background: none; border: 0; padding: 0.2rem 0; text-align: left; cursor: pointer; font: inherit; color: var(--teks); min-height: 44px; justify-content: center; }
	.hist { padding: 0 0.7rem 0.6rem; }
	table { width: 100%; border-collapse: collapse; }
	th, td { text-align: left; padding: 0.35rem 0.3rem; border-top: 1px solid var(--garis); }
	th { width: 7rem; white-space: nowrap; font-weight: 600; }
	.tag { border-radius: 999px; padding: 0.05rem 0.5rem; font-size: 0.8rem; font-weight: 700; }
	.tag.good { background: var(--hijau-100); color: var(--hijau-900); }
	.tag.bad { background: #fdecea; color: #8e1b1b; }
</style>
