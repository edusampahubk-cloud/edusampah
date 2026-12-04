<script lang="ts">
	import { invalidate } from '$app/navigation';
	import { pb } from '#lib/pb.ts';
	import { errorText } from '#lib/admin.ts';

	let { data } = $props();
	const meId = pb.authStore.record?.id;

	let email = $state('');
	let name = $state('');
	let password = $state('');
	let msg = $state('');
	let ok = $state(false);

	function say(text: string, good = false) {
		msg = text;
		ok = good;
	}

	async function create(e: SubmitEvent) {
		e.preventDefault();
		try {
			await pb.collection('users').create({ email, name, password, passwordConfirm: password, active: true, emailVisibility: true });
			say(`Akun ${email} dibuat. Berikan kata sandi awal kepada pemiliknya secara langsung.`, true);
			email = name = password = '';
			await invalidate('app:users');
		} catch (err) {
			say(errorText(err));
		}
	}
	async function toggle(id: string, active: boolean, who: string) {
		if (active && !confirm(`Nonaktifkan ${who}? Ia tidak akan bisa masuk sampai diaktifkan lagi.`)) return;
		try {
			await pb.collection('users').update(id, { active: !active });
			say(`${who} ${active ? 'dinonaktifkan' : 'diaktifkan'}.`, true);
			await invalidate('app:users');
		} catch (err) {
			say(errorText(err));
		}
	}
	async function resetPassword(id: string, who: string) {
		const pw = prompt(`Kata sandi baru untuk ${who} (minimal 8 karakter):`);
		if (!pw) return;
		if (pw.length < 8) return say('Kata sandi minimal 8 karakter.');
		try {
			await pb.collection('users').update(id, { password: pw, passwordConfirm: pw });
			say(`Kata sandi ${who} diganti.`, true);
		} catch (err) {
			say(errorText(err));
		}
	}
</script>

<svelte:head><title>Akun admin · Dashboard</title></svelte:head>

<h1>Akun admin</h1>
<p class="muted">Semua akun di sini bisa mengelola seluruh konten. Pengunjung situs tidak memerlukan akun.</p>
{#if msg}<p class:error={!ok} class:ok role="status">{msg}</p>{/if}

<div class="table-wrap">
	<table>
		<thead><tr><th>Nama</th><th>Email</th><th>Status</th><th><span class="sr-only">Aksi</span></th></tr></thead>
		<tbody>
			{#each data.users as u (u.id)}
				<tr>
					<td>{u.name || '—'}{#if u.id === meId} <span class="badge">Anda</span>{/if}</td>
					<td>{u.email}</td>
					<td><span class="badge" class:badge-residu={!u.active}>{u.active ? 'Aktif' : 'Nonaktif'}</span></td>
					<td class="actions">
						{#if u.id !== meId}
							<button class="link" onclick={() => toggle(u.id, u.active, u.email)}>{u.active ? 'Nonaktifkan' : 'Aktifkan'}</button>
						{/if}
						<button class="link" onclick={() => resetPassword(u.id, u.email)}>Ganti kata sandi</button>
					</td>
				</tr>
			{/each}
		</tbody>
	</table>
</div>

<h2>Tambah admin</h2>
<form class="new" onsubmit={create}>
	<label for="n-name">Nama</label>
	<input id="n-name" required bind:value={name} />
	<label for="n-email">Email</label>
	<input id="n-email" type="email" required bind:value={email} />
	<label for="n-pw">Kata sandi awal</label>
	<input id="n-pw" type="text" minlength="8" required autocomplete="new-password" bind:value={password} />
	<button class="btn">Buat akun</button>
</form>

<style>
	.table-wrap { overflow-x: auto; background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); }
	table { width: 100%; border-collapse: collapse; }
	th, td { text-align: left; padding: 0.6rem 0.75rem; border-bottom: 1px solid var(--garis); }
	th { font-size: 0.85rem; color: var(--teks-lembut); background: var(--hijau-50); }
	.actions { display: flex; gap: 0.75rem; white-space: nowrap; }
	.link { background: none; border: 0; padding: 0; font: inherit; cursor: pointer; text-decoration: underline; color: var(--hijau-800); }
	.new { max-width: 420px; display: flex; flex-direction: column; gap: 0.4rem; }
	.new .btn { margin-top: 0.5rem; align-self: flex-start; }
	.ok { color: var(--hijau-800); font-weight: 600; }
</style>
