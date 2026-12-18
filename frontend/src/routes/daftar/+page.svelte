<script lang="ts">
	import { sb } from '#lib/supabase.ts';
	import { authErrorText, authRedirect, normalizePhone, validPhone } from '#lib/auth.ts';

	let { data } = $props();
	let f = $state({ name: '', email: '', phone: '', address: '', rt_id: '', password: '', password2: '' });
	let agree = $state(false);
	let error = $state('');
	let busy = $state(false);
	let done = $state(false);

	async function submit(e: SubmitEvent) {
		e.preventDefault();
		error = '';
		if (!validPhone(f.phone)) return (error = 'Nomor WhatsApp tidak valid. Contoh: 0812 3456 7890.');
		if (f.password.length < 8 || !/[a-zA-Z]/.test(f.password) || !/\d/.test(f.password))
			return (error = 'Kata sandi minimal 8 karakter dan harus berisi huruf dan angka.');
		if (f.password !== f.password2) return (error = 'Ulangi kata sandi belum sama.');
		busy = true;
		const { data: res, error: err } = await sb.auth.signUp({
			email: f.email.trim(),
			password: f.password,
			options: {
				emailRedirectTo: authRedirect('/masuk'),
				data: { name: f.name.trim(), phone: normalizePhone(f.phone), address: f.address.trim(), rt_id: f.rt_id }
			}
		});
		busy = false;
		if (err) return (error = authErrorText(err));
		// Supabase tidak membocorkan email yang sudah terdaftar: identities kosong berarti email sudah dipakai.
		if (res.user && res.user.identities?.length === 0) return (error = authErrorText({ code: 'user_already_exists' }));
		if (res.session) await sb.auth.signOut();
		done = true;
	}
</script>

<svelte:head><title>Daftar Gaslah · EduSampah</title></svelte:head>

<main class="container">
	{#if done}
		<div class="form-box" role="status">
			<h1>Cek email Anda</h1>
			<p>Kami mengirim tautan konfirmasi ke <strong>{f.email}</strong>. Buka tautan itu untuk memastikan email Anda benar.</p>
			<p>Setelah itu, admin akan memverifikasi pendaftaran rumah Anda. Anda bisa masuk dan melihat jadwal angkut setelah akun disetujui.</p>
			<p class="hint">Tidak menemukan email? Periksa folder Spam atau Promosi.</p>
			<a class="btn btn-outline" href="/">Kembali ke beranda</a>
		</div>
	{:else}
		<form class="form-box" onsubmit={submit}>
			<h1>Daftar layanan Gaslah</h1>
			<p class="muted">
				Gaslah adalah petugas angkut sampah yang sudah dipilah dari rumah Anda. Satu akun untuk satu rumah. Pendaftaran akan
				diverifikasi admin.
			</p>
			{#if !data.rts.length}
				<p class="alert alert-warn">Belum ada RT yang dilayani Gaslah. Silakan cek kembali nanti.</p>
			{/if}
			<div class="field">
				<label for="name">Nama kepala keluarga</label>
				<input id="name" required maxlength="100" autocomplete="name" bind:value={f.name} />
			</div>
			<div class="field">
				<label for="rt">RT</label>
				<select id="rt" required bind:value={f.rt_id}>
					<option value="">— pilih RT —</option>
					{#each data.rts as r (r.id)}<option value={r.id}>{r.label}{r.kecamatan ? `, ${r.kecamatan}` : ''}</option>{/each}
				</select>
				<p class="hint">RT Anda tidak ada di daftar? Berarti Gaslah belum melayani wilayah itu.</p>
			</div>
			<div class="field">
				<label for="address">Alamat rumah</label>
				<input id="address" required maxlength="300" autocomplete="street-address" placeholder="Nama jalan dan nomor rumah" bind:value={f.address} />
			</div>
			<div class="field">
				<label for="phone">Nomor WhatsApp</label>
				<input id="phone" required type="tel" inputmode="tel" autocomplete="tel" placeholder="0812 3456 7890" bind:value={f.phone} />
				<p class="hint">Dipakai petugas untuk menghubungi Anda saat penjemputan.</p>
			</div>
			<div class="field">
				<label for="email">Email</label>
				<input id="email" required type="email" autocomplete="email" bind:value={f.email} />
			</div>
			<div class="field">
				<label for="pw">Kata sandi</label>
				<input id="pw" required type="password" minlength="8" autocomplete="new-password" bind:value={f.password} />
				<p class="hint">Minimal 8 karakter, berisi huruf dan angka.</p>
			</div>
			<div class="field">
				<label for="pw2">Ulangi kata sandi</label>
				<input id="pw2" required type="password" minlength="8" autocomplete="new-password" bind:value={f.password2} />
			</div>
			<label class="check small"
				><input type="checkbox" required bind:checked={agree} /> Saya setuju nama, alamat, dan nomor WA saya dipakai untuk layanan
				Gaslah (<a href="/tentang#privasi" target="_blank">kebijakan privasi</a>).</label
			>
			{#if error}<p class="error" role="alert">{error}</p>{/if}
			<button class="btn" disabled={busy || !data.rts.length}>{busy ? 'Mendaftar…' : 'Daftar'}</button>
			<p class="small">Sudah punya akun? <a href="/masuk">Masuk</a></p>
		</form>
	{/if}
</main>
