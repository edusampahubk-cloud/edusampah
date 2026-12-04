# SPEC — EduSampah

Status: v5 · 2026-12-04
Sumber: `docs/prompt.md`, arahan user 2026-12-04 ("inovasi dihapus; ganti dengan contoh pengolahan sampah; web berbasis edukasi termasuk eco-enzyme")
Domain: `edusampah.zipzip.my.id`

Perubahan dari v4: direktori inovasi, peta inovasi, import CSV Google Form, akun operator PT, data PTS, dan data kecamatan dihapus. Diganti bagian edukasi **Contoh Pengolahan Sampah** (koleksi `methods`), dengan eco-enzyme sebagai sorotan.

## 1. Objective

EduSampah adalah website edukasi pengelolaan sampah rumah tangga berbahasa Indonesia. Pengunjung belajar mengenal jenis sampah, memilah, melihat contoh pengolahan sampah (eco-enzyme, kompos, maggot BSF, biopori, pupuk organik cair, bank sampah, ecobrick, kerajinan daur ulang), lalu mempraktikkannya lewat panduan, kuis, dan tantangan aksi.

Konteks: dikembangkan dalam KKN Tematik Sampah Tuntas 2026, didukung Universitas Bhakti Kencana dan LLDIKTI Wilayah IV, untuk warga Kota Bandung, Kabupaten Bandung, Kabupaten Bandung Barat, Kota Cimahi, dan Kabupaten Sumedang.

### Target pengguna

| Peran | Login | Kemampuan |
|---|---|---|
| Pengunjung (masyarakat, mahasiswa) | Tidak | Baca materi, contoh pengolahan, dan panduan; main kuis; ikut tantangan |
| Admin | Ya (akun dibuat admin lain atau superuser) | CRUD semua konten, kelola akun admin |

### Kriteria sukses

- Semua halaman publik bisa dibuka tanpa login.
- Pengunjung bisa menyelesaikan satu kuis dan melihat skor serta pembahasan.
- Pengunjung bisa membaca contoh eco-enzyme lengkap (bahan, hasil, manfaat, cara singkat, keamanan) dan langsung membuka panduannya.
- Aplikasi berjalan di Raspberry Pi 4 dengan RAM proses < 100 MB.

## 2. Keputusan teknis

| Area | Pilihan | Alasan |
|---|---|---|
| Backend | Go + PocketBase (dipakai sebagai library Go) | Satu binary. Auth, REST API, SQLite, upload file, backup sudah tersedia. RAM ~30–50 MB |
| Database | SQLite (bawaan PocketBase), file di SSD Pi | Tanpa server DB |
| Frontend | SvelteKit 3 + `adapter-static` (SPA), disajikan nginx | Build jadi file statis. nginx juga mem-proxy `/api` ke backend |
| Progres kuis & tantangan | `localStorage` browser | Tanpa login, tanpa beban server |
| Hosting | Raspberry Pi 4 (`myrpi@192.168.1.222`), 1 docker compose (backend + web) | Image arm64 di-build di laptop, dikirim lewat `docker save \| ssh docker load`. Lihat bagian 9 |
| Akses publik | Cloudflare Tunnel | Tanpa buka port router, HTTPS otomatis |
| Styling | CSS biasa per komponen Svelte + CSS variables global | Tanpa framework CSS |
| Font | System font stack | Tanpa unduh webfont |

Hal yang sengaja tidak dipakai: container registry, Redis/cache, akun pengunjung, leaderboard, peta.

## 3. Fitur

### 3.1 Publik (tanpa login)

