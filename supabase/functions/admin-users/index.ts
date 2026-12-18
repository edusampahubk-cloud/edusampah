// Undang user (warga / petugas / admin) lewat email. Hanya admin aktif. SPEC §6.
// POST { action: 'invite', email, role, name, phone?, address?, rt_id?, redirect_to }
import { adminClient, callerClient, cors, json } from '../_shared/supabase.ts';

const ROLES = ['warga', 'petugas', 'admin'];

Deno.serve(async (req) => {
	if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
	if (req.method !== 'POST') return json({ error: 'Metode tidak didukung' }, 405);

	// Pastikan pemanggil admin aktif, dengan query atas namanya sendiri.
	const caller = callerClient(req);
	const { data: role, error: roleErr } = await caller.rpc('app_role');
	if (roleErr || role !== 'admin') return json({ error: 'Hanya admin yang boleh mengundang user' }, 403);

	let body: Record<string, string | null | undefined>;
	try {
		body = await req.json();
	} catch {
		return json({ error: 'Body bukan JSON' }, 400);
	}
	if (body.action !== 'invite') return json({ error: 'Aksi tidak dikenal' }, 400);

	const email = (body.email ?? '').trim().toLowerCase();
	const invitedRole = body.role ?? '';
	const name = (body.name ?? '').trim();
	if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return json({ error: 'Email tidak valid' }, 400);
	if (!ROLES.includes(invitedRole)) return json({ error: 'Peran tidak valid' }, 400);
	if (!name) return json({ error: 'Nama wajib diisi' }, 400);

	const admin = adminClient();
	const { data, error } = await admin.auth.admin.inviteUserByEmail(email, {
		data: { name, phone: body.phone ?? null, address: body.address ?? null },
		redirectTo: body.redirect_to ?? undefined
	});
	if (error || !data.user) {
		const exists = /already|registered|exists/i.test(error?.message ?? '');
		return json({ error: exists ? 'Email ini sudah terdaftar' : `Gagal mengundang: ${error?.message}` }, exists ? 409 : 500);
	}

	// Profil dibuat trigger sebagai warga/menunggu; user undangan langsung aktif dengan peran yang dipilih admin.
	// Undangan ulang (email belum dikonfirmasi) hanya mengubah isian yang dikirim.
	const changes: Record<string, string | null> = { role: invitedRole, status: 'aktif', name };
	if (body.phone) changes.phone = body.phone;
	if (body.address) changes.address = body.address;
	if (invitedRole === 'warga' && body.rt_id) changes.rt_id = body.rt_id;
	if (invitedRole !== 'warga') changes.rt_id = null;
	const { error: upErr } = await admin.from('profiles').update(changes).eq('id', data.user.id);
	if (upErr) return json({ error: `Undangan terkirim, tetapi profil gagal diatur: ${upErr.message}` }, 500);

	return json({ id: data.user.id, email });
});
