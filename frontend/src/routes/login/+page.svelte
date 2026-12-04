<script lang="ts">
	import { goto } from '$app/navigation';
	import { pb } from '#lib/pb.ts';

	let email = $state('');
	let password = $state('');
	let error = $state('');
	let busy = $state(false);

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		busy = true;
		error = '';
		try {
			await pb.collection('users').authWithPassword(email, password);
			goto('/dashboard');
		} catch (err) {
			const status = (err as { status?: number }).status;
			error =
				status === 0
					? 'Tidak bisa terhubung ke server.'
					: status === 403
						? 'Akun ini sedang dinonaktifkan. Hubungi admin lain.'
						: 'Email atau kata sandi salah.';
		} finally {
			busy = false;
		}
	}
</script>

<svelte:head><title>Masuk · EduSampah</title></svelte:head>

<main class="container">
	<form class="box" onsubmit={submit}>
		<h1>Masuk pengelola</h1>
		<p class="muted">Halaman ini khusus admin EduSampah. Pengunjung tidak perlu masuk.</p>
		<label for="email">Email</label>
		<input id="email" type="email" autocomplete="username" required bind:value={email} />
		<label for="password">Kata sandi</label>
		<input id="password" type="password" autocomplete="current-password" required bind:value={password} />
		{#if error}<p class="error" role="alert">{error}</p>{/if}
		<button class="btn" disabled={busy}>{busy ? 'Memproses…' : 'Masuk'}</button>
		<p><a href="/">← Kembali ke beranda</a></p>
	</form>
</main>

<style>
	.box { max-width: 380px; margin: 2rem auto; display: flex; flex-direction: column; gap: 0.5rem; background: #fff; padding: 1.5rem; border-radius: var(--radius); box-shadow: var(--bayangan); border: 1px solid var(--garis); }
	.box h1 { margin: 0; font-size: 1.6rem; }
	.box .btn { margin-top: 0.5rem; }
</style>
