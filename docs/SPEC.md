# SPEC — EduSampah

Status: Draft v4 · 2026-12-04
Sumber: `docs/prompt.md`, Google Form "Pendataan Inovasi KKN Tematik Sampah Tuntas 2026"
Domain: `edusampah.zipzip.my.id`

## 1. Objective

EduSampah adalah website edukasi pengelolaan sampah berbahasa Indonesia. Website ini menghubungkan masyarakat, mahasiswa KKN, dan perguruan tinggi lewat materi edukasi dan direktori inovasi dari Program GRADASI KKN Tematik Sampah Tuntas 2026.

Cakupan wilayah: Kota Bandung, Kabupaten Bandung, Kabupaten Bandung Barat, Kota Cimahi, dan Kabupaten Sumedang. Pesertanya adalah PTS di bawah LLDIKTI Wilayah IV.

Pengunjung publik tidak perlu login. Admin mengelola semua konten. Operator perguruan tinggi mengelola inovasi milik institusinya.

### Target pengguna

| Peran | Login | Kemampuan |
|---|---|---|
| Pengunjung (masyarakat, mahasiswa) | Tidak | Baca artikel & panduan, main kuis, ikut tantangan, jelajah direktori & peta inovasi |
| Operator PT | Ya (akun dibuat admin) | CRUD inovasi milik PT-nya; inovasi baru/diubah berstatus `menunggu` sampai disetujui admin |
| Admin | Ya | CRUD semua konten, kelola PT & akun operator, approve inovasi, import CSV |

### Kriteria sukses

- Semua halaman publik bisa dibuka tanpa login.
- Pengunjung bisa menyelesaikan satu kuis dan melihat skor serta pembahasan.
- Data hasil Google Form bisa masuk lewat satu kali import CSV.
- Operator hanya bisa mengubah inovasi milik PT-nya (ditegakkan di server, bukan hanya di UI).
- Aplikasi berjalan di Raspberry Pi 4 dengan RAM proses < 100 MB.

## 2. Keputusan teknis

| Area | Pilihan | Alasan |
|---|---|---|
| Backend | Go + PocketBase (dipakai sebagai library Go) | Satu binary. Auth, REST API, SQLite, upload file, backup sudah tersedia. RAM ~30–50 MB |
| Database | SQLite (bawaan PocketBase), file di SSD Pi | Tanpa server DB. `shared-postgres` di Pi sengaja tidak dipakai karena PocketBase hanya mendukung SQLite |
| Frontend | SvelteKit + `adapter-static`, disajikan nginx | Build jadi file statis. nginx juga mem-proxy `/api` ke backend. Tidak ada Node di server |
| Peta | Leaflet + tile OpenStreetMap | Gratis, tanpa API key |
| Progres kuis & tantangan | `localStorage` browser | Tanpa login, tanpa beban server |
| Data awal inovasi | Import CSV sekali (export Google Form) | Tanpa Google API |
| Hosting | Raspberry Pi 4 (`myrpi@192.168.1.222`), 1 docker compose (backend + web) | Image arm64 di-build di laptop, dikirim lewat `docker save \| ssh docker load`. Pi tidak build apa pun. Lihat bagian 9 |
| Akses publik | Cloudflare Tunnel | Tanpa buka port router, HTTPS otomatis |
| Styling | CSS biasa per komponen Svelte + CSS variables global | Tanpa framework CSS. Tambah Tailwind hanya kalau tim memintanya |
| Font | System font stack | Tanpa unduh webfont, lebih ringan |

Hal yang sengaja tidak dipakai: container registry (cukup `docker save`), Redis/cache (SQLite cukup untuk skala ini), Google Sheets sync, akun pengunjung, leaderboard.

## 3. Fitur

### 3.1 Publik (tanpa login)

