<script lang="ts">
	import { invalidateAll } from '$app/navigation';
	import { sb, errorText, must } from '#lib/supabase.ts';
	import { authRedirect, formatPhone, normalizePhone, validPhone, STATUS_LABEL, waLink, type Role, type Status } from '#lib/auth.ts';
	import { jam, type AdminUser } from '#lib/gaslah.ts';

	type Rt = { id: string; label: string };

	let { role, users, rts = [], meId, title, intro }: { role: Role; users: AdminUser[]; rts?: Rt[]; meId: string; title: string; intro: string } = $props();

	const isWarga = $derived(role === 'warga');
	const counts = $derived(Object.fromEntries((['menunggu', 'aktif', 'ditolak', 'nonaktif'] as Status[]).map((s) => [s, users.filter((u) => u.status === s).length])));
	let tab = $state<Status | 'semua'>('semua');
	$effect.pre(() => {
		if (tab === 'semua' && isWarga && counts.menunggu) tab = 'menunggu';
	});
	let q = $state('');
	const shown = $derived(
		users.filter(
			(u) =>
				(tab === 'semua' || u.status === tab) &&
				`${u.name} ${u.email} ${u.address ?? ''} ${u.rt_label ?? ''}`.toLowerCase().includes(q.toLowerCase())
		)
	);

	let msg = $state('');
	let ok = $state(false);
	let busyId = $state('');
	const say = (m: string, good = false) => ((msg = m), (ok = good));

	// RT terpilih per baris (untuk menyetujui / memindah warga).
	let rtPick = $state<Record<string, string>>({});
	const rtOf = (u: AdminUser) => rtPick[u.id] ?? u.rt_id ?? '';

	async function update(u: AdminUser, changes: Record<string, unknown>, done: string) {
		busyId = u.id;
		try {
			must(await sb.rpc('admin_update_user', { p_id: u.id, p_changes: changes }));
			say(done, true);
			await invalidateAll();
		} catch (e) {
			say(errorText(e));
		} finally {
			busyId = '';
		}
	}

	function approve(u: AdminUser) {
		const rt = rtOf(u);
		if (isWarga && !rt) return say(`Pilih RT untuk ${u.name} dulu.`);
		update(u, isWarga ? { status: 'aktif', rt_id: rt } : { status: 'aktif' }, `${u.name} sekarang aktif.`);
	}

	async function sendReset(u: AdminUser) {
		busyId = u.id;
		const { error } = await sb.auth.resetPasswordForEmail(u.email, { redirectTo: authRedirect('/akun/password') });
		busyId = '';
		say(error ? errorText(error) : `Tautan atur kata sandi dikirim ke ${u.email}.`, !error);
	}

	// Ubah nama / WA / alamat.
	let editId = $state('');
	let ed = $state({ name: '', phone: '', address: '' });
	function startEdit(u: AdminUser) {
		editId = u.id;
		ed = { name: u.name, phone: u.phone ? formatPhone(u.phone).replace(/-/g, '') : '', address: u.address ?? '' };
	}
	async function saveEdit(u: AdminUser) {
		if (ed.phone && !validPhone(ed.phone)) return say('Nomor WhatsApp tidak valid.');
		await update(u, { name: ed.name.trim(), phone: ed.phone ? normalizePhone(ed.phone) : null, address: ed.address.trim() || null }, 'Data tersimpan.');
		editId = '';
	}

	// Undang lewat email.
	let inv = $state({ email: '', name: '', phone: '', address: '', rt_id: '' });
	let inviting = $state(false);
	let showInvite = $state(false);
	async function invite(e: SubmitEvent) {
		e.preventDefault();
		if (inv.phone && !validPhone(inv.phone)) return say('Nomor WhatsApp tidak valid.');
		if (role === 'petugas' && !inv.phone) return say('Nomor WhatsApp petugas wajib diisi, karena warga menghubungi petugas lewat WA.');
		inviting = true;
		try {
			const { data, error } = await sb.functions.invoke('admin-users', {
				body: {
					action: 'invite',
					role,
					email: inv.email.trim(),
					name: inv.name.trim(),
					phone: inv.phone ? normalizePhone(inv.phone) : null,
					address: inv.address.trim() || null,
					rt_id: inv.rt_id || null,
					redirect_to: authRedirect('/akun/password')
				}
			});
			if (error) {
				const body = await (error as { context?: Response }).context?.json?.().catch(() => null);
				throw new Error(body?.error ?? error.message);
			}
			say(`Undangan dikirim ke ${data.email}. Akun sudah aktif; ${inv.name} tinggal membuat kata sandi dari email.`, true);
			inv = { email: '', name: '', phone: '', address: '', rt_id: '' };
			showInvite = false;
			await invalidateAll();
		} catch (err) {
			say((err as Error).message || errorText(err));
		} finally {
			inviting = false;
		}
	}
