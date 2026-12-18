<script lang="ts">
	import { page } from '$app/state';
	import Editor from '#lib/components/admin/Editor.svelte';

	let { data } = $props();
</script>

<!-- Re-create the editor per record so its local state never leaks between records (e.g. after "baru" is saved). -->
{#key page.url.pathname}
	<Editor {data} />
{/key}