1. **Beranda** — hero, ringkasan angka (jumlah inovasi, PTS, kecamatan, KK penerima manfaat, total pengurangan sampah ke TPS dalam kg/minggu), artikel terbaru, inovasi unggulan, ajakan ikut kuis/tantangan.
2. **Materi edukasi (artikel)** — daftar dengan filter kategori sampah (Organik, Anorganik, B3, Residu, Umum) dan pencarian judul. Halaman detail menampilkan isi rich text dan gambar sampul.
3. **Panduan praktis** — panduan langkah demi langkah (contoh: membuat kompos, memilah sampah, mendirikan bank sampah). Setiap langkah punya judul, isi, dan gambar opsional. Ada checklist alat/bahan.
4. **Kuis interaktif** — daftar kuis. Pilihan ganda, satu soal per layar. Setelah jawab, tampil benar/salah dan pembahasan. Di akhir tampil skor. Skor terbaik disimpan di `localStorage`.
5. **Tantangan aksi** — daftar tantangan sederhana (contoh: "Pilah sampah dapur 7 hari"). Setiap tantangan punya durasi hari dan checklist harian. Progres disimpan di `localStorage`. Ada badge sederhana saat tantangan selesai.
6. **Direktori inovasi** — daftar inovasi yang berstatus `terbit`. Filter: jenis inovasi, aspek pengelolaan, kabupaten/kota, kecamatan, PTS, dan "Pemenang" (`award` tidak kosong). Pencarian judul. Kartu inovasi pemenang menampilkan badge emas berisi teks `award`, dan beranda punya section "Inovasi Pemenang" jika sudah ada datanya. Halaman detail: deskripsi, jenis dan aspek, pihak terlibat dan perannya, kondisi sebelum/sesudah, volume sampah sebelum/sesudah (dengan selisih %), jumlah KK, rencana keberlanjutan, galeri foto, tautan dokumentasi dan video, serta lokasi (kab/kota, kecamatan, desa, RW).
7. **Peta inovasi** — peta Leaflet berpusat di Bandung Raya. Marker diletakkan di titik `lat/lng` inovasi. Jika titik kosong, marker memakai titik tengah kecamatan (bagian 6). Marker yang berdekatan dikelompokkan per kecamatan dengan angka jumlah. Klik marker untuk membuka ringkasan dan tautan ke detail.
8. **Tentang** — penjelasan program KKN Tematik Sampah Tuntas 2026.

### 3.2 Dashboard (`/dashboard`, perlu login)

Admin:
- CRUD artikel, panduan, kuis (+ soal), tantangan.
- CRUD perguruan tinggi.
- Buat, nonaktifkan, dan reset password akun operator. Setiap operator terhubung ke tepat satu PT.
- Antrian review inovasi: setujui (`terbit`) atau tolak (`ditolak` + catatan).
- Import CSV inovasi (bagian 6).

Operator:
- Lihat, tambah, dan ubah inovasi milik PT-nya.
- Simpan dan ajukan akan mengubah status ke `menunggu`. Inovasi tidak tampil publik sampai admin menyetujui.
- Tidak bisa menghapus inovasi yang sudah `terbit` (hanya admin yang bisa).

Superuser PocketBase (`/_/`) hanya untuk pengelola teknis (backup, debugging), dan hanya bisa dibuka lewat SSH tunnel. Konten harian dikelola lewat `/dashboard` yang berbahasa Indonesia.

## 4. Model data (koleksi PocketBase)

Semua koleksi punya `id`, `created`, dan `updated` bawaan.

**users** (auth collection)
- `name` text, wajib
- `role` select: `admin` | `operator`
- `institution` relation → institutions (wajib jika `role = operator`)
- `active` bool, default true

**institutions**
- `name` text, unik (persis sama dengan opsi dropdown "Nama PTS" di Google Form)
- `short_name` text (contoh: UBK)
- `logo` file (opsional)
- Seed: 87 PTS dari dropdown Google Form, disimpan di `backend/migrations/data/pts.json`.

**articles**
- `title`, `slug` (unik), `excerpt` text
- `body` editor (rich text)
- `cover` file
- `category` select: `organik` | `anorganik` | `b3` | `residu` | `umum`
- `published` bool

**guides**
- `title`, `slug`, `summary`
- `cover` file
- `category` select (sama dengan articles)
- `materials` json (array string: alat/bahan)
- `steps` json (array `{title, body, image?}`; `image` adalah nama file di field `step_images`)
- `step_images` file (multiple)
- `published` bool

**quizzes**
- `title`, `slug`, `description`
- `published` bool

**quiz_questions**
- `quiz` relation → quizzes
- `order` number
- `question` text
- `options` json (array 2–5 string)
- `answer` number (index jawaban benar)
- `explanation` text

**challenges**
- `title`, `slug`, `description`
- `duration_days` number (1–30)
- `daily_tasks` json (array string)
- `badge_name` text
- `published` bool

**innovations** (field mengikuti Google Form; label form dalam kurung)