</script>

<div class="page-head">
	<h1>{title}</h1>
	<button class="btn" onclick={() => (showInvite = !showInvite)}>{showInvite ? 'Tutup' : '+ Undang lewat email'}</button>
</div>
<p class="muted">{intro}</p>

{#if showInvite}
	<form class="invite" onsubmit={invite}>
		<h2>Undang {role === 'admin' ? 'admin' : role === 'petugas' ? 'petugas Gaslah' : 'warga'}</h2>
		<div class="grid2">
			<div class="field"><label for="i-name">Nama</label><input id="i-name" required maxlength="100" bind:value={inv.name} /></div>
			<div class="field"><label for="i-email">Email</label><input id="i-email" type="email" required bind:value={inv.email} /></div>
			<div class="field"><label for="i-phone">Nomor WhatsApp</label><input id="i-phone" type="tel" placeholder="0812 3456 7890" bind:value={inv.phone} /></div>
			{#if isWarga}
				<div class="field">
					<label for="i-rt">RT</label>
					<select id="i-rt" required bind:value={inv.rt_id}>
						<option value="">— pilih RT —</option>
						{#each rts as r (r.id)}<option value={r.id}>{r.label}</option>{/each}
					</select>
				</div>
				<div class="field wide"><label for="i-addr">Alamat rumah</label><input id="i-addr" maxlength="300" bind:value={inv.address} /></div>
			{/if}
		</div>
		<p class="hint">Penerima mendapat email untuk membuat kata sandi. Akunnya langsung aktif, tanpa perlu verifikasi.</p>
		<button class="btn" disabled={inviting}>{inviting ? 'Mengirim…' : 'Kirim undangan'}</button>
	</form>
{/if}

{#if msg}<p class:error={!ok} class:alert={ok} role="status">{msg}</p>{/if}

<div class="tools">
	<div class="tabs" role="group" aria-label="Saring status">
		{#each [['semua', `Semua (${users.length})`], ...(['menunggu', 'aktif', 'ditolak', 'nonaktif'] as Status[]).filter((s) => counts[s] || s === 'aktif').map((s) => [s, `${STATUS_LABEL[s]} (${counts[s]})`])] as [key, text] (key)}
			<button type="button" aria-pressed={tab === key} onclick={() => (tab = key as Status | 'semua')}>{text}</button>
		{/each}
	</div>
	<input type="search" placeholder="Cari nama, email, alamat…" aria-label="Cari" bind:value={q} />
</div>

{#if shown.length}
	<div class="table-wrap">
		<table>
			<thead>
				<tr><th>Nama</th><th>Kontak</th>{#if isWarga}<th>RT · estimasi</th>{/if}<th>Status</th><th>Aksi</th></tr>
			</thead>
			<tbody>
				{#each shown as u (u.id)}
					<tr>
						<td>
							{#if editId === u.id}
								<input aria-label="Nama" bind:value={ed.name} />
								{#if isWarga}<input aria-label="Alamat" placeholder="Alamat" bind:value={ed.address} />{/if}
							{:else}
								<strong>{u.name || '(tanpa nama)'}</strong>{#if u.id === meId} <span class="muted small">(Anda)</span>{/if}
								{#if isWarga}<br /><span class="small muted">{u.address ?? '-'}</span>{/if}
							{/if}
						</td>
						<td class="small">
							{u.email}{#if !u.email_confirmed}<br /><span class="badge badge-menunggu">email belum dikonfirmasi</span>{/if}<br />
							{#if editId === u.id}
								<input aria-label="Nomor WhatsApp" type="tel" bind:value={ed.phone} />
							{:else if u.phone}
								<a href={waLink(u.phone)} target="_blank" rel="noopener">{formatPhone(u.phone)}</a>
							{/if}
						</td>
						{#if isWarga}
							<td class="small">
								<select aria-label="RT {u.name}" value={rtOf(u)} onchange={(e) => (rtPick[u.id] = e.currentTarget.value)}>
									<option value="">— belum ada —</option>
									{#each rts as r (r.id)}<option value={r.id}>{r.label}</option>{/each}
								</select>
								{#if u.status === 'aktif' && rtPick[u.id] !== undefined && rtPick[u.id] !== (u.rt_id ?? '')}
									<button class="link-btn" disabled={busyId === u.id} onclick={() => update(u, { rt_id: rtPick[u.id] || null, pickup_eta: null }, `RT ${u.name} dipindah. Atur ulang estimasi jamnya di halaman RT.`)}>Simpan RT</button>
								{/if}
								{#if u.status === 'aktif'}<span class="muted">estimasi {jam(u.pickup_eta)}</span>{/if}
							</td>
						{/if}
						<td><span class="badge badge-{u.status}">{STATUS_LABEL[u.status]}</span></td>
						<td class="act">
							{#if editId === u.id}
								<button class="link-btn" onclick={() => saveEdit(u)}>Simpan</button>
								<button class="link-btn" onclick={() => (editId = '')}>Batal</button>
							{:else if u.id !== meId}
								{#if u.status === 'menunggu'}
									<button class="btn btn-sm" disabled={busyId === u.id} onclick={() => approve(u)}>Setujui</button>
									<button class="link-btn danger" disabled={busyId === u.id} onclick={() => update(u, { status: 'ditolak' }, `Pendaftaran ${u.name} ditolak.`)}>Tolak</button>
								{:else if u.status === 'aktif'}
									<button class="link-btn danger" disabled={busyId === u.id} onclick={() => confirm(`Nonaktifkan ${u.name}? Ia tidak bisa masuk sampai diaktifkan lagi.`) && update(u, { status: 'nonaktif' }, `${u.name} dinonaktifkan.`)}>Nonaktifkan</button>
								{:else}
									<button class="btn btn-sm btn-outline" disabled={busyId === u.id} onclick={() => approve(u)}>Aktifkan</button>
								{/if}
								<button class="link-btn" onclick={() => startEdit(u)}>Ubah</button>
								<button class="link-btn" disabled={busyId === u.id} onclick={() => sendReset(u)} title="Kirim email untuk membuat kata sandi baru">Kirim tautan sandi</button>
							{:else}
								<a href="/akun">Ubah profil saya</a>
							{/if}
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="empty">Tidak ada data.</p>
{/if}

<style>
	.invite { background: #fff; border: 1px solid var(--garis); border-radius: var(--radius); padding: 1rem; margin-bottom: 1rem; display: flex; flex-direction: column; gap: 0.6rem; }
	.invite h2 { margin: 0; font-size: 1.1rem; }
	.grid2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 0.6rem; }
	.wide { grid-column: 1 / -1; }
	.invite .btn { align-self: flex-start; }
	.tools { display: flex; flex-wrap: wrap; gap: 0.6rem; align-items: center; margin: 0.5rem 0 1rem; }
	.tools input { max-width: 300px; }
	.tabs { display: flex; flex-wrap: wrap; gap: 0.3rem; }
	.tabs button { font: inherit; font-size: 0.9rem; border: 1px solid var(--garis); background: #fff; border-radius: 999px; padding: 0.25rem 0.8rem; cursor: pointer; }
	.tabs button[aria-pressed='true'] { background: var(--hijau-500); border-color: var(--hijau-500); color: var(--hijau-900); font-weight: 700; }
	td select { min-width: 180px; }
	.act { display: flex; flex-wrap: wrap; gap: 0.3rem 0.8rem; align-items: center; }
</style>