1. **Beranda** — hero, kartu "Kenali 4 jenis sampah" (organik, anorganik, B3, residu; tautan ke materi per kategori), sorotan eco-enzyme (perbandingan 1:3:10, tautan ke contoh, panduan, dan kuis), contoh pengolahan, materi terbaru, ajakan ikut tantangan.
2. **Materi edukasi (artikel)** — daftar dengan filter kategori (Organik, Anorganik, B3, Residu, Umum) dan pencarian judul. Detail: isi rich text dan gambar sampul.
3. **Contoh pengolahan sampah** (`/pengolahan`) — daftar cara mengolah sampah, filter jenis sampah. Detail: ringkasan, sampah yang bisa diolah, hasil, manfaat, tingkat kesulitan, durasi, penjelasan lengkap (cara kerja, cara singkat, tips, kesalahan umum, keamanan), dan tombol ke panduan langkah demi langkah jika ada.
4. **Panduan praktis** — langkah demi langkah (memilah 3 wadah, kompos Takakura, maggot BSF, eco-enzyme). Setiap langkah punya judul, isi, dan gambar opsional. Ada checklist alat/bahan.
5. **Kuis interaktif** — pilihan ganda, satu soal per layar, benar/salah + pembahasan, skor akhir. Skor terbaik di `localStorage`. Termasuk kuis "Mengenal Eco-Enzyme".
6. **Tantangan aksi** — durasi hari dan checklist harian. Progres di `localStorage`. Badge saat selesai.
7. **Tentang** — tujuan EduSampah, konteks KKN Tematik Sampah Tuntas 2026, pendukung, privasi.

### 3.2 Dashboard (`/dashboard`, perlu login admin)

- CRUD materi, contoh pengolahan, panduan, kuis (+ soal), tantangan.
- Buat, nonaktifkan, dan reset password akun admin.

Superuser PocketBase (`/_/`) hanya untuk pengelola teknis (backup, debugging), dan hanya bisa dibuka lewat SSH tunnel.

## 4. Model data (koleksi PocketBase)

Semua koleksi punya `id`, `created`, `updated`. Koleksi konten punya `title`, `slug` (unik, dibuat otomatis dari judul jika kosong, akhiran `-2`, `-3` jika bentrok), dan `published` bool.

**users** (auth collection bawaan) — tambahan `active` bool. Semua user adalah admin (tidak ada pendaftaran publik).

**articles** — `excerpt`, `body` editor, `cover` file, `category` select: `organik` | `anorganik` | `b3` | `residu` | `umum`.

**methods** (contoh pengolahan sampah)
- `summary` text ≤ 300
- `cover` file
- `category` select (sama dengan articles)
- `inputs` json (array string: sampah yang bisa diolah)
- `outputs` json (array string: hasil)
- `benefits` json (array string: manfaat)
- `difficulty` select: `mudah` | `sedang` | `sulit`
- `duration` text (contoh "±3 bulan fermentasi")
- `body` editor (penjelasan lengkap)
- `guide` relation → guides (opsional)
- `order` number (urutan tampil)

**guides** — `summary`, `cover`, `category`, `materials` json (array string), `steps` json (array `{title, body, image?}`; `image` = nama file di `step_images`), `step_images` file (multiple).

**quizzes** — `description`. **quiz_questions** — `quiz` relation, `order`, `question`, `options` json (2–5 string), `answer` number (index), `explanation`.

**challenges** — `description`, `duration_days` (1–30), `daily_tasks` json (array string), `badge_name`.

Label tampilan select (`category`, `difficulty`) disimpan di `backend/labels.json`. Frontend meng-import file itu; test Go memastikan kodenya sama dengan skema.

Batas file: gambar jpg/png/webp, maksimum 2 MB.

### Aturan akses (API rules PocketBase)

| Koleksi | list/view | create/update/delete |
|---|---|---|
| articles, methods, guides, quizzes, challenges | publik jika `published = true`; admin melihat semua | admin |
| quiz_questions | publik jika `quiz.published = true` | admin |
| users | diri sendiri; admin melihat semua | admin |

Admin = user koleksi `users` dengan `active = true`. Login ditolak jika `active = false` (auth rule), dan token lama ikut tidak berlaku karena setiap rule memeriksa `@request.auth.active`.

Catatan: jawaban kuis (`answer`) ikut terkirim ke browser. Ini diterima karena kuis tidak punya taruhan.

## 5. Halaman & rute