A. Identitas & B. Wilayah
- `institution` relation → institutions, wajib (Nama PTS)
- `regency` select, wajib (Kabupaten/Kota): `Kota Bandung` | `Kabupaten Bandung` | `Kabupaten Bandung Barat` | `Kota Cimahi` | `Kabupaten Sumedang`
- `district` text, wajib (Kecamatan; divalidasi terhadap daftar 56 kecamatan di `backend/migrations/data/kecamatan.json`)
- `village` text, wajib (Kelurahan/Desa)
- `rw` text, wajib (RW; contoh `RW 05, RW 07`)
- `lat`, `lng` number, opsional. Operator bisa memilih titik di peta. Jika kosong, peta memakai titik tengah kecamatan.

C. Inovasi
- `title` text, wajib (Nama/Judul Inovasi)
- `slug` text, unik (dibuat otomatis dari judul)
- `types` select multiple, wajib (Jenis Inovasi): `sosial` | `teknologi` | `digital` | `produk` | `kelembagaan`
- `types_other` text (isian "Lainnya")
- `aspects` select multiple, wajib (Aspek Pengelolaan Sampah): `pemilahan` | `pengurangan` | `organik` | `anorganik` | `pengumpulan` | `edukasi`
- `aspects_other` text (isian "Lainnya")
- `description` text, wajib (Deskripsi Inovasi; teks biasa, ditampilkan dengan `white-space: pre-line`, tanpa HTML)
- `summary` text ≤ 300 karakter (tidak ada di form; dibuat dari 300 karakter pertama `description` saat import, bisa diedit)

D. Pihak terlibat
- `stakeholders` select multiple, wajib (Pihak yang Terlibat): `mahasiswa` | `dpl` | `rt_rw` | `desa` | `kecamatan` | `dlh` | `pkk` | `karang_taruna` | `bank_sampah` | `sekolah` | `tokoh` | `csr`
- `stakeholders_other` text
- `roles` text, wajib (Uraian Peran Masing-masing Pihak)
- `households` number, wajib (Jumlah Warga/KK)

E. Dampak
- `before` text, wajib (Kondisi SEBELUM)
- `after` text, wajib (Kondisi SESUDAH)
- `volume_before`, `volume_after` number, opsional (kg/minggu ke TPS)
- `sustainability` text, wajib (Rencana Keberlanjutan)

F. Dokumentasi
- `docs_url` url, wajib (Link Folder Dokumentasi Google Drive)
- `media_url` url, opsional (Link Video / Media Sosial)
- `photos` file (multiple, maks 6, masing-masing ≤ 2 MB, jpg/png/webp). Diunggah lewat dashboard karena form hanya menyimpan link Drive.

Sistem
- `year` number (default 2026)
- `status` select: `draf` | `menunggu` | `terbit` | `ditolak`
- `review_note` text
- `source` select: `form` | `dashboard`
- `featured` bool
- `award` text, opsional, khusus admin (contoh: "Juara 1", "Inovasi Terfavorit"). Diisi setelah pengumuman kompetisi pada Rakor Pimpinan PTS, 16 Desember 2026.
- `form_submitted_at` date (Timestamp dari CSV)

Label tampilan untuk setiap nilai select (contoh: `organik` → "Pengolahan sampah organik (kompos, maggot BSF, eco-enzyme, dll.)") disimpan di satu file `backend/labels.json`. Go meng-embed file itu (`//go:embed labels.json`) untuk mapping CSV, dan frontend meng-import file yang sama lewat alias Vite `$labels`. Hanya ada satu sumber.

Field "Pernyataan" di form tidak disimpan, karena semua respons wajib mencentangnya.

### Aturan akses (API rules PocketBase)

| Koleksi | list/view | create/update | delete |
|---|---|---|---|
| articles, guides, quizzes, challenges | publik jika `published = true`; admin melihat semua | admin | admin |
| quiz_questions | publik jika `quiz.published = true` | admin | admin |
| institutions | publik | admin | admin |
| innovations | publik jika `status = "terbit"`; operator melihat milik PT-nya; admin melihat semua | admin; operator jika `institution = @request.auth.institution` | admin |
| users | diri sendiri; admin melihat semua | admin | admin |

Hook Go server-side pada innovations:
- Request create/update dari operator: paksa `status = "menunggu"` dan `institution = auth.institution`. Field `featured`, `award`, dan `review_note` diabaikan.
- Login ditolak jika `active = false`.

