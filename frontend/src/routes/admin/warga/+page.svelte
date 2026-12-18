<script lang="ts">
	import UserAdmin from '#lib/components/gaslah/UserAdmin.svelte';

	let { data } = $props();
</script>

<svelte:head><title>Warga · Admin</title></svelte:head>

<UserAdmin
	role="warga"
	users={data.users}
	rts={data.rts}
	meId={data.me.id}
	title="Warga"
	intro="Satu akun untuk satu rumah. Pendaftar baru menunggu verifikasi: pastikan RT-nya benar, lalu setujui. Pendaftar yang ditolak bisa diaktifkan kembali kapan saja."
/>
