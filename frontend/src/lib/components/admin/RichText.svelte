<script lang="ts">
	// Minimal rich-text editor on contenteditable + execCommand (no dependency). Output is HTML for trusted admins.
	let { value = $bindable(''), id }: { value: string; id: string } = $props();
	let el: HTMLDivElement;

	function init(node: HTMLDivElement) {
		node.innerHTML = value ?? '';
	}
	function cmd(name: string, arg?: string) {
		el.focus();
		document.execCommand(name, false, arg);
		value = el.innerHTML;
	}
	function link() {
		const url = prompt('Alamat tautan (https://…)');
		if (url && /^https?:\/\//.test(url)) cmd('createLink', url);
	}
	const tools: [string, string, () => void][] = [
		['Judul', 'Jadikan subjudul', () => cmd('formatBlock', 'h2')],
		['Paragraf', 'Jadikan paragraf biasa', () => cmd('formatBlock', 'p')],
		['B', 'Tebal', () => cmd('bold')],
		['• Daftar', 'Daftar berbutir', () => cmd('insertUnorderedList')],
		['1. Daftar', 'Daftar bernomor', () => cmd('insertOrderedList')],
		['Tautan', 'Sisipkan tautan', link],
		['Hapus format', 'Hapus format teks terpilih', () => cmd('removeFormat')]
	];
</script>

<div class="rt">
	<div class="bar" role="toolbar" aria-label="Format teks">
		{#each tools as [text, title, fn] (text)}
			<button type="button" {title} onmousedown={(e) => e.preventDefault()} onclick={fn}>{text}</button>
		{/each}
	</div>
	<div
		{id}
		class="area prose"
		contenteditable="true"
		role="textbox"
		aria-multiline="true"
		tabindex="0"
		bind:this={el}
		use:init
		oninput={() => (value = el.innerHTML)}
	></div>
</div>

<style>
	.rt { border: 1px solid #cbd5e1; border-radius: 8px; background: #fff; }
	.bar { display: flex; flex-wrap: wrap; gap: 0.25rem; padding: 0.4rem; border-bottom: 1px solid var(--garis); background: #f8fafc; border-radius: 8px 8px 0 0; position: sticky; top: 67px; z-index: 1; }
	.bar button { font: inherit; font-size: 0.85rem; padding: 0.25rem 0.6rem; border: 1px solid var(--garis); border-radius: 6px; background: #fff; cursor: pointer; }
	.bar button:hover { background: var(--hijau-50); }
	.area { min-height: 280px; padding: 0.75rem 1rem; outline: none; max-width: none; }
	.area:focus { box-shadow: inset 0 0 0 2px var(--hijau-300); }
</style>