Catatan: jawaban kuis (`answer`) ikut terkirim ke browser. Ini diterima karena kuis tidak punya nilai taruhan. Jika suatu saat ada hadiah atau leaderboard, pindahkan penilaian ke endpoint server.

## 5. Halaman & rute

Publik:
```
/                         Beranda
/materi                   Daftar artikel
/materi/[slug]            Detail artikel
/panduan                  Daftar panduan
/panduan/[slug]           Detail panduan
/kuis                     Daftar kuis
/kuis/[slug]              Main kuis
/tantangan                Daftar tantangan + progres saya
/tantangan/[slug]         Detail & checklist harian
/inovasi                  Direktori inovasi
/inovasi/[slug]           Detail inovasi
/peta                     Peta inovasi
/tentang                  Tentang program
```

Dashboard:
```
/login
/dashboard                       Ringkasan (sesuai role)
/dashboard/inovasi               Daftar inovasi (operator: milik PT-nya)
/dashboard/inovasi/baru
/dashboard/inovasi/[id]
/dashboard/review                Admin: antrian status "menunggu"
/dashboard/import                Admin: import CSV
/dashboard/materi[/id]           Admin
/dashboard/panduan[/id]          Admin
/dashboard/kuis[/id]             Admin (+ editor soal)
/dashboard/tantangan[/id]        Admin
/dashboard/perguruan-tinggi      Admin
/dashboard/operator              Admin
```

SvelteKit memakai `adapter-static` dengan `fallback: 'index.html'` (mode SPA). Data diambil dari PocketBase lewat JS SDK `pocketbase`. nginx (container `web`) melayani file statis di `/` dan mem-proxy `/api/*` ke container `backend`.

Keterbatasan SEO: halaman detail dirender di sisi klien, jadi meta OG per halaman tidak terbaca oleh crawler. Jika butuh preview link di WhatsApp atau media sosial, arahkan `/inovasi/{slug}` dan `/materi/{slug}` di nginx ke route Go yang menyisipkan tag `<meta>` ke `index.html`.

## 6. Import CSV Google Form

Endpoint custom: `POST /api/edusampah/import-innovations` (khusus admin, multipart `file`, opsional `dry_run=true`).

Sumber: Google Sheet respons form → File → Download → CSV. Header CSV = judul pertanyaan form (persis). Mapping dicocokkan berdasarkan header setelah di-trim dan dibuat lowercase:

| Header CSV | Field | Konversi |
|---|---|---|
| Timestamp | `form_submitted_at`, `year` | format `dd/mm/yyyy HH:MM:SS` (locale Indonesia) |
| Nama PTS | `institution` | cari berdasarkan `name` persis; baris error jika tidak ditemukan |
| Kabupaten/Kota | `regency` | harus salah satu dari 5 nilai |
| Kecamatan | `district` | harus ada di `kecamatan.json` |
| Kelurahan/Desa | `village` | trim, Title Case |
| RW | `rw` | apa adanya |
| Nama/Judul Inovasi | `title`, `slug` | |
| Jenis Inovasi | `types` + `types_other` | lihat aturan checkbox di bawah |
| Aspek Pengelolaan Sampah yang Disasar | `aspects` + `aspects_other` | idem |
| Deskripsi Inovasi | `description`, `summary` | newline jadi `<p>`; summary = 300 karakter pertama |
| Pihak yang Terlibat | `stakeholders` + `stakeholders_other` | idem |
| Uraian Peran Masing-masing Pihak | `roles` | |
| Jumlah Warga/KK yang Terlibat atau Menerima Manfaat | `households` | ambil angka pertama (`"±60 KK"` → 60); kosong/tanpa angka → 0 + peringatan |
| Kondisi SEBELUM Inovasi | `before` | |
| Kondisi SESUDAH Inovasi | `after` | |
| Perkiraan Volume Sampah ke TPS SEBELUM Inovasi (kg/minggu) | `volume_before` | angka pertama, koma desimal diterima; kosong → null |
| Perkiraan Volume Sampah ke TPS SESUDAH Inovasi (kg/minggu) | `volume_after` | idem |
| Rencana Keberlanjutan Inovasi | `sustainability` | |
| Link Folder Dokumentasi (Foto Sebelum & Sesudah) | `docs_url` | harus URL http(s); jika tidak valid, disimpan di `review_note` |
| Link Video / Unggahan Media Sosial | `media_url` | idem, opsional |
| Pernyataan | diabaikan | |
| Email Address | diabaikan | data pribadi pengisi; tidak disimpan dan tidak ditampilkan |
| Kolom lain yang tidak dikenal | diabaikan | dilaporkan sebagai peringatan di `dry_run` |

