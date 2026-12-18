# Deploy EduSampah v6 (Supabase + Vercel)

Checklist rilis pertama (PLAN OPS-5 … OPS-7). Cara membuat akun Gmail, Supabase, dan Vercel ada di [`SETUP-AKUN.md`](SETUP-AKUN.md).

> **Penting:** Supabase CLI 3.x menarget DB **lokal** secara default. Perintah ke cloud butuh `--remote` (atau `--project-ref`) dan `--yes`.

Project saat ini: ref `ezwymuzwzfjyekktsocd` (region ap-southeast-1, Singapura), situs `https://edusampah.zipzip.my.id` (CNAME `edusampah` di Cloudflare → Vercel, **DNS only**; cadangan `https://edusampah.vercel.app`). Site URL Supabase dan secret `APP_URL` memakai domain ini.

Ganti `<ref>` dengan project ref Supabase (kode di URL `supabase.com/dashboard/project/<ref>`) dan `<app>` dengan nama project Vercel (`https://<app>.vercel.app`).

> **Jangan pernah** menempel kata sandi, App Password Gmail, atau secret/service key ke chat, repo, atau frontend. Key yang boleh dipakai di frontend hanya **publishable key** (`sb_publishable_…`).

---

## Status

- [x] Kode v6 di-merge ke `main` (2026-12-18). Kode v5 (Go + PocketBase) tersimpan di tag `v5-pocketbase`.
- [x] 1 login CLI, 2 migrasi (`db push`), 3 Edge Functions + secret (kecuali `SMTP_USER`/`SMTP_PASS`/`SMTP_FROM`), 4 Vault + cron, 5 Site URL/redirect/password, 6 Vercel root `frontend` + env
- [x] 5 SMTP Gmail (`edusampah.ubk@gmail.com`) + template email; secret `SMTP_USER`/`SMTP_PASS`/`SMTP_FROM`
- [x] 7 admin pertama (undangan ke `edusampah.ubk@gmail.com`)
- [ ] 8 verifikasi live
- [ ] Situs lama di Raspberry Pi dihentikan (hanya atas persetujuan user, setelah versi Vercel terverifikasi)

---

## 1. Login Supabase CLI (user)

Jalankan sendiri di terminal (atau `! npx supabase login` di Claude Code). Browser akan terbuka untuk login.

```bash
npx supabase login
npx supabase link --project-ref <ref>      # minta password database project
```

## 2. Migrasi database

Integrasi GitHub Supabase menjalankan migrasi otomatis setiap ada push ke `main`. Cek hasilnya:

```bash
npx supabase migration list --remote       # kolom Remote harus terisi untuk semua migrasi
```

Jika ada migrasi yang belum masuk:

```bash
npx supabase db push --remote --yes
```

Setelah itu, project cloud berisi tabel, RLS, bucket `konten` dan `bukti-angkut`, serta konten edukasi awal. `supabase/seed.sql` (akun demo) **tidak** ikut ke cloud.

## 3. Edge Functions dan secret

```bash
npx supabase functions deploy admin-users cleanup-photos --project-ref <ref> --yes
```

Buat string acak untuk `CRON_SECRET`, lalu pasang secret yang tidak rahasia lewat CLI:

```bash
CRON=$(openssl rand -hex 32); echo "$CRON"          # catat untuk langkah 4
npx supabase secrets set --project-ref <ref> --yes CRON_SECRET="$CRON" APP_URL=https://<app>.vercel.app \
  SMTP_HOST=smtp.gmail.com SMTP_PORT=465 SMTP_USER=<gmail-khusus>@gmail.com SMTP_FROM=<gmail-khusus>@gmail.com
```

**SMTP_PASS** (App Password Gmail) diisi sendiri oleh user di Dashboard → Edge Functions → Secrets, atau dengan `npx supabase secrets set SMTP_PASS=...` di terminal sendiri.

`SUPABASE_URL` dan service key sudah tersedia otomatis di Edge Function; tidak perlu diisi.

## 4. Jadwal hapus foto (pg_cron + Vault)

Dashboard → SQL Editor, jalankan sekali (pakai `CRON_SECRET` yang sama dengan langkah 3):

```sql
select vault.create_secret('https://<ref>.supabase.co', 'project_url');
select vault.create_secret('<CRON_SECRET>', 'cron_secret');
```

Job `gaslah-cleanup-photos` berjalan setiap hari pukul 02.00 WIB. Selama dua secret itu belum ada, job tidak mengirim apa-apa. Cek riwayatnya:

```sql
select status, return_message, start_time from cron.job_run_details order by start_time desc limit 5;
```

## 5. Auth (Dashboard → Authentication)

Site URL, Redirect URLs, dan aturan password ada di blok `remotes.production` di `supabase/config.jsonc`. Cek dulu dengan `npx supabase config diff --yes`, lalu terapkan dengan `npx supabase config push --yes`. Template email baru bisa di-push **setelah SMTP sendiri aktif** (free tier menolak perubahan template pada SMTP bawaan).


- **URL Configuration**
  - Site URL: `https://<app>.vercel.app`
  - Redirect URLs: `https://<app>.vercel.app/**`, ditambah `https://*-<akun-vercel>.vercel.app/**` jika preview deploy juga dipakai
