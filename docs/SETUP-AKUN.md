# Akun & konfigurasi layanan

Panduan membuat akun yang dibutuhkan EduSampah v6. Semuanya gratis. Simpan password dan kunci di password manager, **jangan** di repo atau di chat.

Urutan: 1 → 2 → 3 → 4. Langkah 1 dan 2 boleh dikerjakan sekarang. Langkah 3 dan 4 baru dipakai saat rilis (OPS-5, OPS-6).

## 1. Akun Gmail khusus EduSampah (untuk kirim email)

Supabase butuh SMTP agar email konfirmasi, undangan, reset password, dan peringatan retensi foto bisa terkirim ke semua alamat. Selama domain sendiri belum ada, kita pakai Gmail.

1. Buat akun Gmail baru, misalnya `edusampah.noreply@gmail.com`. Jangan pakai Gmail pribadi, karena password aplikasinya akan disimpan di Supabase.
2. Aktifkan **Verifikasi 2 Langkah**: <https://myaccount.google.com/signinoptions/twosv>. App Password tidak bisa dibuat tanpa ini.
3. Buat **App Password**: <https://myaccount.google.com/apppasswords>, beri nama `Supabase EduSampah`. Google menampilkan 16 huruf (misalnya `abcd efgh ijkl mnop`). Salin **tanpa spasi**. Kode ini hanya ditampilkan sekali.

Nilai yang nanti dipakai:

| Isian | Nilai |
|---|---|
| Host | `smtp.gmail.com` |
| Port | `465` |
| Username | alamat Gmail tadi |
| Password | App Password 16 huruf (tanpa spasi) |
| Sender email | alamat Gmail tadi (harus sama dengan username) |
| Sender name | `EduSampah` |

Batas Gmail sekitar 500 email per hari, cukup untuk skala RT/RW. Setelah punya domain sendiri, ganti ke Resend atau Brevo.

## 2. GitHub (untuk Vercel)

Vercel men-deploy otomatis dari repo GitHub. Repo ini belum punya remote.

1. Buat repo **private** baru di <https://github.com/new>, misalnya `edu-sampah`, tanpa README.
2. Beri tahu Claude nama repo-nya. Claude akan menambahkan remote dan push branch-nya (atas persetujuanmu).

## 3. Supabase

1. Daftar di <https://supabase.com/dashboard> → **Continue with GitHub**.
2. **New organization** → plan **Free**.
3. **New project**:
   - Name: `edusampah`
   - Database password: klik **Generate**, lalu simpan di password manager
   - Region: **Southeast Asia (Singapore)**
4. Setelah project jadi, catat dari **Project Settings → API Keys** dan **Project Settings → General**:
   - **Project URL** (`https://<ref>.supabase.co`)
   - **Project ref** (bagian `<ref>` di URL)
   - **Publishable key** (`sb_publishable_…`, aman untuk frontend)
   - **Secret key** (`sb_secret_…`): **jangan dibagikan**. Kunci ini hanya dipakai oleh Edge Function dan sudah otomatis tersedia di sana, jadi tidak perlu disalin ke mana pun.
5. SMTP: **Authentication → Emails → SMTP Settings** → aktifkan **Enable custom SMTP**, lalu isi tabel di langkah 1.
6. Batas kirim email: **Authentication → Rate Limits** → "Rate limit for sending emails" ubah menjadi `100` per jam.
7. Hubungkan dari laptop (Claude yang menjalankan, kamu cukup login sekali):
   ```bash
   npx supabase login                       # buka browser, setujui
   npx supabase link --project-ref <ref>    # minta database password dari langkah 3
   ```
8. Secret untuk Edge Function (diisi saat OPS-5):
   ```bash
   npx supabase secrets set SMTP_HOST=smtp.gmail.com SMTP_PORT=465 \
     SMTP_USER=<gmail> SMTP_PASS=<app-password> CRON_SECRET=$(openssl rand -hex 32)
   ```

## 4. Vercel

1. Daftar di <https://vercel.com/signup> → plan **Hobby** → **Continue with GitHub**.
2. **Add New → Project** → pilih repo `edu-sampah` (izinkan akses Vercel ke repo itu).
3. Konfigurasi:
   - Root Directory: `frontend`
   - Framework Preset: SvelteKit (terdeteksi otomatis)
   - Build Command: `npm run build`, Output Directory: `build`
   - Environment Variables:
     - `PUBLIC_SUPABASE_URL` = Project URL dari langkah 3
     - `PUBLIC_SUPABASE_ANON_KEY` = Publishable key dari langkah 3
4. **Deploy**. URL-nya `https://<nama-project>.vercel.app`.
5. Kembali ke Supabase → **Authentication → URL Configuration**:
   - Site URL: `https://<nama-project>.vercel.app`
   - Redirect URLs: `https://<nama-project>.vercel.app/**`

## Nanti, setelah domain dipilih

1. Vercel → Project → **Settings → Domains** → tambahkan domain, lalu ikuti record DNS yang diminta. Jika DNS di Cloudflare, pilih **DNS only** (awan abu-abu).
2. Supabase → **Authentication → URL Configuration**: ganti Site URL dan Redirect URLs ke domain baru.
3. Opsional: pindah SMTP ke Resend (<https://resend.com>, 3.000 email/bulan) dengan domain sendiri, supaya email dikirim dari `noreply@<domain>`.