Aturan checkbox: Google Sheets menggabungkan pilihan dengan `", "`. Karena teks opsi sendiri mengandung koma (contoh: "Pengolahan sampah organik (kompos, maggot BSF, eco-enzyme, dll.)"), sel **tidak** dipecah berdasarkan koma. Parser mencari setiap teks opsi yang dikenal (dari `labels.json`) di dalam sel, mengambil kode-kodenya, lalu menghapus teks tersebut. Sisa teks yang tidak kosong menjadi isian `*_other` ("Lainnya").

Aturan import:
- Status hasil import adalah `menunggu`, dengan `source = form`. Admin menerbitkan setelah review.
- Kunci duplikat: `lower(title) + institution + district`. Baris duplikat dilewati, sehingga import ulang CSV yang lebih baru aman.
- Foto di Google Drive tidak diunduh. `docs_url` ditampilkan sebagai tombol "Lihat dokumentasi". Foto galeri diunggah operator lewat dashboard.
- `dry_run` mengembalikan pratinjau: jumlah baris valid, duplikat, error, dan peringatan (nomor baris + alasan). Tidak ada data yang ditulis.
- Satu import dijalankan dalam satu transaksi. Jika ada error tak terduga, tidak ada data yang tertulis sebagian.

Lokasi peta: `backend/migrations/data/kecamatan.json` berisi 56 kecamatan dari dropdown form, `{name, regency, lat, lng}`. Titik tengah diambil sekali dari OpenStreetMap/Nominatim saat pengembangan, dicek manual, lalu di-commit. Aplikasi tidak memanggil geocoder saat runtime.

Catatan: kecamatan di form tidak dikelompokkan per kabupaten/kota. Validasi pasangan `regency` dan `district` hanya menghasilkan peringatan (bukan error), karena satu nama bisa saja dipilih keliru oleh pengisi.

## 7. Struktur proyek

```
edu-sampah/
├── docs/                       # prompt.md, SPEC.md, PLAN.md, logo sumber
├── backend/                    # Go module `edusampah`
│   ├── main.go                 # PocketBase app, register hooks, route, migrations
│   ├── hooks.go                # rule operator: paksa status/institution, cek active
│   ├── importcsv.go            # endpoint import CSV
│   ├── importcsv_test.go
│   ├── hooks_test.go
│   ├── labels.json             # label select; sumber tunggal (di-embed Go, di-import frontend)
│   ├── migrations/             # definisi koleksi (Go migrations PocketBase) + seed
│   │   └── data/               # pts.json, kecamatan.json, seed/*.json
│   ├── testdata/form.csv
│   └── Dockerfile              # build arm64 di laptop → distroless static
├── frontend/                   # SvelteKit adapter-static
│   ├── src/lib/pb.ts           # instance PocketBase JS SDK (base URL = origin yang sama)
│   ├── src/lib/progress.ts     # localStorage kuis & tantangan
│   ├── src/routes/...          # sesuai bagian 5
│   ├── static/logo/            # ubk.jpg, lldikti4.webp (dari docs/)
│   ├── nginx/default.conf      # SPA fallback + proxy /api → backend
│   ├── vite.config.ts          # alias `$labels` → ../backend/labels.json; proxy /api saat dev
│   └── Dockerfile              # build statis di laptop → nginx-unprivileged
├── deploy/
│   └── docker-compose.yml      # 2 service: backend + web (dipakai di Pi)
├── Makefile                    # dev, test, build, ship, deploy
└── .gitignore                  # pb_data/, node_modules/, build/, *.csv kecuali testdata
```

`labels.json` ada di `backend/` karena `go:embed` tidak bisa mengambil file di luar module. Frontend meng-import file itu lewat alias Vite. Karena itu image frontend di-build dengan context root repo: `docker buildx build -f frontend/Dockerfile .`.

## 8. Perintah

