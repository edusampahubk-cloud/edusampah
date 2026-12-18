<script lang="ts">
	import { untrack } from 'svelte';
	import { goto } from '$app/navigation';
	import { sb, errorText } from '#lib/supabase.ts';
	import { HOME, ROLE_LABEL, STATUS_LABEL, formatPhone, logout, normalizePhone, validPhone } from '#lib/auth.ts';

	let { data } = $props();
	const me = untrack(() => data.me);
	let f = $state({ name: me.name, phone: me.phone ? formatPhone(me.phone).replace(/-/g, '') : '', address: me.address ?? '' });
	let msg = $state('');
	let ok = $state(false);
	let busy = $state(false);

	async function save(e: SubmitEvent) {
		e.preventDefault();
		msg = '';
		ok = false;
		if (f.phone && !validPhone(f.phone)) return (msg = 'Nomor WhatsApp tidak valid. Contoh: 0812 3456 7890.');
		busy = true;
		const { error } = await sb
			.from('profiles')
			.update({ name: f.name.trim(), phone: f.phone ? normalizePhone(f.phone) : null, address: f.address.trim() || null })
			.eq('id', me.id);
		busy = false;
		if (error) msg = errorText(error);
		else {
			msg = 'Profil tersimpan.';
			ok = true;
		}
	}

	async function out() {
		await logout();
		goto('/');
	}
</script>

<svelte:head><title>Akun saya · EduSampah</title></svelte:head>

<main class="container">
	<form class="form-box" onsubmit={save}>
		<h1>Akun saya</h1>
		<p class="muted small">{me.email} · {ROLE_LABEL[me.role]} · {STATUS_LABEL[me.status]}</p>
		{#if me.status === 'aktif'}<p><a href={HOME[me.role]}>← Kembali ke dashboard</a></p>{/if}
		<div class="field">
			<label for="name">Nama</label>
			<input id="name" required maxlength="100" bind:value={f.name} />
		</div>
		<div class="field">
			<label for="phone">Nomor WhatsApp</label>
			<input id="phone" type="tel" inputmode="tel" placeholder="0812 3456 7890" bind:value={f.phone} />
		</div>
		{#if me.role === 'warga'}
			<div class="field">
				<label for="address">Alamat rumah</label>
				<input id="address" maxlength="300" bind:value={f.address} />
				<p class="hint">Pindah RT? Hubungi admin, karena RT menentukan jadwal dan petugas Anda.</p>
			</div>
		{/if}
		{#if msg}<p class:error={!ok} class:ok role="status">{msg}</p>{/if}
		<button class="btn" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan'}</button>
		<p class="small"><a href="/lupa-password">Ganti kata sandi</a> · <button type="button" class="link-btn" onclick={out}>Keluar</button></p>
	</form>
</main>
