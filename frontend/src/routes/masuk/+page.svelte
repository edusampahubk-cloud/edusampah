<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { onMount } from 'svelte';
	import { sb } from '#lib/supabase.ts';
	import { currentProfile, homeFor, authErrorText } from '#lib/auth.ts';

	let email = $state('');
	let password = $state('');
	let error = $state('');
	let busy = $state(false);
	const next = page.url.searchParams.get('lanjut');

	async function go() {
		const me = await currentProfile();
		if (me) goto(homeFor(me, next), { replace: true });
		return me;
	}

	// Sudah masuk (atau baru konfirmasi email lewat tautan) → langsung ke halaman perannya.
	onMount(() => {
		go();
	});

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		error = '';
		const { error: err } = await sb.auth.signInWithPassword({ email: email.trim(), password });
		if (err) {
			error = authErrorText(err);
			busy = false;
			return;
		}
		if (!(await go())) error = 'Profil akun tidak ditemukan. Hubungi admin.';
		busy = false;
	}
</script>

<svelte:head><title>Masuk · EduSampah</title></svelte:head>

<main class="container">
	<form class="form-box" onsubmit={submit}>
		<h1>Masuk</h1>
		<p class="muted">Untuk warga, petugas Gaslah, dan admin. Materi edukasi bisa dibaca tanpa masuk.</p>
		<div class="field">
			<label for="email">Email</label>
			<input id="email" type="email" autocomplete="username" required bind:value={email} />
		</div>
		<div class="field">
			<label for="password">Kata sandi</label>
			<input id="password" type="password" autocomplete="current-password" required bind:value={password} />
		</div>
		{#if error}<p class="error" role="alert">{error}</p>{/if}
		<button class="btn" disabled={busy}>{busy ? 'Memproses…' : 'Masuk'}</button>
		<p class="small"><a href="/lupa-password">Lupa kata sandi?</a></p>
		<p class="small">Belum punya akun? <a href="/daftar">Daftar layanan Gaslah</a></p>
	</form>
</main>