```bash
# dev (laptop)
make dev            # backend: cd backend && go run . serve --http=127.0.0.1:8095 --dir=./pb_data
                    # frontend: cd frontend && npm run dev   (Vite proxy /api -> :8095)

# test
make test           # cd backend && go test ./...  ;  cd frontend && npm run check

# build image arm64 di laptop (cross-compile, tanpa emulasi QEMU untuk Go)
make build TAG=$(git rev-parse --short HEAD)
#   docker buildx build --platform linux/arm64 -t edusampah-backend:$TAG --load backend/
#   docker buildx build --platform linux/arm64 -t edusampah-web:$TAG -f frontend/Dockerfile --load .

# kirim image ke Pi (tanpa registry)
make ship TAG=...
#   docker save edusampah-backend:$TAG edusampah-web:$TAG | gzip | ssh myrpi@192.168.1.222 'gunzip | docker load'

# deploy
make deploy TAG=...
#   scp deploy/docker-compose.yml myrpi@192.168.1.222:~/docker/edusampah/
#   ssh myrpi@192.168.1.222 'cd ~/docker/edusampah && EDUSAMPAH_TAG=$TAG docker compose up -d'
```

Pi hanya menjalankan `docker load` dan `docker compose up`. Tidak ada build, `npm`, atau `go` di Pi.

## 9. Deploy — Raspberry Pi (docker compose)

Hasil pengecekan target (2026-12-04):
- Raspberry Pi 4 Model B, `aarch64`, Debian 13 (trixie), RAM 3.8 GB (~2.6 GB tersedia)
- Kartu SD: sisa 7.4 GB. **SSD `/mnt/ssd`: sisa 226 GB**, jadi data EduSampah disimpan di SSD.
- Docker compose per service ada di `~/docker/<nama>/` (pola dari `photo-annotated` dan `baseline-cipadung`).
- `cloudflared` berjalan di host sebagai service, dengan tunnel yang dikelola dari dashboard Cloudflare.
- Port host yang sudah dipakai: 3000, 3030, 3333, 5432, 7860, 8080, 8081, 8090, 8091. **EduSampah memakai 8092 (web) dan 8093 (backend, hanya localhost).**
- Domain `zipzip.my.id` sudah memakai nameserver Cloudflare.
- Ada `shared-postgres`, tetapi tidak dipakai, karena PocketBase memakai SQLite (keputusan 2026-12-04).

`deploy/docker-compose.yml` (garis besar):
```yaml
name: edusampah
services:
  backend:
    image: edusampah-backend:${EDUSAMPAH_TAG:-latest}
    command: ["serve", "--http=0.0.0.0:8090", "--dir=/pb_data"]
    restart: unless-stopped
    read_only: true
    cap_drop: [ALL]
    security_opt: ["no-new-privileges:true"]
    environment: { TZ: Asia/Jakarta }
    volumes:
      - /mnt/ssd/edusampah/pb_data:/pb_data     # SQLite + upload + backup; pemilik UID 65532
    ports:
      - "127.0.0.1:8093:8090"                    # hanya untuk superuser /_/ lewat SSH tunnel
    deploy: { resources: { limits: { memory: 256m } } }

  web:
    image: edusampah-web:${EDUSAMPAH_TAG:-latest}
    restart: unless-stopped
    depends_on: [backend]
    read_only: true
    tmpfs: [/tmp]
    cap_drop: [ALL]
    security_opt: ["no-new-privileges:true"]
    ports:
      - "127.0.0.1:8092:8080"                    # target Cloudflare Tunnel
    deploy: { resources: { limits: { memory: 64m } } }
```

`frontend/nginx/default.conf`:
- `location /api/` → `proxy_pass http://backend:8090` (termasuk `/api/files/...` untuk foto). `client_max_body_size 12m`.
- `location /_/` → `return 404`. Admin UI PocketBase tidak dibuka ke publik.
- `location /` → `try_files $uri $uri/ /index.html`. Aset `/_app/immutable/` di-cache 1 tahun.
- Header keamanan: `X-Content-Type-Options`, `Referrer-Policy`, `X-Frame-Options: DENY`.

Langkah pertama kali di Pi:
1. `sudo mkdir -p /mnt/ssd/edusampah/pb_data && sudo chown 65532:65532 /mnt/ssd/edusampah/pb_data`
2. `mkdir -p ~/docker/edusampah`, lalu `make ship deploy` dari laptop.
3. Buat superuser: `docker compose exec backend /edusampah superuser create <email> <password>`. Buka `/_/` lewat `ssh -L 8093:127.0.0.1:8093 myrpi@192.168.1.222`, lalu buat user `role=admin` pertama.
4. Cloudflare Zero Trust → Networks → Tunnels → (tunnel Pi) → Public Hostname: `edusampah.zipzip.my.id` → `HTTP` → `localhost:8092`.
5. Backup: aktifkan backup terjadwal bawaan PocketBase (harian, simpan 7, tersimpan di `pb_data/backups` di SSD). SSD lebih awet dari kartu SD, tetapi tetap salin backup ke luar Pi secara berkala.

