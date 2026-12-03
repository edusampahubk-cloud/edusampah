# PLAN — EduSampah

Acuan: `docs/SPEC.md` v4. Tanggal: 2026-12-04.
Notasi: `BE-x` = backend, `FE-x` = frontend, `OPS-x` = deploy. "Butuh" adalah dependensi. "Selesai jika" adalah kriteria penerimaan.

## Urutan kerja

```
Fase 0  Kerangka        BE-1 ─┬─ FE-1
                              │
Fase 1  Data & aturan   BE-2 ─ BE-3 ─ BE-4 ─ BE-5        FE-2 (layout, desain)
                                                          │
Fase 2  Publik          FE-3 … FE-9 (butuh BE-2, BE-4)
Fase 3  Dashboard       FE-10 … FE-14 (butuh BE-3, BE-5)
Fase 4  Konten          BE-6 (seed konten) ─ BE-7 (inovasi contoh dev)
Fase 5  Deploy          OPS-1 ─ OPS-2 ─ OPS-3 ─ OPS-4
```

Checkpoint (berhenti dan review bersama):
- **C1** setelah Fase 1: koleksi, aturan akses, dan import CSV lulus test.
- **C2** setelah Fase 2: semua halaman publik jalan di laptop dengan data seed.
- **C3** setelah Fase 3: alur operator → review admin → terbit berjalan end-to-end.
- **C4** setelah Fase 5: live di `edusampah.zipzip.my.id`.

Waktu yang tersedia: batas pengisian form 10 Desember 2026, pengumuman pemenang 16 Desember 2026. Target: Fase 0–2 dan import CSV siap sebelum 10 Desember. Dashboard dan badge pemenang siap sebelum 16 Desember.

---

## Backend (`backend/`)

### BE-1 · Kerangka PocketBase
- [x] `go mod init edusampah`, pin versi PocketBase terbaru yang stabil
- [x] `main.go`: `pocketbase.New()`, aktifkan `migratecmd` (Go migrations, `Automigrate` hanya saat dev)
- [x] Route `GET /api/edusampah/health` → `{"ok":true}`
- [x] `.gitignore` root: `pb_data/`, `node_modules/`, `build/`, `*.csv` kecuali `backend/testdata/`
- Selesai jika: `go run . serve --http=127.0.0.1:8095 --dir=./pb_data` jalan dan health mengembalikan 200.

### BE-2 · Koleksi & data referensi (butuh BE-1)
- [x] Migration koleksi: `users` (field `name`, `role`, `institution`, `active`), `institutions`, `articles`, `guides`, `quizzes`, `quiz_questions`, `challenges`, `innovations`. Semua field sesuai SPEC §4.
- [x] `labels.json`: kode → label untuk `types`, `aspects`, `stakeholders`, `regency`, kategori artikel. Teks label persis sama dengan opsi Google Form.
- [ ] `migrations/data/pts.json` (87 PTS) dan migration seed `institutions`
- [x] `migrations/data/kecamatan.json` (56 kecamatan, `{name, regency, lat, lng}`). Titik diambil sekali dari Nominatim lalu dicek manual.
- [x] Index unik `innovations(lower(title), institution, district)` dan index `slug` unik di semua koleksi konten
- [x] Batas file: `photos` maksimum 6 file, 2 MB, mime jpg/png/webp. `cover` dan `step_images` maksimum 2 MB.
- Selesai jika: DB baru → migrate → 87 institutions dan semua koleksi ada; `go test` memeriksa jumlah PTS dan kecamatan.

