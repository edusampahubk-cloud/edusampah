<script lang="ts">
	import UserAdmin from '#lib/components/gaslah/UserAdmin.svelte';

	let { data } = $props();
</script>

<svelte:head><title>Petugas · Admin</title></svelte:head>

<UserAdmin
	role="petugas"
	users={data.users}
	meId={data.me.id}
	title="Petugas Gaslah"
	intro="Petugas mencatat berat sampah dan foto bukti di setiap rumah. Nomor WA petugas ditampilkan ke warga di RT yang dipegangnya. Atur RT yang dipegang di halaman RT & jadwal."
/>