Rollback: `EDUSAMPAH_TAG=<tag lama> docker compose up -d`. Image lama tetap ada di Pi sampai di-prune.

## 10. Desain visual

Warna utama: hijau muda. Palet disimpan sebagai CSS variables di `frontend/src/app.css`:

| Token | Hex | Pemakaian |
|---|---|---|
| `--hijau-50` | `#F1F8E9` | latar section, kartu |
| `--hijau-100` | `#DCEDC8` | latar badge, hover |
| `--hijau-300` | `#AED581` | garis, ilustrasi |
| `--hijau-500` | `#8BC34A` | warna brand: tombol utama, header, marker peta |
| `--hijau-800` | `#33691E` | link dan teks aksen di latar putih (kontras 6.6:1) |
| `--hijau-900` | `#1B3D0F` | teks di atas `--hijau-500` (kontras 5.8:1) |
| `--teks` | `#1F2937` | teks isi |
| `--latar` | `#FFFFFF` | latar halaman |
| `--peringatan` / `--bahaya` | `#F9A825` / `#C62828` | status `menunggu` / `ditolak`, sampah B3 |

Aturan kontras: teks di atas `--hijau-500` wajib `--hijau-900`, bukan putih (putih di atas `#8BC34A` hanya 2.2:1 dan gagal WCAG AA).

Logo:
- Header kiri: wordmark "EduSampah" (teks + ikon daun SVG inline).
- Header kanan (desktop) dan footer (semua layar): logo **Universitas Bhakti Kencana** dan **LLDIKTI Wilayah IV** dengan teks "Didukung oleh". Tinggi logo 40 px, dengan `alt` berisi nama lengkap institusi.
- File sumber dari user ada di `docs/`. Saat implementasi, salin ke:
  - `docs/WhatsApp Image 2026-11-28 at 20.24.53.jpeg` → `frontend/static/logo/ubk.jpg` (765×600, latar putih tidak transparan)
  - `docs/01hpnpzz3q7e6axcda32fpr7x2.webp` → `frontend/static/logo/lldikti4.webp` (640×289, transparan)
- Karena logo UBK berlatar putih, area logo (header dan footer) wajib berlatar putih. Footer memakai latar putih dengan garis atas `--hijau-500`, bukan latar hijau penuh.
- Kecilkan file saat disalin (lebar maksimum 320 px) agar halaman tetap ringan.

Tata letak: mobile-first (mayoritas warga membuka dari HP), lebar konten maksimum 1100 px. Kartu inovasi dan artikel memakai grid `repeat(auto-fill, minmax(280px, 1fr))`. Warna kategori sampah: organik hijau, anorganik biru `#1E88E5`, B3 merah `--bahaya`, residu abu `#757575`. Warna ini sama dengan tempat sampah terpilah agar mudah dikenali.

## 11. Konten contoh (seed)

Konten awal ditulis oleh pengembang (Claude) di `backend/migrations/data/seed/*.json` dan dimuat oleh satu migration saat database pertama kali dibuat. Status awal `published = true` agar website langsung terisi. **Admin wajib meninjau isinya sebelum rilis publik**, terutama angka, regulasi, dan nama lembaga lokal.

Artikel (5):
1. Mengenal 4 Jenis Sampah: Organik, Anorganik, B3, dan Residu
2. Kenapa Memilah Sampah Harus Dimulai dari Rumah
3. Bahaya Membakar Sampah bagi Kesehatan dan Lingkungan
4. Sampah B3 Rumah Tangga: Contoh dan Cara Membuangnya
5. Mengenal Bank Sampah dan TPS3R

Panduan (4):
1. Memilah Sampah dengan 3 Wadah di Rumah
2. Membuat Kompos Takakura
3. Budidaya Maggot BSF Skala Rumah Tangga
4. Membuat Eco-Enzyme dari Kulit Buah

Kuis (3, masing-masing 8–10 soal + pembahasan):
1. Pilah atau Buang? (jenis sampah)
2. Serba-serbi Kompos dan Sampah Organik
3. Waspada Sampah B3