Publik:
```
/                         Beranda
/materi                   Daftar artikel
/materi/[slug]            Detail artikel
/pengolahan               Daftar contoh pengolahan sampah
/pengolahan/[slug]        Detail contoh pengolahan
/panduan                  Daftar panduan
/panduan/[slug]           Detail panduan
/kuis                     Daftar kuis
/kuis/[slug]              Main kuis
/tantangan                Daftar tantangan + progres saya
/tantangan/[slug]         Detail & checklist harian
/tentang                  Tentang
```

Dashboard:
```
/login
/dashboard                       Ringkasan
/dashboard/materi[/id]
/dashboard/pengolahan[/id]
/dashboard/panduan[/id]
/dashboard/kuis[/id]             (+ editor soal)
/dashboard/tantangan[/id]
/dashboard/admin                 Akun admin
```

SvelteKit memakai `adapter-static` dengan `fallback: 'index.html'` (SPA). Data diambil lewat JS SDK `pocketbase`. nginx (container `web`) melayani file statis dan mem-proxy `/api/*` ke container `backend`.

Keterbatasan SEO: halaman dirender di klien, jadi meta OG per halaman tidak terbaca crawler. Jika butuh preview link di WhatsApp, tambahkan route Go yang menyisipkan `<meta>` ke `index.html`.

## 6. (dihapus di v5)

Import CSV Google Form tidak dipakai lagi karena direktori inovasi dihapus.

## 7. Struktur proyek

```
edu-sampah/
├── docs/                       # prompt.md, SPEC.md, PLAN.md, logo sumber
├── backend/                    # Go module `edusampah`
│   ├── main.go                 # PocketBase app, hook, route health
│   ├── hooks.go                # slug otomatis
│   ├── hooks_test.go
│   ├── labels.json             # label select; dipakai frontend, dicek test Go
│   ├── migrations/             # definisi koleksi + seed
│   │   └── data/seed/          # articles, methods, guides, quizzes, challenges (.json)
│   └── Dockerfile              # build arm64 di laptop → distroless static
├── frontend/                   # SvelteKit 3 adapter-static
│   ├── src/lib/                # pb.ts, progress.ts, labels.ts, url.ts, components/
│   ├── src/routes/...          # sesuai bagian 5
│   ├── static/logo/            # ubk.jpg, lldikti4.webp
│   ├── nginx/default.conf      # SPA fallback + proxy /api → backend
│   └── Dockerfile              # build statis → nginx-unprivileged (context root repo)
├── deploy/docker-compose.yml   # backend + web (dipakai di Pi)
└── Makefile                    # dev, test, build, ship, deploy
```

## 8. Perintah

```bash
# dev (laptop)
make dev            # backend: cd backend && go run . serve --http=127.0.0.1:8095 --dir=./pb_data
                    # frontend: cd frontend && npm run dev   (Vite proxy /api -> :8095)
# test
make test           # cd backend && go test ./...  ;  cd frontend && npm run check
# build image arm64 di laptop
make build TAG=$(git rev-parse --short HEAD)
# kirim image ke Pi (tanpa registry)
make ship TAG=...   # docker save ... | gzip | ssh myrpi@192.168.1.222 'gunzip | docker load'
# deploy
make deploy TAG=... # scp compose, lalu docker compose up -d di Pi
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
| `--hijau-500` | `#8BC34A` | warna brand: tombol utama, header |
| `--hijau-800` | `#33691E` | link dan teks aksen di latar putih (kontras 6.6:1) |
| `--hijau-900` | `#1B3D0F` | teks di atas `--hijau-500` (kontras 5.8:1) |
| `--teks` | `#1F2937` | teks isi |
| `--latar` | `#FFFFFF` | latar halaman |
| `--peringatan` / `--bahaya` | `#F9A825` / `#C62828` | peringatan, sampah B3 |

Aturan kontras: teks di atas `--hijau-500` wajib `--hijau-900`, bukan putih (putih di atas `#8BC34A` hanya 2.2:1 dan gagal WCAG AA).

