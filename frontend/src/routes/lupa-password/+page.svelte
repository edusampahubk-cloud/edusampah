<script lang="ts">
	import { sb } from '#lib/supabase.ts';
	import { authErrorText, authRedirect } from '#lib/auth.ts';

	let email = $state('');
	let error = $state('');
	let busy = $state(false);
	let sent = $state(false);

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		error = '';
		const { error: err } = await sb.auth.resetPasswordForEmail(email.trim(), { redirectTo: authRedirect('/akun/password') });
		busy = false;
		if (err) error = authErrorText(err);
		else sent = true;
	}
</script>

<svelte:head><title>Lupa kata sandi · EduSampah</title></svelte:head>

<main class="container">
	<form class="form-box" onsubmit={submit}>
		<h1>Lupa kata sandi</h1>
		{#if sent}
			<p role="status">Jika <strong>{email}</strong> terdaftar, tautan untuk membuat kata sandi baru sudah dikirim. Periksa juga folder Spam.</p>
		{:else}
			<p class="muted">Masukkan email akun Anda. Kami akan mengirim tautan untuk membuat kata sandi baru.</p>
			<div class="field">
				<label for="email">Email</label>
				<input id="email" type="email" required autocomplete="email" bind:value={email} />
			</div>
			{#if error}<p class="error" role="alert">{error}</p>{/if}
			<button class="btn" disabled={busy}>{busy ? 'Mengirim…' : 'Kirim tautan'}</button>
		{/if}
		<p class="small"><a href="/masuk">← Kembali ke halaman masuk</a></p>
	</form>
</main>