Tantangan (3):
1. 7 Hari Pilah Sampah Dapur
2. 14 Hari Tanpa Kantong Plastik Sekali Pakai
3. 30 Hari Kompos Rumah

Inovasi contoh: 3 data berawalan "[Contoh]", **hanya dimuat di mode dev** (`EDUSAMPAH_DEV=1`). Data ini tidak dimuat di produksi agar tidak tercampur dengan data KKN asli. Direktori produksi diisi dari import CSV.

Halaman Tentang: ringkasan Program GRADASI KKN Tematik Sampah Tuntas 2026, wilayah sasaran (5 kab/kota), dan dukungan UBK serta LLDIKTI Wilayah IV.

## 12. Code style

- Go: `gofmt`, error dibungkus dengan `fmt.Errorf("...: %w", err)`, tanpa layer repository/service tambahan di atas PocketBase.
- Svelte: TypeScript, satu komponen per file, dan state lokal dulu. Tambahkan store hanya jika state dipakai lintas halaman.
- Semua teks UI berbahasa Indonesia, ditulis langsung di komponen (tanpa i18n; hanya satu bahasa).

Contoh helper progres:
```ts
// frontend/src/lib/progress.ts
const KEY = 'edusampah:progress';
type Progress = { quiz: Record<string, number>; challenge: Record<string, { start: string; done: number[] }> };

export function load(): Progress {
  try { return JSON.parse(localStorage.getItem(KEY) ?? '') as Progress; }
  catch { return { quiz: {}, challenge: {} }; }
}
export function save(p: Progress) { localStorage.setItem(KEY, JSON.stringify(p)); }
```

## 13. Strategi testing

- `importcsv_test.go` dengan fixture `backend/testdata/form.csv` (header persis seperti form, 5–6 baris rekaan). Kasus yang diuji:
  - checkbox yang opsinya mengandung koma ("kompos, maggot BSF, eco-enzyme, dll.") terpetakan ke satu kode `organik`
  - isian "Lainnya" masuk ke `*_other`
  - angka KK/volume dari teks bebas (`"±60 KK"`, `"12,5"`, kosong)
  - PTS atau kecamatan tidak dikenal menjadi baris error
  - baris duplikat dilewati
  - `dry_run` tidak menulis data
- `hooks_test.go`: operator tidak bisa mengubah inovasi PT lain, status dipaksa `menunggu`, dan user nonaktif ditolak (memakai test app PocketBase `tests.NewTestApp`).
- Frontend: `svelte-check` untuk tipe. Alur kuis dan tantangan diuji manual di browser sebelum rilis.
- Tidak ada E2E framework di MVP.

## 14. Batasan

Selalu:
- Validasi kepemilikan inovasi di server (API rule + hook).
- Hanya tampilkan inovasi berstatus `terbit` ke publik.
- Batasi tipe dan ukuran file upload.

Tanya dulu:
- Menambah dependency baru (Go atau npm) di luar PocketBase, SvelteKit, `pocketbase` JS SDK, dan Leaflet.
- Mengubah skema koleksi setelah data produksi masuk.
- Membuka port di router, karena Cloudflare Tunnel sudah cukup.

Jangan:
- Commit `pb_data/`, `.env`, `/etc/cloudflared/token`, atau CSV respons asli (berisi data kontak pengisi).
- Mengubah atau me-restart service lain di Pi (compose lain di `~/docker/`, `shared-postgres`, `cloudflared`). Deploy hanya menyentuh `~/docker/edusampah/` dan `/mnt/ssd/edusampah/`.
- Build image atau menjalankan `npm`/`go` di Pi.
- Menyimpan data pribadi pengunjung.

## 15. Di luar MVP

- Akun pengunjung, poin, leaderboard
- Upload bukti foto tantangan
- Sinkronisasi otomatis Google Sheets
- Meta OG server-side per halaman (lihat bagian 5)
- Multi-bahasa

## 16. Pertanyaan terbuka

Tidak ada. Semua pertanyaan sebelumnya sudah dijawab:
- Domain: `edusampah.zipzip.my.id`
- Kolom CSV: diambil dari Google Form (bagian 6)
- Konten awal: ditulis pengembang, lalu ditinjau admin (bagian 11)
- Identitas visual: hijau muda, logo UBK + LLDIKTI Wilayah IV (bagian 10)
- Email pengisi: diabaikan saat import
- Badge pemenang: field `award` (bagian 4)