Logo:
- Header kiri: wordmark "EduSampah" (teks + ikon daun SVG inline).
- Header kanan (desktop) dan footer (semua layar): logo **Universitas Bhakti Kencana** dan **LLDIKTI Wilayah IV** dengan teks "Didukung oleh". Tinggi logo 40 px, dengan `alt` berisi nama lengkap institusi.
- File sumber dari user ada di `docs/`. Saat implementasi, salin ke:
  - `docs/WhatsApp Image 2026-11-28 at 20.24.53.jpeg` → `frontend/static/logo/ubk.jpg` (765×600, latar putih tidak transparan)
  - `docs/01hpnpzz3q7e6axcda32fpr7x2.webp` → `frontend/static/logo/lldikti4.webp` (640×289, transparan)
- Karena logo UBK berlatar putih, area logo (header dan footer) wajib berlatar putih. Footer memakai latar putih dengan garis atas `--hijau-500`, bukan latar hijau penuh.
- Kecilkan file saat disalin (lebar maksimum 320 px) agar halaman tetap ringan.

Tata letak: mobile-first (mayoritas warga membuka dari HP), lebar konten maksimum 1100 px. Kartu konten memakai grid `repeat(auto-fill, minmax(280px, 1fr))`. Warna kategori sampah: organik hijau, anorganik biru `#1E88E5`, B3 merah `--bahaya`, residu abu `#757575`. Warna ini sama dengan tempat sampah terpilah agar mudah dikenali.

## 11. Konten contoh (seed)

Konten awal ditulis pengembang (Claude) di `backend/migrations/data/seed/*.json`, dimuat sekali saat database dibuat, berstatus `published = true`. **Admin wajib meninjau isinya sebelum rilis publik**, terutama takaran, waktu fermentasi, dan klaim keamanan.

- Artikel (5): 4 jenis sampah; memilah dari rumah; bahaya membakar sampah; sampah B3 rumah tangga; bank sampah dan TPS3R.
- Contoh pengolahan (8): Eco-Enzyme, Kompos Takakura, Budidaya Maggot BSF, Lubang Resapan Biopori, Pupuk Organik Cair, Bank Sampah, Ecobrick, Kerajinan Daur Ulang.
- Panduan (4): memilah 3 wadah, kompos Takakura, maggot BSF, eco-enzyme.
- Kuis (4): Pilah atau Buang?; Serba-serbi Kompos; Waspada Sampah B3; Mengenal Eco-Enzyme.
- Tantangan (3): 7 hari pilah sampah dapur; 14 hari tanpa kantong plastik; 30 hari kompos rumah.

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

- `hooks_test.go` (`tests.NewTestApp`): publik tidak melihat konten belum terbit; publik tidak bisa menulis atau mendaftar; user nonaktif ditolak login dan token lamanya tidak bisa menulis; admin bisa membuat konten dan slug terisi otomatis; slug unik; jumlah seed; `labels.json` sama dengan skema.
- Frontend: `svelte-check`. Alur kuis dan tantangan diuji di browser (Playwright ad hoc) sebelum rilis.

## 14. Batasan

Selalu:
- Hanya tampilkan konten `published` ke publik.
- Batasi tipe dan ukuran file upload.

Tanya dulu:
- Menambah dependency baru di luar PocketBase, SvelteKit, dan `pocketbase` JS SDK.
- Mengubah skema koleksi setelah data produksi masuk.
- Membuka port di router.

Jangan:
- Commit `pb_data/` atau `.env`.
- Mengubah atau me-restart service lain di Pi. Deploy hanya menyentuh `~/docker/edusampah/` dan `/mnt/ssd/edusampah/`.
- Build image atau menjalankan `npm`/`go` di Pi.
- Menyimpan data pribadi pengunjung.

## 15. Di luar MVP

- Akun pengunjung, poin, leaderboard
- Upload bukti foto tantangan
- Meta OG server-side per halaman
- Multi-bahasa
- Direktori/peta inovasi KKN (dihapus di v5)
