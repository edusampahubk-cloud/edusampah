// Retensi foto bukti (SPEC §6). Dipanggil pg_cron harian dengan header x-cron-secret.
// 1. Hapus file foto yang lewat masa simpan (lewat Storage API), tandai photo_deleted_at.
// 2. Kirim email peringatan ke admin aktif, maksimal seminggu sekali, jika ada foto yang akan dihapus.
import nodemailer from 'nodemailer';
import { adminClient, json } from '../_shared/supabase.ts';

const BATCH = 500;
const DAY = 24 * 60 * 60 * 1000;

function jakartaToday(): Date {
	const s = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Jakarta' }).format(new Date());
	return new Date(`${s}T00:00:00Z`);
}
const iso = (d: Date) => d.toISOString().slice(0, 10);

async function sendWarning(to: string[], count: number, firstDeleteOn: string, appUrl: string) {
	const host = Deno.env.get('SMTP_HOST');
	if (!host) return 'SMTP_HOST belum diatur, email dilewati';
	const port = Number(Deno.env.get('SMTP_PORT') ?? '465');
	const user = Deno.env.get('SMTP_USER');
	const transport = nodemailer.createTransport({
		host,
		port,
		secure: port === 465,
		auth: user ? { user, pass: Deno.env.get('SMTP_PASS') } : undefined
	});
	const link = `${appUrl.replace(/\/$/, '')}/admin/foto`;
	await transport.sendMail({
		from: `EduSampah <${Deno.env.get('SMTP_FROM') ?? user}>`,
		to,
		subject: `[EduSampah] ${count} foto bukti Gaslah akan dihapus`,
		text:
			`Halo Admin,\n\n${count} foto bukti pengambilan sampah akan dihapus otomatis karena melewati masa simpan. ` +
			`Penghapusan pertama dijadwalkan ${firstDeleteOn}.\n\nData berat sampah tetap disimpan. ` +
			`Jika ada foto yang perlu disimpan, unduh sebelum tanggal tersebut di:\n${link}\n\nEmail ini dikirim otomatis seminggu sekali.`
	});
	return 'terkirim';
}

Deno.serve(async (req) => {
	const secret = Deno.env.get('CRON_SECRET');
	if (!secret || req.headers.get('x-cron-secret') !== secret) return json({ error: 'Tidak diizinkan' }, 401);

	const db = adminClient();
	const { data: s, error: sErr } = await db.from('settings').select('*').single();
	if (sErr || !s) return json({ error: `Gagal membaca pengaturan: ${sErr?.message}` }, 500);

	const today = jakartaToday();
	const deleteBefore = iso(new Date(today.getTime() - s.photo_retention_days * DAY));
	const warnBefore = iso(new Date(today.getTime() - (s.photo_retention_days - s.photo_warn_days) * DAY));

	// 1. Hapus foto lewat masa simpan.
	const { data: old, error: oErr } = await db
		.from('pickups')
		.select('id, photo_path')
		.not('photo_path', 'is', null)
		.lt('pickup_date', deleteBefore)
		.order('pickup_date')
		.limit(BATCH);
	if (oErr) return json({ error: oErr.message }, 500);

	let deleted = 0;
	if (old.length) {
		const { error: rmErr } = await db.storage.from('bukti-angkut').remove(old.map((r) => r.photo_path as string));
		if (rmErr) return json({ error: `Gagal menghapus file: ${rmErr.message}` }, 500);
		const { error: upErr } = await db
			.from('pickups')
			.update({ photo_path: null, photo_deleted_at: new Date().toISOString() })
			.in('id', old.map((r) => r.id));
		if (upErr) return json({ error: upErr.message }, 500);
		deleted = old.length;
	}

	// 2. Peringatan untuk foto yang akan dihapus dalam masa peringatan.
	const { count, error: cErr } = await db
		.from('pickups')
		.select('id', { count: 'exact', head: true })
		.not('photo_path', 'is', null)
		.lt('pickup_date', warnBefore);
	if (cErr) return json({ error: cErr.message }, 500);

	let email = 'tidak perlu';
	const lastSent = s.last_warn_email_at ? new Date(s.last_warn_email_at).getTime() : 0;
	if ((count ?? 0) > 0 && Date.now() - lastSent >= 7 * DAY) {
		const { data: first } = await db
			.from('pickups')
			.select('pickup_date')
			.not('photo_path', 'is', null)
			.order('pickup_date')
			.limit(1)
			.single();
		const firstDeleteOn = first ? iso(new Date(new Date(`${first.pickup_date}T00:00:00Z`).getTime() + s.photo_retention_days * DAY)) : '-';
		const { data: admins, error: aErr } = await db.rpc('admin_emails');
		if (aErr) return json({ error: aErr.message }, 500);
		const to = (admins as string[]) ?? [];
		if (to.length) {
			try {
				email = await sendWarning(to, count ?? 0, firstDeleteOn, Deno.env.get('APP_URL') ?? '');
			} catch (e) {
				email = `gagal: ${(e as Error).message}`;
			}
			if (email === 'terkirim') await db.from('settings').update({ last_warn_email_at: new Date().toISOString() }).eq('id', true);
		} else {
			email = 'tidak ada admin aktif';
		}
	}

	return json({ deleted, more: old.length === BATCH, expiring: count ?? 0, email });
});
