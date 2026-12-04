<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import { pb } from '#lib/pb.ts';
	import { label } from '#lib/labels.ts';
	import { errorText } from '#lib/admin.ts';

	let { data } = $props();
	const s = $derived(data.section);
	let q = $state('');
	let msg = $state('');
	const items = $derived(data.items.filter((i) => i.title.toLowerCase().includes(q.toLowerCase())));
	const fmt = new Intl.DateTimeFormat('id-ID', { dateStyle: 'medium', timeStyle: 'short' });

	async function togglePublished(id: string, published: boolean) {
		try {
			await pb.collection(s.collection).update(id, { published: !published });
			await invalidateAll();
		} catch (e) {
			msg = errorText(e);
		}
	}
	async function remove(id: string, title: string) {
		if (!confirm(`Hapus "${title}"? Tindakan ini tidak bisa dibatalkan.`)) return;
		try {
			await pb.collection(s.collection).delete(id);
			await invalidateAll();
		} catch (e) {
			msg = errorText(e);
		}
	}
</script>

<svelte:head><title>{s.title} · Dashboard</title></svelte:head>

<div class="head">
	<h1>{s.title}</h1>
	<a class="btn" href="/dashboard/{data.key}/baru">+ Tambah {s.singular}</a>
</div>
<input type="search" placeholder="Cari judul…" aria-label="Cari judul" bind:value={q} />
{#if msg}<p class="error" role="alert">{msg}</p>{/if}

{#if items.length}
	<div class="table-wrap">
		<table>
			<thead><tr><th>Judul</th>{#if s.listExtra}<th>Kategori</th>{/if}<th>Status</th><th>Diubah</th><th><span class="sr-only">Aksi</span></th></tr></thead>
			<tbody>
				{#each items as it (it.id)}
					<tr>
						<td><a href="/dashboard/{data.key}/{it.id}"><strong>{it.title}</strong></a></td>
						{#if s.listExtra}<td><span class="badge badge-{it.category}">{label('category', it.category)}</span></td>{/if}
						<td>
							<button class="pill" class:on={it.published} onclick={() => togglePublished(it.id, it.published)} title="Klik untuk mengubah">
								{it.published ? 'Terbit' : 'Disembunyikan'}
							</button>
						</td>
						<td class="muted small">{fmt.format(new Date(it.updated))}</td>
						<td class="actions">
							{#if it.published}<a href="{s.publicPath}/{it.slug}" target="_blank" rel="noopener">Lihat</a>{/if}
							<a href="/dashboard/{data.key}/{it.id}">Ubah</a>
							<button class="link danger" onclick={() => remove(it.id, it.title)}>Hapus</button>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="empty">Belum ada {s.singular}.</p>
{/if}

<style>
	.head { display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap; margin-bottom: 1rem; }
	.head h1 { margin: 0; }
	input[type='search'] { max-width: 360px; margin-bottom: 1rem; }
	.table-wrap { overflow-x: auto; background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); }
	table { width: 100%; border-collapse: collapse; }
	th, td { text-align: left; padding: 0.6rem 0.75rem; border-bottom: 1px solid var(--garis); vertical-align: middle; }
	th { font-size: 0.85rem; color: var(--teks-lembut); background: var(--hijau-50); }
	.small { font-size: 0.85rem; white-space: nowrap; }
	.actions { white-space: nowrap; display: flex; gap: 0.75rem; }
	.pill { font: inherit; font-size: 0.8rem; font-weight: 700; border-radius: 999px; padding: 0.15rem 0.7rem; border: 1px solid #bdbdbd; background: #eee; color: #424242; cursor: pointer; }
	.pill.on { background: var(--hijau-100); border-color: var(--hijau-300); color: var(--hijau-900); }
	.link { background: none; border: 0; padding: 0; font: inherit; cursor: pointer; text-decoration: underline; }
	.danger { color: var(--bahaya); }
</style>