### BE-3 · Aturan akses & hook (butuh BE-2)
- [x] API rules sesuai SPEC §4 (publik: `published = true` atau `status = "terbit"`; operator: `institution = @request.auth.institution`; admin: `@request.auth.role = "admin"`)
- [x] Hook create/update `innovations` oleh operator: paksa `status = "menunggu"` dan `institution = auth.institution`; abaikan `featured`, `award`, `review_note`; isi `source = "dashboard"`
- [x] Hook: buat `slug` otomatis dari `title` (unik, tambah akhiran `-2`, `-3` jika bentrok) untuk semua koleksi konten
- [x] Hook auth: tolak login jika `active = false`
- [x] Operator tidak bisa menghapus inovasi berstatus `terbit`
- [x] `hooks_test.go` (`tests.NewTestApp`): operator A tidak bisa membaca atau mengubah draf PT B; status dipaksa `menunggu`; `award` dari operator diabaikan; user nonaktif gagal login; publik tidak melihat `menunggu`
- Selesai jika: semua test lulus.

### BE-4 · Endpoint statistik & peta (butuh BE-2)
- [x] `GET /api/edusampah/stats` → jumlah inovasi terbit, PTS, kecamatan, total KK, total selisih volume (kg/minggu). Hanya menghitung `terbit`. Cache di memori 5 menit.
- [x] `GET /api/edusampah/map` → array `{slug, title, institution, district, lat, lng, award}`. Jika `lat/lng` kosong, isi dengan titik tengah kecamatan.
- [x] Test kecil: inovasi tanpa koordinat mendapat titik kecamatan; inovasi `menunggu` tidak ikut.
- Selesai jika: kedua endpoint mengembalikan data benar dari seed dev.

### BE-5 · Import CSV Google Form (butuh BE-2)
- [x] `POST /api/edusampah/import-innovations` (khusus admin, multipart `file`, `dry_run`)
- [x] Mapping header sesuai SPEC §6 (trim dan lowercase). `Email Address` dan `Pernyataan` diabaikan; header tak dikenal menjadi peringatan.
- [x] Parser checkbox berdasarkan teks opsi dari `labels.json`; sisa teks masuk ke `*_other`
- [x] Parser angka bebas (`"±60 KK"` → 60, `"12,5"` → 12.5)
- [x] Timestamp `dd/mm/yyyy HH:MM:SS` → `form_submitted_at` dan `year`
- [x] Validasi PTS dan kecamatan (error), pasangan kab/kota–kecamatan (peringatan), dan URL
- [x] Duplikat dilewati; satu import dalam satu transaksi
- [x] Respons: `{valid, duplicate, errors:[{row, reason}], warnings:[{row, reason}], created}`
- [x] `testdata/form.csv` (header persis dari form, 6 baris rekaan) dan `importcsv_test.go` dengan kasus di SPEC §13
- Selesai jika: test lulus; import CSV yang sama dua kali menghasilkan 0 baris baru di import kedua.

### BE-6 · Seed konten contoh (butuh BE-2)
- [x] `migrations/data/seed/articles.json` (5), `guides.json` (4), `quizzes.json` (3 kuis, 8–10 soal), `challenges.json` (3). Judul sesuai SPEC §11.
- [x] Migration seed hanya dijalankan jika koleksi masih kosong
- Selesai jika: DB baru langsung berisi konten contoh. Isi ditandai "perlu ditinjau admin".

### BE-7 · Inovasi contoh khusus dev (butuh BE-2)
- [x] 3 inovasi "[Contoh] …" berstatus `terbit` (1 dengan `award`), hanya dimuat jika `EDUSAMPAH_DEV=1`
- Selesai jika: tidak ada data contoh di DB produksi.

### BE-8 · Dockerfile backend
- [x] Multi-stage: `golang` (`--platform=$BUILDPLATFORM`, `CGO_ENABLED=0 GOARCH=arm64`) → `gcr.io/distroless/static-debian12:nonroot`, binary di `/edusampah`, user 65532
- [x] `ENTRYPOINT ["/edusampah"]`
- Selesai jika: `docker buildx build --platform linux/arm64 --load backend/` sukses di laptop dan image < 50 MB.

---

## Frontend (`frontend/`)

