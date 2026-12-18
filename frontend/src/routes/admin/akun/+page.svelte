<script lang="ts">
	import UserAdmin from '#lib/components/gaslah/UserAdmin.svelte';

	let { data } = $props();
</script>

<svelte:head><title>Akun admin · Admin</title></svelte:head>

<UserAdmin
	role="admin"
	users={data.users}
	meId={data.me.id}
	title="Akun admin"
	intro="Admin bisa mengelola semua data. Anda tidak bisa menonaktifkan akun Anda sendiri; minta admin lain jika perlu."
/>
