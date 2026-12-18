<script lang="ts">
	import { formatPhone, waLink } from '#lib/auth.ts';
	import { jam, kg, tanggal } from '#lib/gaslah.ts';

	let { data } = $props();
</script>

<svelte:head><title>Rute hari ini · Gaslah</title></svelte:head>

<h1>Rute hari ini</h1>
<p class="muted">{tanggal(data.today)}{#if data.total} · <strong>{data.done}/{data.total}</strong> rumah sudah dicatat{/if}</p>

{#if !data.groups.length}
	<p class="empty">Tidak ada jadwal angkut untuk Anda hari ini. Lihat <a href="/petugas/jadwal">jadwal saya</a>.</p>
{/if}

{#each data.groups as g (g.rt_id)}
	<section>
		<h2>{g.rt_label}</h2>
		<p class="muted small">Jam {jam(g.start_time)}–{jam(g.end_time)} WIB{g.note ? ` · ${g.note}` : ''}</p>
		<ol class="route">
			{#each g.rows as r (r.household_id)}
				<li class:done={r.pickup_id}>
					<div class="eta">{jam(r.pickup_eta)}</div>
					<div class="who">
						<strong>{r.name}</strong>
						<span class="small muted">{r.address ?? '-'}</span>
						{#if r.pickup_id}
							<span class="small">{r.pickup_status === 'diambil' ? `✔ Diambil · ${kg(r.total_kg)}` : '✔ Tidak ada sampah'}</span>
						{/if}
					</div>
					<div class="act">
						<a class="btn btn-sm" class:btn-outline={r.pickup_id} href="/petugas/catat/{r.household_id}">{r.pickup_id ? 'Ubah' : 'Catat'}</a>
						{#if r.phone}<a class="btn btn-sm btn-wa" href={waLink(r.phone)} target="_blank" rel="noopener" aria-label="WhatsApp {r.name} ({formatPhone(r.phone)})">WA</a>{/if}
					</div>
				</li>
			{/each}
		</ol>
	</section>
{/each}

<style>
	section { margin-bottom: 1.5rem; }
	h2 { margin: 0; font-size: 1.15rem; }
	.route { list-style: none; padding: 0; margin: 0.5rem 0 0; display: flex; flex-direction: column; gap: 0.5rem; }
	li { display: grid; grid-template-columns: 3.4rem 1fr auto; gap: 0.6rem; align-items: center; background: #fff; border: 1px solid var(--garis); border-left: 5px solid var(--peringatan); border-radius: 10px; padding: 0.6rem; }
	li.done { border-left-color: var(--hijau-500); background: var(--hijau-50); }
	.eta { font-weight: 800; font-size: 1.05rem; color: var(--hijau-800); }
	.who { display: flex; flex-direction: column; min-width: 0; }
	.act { display: flex; gap: 0.4rem; }
	.act .btn { min-height: 44px; min-width: 52px; }
</style>
