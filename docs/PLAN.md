# PLAN — EduSampah

Acuan: `docs/SPEC.md` v6. Diperbarui: 2026-12-18. Branch: `supabase`.
Notasi: `SB-x` = Supabase (database, auth, storage, function), `FE-x` = frontend, `OPS-x` = deploy. "Selesai jika" adalah kriteria penerimaan.

Tugas v5 (BE-1…BE-4, FE-1…FE-12, OPS-1…OPS-4) sudah selesai di branch `backend` dan rilis `e5cf70e` di Pi. Daftarnya ada di riwayat git file ini.

## Urutan kerja

```
Fase 5  Fondasi Supabase   SB-1, SB-2, SB-3, FE-13            (C5)
Fase 6  Akun & peran       SB-4, SB-5, FE-14                  (C6)
Fase 7  Gaslah             SB-6, SB-7, FE-15, FE-16, FE-17    (C7)
Fase 8  Admin & retensi    SB-8, FE-18, FE-19
Fase 9  Rilis              OPS-5 … OPS-8                      (C8)
Fase 10 Menu Gaslah        SB-9, FE-20                        (v6.1)
```

Checkpoint:
- **C5**: semua halaman edukasi publik jalan di laptop dengan Supabase lokal dan data seed. Tidak ada lagi import `pocketbase` di halaman publik.
- **C6**: daftar → konfirmasi email → menunggu → disetujui admin → masuk sesuai peran.
- **C7**: petugas mencatat pengambilan + foto di HP, lalu warga melihatnya di dashboard.
- **C8**: live di domain bawaan Vercel + Supabase cloud. Domain sendiri dan penghentian Pi menyusul atas keputusan user.

---

## Supabase (`supabase/`)

### SB-1 · Kerangka ✔
- [x] `npx supabase init` (CLI 3.7.0, config `supabase/config.jsonc`); `supabase` CLI sebagai devDependency di root (`package.json` root minimal)
- [x] `config.jsonc`: signup aktif, email confirm aktif, password ≥ 8 huruf+angka, `site_url` `localhost:5173`, redirect `/**`, analytics lokal mati
- [x] `.gitignore`: `supabase/.temp/`, `.env*`
- Selesai jika: `npx supabase start` jalan dan Studio terbuka di `:54323`.

### SB-2 · Skema konten edukasi + RLS ✔
- [x] Tabel `articles`, `methods`, `guides`, `quizzes`, `quiz_questions`, `challenges` (SPEC §4.1), domain `category`/`difficulty`, trigger `updated_at` (`20261218100100_content.sql`)
- [x] Trigger `set_slug()` (unik, `-2`, `-3`)
- [x] Tabel `profiles` dasar + fungsi `app_role()` (`20261218100000_base.sql`); RLS: publik baca `published`, admin tulis; grant eksplisit
- [x] Bucket `konten` (publik, 2 MB, jpg/png/webp), policy tulis admin
- [x] `scripts/check-labels.mjs` (membaca `frontend/src/lib/labels.json`); `npm test` di root
- Selesai jika: test pgTAP konten lulus (anon hanya `published`, anon tidak bisa menulis, slug). ✔ `supabase/tests/content.test.sql` 19/19

### SB-3 · Seed konten ✔
- [x] Konversi `backend/migrations/data/seed/*.json` → migrasi SQL yang mengisi hanya jika tabel kosong (`methods.guide_slug` → `guide_id`)
- Selesai jika: jumlah seed 5/8/4/4/3 dan relasi panduan pada metode terisi.

### SB-4 · Profil & peran ✔
- [x] Tabel `profiles` (SPEC §4.2), trigger `on auth.users insert` (metadata user hanya untuk nama/WA/alamat; peran dari `app_metadata`)
- [x] Grant update per kolom (`name`, `phone`, `address`); RLS profil
- [x] RPC `admin_update_user(id, changes jsonb)`, `admin_list_users(role)` (profil sendiri dibaca langsung dari tabel)
- Selesai jika: pgTAP: signup dengan `role=admin` di metadata tetap `warga/menunggu`; warga tidak bisa mengubah `role`; user nonaktif kehilangan akses.

### SB-5 · Edge Function `admin-users` ✔
- [x] Aksi `invite` (undangan ulang ke email yang belum dikonfirmasi = kirim ulang); cek pemanggil admin aktif lewat `app_role()`; peran diatur di profil oleh service role setelah undangan (`inviteUserByEmail` tidak bisa mengisi `app_metadata`)
- Selesai jika: undangan lokal terkirim ke Inbucket/Mailpit (`:54324`), dan user undangan langsung `aktif` dengan peran yang benar; non-admin ditolak 403.