### FE-1 · Kerangka SvelteKit
- [ ] `npx sv create` (TypeScript, tanpa template tambahan), `@sveltejs/adapter-static` dengan `fallback: 'index.html'`, `ssr = false` di root layout
- [ ] Dependency: `pocketbase` (JS SDK), `leaflet`
- [ ] `vite.config.ts`: proxy `/api` → `http://127.0.0.1:8095`; alias `$labels` → `../backend/labels.json`
- [ ] `src/lib/pb.ts`: `new PocketBase('/')`
- Selesai jika: `npm run dev` menampilkan halaman kosong yang sukses memanggil `/api/edusampah/health`.

### FE-2 · Layout & desain (butuh FE-1)
- [ ] `app.css`: token warna SPEC §10, system font, reset ringan, kontainer 1100 px, grid kartu
- [ ] Salin dan kecilkan logo dari `docs/` ke `static/logo/ubk.jpg` dan `static/logo/lldikti4.webp` (lebar maksimum 320 px)
- [ ] Header: wordmark EduSampah (ikon daun SVG), navigasi (Materi, Panduan, Kuis, Tantangan, Inovasi, Peta), menu hamburger di mobile, logo mitra di desktop
- [ ] Footer putih dengan garis hijau, teks "Didukung oleh" + logo UBK dan LLDIKTI Wilayah IV
- [ ] Komponen kecil: `Card`, `Badge` (kategori dan award), `Empty`, `Pagination`, `FilterBar`
- Selesai jika: layout rapi di lebar 360 px dan 1280 px; kontras teks lolos AA.

### FE-3 · Beranda (butuh FE-2, BE-4)
- [ ] Hero + ajakan (Kuis, Tantangan, Jelajah Inovasi)
- [ ] Angka dari `/api/edusampah/stats`
- [ ] 3 artikel terbaru, inovasi unggulan (`featured`), section "Inovasi Pemenang" (hanya jika ada `award`)

### FE-4 · Materi edukasi (butuh FE-2)
- [ ] `/materi`: daftar, filter kategori, cari judul, pagination
- [ ] `/materi/[slug]`: sampul, isi (HTML editor dari admin), artikel terkait

### FE-5 · Panduan (butuh FE-2)
- [ ] `/panduan`, `/panduan/[slug]`: alat/bahan sebagai checklist, langkah bernomor dengan gambar

### FE-6 · Kuis (butuh FE-2)
- [ ] `src/lib/progress.ts` (SPEC §12)
- [ ] `/kuis`: daftar dan skor terbaik dari localStorage
- [ ] `/kuis/[slug]`: satu soal per layar, umpan balik benar/salah + pembahasan, skor akhir, tombol ulang
- Selesai jika: skor terbaik tetap ada setelah reload.

### FE-7 · Tantangan (butuh FE-6)
- [ ] `/tantangan`: daftar + progres saya
- [ ] `/tantangan/[slug]`: tombol mulai, checklist per hari, badge saat semua hari selesai, tombol reset
- Selesai jika: progres tetap ada setelah reload; hari berikutnya tidak bisa dicentang sebelum tanggalnya.

### FE-8 · Direktori inovasi (butuh FE-2)
- [ ] `/inovasi`: filter jenis, aspek, kab/kota, kecamatan, PTS, Pemenang; cari judul; filter tersimpan di query string URL
- [ ] `/inovasi/[slug]`: semua field SPEC §3.1 no. 6, galeri foto, selisih volume %, tombol "Lihat dokumentasi" dan "Lihat video", badge award
- Selesai jika: URL dengan filter bisa dibagikan dan membuka hasil yang sama.

### FE-9 · Peta (butuh FE-2, BE-4)
- [ ] `/peta`: Leaflet + tile OSM, pusat Bandung Raya, data dari `/api/edusampah/map`
- [ ] Kelompokkan marker per kecamatan (lingkaran berangka). Klik → daftar inovasi di kecamatan itu. Tanpa plugin cluster.
- [ ] `/tentang`: halaman statis (SPEC §11)

### FE-10 · Login & guard dashboard (butuh FE-2, BE-3)
- [ ] `/login`: `pb.collection('users').authWithPassword`, pesan error berbahasa Indonesia
- [ ] Layout `/dashboard`: redirect ke `/login` jika belum login; menu sesuai role; tombol keluar

