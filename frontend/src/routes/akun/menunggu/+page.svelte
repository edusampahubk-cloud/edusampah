<script lang="ts">
	import { untrack } from 'svelte';
	import { goto } from '$app/navigation';
	import { logout } from '#lib/auth.ts';

	let { data } = $props();
	const me = untrack(() => data.me);

	async function out() {
		await logout();
		goto('/');
	}
</script>

<svelte:head><title>Status akun · EduSampah</title></svelte:head>

<main class="container">
	<div class="form-box" role="status">
		{#if me.status === 'menunggu'}
			<h1>Menunggu verifikasi</h1>
			<p>Terima kasih, <strong>{me.name}</strong>. Pendaftaran rumah Anda sudah kami terima dan sedang menunggu verifikasi admin.</p>
			<p>Setelah disetujui, Anda bisa melihat jadwal angkut, estimasi jam jemput, dan nomor WhatsApp petugas Gaslah.</p>
		{:else if me.status === 'ditolak'}
			<h1>Pendaftaran belum disetujui</h1>
			<p>Admin belum bisa menyetujui pendaftaran ini, misalnya karena RT Anda belum dilayani atau data belum lengkap.</p>
			<p>Silakan hubungi pengurus RT atau admin EduSampah. Admin bisa mengaktifkan akun ini kembali tanpa perlu mendaftar ulang.</p>
		{:else}
			<h1>Akun nonaktif</h1>
			<p>Akun ini sedang dinonaktifkan. Hubungi admin EduSampah jika menurut Anda ini keliru.</p>
		{/if}
		<p class="small"><a href="/akun">Ubah profil</a> · <button type="button" class="link-btn" onclick={out}>Keluar</button></p>
		<a class="btn btn-outline" href="/materi">Sambil menunggu, baca materi memilah sampah</a>
	</div>
</main>