### SB-6 · Skema Gaslah + RLS ✔
- [x] Tabel `rts` (RT + jadwal), `pickups`, `settings` (SPEC §4.3); kolom `rt_id`, `pickup_order`, `pickup_eta` di `profiles`
- [x] `unique (rt, rw, kelurahan)`, `unique (household_id, pickup_date)`, foto wajib saat insert jika `diambil`
- [x] RLS sesuai SPEC §4.5 (petugas hanya warga aktif di RT-nya; ubah hanya hari yang sama)
- [x] Bucket `bukti-angkut` (privat, 1 MB, webp/jpeg) + policy path `<household_id>/...`
- Selesai jika: pgTAP Gaslah lulus untuk keempat peran (anon, warga, petugas, admin).

### SB-7 · RPC Gaslah + data demo ✔
- [x] `public_rts()`, `my_gaslah()`, `today_route()`, `pickup_stats(p_from, p_to, p_bucket)` (zona `Asia/Jakarta`)
- [x] `admin_update_user()` (peran, status, RT, urutan, estimasi jam, aktifkan kembali yang ditolak), `admin_fill_eta(rt_id)`, `admin_overview()`, `route_for(date)` (pengganti `today_route()`)
- [x] `seed.sql` lokal: 1 admin, 2 petugas, 3 RT, 8 warga (1 menunggu, 1 ditolak), estimasi jam jemput, pengambilan 2 bulan
- Selesai jika: `pickup_stats` cocok dengan penjumlahan manual di test; warga hanya mendapat angka rumahnya.

### SB-8 · Retensi foto ✔
- [x] `photos_expiring()`; Edge Function `cleanup-photos` (hapus lewat Storage API, isi `photo_deleted_at`, maksimal 500 per jalan)
- [x] Email peringatan mingguan ke admin aktif (library SMTP Deno, sudah disetujui)
- [x] `pg_cron` + `pg_net` harian 02.00 WIB dengan `CRON_SECRET`
- Selesai jika: lokal, foto dengan tanggal lewat retensi terhapus dari storage dan barisnya tetap ada; foto dalam masa peringatan muncul di `photos_expiring()`; email masuk ke Mailpit.

---

## Frontend (`frontend/`)

### FE-13 · Klien Supabase untuk halaman publik
- [x] Pindah `backend/labels.json` → `frontend/src/lib/labels.json` (perbarui `labels.ts`, `vite.config.ts`)
- [x] Ganti `pocketbase` dengan `@supabase/supabase-js`; `#lib/supabase.ts` + helper URL gambar bucket `konten`
- [x] Port `+page.ts` beranda, materi, pengolahan, panduan, kuis, tantangan (filter kategori, pencarian, paginasi)
- [x] `vercel.json` (SPA fallback, header keamanan, cache `/_app/immutable/`)
- Selesai jika: C5; `npm run check` bersih.

### FE-14 · Akun
- [x] `/masuk`, `/daftar`, `/lupa-password`, `/akun/password`, `/akun`, `/akun/menunggu`
- [x] `#lib/auth.ts`: sesi, profil, redirect per peran; guard `+layout.ts` per grup
- [x] Validasi nomor WA (normalisasi ke `62…`), pesan error berbahasa Indonesia
- Selesai jika: C6.

### FE-15 · Petugas
- [x] `/petugas` (RT hari ini, rumah urut estimasi jam jemput, status per rumah, tombol WA), `/petugas/catat/[rumah]` (4 input kg, kamera, "Tidak ada sampah"), `/petugas/jadwal`, `/petugas/ringkasan`
- [x] `#lib/image.ts`: kompres sesuai SPEC §4.6 (foto bukti 1024 px, ≤ 60 KB)
- Selesai jika: catat satu rumah dari HP (viewport 360 px) tanpa scroll horizontal; foto tersimpan di `bukti-angkut`.

### FE-16 · Warga
- [x] `/warga`: jadwal RT, estimasi jam jemput, status hari ini, petugas + tombol WA, total per kategori dengan filter 1 minggu / 1 bulan / 1 tahun, grafik batang bertumpuk (SVG, tanpa library)
- [x] `/warga/riwayat`: daftar + foto (signed URL)
- Selesai jika: C7.

### FE-17 · Komponen dashboard bersama
- [x] `StatCards` (kg per kategori), `StackedBars` (SVG + tabel angka untuk aksesibilitas), `PeriodFilter`
- Dipakai oleh warga, petugas, dan admin.

### FE-18 · Admin Gaslah
- [x] `/admin` ringkasan (SPEC §3.3 butir 1) + banner peringatan foto yang akan dihapus
- [x] `/admin/rt[/id]` (RT, hari, jam, petugas; rumah dengan urutan dan estimasi jam jemput, tombol "Isi otomatis")
- [x] `/admin/foto` (daftar foto yang akan dihapus, unduh, pengaturan masa simpan)
- [x] `/admin/petugas`, `/admin/warga` (undang, verifikasi, tolak, aktifkan kembali, pindah RT, nonaktifkan), `/admin/akun`
- [x] `/admin/pengambilan` (filter tanggal/petugas/RT, lihat foto, koreksi)

