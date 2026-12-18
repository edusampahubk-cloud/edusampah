<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import { untrack } from 'svelte';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { tanggal } from '#lib/gaslah.ts';

	let { data } = $props();
	let retensi = $state(untrack(() => data.settings.photo_retention_days));
	let warn = $state(untrack(() => data.settings.photo_warn_days));
	let msg = $state('');
	let ok = $state(false);
	let busy = $state(false);

	async function save(e: SubmitEvent) {
		e.preventDefault();
		if (retensi < data.settings.photo_retention_days && !confirm(`Masa simpan diperpendek menjadi ${retensi} hari. Foto yang lebih tua akan dihapus pada pembersihan berikutnya (02.00 WIB). Lanjutkan?`)) return;
		busy = true;
		try {
			must(await sb.from('settings').update({ photo_retention_days: retensi, photo_warn_days: warn }).eq('id', true));
			msg = 'Pengaturan tersimpan.';
			ok = true;
			await invalidateAll();
		} catch (err) {
			msg = errorText(err);
			ok = false;
		} finally {
			busy = false;
		}
	}

	async function download(path: string, name: string) {
		const { data: blob, error } = await sb.storage.from('bukti-angkut').download(path);
		if (error || !blob) return (msg = errorText(error));
		const a = document.createElement('a');
		a.href = URL.createObjectURL(blob);
		a.download = name;
		a.click();
		URL.revokeObjectURL(a.href);
	}
	const fileName = (e: { pickup_date: string; household_name: string }) => `bukti-${e.pickup_date}-${e.household_name.replace(/[^a-z0-9]+/gi, '-')}.webp`;
</script>

<svelte:head><title>Retensi foto · Admin</title></svelte:head>

<h1>Retensi foto bukti</h1>
<p class="muted">
	Foto bukti dihapus otomatis setiap hari pukul 02.00 WIB jika lebih tua dari masa simpan, supaya penyimpanan gratis (1 GB) tidak penuh. Data berat
	sampah tetap disimpan. Admin mendapat peringatan di dashboard dan email mingguan sebelum foto dihapus.
</p>

<form class="box" onsubmit={save}>
	<div class="grid">
		<div class="field">
			<label for="ret">Masa simpan foto (hari)</label>
			<input id="ret" type="number" min="30" max="3650" required bind:value={retensi} />
		</div>
		<div class="field">
			<label for="warn">Peringatan sebelum dihapus (hari)</label>
			<input id="warn" type="number" min="1" max="90" required bind:value={warn} />
		</div>
	</div>
	{#if msg}<p class:error={!ok} class:ok role="status">{msg}</p>{/if}
	<button class="btn" disabled={busy}>Simpan pengaturan</button>
</form>

<h2>Akan dihapus dalam {data.settings.photo_warn_days} hari ({data.expiring.length})</h2>
{#if data.expiring.length}
	<div class="table-wrap">
		<table>
			<thead><tr><th>Foto</th><th>Rumah</th><th>Tanggal angkut</th><th>Dihapus pada</th><th></th></tr></thead>
			<tbody>
				{#each data.expiring as e (e.pickup_id)}
					<tr>
						<td>{#if data.photos[e.photo_path]}<img src={data.photos[e.photo_path]} alt="Foto bukti {e.household_name}" loading="lazy" />{/if}</td>
						<td><strong>{e.household_name}</strong><br /><span class="small muted">{e.rt_label}</span></td>
						<td class="nowrap">{tanggal(e.pickup_date)}</td>
						<td class="nowrap">{tanggal(e.delete_on)}</td>
						<td><button class="link-btn" onclick={() => download(e.photo_path, fileName(e))}>Unduh</button></td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="empty">Tidak ada foto yang akan dihapus dalam waktu dekat.</p>
{/if}

<style>
	.box { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; margin-bottom: 1.5rem; display: flex; flex-direction: column; gap: 0.6rem; max-width: 560px; }
	.box .btn { align-self: flex-start; }
	.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.6rem; }
	td img { width: 64px; height: 64px; object-fit: cover; border-radius: 6px; }
</style>
