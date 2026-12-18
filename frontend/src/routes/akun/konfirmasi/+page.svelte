<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import { onMount } from 'svelte';
	import type { EmailOtpType } from '@supabase/supabase-js';
	import { sb } from '#lib/supabase.ts';
	import { currentProfile, homeFor } from '#lib/auth.ts';

	// Tautan di email Auth mengarah ke sini: /akun/konfirmasi?token_hash=…&type=signup|invite|recovery|email_change.
	// Token baru dipakai di browser (bukan saat Gmail memeriksa tautan), dan berlaku untuk undangan dari server
	// maupun pendaftaran dari browser.
	const TYPES: EmailOtpType[] = ['signup', 'email', 'invite', 'recovery', 'email_change', 'magiclink'];
	let error = $state('');

	onMount(async () => {
		const q = page.url.searchParams;
		const tokenHash = q.get('token_hash');
		const type = q.get('type') as EmailOtpType | null;
		if (!tokenHash || !type || !TYPES.includes(type)) {
			error = 'Tautan tidak lengkap. Buka lagi tautan dari email Anda.';
			return;
		}
		const { error: err } = await sb.auth.verifyOtp({ token_hash: tokenHash, type });
		if (err) {
			error =
				type === 'invite'
					? 'Tautan undangan tidak berlaku atau sudah kedaluwarsa. Minta admin mengirim undangan ulang, atau pakai "Lupa kata sandi" dengan email yang diundang.'
					: 'Tautan tidak berlaku atau sudah kedaluwarsa (tautan hanya bisa dipakai sekali).';
			return;
		}
		if (type === 'invite' || type === 'recovery') return goto('/akun/password', { replace: true });
		if (type === 'email_change') return goto('/akun', { replace: true });
		const me = await currentProfile();
		goto(me ? homeFor(me) : '/masuk', { replace: true });
	});
</script>

<svelte:head><title>Konfirmasi · EduSampah</title></svelte:head>

<main class="container form-box">
	<h1>Konfirmasi</h1>
	{#if error}
		<p class="alert alert-warn">{error}</p>
		<p><a href="/lupa-password">Lupa kata sandi</a> · <a href="/masuk">Masuk</a></p>
	{:else}
		<p class="muted">Memeriksa tautan…</p>
	{/if}
</main>