### FE-19 · Admin konten (port dari `/dashboard`)
- [x] `sections` di `#lib/admin.ts` dipetakan ke tabel Supabase; editor generik tetap
- [x] Upload gambar ke bucket `konten`; editor langkah panduan
- [x] Hapus `/dashboard`, `/login`, `pb.ts`, dependency `pocketbase`

---

### SB-9 · Pilah dan ringkasan Gaslah (SPEC §3.6) ✔
- [x] Migrasi `20261219100000_gaslah_pilah.sql`: `pickups.campur_kg`, kolom jadwal setor di `settings`, `pickup_stats` + `route_for` ikut menghitung campur
- [x] `habit_of()`, `household_habits()` (invoker), `gaslah_public()` (definer, tanpa identitas, anon boleh)
- [x] pgTAP `gaslah_pilah.test.sql` (18 tes); seed: rumah rutin/kadang/belum, setor Sabtu 08.00
- Selesai jika: anon tidak melihat nama; petugas hanya RT-nya; kebiasaan 4 minggu dihitung benar

### FE-20 · Menu Gaslah (SPEC §3.6) ✔
- [x] `/gaslah` (ringkasan, ilustrasi desa `VillageMap`/`VillagePanel`, `WeekBars`, persentase per RW/RT; rumah perlu didampingi + laporan WA untuk admin/petugas), `/gaslah/jadwal`, `/gaslah/warga`
- [x] Kategori `campur` di `KATEGORI` (form catat, grafik, kartu, riwayat); form jadwal setor di `/admin/rt`; teks privasi di `/tentang`
- [x] Dicek di lebar HP (390 px) dan desktop
- Selesai jika: tampilan mengikuti presentasi hlm. 21–27 dan tetap rapi di HP

## Rilis

### OPS-5 · Supabase cloud
- [ ] Langkah lengkap: `docs/DEPLOY.md`. Project region Singapore; `supabase link`; `db push`; `functions deploy admin-users cleanup-photos`; secrets; `pg_cron`
- [ ] Auth: site URL, redirect URL, template email bahasa Indonesia (sudah ada di `supabase/templates/`, salin ke dashboard)
- [ ] SMTP Gmail (akun khusus + App Password) sampai domain sendiri ada
- [ ] Admin pertama (SPEC §9 langkah 4)

### OPS-6 · Vercel
- [ ] Import repo, root `frontend`, env `PUBLIC_SUPABASE_URL` / `PUBLIC_SUPABASE_ANON_KEY`
- [ ] Preview deploy berjalan dengan project Supabase cloud

### OPS-7 · Verifikasi live
- [ ] Uji dari HP di URL `*.vercel.app`: daftar, verifikasi, catat + foto, dashboard warga
- [x] Domain `edusampah.zipzip.my.id`: CNAME Cloudflare (DNS only) ke Vercel, `site_url` + redirect Supabase, `APP_URL` (SMTP tetap Gmail)
- [x] Hentikan stack di Pi (disetujui user 2026-12-18): `docker compose down` di `~/docker/edusampah`; data `/mnt/ssd/edusampah/pb_data` dan image `e5cf70e` masih disimpan

### OPS-8 · Bersih-bersih
- [x] Hapus `backend/`, `deploy/`, `frontend/Dockerfile`, `frontend/nginx/`; perbarui `Makefile` dan `CLAUDE.md` (kode v5 di tag `v5-pocketbase`)

---

## Risiko

| Risiko | Mitigasi |
|---|---|
| Storage 1 GB penuh oleh foto | Kompres ≤ 60 KB (±20.000 foto); retensi foto (default 365 hari) dengan peringatan ke admin; pantau di dashboard Supabase |
| Project Supabase dijeda (7 hari tanpa aktivitas) | Pencatatan harian menjaga project aktif; jika dijeda, restore dari dashboard |
| Tidak ada backup otomatis di free tier | Ekspor `db dump` bulanan oleh admin |
| Email undangan/konfirmasi tidak terkirim atau masuk spam | Gmail SMTP sementara; pindah ke penyedia dengan domain sendiri setelah domain ada |
| Kebocoran data pribadi warga (alamat, WA) | RLS + test pgTAP per peran; service key hanya di Edge Function |
| Konten contoh kurang akurat | Ditinjau admin sebelum rilis publik |
| Sinyal lemah saat petugas mencatat | Foto dikecilkan sebelum unggah; form tidak hilang jika unggah gagal (bisa dicoba ulang) |