- **Sign In / Providers → Email:** Confirm email aktif; password minimal 8 karakter, huruf + angka
- **Emails → SMTP Settings:** isi sesuai tabel di `SETUP-AKUN.md` (host `smtp.gmail.com`, port 465, App Password)
- **Emails → Templates:** salin subjek dan isi dari `supabase/templates/`:

  | Template | Subjek | File |
  |---|---|---|
  | Confirm signup | Konfirmasi email EduSampah | `confirmation.html` |
  | Invite user | Undangan akun EduSampah | `invite.html` |
  | Reset password | Atur ulang kata sandi EduSampah | `recovery.html` |
  | Change email | Konfirmasi email baru EduSampah | `email_change.html` |

- **Rate Limits:** email per jam = 100 (batas Gmail aman)

## 6. Vercel (user)

Project → Settings:

- **Build & Deployment:** Root Directory `frontend`. Framework, build command, dan output sudah diatur di `frontend/vercel.json`.
- **Environment Variables** (Production dan Preview):

  | Nama | Nilai |
  |---|---|
  | `PUBLIC_SUPABASE_URL` | `https://<ref>.supabase.co` |
  | `PUBLIC_SUPABASE_ANON_KEY` | publishable key `sb_publishable_…` (Supabase → Project Settings → API Keys) |

- Deployments → **Redeploy** commit terbaru `main`. Build sebelum env diisi akan gagal; itu normal.

## 7. Admin pertama

`/daftar` butuh minimal satu RT, sedangkan RT dibuat oleh admin. Karena itu admin pertama dibuat lewat undangan. Secret key hanya dipakai di terminal, tidak disimpan dan tidak ditampilkan:

```bash
R=<ref>; SK=$(npx supabase projects api-keys --project-ref $R --reveal --yes -o json | grep -oE 'sb_secret_[A-Za-z0-9_-]+' | head -1)
curl -X POST "https://$R.supabase.co/auth/v1/invite?redirect_to=https%3A%2F%2F<app>.vercel.app%2Fakun%2Fpassword" \
  -H "apikey: $SK" -H "Content-Type: application/json" -d '{"email":"<email-admin>","data":{"name":"Admin EduSampah"}}'; unset SK
npx supabase db query --remote --yes "update public.profiles set role='admin', status='aktif', rt_id=null where id=(select id from auth.users where email='<email-admin>')"
```

Penerima membuat kata sandi dari email undangan, lalu masuk di `/masuk` dan diarahkan ke `/admin`. Admin berikutnya cukup diundang dari **Admin → Akun admin**.

Status: admin pertama `edusampah.ubk@gmail.com` diundang 2026-12-18. Jika tautan undangan sudah tidak berlaku, kirim email atur ulang kata sandi dari `/lupa-password` (undangan ulang ditolak untuk email yang sudah ada).

Tautan di semua email Auth mengarah ke `/akun/konfirmasi?token_hash=…&type=…` (template di `supabase/templates/`). Setelah mengubah template, jalankan `npx supabase config push --yes`.

## 8. Verifikasi live (dari HP)

- [ ] Halaman publik terbuka: beranda, materi, pengolahan, panduan, kuis, tantangan
- [ ] Admin: tambah RT (hari, jam, petugas), undang petugas, dan email undangan masuk
- [ ] Warga mendaftar di `/daftar`, konfirmasi email, lalu admin menyetujui di **Admin → Warga**
- [ ] Admin → RT: **Isi otomatis** estimasi jam
- [ ] Petugas: rute hari ini, catat berat + foto dari kamera HP, simpan
- [ ] Warga: dashboard (jadwal, estimasi jam, tombol WA petugas, total kg, filter minggu/bulan/tahun) dan riwayat dengan foto
- [ ] Lupa password: email reset masuk dan tautan membuka `/akun/password`
- [ ] Admin meninjau konten edukasi awal, terutama takaran, waktu fermentasi, dan catatan keamanan eco-enzyme
- [ ] Uji cron sekali (opsional): Dashboard → Edge Functions → `cleanup-photos` → Logs setelah pukul 02.00 WIB

---

## Catatan free tier

- **Keep-alive:** `.github/workflows/keep-alive.yml` mengirim satu request ke Supabase setiap 3 hari supaya project tidak dijeda, dan mengaktifkan ulang dirinya sendiri supaya tidak dimatikan GitHub setelah 60 hari. Jika workflow merah, kemungkinan project sudah dijeda: buka dashboard Supabase lalu klik **Restore**. Kalau project Supabase diganti, perbarui URL dan publishable key di file itu.

- **Supabase:** project dijeda setelah 7 hari tanpa aktivitas (restore dari dashboard); tanpa backup otomatis. Ekspor bulanan:

  ```bash
  npx supabase db dump --linked -f backup-$(date +%F).sql          # skema
  npx supabase db dump --linked --data-only -f data-$(date +%F).sql
  ```

  File dump berisi data pribadi warga: simpan di tempat aman, jangan di-commit.
- **Storage 1 GB:** foto bukti ±30–60 KB; retensi standar 365 hari (ubah di **Admin → Retensi foto**).
- **Vercel Hobby:** hanya untuk penggunaan non-komersial.

## Nanti, setelah domain dipilih

1. Vercel → Domains: tambah domain dan atur DNS sesuai petunjuk.
2. Supabase Auth: ganti Site URL dan Redirect URLs ke domain baru.
3. `npx supabase secrets set APP_URL=https://<domain>`
4. SMTP: pindah dari Gmail ke penyedia email dengan domain sendiri.
