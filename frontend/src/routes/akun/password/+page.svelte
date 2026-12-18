<script lang="ts">
	import { goto } from '$app/navigation';
	import { onMount } from 'svelte';
	import { sb } from '#lib/supabase.ts';
	import { authErrorText, currentProfile, homeFor } from '#lib/auth.ts';

	// Dibuka dari tautan undangan atau reset password: supabase-js menukar kode di URL menjadi sesi.
	let ready = $state<'cek' | 'ya' | 'tidak'>('cek');
	let password = $state('');
	let password2 = $state('');
	let error = $state('');
	let busy = $state(false);

	onMount(() => {
		const check = async () => {
			const { data } = await sb.auth.getSession();
			if (data.session) ready = 'ya';
		};
		const { data: sub } = sb.auth.onAuthStateChange((_e, session) => {
			if (session) ready = 'ya';
		});
		check();
		const t = setTimeout(() => {
			if (ready === 'cek') ready = 'tidak';
		}, 4000);
		return () => {
			sub.subscription.unsubscribe();
			clearTimeout(t);
		};
	});

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		error = '';
		if (password.length < 8 || !/[a-zA-Z]/.test(password) || !/\d/.test(password))
			return (error = 'Kata sandi minimal 8 karakter dan harus berisi huruf dan angka.');
		if (password !== password2) return (error = 'Ulangi kata sandi belum sama.');
		busy = true;
		const { error: err } = await sb.auth.updateUser({ password });
		busy = false;
		if (err) return (error = authErrorText(err));
		const me = await currentProfile();
		goto(me ? homeFor(me) : '/masuk', { replace: true });
	}
</script>

<svelte:head><title>Atur kata sandi · EduSampah</title></svelte:head>

<main class="container">
	<form class="form-box" onsubmit={submit}>
		<h1>Atur kata sandi</h1>
		{#if ready === 'cek'}
			<p class="muted" role="status">Memeriksa tautan…</p>
		{:else if ready === 'tidak'}
			<p class="alert alert-warn">Tautan tidak berlaku atau sudah kedaluwarsa. Minta tautan baru di halaman <a href="/lupa-password">lupa kata sandi</a>.</p>
		{:else}
			<p class="muted">Buat kata sandi untuk akun Anda.</p>
			<div class="field">
				<label for="pw">Kata sandi baru</label>
				<input id="pw" type="password" required minlength="8" autocomplete="new-password" bind:value={password} />
				<p class="hint">Minimal 8 karakter, berisi huruf dan angka.</p>
			</div>
			<div class="field">
				<label for="pw2">Ulangi kata sandi</label>
				<input id="pw2" type="password" required minlength="8" autocomplete="new-password" bind:value={password2} />
			</div>
			{#if error}<p class="error" role="alert">{error}</p>{/if}
			<button class="btn" disabled={busy}>{busy ? 'Menyimpan…' : 'Simpan kata sandi'}</button>
		{/if}
	</form>
</main>
