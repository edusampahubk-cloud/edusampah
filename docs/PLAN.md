# PLAN — EduSampah

Acuan: `docs/SPEC.md` v5. Diperbarui: 2026-12-04.
Notasi: `BE-x` = backend, `FE-x` = frontend, `OPS-x` = deploy. "Selesai jika" adalah kriteria penerimaan.

Perubahan v5: semua tugas direktori inovasi, peta, import CSV, akun operator, dan data PTS/kecamatan dihapus (kode lama ada di riwayat git, commit `0941792` dan `01b5df6`). Diganti bagian edukasi "Contoh Pengolahan Sampah" (koleksi `methods`) dengan eco-enzyme sebagai sorotan.

## Urutan kerja

```
Fase 0  Kerangka        BE-1, FE-1                        ✔
Fase 1  Data & aturan   BE-2, BE-3, FE-2                  ✔
Fase 2  Publik          FE-3 … FE-8                       ✔ (C2)
Fase 3  Dashboard       FE-9 … FE-11                      ✔ (C3)
Fase 4  Deploy          BE-4, FE-12, OPS-1 … OPS-4
```

Checkpoint:
- **C2** setelah Fase 2: semua halaman publik jalan di laptop dengan data seed.
- **C3** setelah Fase 3: admin bisa login dan mengelola semua konten.
- **C4** setelah Fase 4: live di `edusampah.zipzip.my.id`.

---

## Backend (`backend/`)

### BE-1 · Kerangka PocketBase ✔
- [x] Modul `edusampah`, PocketBase v0.40, `migratecmd` (Automigrate hanya saat `go run`), `GET /api/edusampah/health`, `.gitignore`

### BE-2 · Koleksi & seed ✔
- [x] Koleksi `users` (+`active`), `articles`, `methods`, `guides`, `quizzes`, `quiz_questions`, `challenges`; index `slug` unik; batas file gambar 2 MB
- [x] `labels.json` (`category`, `difficulty`)
- [x] Seed: 5 artikel, 8 contoh pengolahan (termasuk eco-enzyme), 4 panduan, 4 kuis (termasuk "Mengenal Eco-Enzyme"), 3 tantangan; hanya jika koleksi kosong

### BE-3 · Aturan akses & hook ✔
- [x] Publik hanya melihat `published = true`; tulis hanya admin aktif; tidak ada pendaftaran publik
- [x] Auth rule `active = true`; setiap rule memeriksa `@request.auth.active`
- [x] Hook slug otomatis (unik, `-2`, `-3`)
- [x] `hooks_test.go` lulus

### BE-4 · Dockerfile backend ✔
- [x] Multi-stage, cross-compile arm64 → `distroless/static:nonroot`; image 26 MB

---

## Frontend (`frontend/`)

### FE-1 · Kerangka SvelteKit 3 ✔
### FE-2 · Layout & desain ✔
### FE-3 · Beranda ✔ — 4 jenis sampah, sorotan eco-enzyme, contoh pengolahan, materi terbaru
### FE-4 · Materi ✔
### FE-5 · Contoh pengolahan ✔ — `/pengolahan`, `/pengolahan/[slug]`
### FE-6 · Panduan ✔
### FE-7 · Kuis ✔
### FE-8 · Tantangan + Tentang ✔

### FE-9 · Login & guard dashboard
- [x] `/login`: `pb.collection('users').authWithPassword`, pesan error berbahasa Indonesia
- [x] Layout `/dashboard`: redirect ke `/login` jika belum login; menu; tombol keluar

### FE-10 · CRUD konten
- [x] Materi (editor rich text), contoh pengolahan (daftar bahan/hasil/manfaat, pilih panduan), panduan (editor langkah + gambar), kuis (editor soal, urutan), tantangan (tugas harian)
- [x] Upload gambar: resize di browser ke lebar maksimum 1600 px webp sebelum unggah
- [x] Tombol terbit/sembunyikan

### FE-11 · Akun admin
- [x] Buat (email, nama, password awal), nonaktifkan, reset password

### FE-12 · Dockerfile frontend + nginx
- [x] `nginx/default.conf` (proxy `/api/`, blok `/_/`, SPA fallback, cache aset, header keamanan)
- [x] Multi-stage `node` → `nginxinc/nginx-unprivileged:alpine`, context root repo

---

## Deploy (`deploy/`, `Makefile`)

### OPS-1 · Compose & Makefile ✔
- [x] `deploy/docker-compose.yml` sesuai SPEC §9; `Makefile`: `dev`, `test`, `build`, `ship`, `deploy`, `local`
- [x] Uji lokal compose dengan image amd64 (trace ujung ke ujung: publik, kuis, tantangan, admin, upload, nonaktif, `/_/` 404)

### OPS-2 · Persiapan Pi (sekali) ✔
- [x] `/mnt/ssd/edusampah/pb_data` milik 65532; `~/docker/edusampah/`; port 8092 dan 8093 masih kosong

### OPS-3 · Rilis pertama
- [x] `make build ship deploy` (rilis `e5cf70e`)
- [x] Backup harian 03:00, simpan 7 (migrasi `3_settings.go`, bersama trusted proxy `CF-Connecting-IP` dan rate limit)
- [ ] Superuser + admin pertama lewat SSH tunnel `/_/` (kredensial dipilih pemilik)
- [ ] Cloudflare Public Hostname `edusampah.zipzip.my.id` → `HTTP` → `localhost:8092`

### OPS-4 · Verifikasi live
- [x] Di Pi: `/_/` 404 lewat web; RAM backend 28 MB, web 18 MB; rollback ke tag lama dan kembali lancar
- [ ] HTTPS dari HP setelah hostname Cloudflare aktif
- Catatan: Pi boot dengan `cgroup_disable=memory`, jadi `mem_limit` di compose tidak berlaku. Mengaktifkannya butuh ubah `/boot/firmware/cmdline.txt` + reboot (memengaruhi semua layanan di Pi), jadi tidak dilakukan.

---

## Risiko

| Risiko | Mitigasi |
|---|---|
| Konten contoh kurang akurat (takaran, klaim keamanan) | Ditinjau admin sebelum rilis publik |
| Kartu SD rusak | Data dan backup di SSD; salin backup ke luar Pi |