### FE-11 · Inovasi di dashboard (butuh FE-10)
- [ ] `/dashboard/inovasi`: tabel + filter status (operator: hanya PT-nya, sesuai aturan server)
- [ ] Form inovasi: semua field form Google; checkbox dari `labels.json`; pemilih titik di peta (opsional)
- [ ] Upload foto: resize di browser ke lebar maksimum 1600 px webp (canvas), maksimum 6 foto, hapus dan urutkan
- [ ] Tampilkan `review_note` jika status `ditolak`
- Selesai jika: operator membuat inovasi → status `menunggu`; tidak tampil di publik.

### FE-12 · Review & award admin (butuh FE-11)
- [ ] `/dashboard/review`: antrian `menunggu`, pratinjau, tombol Terbitkan / Tolak + catatan
- [ ] Di form inovasi (khusus admin): field `featured` dan `award`

### FE-13 · Import CSV (butuh FE-10, BE-5)
- [ ] `/dashboard/import`: unggah file → dry run → tabel ringkasan, error, dan peringatan → tombol "Import sekarang"

### FE-14 · CRUD konten & pengguna (butuh FE-10)
- [ ] Materi, panduan (editor langkah), kuis (editor soal, urutan), tantangan (daftar tugas harian)
- [ ] Perguruan tinggi
- [ ] Operator: buat (email, nama, PT, password awal), nonaktifkan, reset password

### FE-15 · Dockerfile frontend + nginx
- [ ] `nginx/default.conf` sesuai SPEC §9 (proxy `/api/`, blok `/_/`, SPA fallback, cache aset, header keamanan)
- [ ] Multi-stage: `node` (`--platform=$BUILDPLATFORM`, context root repo) → `nginxinc/nginx-unprivileged:alpine`
- Selesai jika: `docker buildx build --platform linux/arm64 -f frontend/Dockerfile --load .` sukses.

---

## Deploy (`deploy/`, `Makefile`)

### OPS-1 · Compose & Makefile (butuh BE-8, FE-15)
- [ ] `deploy/docker-compose.yml` sesuai SPEC §9
- [ ] `Makefile`: `dev`, `test`, `build`, `ship`, `deploy`; `TAG` default `git rev-parse --short HEAD`
- [ ] Uji lokal: compose dengan image amd64 (`--platform linux/amd64`) di laptop

### OPS-2 · Persiapan Pi (sekali)
- [ ] `/mnt/ssd/edusampah/pb_data` milik 65532; `~/docker/edusampah/`
- [ ] Pastikan port 8092 dan 8093 masih kosong sebelum deploy

### OPS-3 · Rilis pertama
- [ ] `make build ship deploy`
- [ ] Buat superuser, lalu user admin pertama lewat SSH tunnel `/_/`
- [ ] Aktifkan backup harian PocketBase (simpan 7)
- [ ] Cloudflare Public Hostname `edusampah.zipzip.my.id` → `localhost:8092`

### OPS-4 · Verifikasi live
- [ ] Halaman publik terbuka lewat HTTPS dari HP (jaringan seluler)
- [ ] `/_/` mengembalikan 404 dari luar
- [ ] Import CSV asli dengan dry run, lalu import
- [ ] Cek RAM: `docker stats` untuk backend < 100 MB dan web < 20 MB
- [ ] Uji rollback ke tag sebelumnya

---

## Risiko

| Risiko | Mitigasi |
|---|---|
| Format CSV asli berbeda dari asumsi (urutan atau teks header berubah) | Mapping berdasarkan header; dry run menampilkan header tak dikenal |
| Pengisi form mengetik angka bebas ("kurang lebih 50") | Parser mengambil angka pertama; kosong → peringatan, bukan error |
| Titik tengah kecamatan kurang tepat | Dicek manual sekali; operator bisa memilih titik sendiri |
| Kartu SD rusak | Data dan backup di SSD; salin backup ke luar Pi |
| Konten contoh kurang akurat | Ditandai untuk ditinjau admin sebelum rilis publik |
