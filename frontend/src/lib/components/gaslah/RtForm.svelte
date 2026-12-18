<script lang="ts" module>
	export type RtValue = {
		rt: string;
		rw: string;
		kelurahan: string;
		kecamatan: string;
		days: number[];
		start_time: string;
		end_time: string;
		petugas_id: string;
		active: boolean;
		note: string;
	};
	export function blankRt(): RtValue {
		return { rt: '', rw: '', kelurahan: '', kecamatan: '', days: [], start_time: '07:00', end_time: '09:00', petugas_id: '', active: true, note: '' };
	}
</script>

<script lang="ts">
	import { HARI } from '#lib/gaslah.ts';

	let { value = $bindable(), petugas }: { value: RtValue; petugas: { id: string; name: string }[] } = $props();

	function toggleDay(d: number) {
		value.days = value.days.includes(d) ? value.days.filter((x) => x !== d) : [...value.days, d].sort();
	}
</script>

<div class="grid">
	<div class="field"><label for="rt-rt">RT</label><input id="rt-rt" required inputmode="numeric" pattern="[0-9]{'{1,3}'}" placeholder="03" bind:value={value.rt} /></div>
	<div class="field"><label for="rt-rw">RW</label><input id="rt-rw" required inputmode="numeric" pattern="[0-9]{'{1,3}'}" placeholder="05" bind:value={value.rw} /></div>
	<div class="field"><label for="rt-kel">Kelurahan/desa</label><input id="rt-kel" required maxlength="100" bind:value={value.kelurahan} /></div>
	<div class="field"><label for="rt-kec">Kecamatan</label><input id="rt-kec" maxlength="100" bind:value={value.kecamatan} /></div>
</div>
<fieldset>
	<legend>Hari angkut</legend>
	<div class="days">
		{#each HARI as h, i (h)}
			<label class="check"><input type="checkbox" checked={value.days.includes(i + 1)} onchange={() => toggleDay(i + 1)} /> {h}</label>
		{/each}
	</div>
	{#if !value.days.length}<p class="hint">Pilih minimal satu hari.</p>{/if}
</fieldset>
<div class="grid">
	<div class="field"><label for="rt-start">Jam mulai</label><input id="rt-start" type="time" required bind:value={value.start_time} /></div>
	<div class="field"><label for="rt-end">Jam selesai</label><input id="rt-end" type="time" required bind:value={value.end_time} /></div>
	<div class="field">
		<label for="rt-pt">Petugas Gaslah</label>
		<select id="rt-pt" bind:value={value.petugas_id}>
			<option value="">— belum ada —</option>
			{#each petugas as p (p.id)}<option value={p.id}>{p.name}</option>{/each}
		</select>
	</div>
</div>
<div class="field"><label for="rt-note">Catatan untuk warga</label><input id="rt-note" maxlength="300" placeholder="Misalnya: titik kumpul di pos ronda" bind:value={value.note} /></div>
<label class="check"><input type="checkbox" bind:checked={value.active} /> Aktif (tampil di form daftar dan jadwal petugas)</label>

<style>
	.grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 0.6rem; }
	fieldset { border: 1px solid var(--garis); border-radius: 10px; padding: 0.6rem 0.8rem; margin: 0; }
	legend { font-weight: 600; padding: 0 0.3rem; }
	.days { display: flex; flex-wrap: wrap; gap: 0.4rem 1rem; }
	.check { font-weight: 500; }
</style>
