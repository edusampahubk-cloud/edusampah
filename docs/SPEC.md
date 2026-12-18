# SPEC — EduSampah

Status: v6.1 · 2026-12-18 (keputusan terbuka dijawab user 2026-12-18, lihat §14; menu Gaslah dari presentasi `docs/edukasi sampah.pdf` hlm. 21–27, §3.6)
Sumber: `docs/prompt.md`, arahan user 2026-12-04 (v5: edukasi + contoh pengolahan), arahan user 2026-12-18 (v6: pindah ke Supabase + Vercel; fitur pengangkutan sampah **Gaslah**)
Domain: `https://edusampah.zipzip.my.id` (CNAME di Cloudflare ke Vercel, DNS only; sejak 2026-12-18). `https://edusampah.vercel.app` tetap aktif sebagai cadangan

Perubahan dari v5:
- Backend Go + PocketBase di Raspberry Pi diganti **Supabase** (Postgres, Auth, Storage, Edge Functions). Frontend di-hosting di **Vercel**. Keduanya memakai free tier.
- Fitur baru **Gaslah**: petugas angkut sampah yang sudah terpilah dari rumah warga. Jadwal dibagi per RT, dan setiap rumah mendapat estimasi jam jemput. Ada tiga peran login: **admin**, **petugas** (petugas Gaslah), dan **warga** (satu akun per rumah).
- Bagian edukasi v5 (materi, contoh pengolahan, panduan, kuis, tantangan) tetap sama dan tetap bisa dibuka tanpa login.

## 1. Objective

EduSampah adalah website edukasi pengelolaan sampah rumah tangga berbahasa Indonesia, sekaligus aplikasi layanan angkut sampah **Gaslah**.

- **Edukasi (publik):** pengunjung belajar mengenal jenis sampah, memilah, melihat contoh pengolahan sampah (eco-enzyme, kompos, maggot BSF, biopori, pupuk organik cair, bank sampah, ecobrick, kerajinan daur ulang), lalu mempraktikkannya lewat panduan, kuis, dan tantangan aksi.
- **Gaslah (perlu login):** Gaslah adalah petugas angkut sampah yang sudah dipilah warga. Admin mengatur jadwal per RT, petugasnya, dan estimasi jam jemput tiap rumah. Petugas mencatat berat sampah per kategori dan foto bukti di setiap rumah yang diambil. Warga melihat jadwal dan estimasi jam jemputnya, kontak WhatsApp petugasnya, dan jumlah sampah yang sudah terkumpul.

Konteks: dikembangkan dalam KKN Tematik Sampah Tuntas 2026, didukung Universitas Bhakti Kencana dan LLDIKTI Wilayah IV, untuk warga Kota Bandung, Kabupaten Bandung, Kabupaten Bandung Barat, Kota Cimahi, dan Kabupaten Sumedang.

### Target pengguna

| Peran | Login | Cara dapat akun | Kemampuan |
|---|---|---|---|
| Pengunjung | Tidak | — | Baca materi, contoh pengolahan, dan panduan; main kuis; ikut tantangan |
| Warga (per rumah) | Ya | Daftar sendiri lalu **diverifikasi admin**, atau diundang admin lewat email | Lihat jadwal angkut dan estimasi jam jemput, kontak WA petugas, riwayat dan total sampah (filter 1 minggu / 1 bulan / 1 tahun), dashboard |
| Petugas Gaslah | Ya | Diundang admin lewat email | Lihat jadwal angkut, catat sampah per rumah (kg per kategori + foto bukti), dashboard |
| Admin | Ya | Diundang admin lain; admin pertama dibuat lewat dashboard Supabase | Kelola jadwal per RT, estimasi jam jemput, petugas, warga (undang, verifikasi, nonaktifkan); kelola konten edukasi; dashboard ringkasan; peringatan retensi foto |

### Kriteria sukses

- Semua halaman edukasi bisa dibuka tanpa login.
- Warga yang mendaftar sendiri tidak bisa melihat data apa pun sebelum admin memverifikasinya.
- Petugas bisa mencatat satu pengambilan (4 kategori kg + foto dari kamera HP) dalam kurang dari 1 menit di jaringan seluler.
- Warga hanya melihat data rumahnya sendiri. Petugas hanya melihat rumah di RT yang dipegangnya.
- Admin mendapat peringatan sebelum foto bukti dihapus karena masa simpan.
- Biaya hosting Rp0 (Supabase Free + Vercel Hobby).

## 2. Keputusan teknis

| Area | Pilihan | Alasan |
|---|---|---|
| Database | Supabase Postgres | Free tier 500 MB. Aturan akses ditulis sebagai Row Level Security (RLS) |
| Auth | Supabase Auth (email + password, undangan email) | Pendaftaran, verifikasi email, undangan, reset password sudah tersedia |
| File | Supabase Storage (object storage, API kompatibel S3) | Bucket publik `konten` (gambar edukasi), bucket privat `bukti-angkut` (foto bukti, dengan retensi) |
| Logika server | SQL (trigger, fungsi RPC) + Edge Function `admin-users` dan `cleanup-photos` | Hanya operasi yang butuh service key (undang user, hapus file storage) yang memakai Edge Function |
| Tugas terjadwal | `pg_cron` + `pg_net` (tersedia di free tier) | Memanggil `cleanup-photos` setiap hari |
| Frontend | SvelteKit 3 + `adapter-static` (SPA), di-hosting Vercel (Hobby) | Build jadi file statis; tanpa server Node |
| Klien data | `@supabase/supabase-js` | Menggantikan SDK `pocketbase` (disetujui user 2026-12-18) |
| Tooling lokal | Supabase CLI lewat `npx supabase` (butuh Docker) | Menjalankan Supabase lokal, migrasi, dan test pgTAP |
| Email | SMTP eksternal. Selama domain belum ada: Gmail SMTP dengan akun Gmail khusus + App Password (±500 email/hari) | SMTP bawaan Supabase hanya untuk uji coba dan dibatasi beberapa email per jam. Resend/Brevo butuh domain sendiri agar email tidak masuk spam |
| Progres kuis & tantangan | `localStorage` browser | Tidak berubah dari v5 |
| Styling | CSS biasa per komponen + CSS variables global | Tanpa framework CSS. Grafik dashboard dibuat dengan CSS/SVG, tanpa library chart |

Batasan free tier yang memengaruhi desain:
- **Supabase Free** menjeda project yang tidak aktif 7 hari. Dengan petugas mencatat setiap hari, project tetap aktif. Tidak ada backup yang bisa diunduh, jadi admin perlu ekspor berkala (lihat §9).
- **Storage 1 GB.** Semua gambar dikompres di browser sebelum diunggah (§4.6). Foto bukti ±50 KB, jadi 1 GB cukup untuk ±20.000 foto. Foto lebih tua dari masa retensi dihapus otomatis, dengan peringatan ke admin lebih dulu (§3.3 butir 6).
- **Transformasi gambar Supabase** (thumbnail) hanya ada di paket berbayar. Gambar dikecilkan di browser sebelum diunggah, seperti di v5.
- **Vercel Hobby** hanya untuk penggunaan non-komersial.

Hal yang sengaja tidak dipakai: server backend sendiri, peta, notifikasi push, pembayaran online, library chart.

## 3. Fitur

### 3.1 Edukasi publik (tanpa login)

Sama dengan v5:
1. **Beranda** — hero, kartu "Kenali 4 jenis sampah", sorotan eco-enzyme, contoh pengolahan, materi terbaru, ajakan ikut tantangan. Ditambah ajakan "Daftar layanan Gaslah" dan tombol masuk.
2. **Materi edukasi** — filter kategori dan pencarian judul.
3. **Contoh pengolahan sampah** (`/pengolahan`).
4. **Panduan praktis** — langkah demi langkah dengan gambar opsional dan checklist bahan.
5. **Kuis interaktif** — skor terbaik di `localStorage`.
6. **Tantangan aksi** — progres di `localStorage`.
7. **Tentang** — ditambah kebijakan privasi data Gaslah (data apa yang disimpan, siapa yang bisa melihat).

### 3.2 Akun (semua peran)

- **Daftar** (`/daftar`, khusus warga): email, password, nama kepala keluarga, nomor WA, alamat (jalan/nomor rumah), lalu pilih **RT** dari daftar RT yang dilayani Gaslah. Setelah konfirmasi email, status akun **menunggu verifikasi**. Warga hanya melihat halaman "Akun sedang menunggu verifikasi admin" sampai disetujui.
- **Masuk** (`/masuk`): email + password. Setelah masuk, diarahkan sesuai peran: admin → `/admin`, petugas → `/petugas`, warga → `/warga`.
- **Lupa password** dan **atur password** (dari tautan undangan atau reset).
- **Profil**: ubah nama, nomor WA, alamat. Peran, status, RT, dan estimasi jam jemput hanya bisa diubah admin.

### 3.3 Admin

1. **Dashboard ringkasan** — filter periode (1 minggu, 1 bulan, 1 tahun):
   - total sampah terkumpul (kg) per kategori: organik, anorganik, B3, residu;
   - grafik batang per minggu (atau per bulan untuk periode 1 tahun), ditumpuk per kategori;
   - jumlah rumah aktif, jumlah pengambilan, dan rekap per petugas;
   - progres hari ini: rumah terjadwal vs sudah dicatat;
   - jumlah warga menunggu verifikasi (tautan ke daftar).
2. **Jadwal per RT** — CRUD RT (RT, RW, kelurahan, kecamatan) beserta jadwalnya: hari angkut (bisa lebih dari satu), jam mulai–selesai, petugas, keterangan, aktif/nonaktif.
   - Halaman detail RT menampilkan rumah-rumah di RT itu, diurutkan sesuai urutan jemput. Admin mengatur **estimasi jam jemput** tiap rumah, misalnya 07.15 atau 07.30.
   - Tombol "Isi otomatis" membagi rentang jam RT secara merata ke rumah sesuai urutan. Admin bisa mengubahnya per rumah.
3. **Petugas** — undang lewat email (nama, nomor WA), ubah nama/nomor WA, nonaktifkan.
4. **Warga** — undang lewat email (akun langsung aktif); verifikasi pendaftar (setujui / tolak); pindah RT dan atur estimasi jam jemput; nonaktifkan. Pendaftar yang ditolak bisa diaktifkan kembali oleh admin dengan email yang sama.
5. **Data pengambilan** — daftar semua pengambilan dengan filter tanggal, petugas, dan RT. Bisa melihat foto dan mengoreksi data.
6. **Retensi foto bukti** — masa simpan foto diatur admin (default 365 hari, peringatan 14 hari sebelumnya).
   - Dashboard admin menampilkan peringatan: "N foto bukti akan dihapus dalam X hari", dengan tautan ke daftar foto tersebut. Admin bisa mengunduh foto satu per satu bila perlu disimpan.
   - Setelah lewat masa retensi, file foto dihapus dari storage. Data kg dan tanggal tetap ada, dan riwayat menampilkan "Foto sudah dihapus (lewat masa simpan)".
   - Peringatan juga dikirim lewat email ke semua admin aktif seminggu sekali selama ada foto yang akan dihapus.
7. **Konten edukasi** — CRUD materi, contoh pengolahan, panduan, kuis (+ soal), tantangan (sama dengan v5).
8. **Admin** — undang admin lain, nonaktifkan.

### 3.4 Petugas

1. **Jadwal hari ini** (halaman utama petugas): RT yang dijadwalkan hari ini, lalu daftar rumahnya **diurutkan menurut estimasi jam jemput**, dengan nama, alamat, estimasi jam, dan status (belum / sudah dicatat / tidak ada sampah). Tombol WA ke warga.
2. **Catat pengambilan** per rumah: berat organik, anorganik, B3, residu (kg, 2 desimal, boleh 0), foto bukti (kamera HP, wajib jika status "diambil"), catatan opsional. Pilihan "Tidak ada sampah" (tanpa foto).
3. **Ubah catatan** milik sendiri pada hari yang sama.
4. **Semua jadwal saya** — RT yang dipegang per hari dalam seminggu.
5. **Dashboard** — total kg yang dikumpulkan per kategori dan jumlah rumah, dengan filter periode yang sama.

### 3.5 Warga

1. **Dashboard** (halaman utama warga):
   - jadwal angkut Gaslah untuk RT-nya (hari), **estimasi jam jemput rumahnya**, dan nama petugas;
   - status hari ini jika hari ini jadwal angkut: belum dijemput / sudah dijemput (dengan berat);
   - tombol **WhatsApp petugas** (`https://wa.me/<nomor>`) sesuai petugas RT-nya;
   - total sampah terkumpul per kategori dengan filter **1 minggu, 1 bulan, 1 tahun**, dan grafik batang per periode;
   - tautan ke materi pemilahan (menghubungkan Gaslah dengan edukasi).
2. **Riwayat pengambilan** — tanggal, berat per kategori, petugas, foto bukti.

### 3.6 Menu Gaslah (v6.1)

Menu baru **Gaslah** di navigasi utama (`/gaslah`), tampilannya mengikuti rancangan di presentasi `docs/edukasi sampah.pdf` (hlm. 21–27). Header "GASLAH · Angkut sampah terpilah, RW …" dengan tab Ringkasan · Jadwal, ditambah Warga dan Catat angkut (petugas) atau Dashboard admin untuk admin/petugas yang masuk.

Terpilah atau campur:
- Petugas mengisi berat per kategori seperti biasa, ditambah **Belum terpilah (campur)** (`campur_kg`) untuk sampah yang masih tercampur.
- Satu angkutan dihitung **campur** jika `campur_kg > 0`, selain itu **terpilah**.
- Rumah **sudah memilah minggu ini** = semua angkutannya sejak Senin tanpa campur.
- **Kebiasaan rumah** (28 hari terakhir): `rutin` (tidak ada campur), `kadang` (ada campur, kurang dari separuh), `belum` (separuh atau lebih campur, "perlu didampingi"), `kosong` (belum ada angkutan).

Publik (tanpa login, hanya angka gabungan, tanpa nama/alamat/WA/nama petugas):
1. **Ringkasan** — judul "Minggu ini, N% rumah sudah memilah sampahnya" dan selisih dari minggu lalu; angka kg terpilah, kg campur, jumlah rumah perlu didampingi, angkut berikutnya; **ilustrasi desa** (panel per RW, baris rumah per RT urut jemput, warna atap = kebiasaan, gerobak di RT yang jadwal hari ini, truk Gaslah, bank sampah); grafik batang 5 minggu (5 warna: 4 kategori + campur, total di atas batang); persentase memilah per RW dan per RT (4 minggu).
2. **Jadwal** — angkut berikutnya, jadwal mingguan dikelompokkan per RW (jadwal tetap disimpan per RT), daftar 14 hari ke depan, dan jadwal **timbang & setor ke bank sampah** (semua RW) yang diatur admin di `/admin/rt`.

Admin dan petugas (data dibatasi RLS; petugas hanya RT-nya):
3. Di Ringkasan: **Rumah yang perlu didampingi** (nama, RT/RW, "x dari y" angkutan campur, tanggal terakhir) dan **Laporan untuk grup warga** (teks siap tempel, tombol Salin dan Kirim lewat WhatsApp).
4. **Warga** (`/gaslah/warga`) — kebiasaan semua rumah dengan saringan, riwayat 4 minggu per rumah, tombol WA.

Semua gambar di menu ini digambar SVG dengan skala 1:1 terhadap lebar layar: di HP rumah dibungkus ke baris berikutnya, bukan diperkecil.

Definisi periode: 1 minggu = 7 hari terakhir termasuk hari ini, 1 bulan = 30 hari terakhir, 1 tahun = 365 hari terakhir. Tanggal dihitung dalam zona `Asia/Jakarta`.

## 4. Model data (Postgres)

Semua tabel di schema `public`, kolom `id uuid default gen_random_uuid()`, `created_at`, `updated_at timestamptz` (trigger mengisi `updated_at`). Kode kategori sampah dan tingkat kesulitan dijaga dengan `CHECK`. Label tampilannya ada di `frontend/src/lib/labels.json` (dipindah dari `backend/labels.json`). Script `scripts/check-labels.mjs` memastikan kodenya sama dengan migrasi.

### 4.1 Konten edukasi

Struktur sama dengan v5, dengan nama kolom yang sama, supaya halaman publik cukup diganti klien datanya.

- `articles` — `title`, `slug` unik, `excerpt`, `body` (HTML), `cover` (path di bucket `konten`), `category`, `published`.
- `methods` — `title`, `slug`, `summary`, `cover`, `category`, `inputs`/`outputs`/`benefits` (`text[]`), `difficulty`, `duration`, `body`, `guide_id` → guides (nullable), `sort_order`, `published`.
- `guides` — `title`, `slug`, `summary`, `cover`, `category`, `materials text[]`, `steps jsonb` (array `{title, body, image?}`; `image` = path di bucket `konten`), `published`.
- `quizzes` — `title`, `slug`, `description`, `published`. `quiz_questions` — `quiz_id` → quizzes (cascade), `sort_order`, `question`, `options text[]` (2–5), `answer smallint`, `explanation`.
- `challenges` — `title`, `slug`, `description`, `duration_days` (1–30), `daily_tasks text[]`, `badge_name`, `published`.

Kategori (`category`): `organik` | `anorganik` | `b3` | `residu` | `umum`. Kesulitan: `mudah` | `sedang` | `sulit`.
Slug dibuat trigger `set_slug()` dari judul jika kosong, dengan akhiran `-2`, `-3` jika bentrok.

### 4.2 Akun

**profiles** — satu baris per user Auth, dibuat trigger saat user Auth dibuat.

| Kolom | Tipe | Catatan |
|---|---|---|
| `id` | uuid PK → `auth.users` (cascade) | |
| `role` | text: `admin` \| `petugas` \| `warga` | default `warga` |
| `status` | text: `menunggu` \| `aktif` \| `ditolak` \| `nonaktif` | default `menunggu` |
| `name` | text | nama kepala keluarga / petugas |
| `phone` | text | nomor WA, disimpan format `62…` |
| `address` | text | jalan dan nomor rumah (warga) |
| `rt_id` | uuid → rts (nullable) | RT rumah ini (warga). Diisi saat daftar, bisa diubah admin |
| `pickup_order` | smallint | urutan jemput dalam RT (warga) |
| `pickup_eta` | time (nullable) | estimasi jam jemput (warga), diatur admin |

Aturan keamanan pembuatan profil:
- Pendaftaran sendiri (`signUp`) **selalu** menghasilkan `role = warga, status = menunggu`. `raw_user_meta_data` (bisa diisi siapa saja) hanya dipakai untuk `name`, `phone`, `address`, `rt_id`.
- Peran dan status user undangan diatur Edge Function `admin-users` (service key) langsung di `profiles` setelah undangan dibuat. User undangan langsung `aktif`.
- User hanya boleh mengubah `name`, `phone`, `address` miliknya (grant per kolom). Perubahan `role`, `status`, `rt_id`, `pickup_order`, `pickup_eta` hanya lewat fungsi RPC admin.
- Status `ditolak` bisa diubah admin menjadi `aktif` (email yang sama, tanpa daftar ulang).

### 4.3 Gaslah

**rts** (RT yang dilayani, sekaligus jadwal angkutnya)

| Kolom | Tipe | Catatan |
|---|---|---|
| `rt`, `rw` | text | contoh `03`, `05` |
| `kelurahan`, `kecamatan` | text | |
| `days` | smallint[] | hari angkut, 1 = Senin … 7 = Minggu; minimal 1 hari |
| `start_time`, `end_time` | time | rentang jam angkut di RT ini |
| `petugas_id` | uuid → profiles (role `petugas`, nullable) | petugas Gaslah RT ini |
| `active` | bool | RT nonaktif tidak muncul di form daftar dan jadwal petugas |
| `note` | text | contoh "titik kumpul di pos ronda" |

`unique (rt, rw, kelurahan)`. Satu rumah ada di satu RT, dan satu RT punya satu petugas. Satu petugas bisa memegang beberapa RT.

**pickups** (catatan pengambilan)

| Kolom | Tipe | Catatan |
|---|---|---|
| `household_id` | uuid → profiles (warga) | |
| `rt_id` | uuid → rts | RT saat dicatat (tetap benar walau rumah pindah RT) |
| `petugas_id` | uuid → profiles | default `auth.uid()` |
| `pickup_date` | date | default tanggal hari ini (`Asia/Jakarta`) |
| `status` | text: `diambil` \| `tidak_ada` | |
| `organik_kg`, `anorganik_kg`, `b3_kg`, `residu_kg` | numeric(6,2) ≥ 0 | default 0 |
| `campur_kg` | numeric(6,2) ≥ 0 | default 0; berat sampah yang belum terpilah (v6.1) |
| `photo_path` | text | path di bucket `bukti-angkut`; wajib saat dibuat jika `status = diambil` |
| `photo_deleted_at` | timestamptz | diisi saat foto dihapus karena retensi |
| `note` | text | |

`unique (household_id, pickup_date)`: satu catatan per rumah per hari.

**settings** (satu baris)

| Kolom | Default | Catatan |
|---|---|---|
| `photo_retention_days` | 365 | foto lebih tua dari ini dihapus |
| `photo_warn_days` | 14 | peringatan mulai muncul sekian hari sebelum dihapus |
| `last_warn_email_at` | null | agar email peringatan maksimal seminggu sekali |
| `setor_days` | `{}` | hari timbang & setor ke bank sampah (1 = Senin); kosong = tidak ditampilkan |
| `setor_time`, `setor_note` | `08:00`, "Timbang dan setor ke bank sampah" | |

### 4.4 Fungsi RPC

| Fungsi | Untuk | Isi |
|---|---|---|
| `public_rts()` | publik | daftar RT aktif (id, RT, RW, kelurahan) untuk form daftar. Tanpa data petugas |
| `my_gaslah()` | warga | RT, hari angkut, rentang jam, **estimasi jam jemput rumah**, nama dan nomor WA petugas. `security definer`, jadi warga tidak perlu akses ke tabel profil petugas |
| `pickup_stats(p_from, p_to, p_bucket, p_rt?, p_petugas?)` | semua peran | total kg per kategori (termasuk `campur`) per hari/minggu/bulan. `security invoker`: hasilnya otomatis dibatasi RLS (warga = rumahnya, petugas = RT yang dipegangnya, admin = semua) |
| `route_for(p_date)` | petugas, admin | RT yang dijadwalkan pada tanggal itu (default hari ini) + rumahnya urut estimasi jam jemput + status catatannya |
| `admin_update_user(id, changes jsonb)` | admin | ubah hanya kunci yang dikirim: `role`, `status`, `name`, `phone`, `address`, `rt_id`, `pickup_order`, `pickup_eta`. Admin tidak bisa mengubah peran/status dirinya sendiri |
| `admin_list_users(role)` | admin | daftar user + email dan status konfirmasi email |
| `admin_overview()` | admin | angka dashboard: warga aktif/menunggu, petugas, RT, progres hari ini, foto yang akan dihapus |
| `admin_fill_eta(rt_id)` | admin | bagi rentang jam RT merata ke rumah aktif sesuai `pickup_order` |
| `gaslah_public()` | publik | ringkasan menu Gaslah (jsonb): 5 minggu terakhir per kategori + rumah memilah, RT aktif dengan jadwal, persentase 4 minggu, dan daftar kebiasaan rumah urut jemput **tanpa identitas**; jadwal setor. `security definer` |
| `household_habits()` | admin, petugas | kebiasaan tiap rumah aktif (nama, alamat, WA, jumlah angkutan dan campur 28 hari, tanggal terakhir). `security invoker`: dibatasi RLS |
| `photos_expiring()` | admin | daftar foto yang akan dihapus dalam `photo_warn_days` hari |

### 4.5 Aturan akses (RLS)

Fungsi bantu `app_role()` (`security definer`) mengembalikan peran user yang sedang login **hanya jika `status = aktif`**, selain itu `null`. Semua policy memakai fungsi ini, jadi user yang dinonaktifkan langsung kehilangan akses walaupun tokennya masih berlaku.

| Tabel | Baca | Tulis |
|---|---|---|
| konten edukasi | publik jika `published`; admin semua | admin |
| `quiz_questions` | publik jika kuisnya `published`; admin | admin |
| `profiles` | diri sendiri (status apa pun); petugas: warga **aktif** di RT yang dipegangnya; admin: semua | diri sendiri: `name`, `phone`, `address`; selebihnya lewat RPC admin |
| `rts` | admin: semua; petugas: RT yang dipegangnya; warga: lewat `my_gaslah()`; publik: lewat `public_rts()` | admin |
| `pickups` | admin: semua; petugas: catatan rumah di RT yang dipegangnya; warga: rumahnya | insert: petugas, untuk rumah aktif di RT-nya; update: petugas pemilik catatan pada hari yang sama, atau admin; delete: admin |
| `settings` | admin | admin |

Storage:
- `konten` (publik baca): tulis hanya admin. Path `<tabel>/<id>/<nama-file>`.
- `bukti-angkut` (privat): upload oleh petugas ke path `<household_id>/<tanggal>-<acak>.webp` untuk rumah di RT-nya. Baca: admin, petugas RT itu, dan warga pemilik rumah, lewat signed URL. Batas 300 KB, tipe `image/webp` atau `image/jpeg`.

Catatan: jawaban kuis (`answer`) ikut terkirim ke browser. Ini diterima karena kuis tidak punya taruhan.

### 4.6 Kompresi gambar

Semua gambar dikompres di browser (`#lib/image.ts`, canvas → webp, tanpa library) sebelum diunggah. Batas ukuran di bucket menjadi pengaman kedua.

| Jenis | Sisi terpanjang | Target ukuran | Batas bucket |
|---|---|---|---|
| Foto bukti angkut | 1024 px | ≤ 60 KB: kualitas mulai 0.6, turun 0.1 per percobaan sampai minimal 0.4; jika masih besar, sisi dikecilkan 20% | 300 KB |
| Gambar konten edukasi (sampul, langkah panduan) | 1600 px | ≤ 250 KB dengan cara yang sama, kualitas mulai 0.8 | 2 MB |

Data EXIF (termasuk lokasi GPS dari kamera HP) ikut terbuang karena gambar digambar ulang lewat canvas. Ini disengaja untuk privasi warga.

## 5. Halaman & rute

Publik (sama dengan v5): `/`, `/materi[/slug]`, `/pengolahan[/slug]`, `/panduan[/slug]`, `/kuis[/slug]`, `/tantangan[/slug]`, `/tentang`.

Menu Gaslah (§3.6):
```
/gaslah                   Ringkasan (publik; + rumah perlu didampingi & laporan WA untuk admin/petugas)
/gaslah/jadwal            Jadwal angkut, 14 hari ke depan, jadwal setor (publik)
/gaslah/warga             Kebiasaan memilah per rumah (admin, petugas)
```

Akun:
```
/masuk                    Masuk (menggantikan /login)
/daftar                   Daftar warga
/lupa-password
/akun/password            Atur password (tautan undangan/reset)
/akun                     Profil
/akun/menunggu            Akun menunggu verifikasi / ditolak / nonaktif
```

Warga:
```
/warga                    Dashboard: jadwal RT, estimasi jam jemput, WA petugas, total per periode, grafik
/warga/riwayat            Riwayat pengambilan + foto
```

Petugas:
```
/petugas                  Jadwal hari ini
/petugas/catat/[rumah]    Form catat pengambilan
/petugas/jadwal           Semua jadwal saya
/petugas/ringkasan        Dashboard petugas
```

Admin (menggantikan `/dashboard`):
```
/admin                    Dashboard ringkasan
/admin/rt[/id]            RT + jadwal + rumah (urutan & estimasi jam jemput)
/admin/petugas            Petugas
/admin/warga              Warga + verifikasi + undang
/admin/pengambilan        Data pengambilan
/admin/foto               Foto yang akan dihapus (retensi) + pengaturan masa simpan
/admin/materi[/id]  /admin/pengolahan[/id]  /admin/panduan[/id]  /admin/kuis[/id]  /admin/tantangan[/id]
/admin/akun               Akun admin
```

Guard di `+layout.ts` tiap grup: belum masuk → `/masuk`; status bukan `aktif` → `/akun/menunggu`; peran salah → halaman utama perannya. Guard di frontend hanya untuk kenyamanan. Keamanan sebenarnya ada di RLS.

SvelteKit memakai `adapter-static` dengan `fallback: 'index.html'`. `vercel.json` mengarahkan semua rute yang bukan file ke `index.html`.

## 6. Edge Function

Service key hanya ada di environment Edge Function, tidak pernah di frontend.

**`admin-users`** — memeriksa JWT pemanggil, lalu memastikan `app_role() = 'admin'` dengan query sebagai user tersebut. Aksi:
- `invite` — `auth.admin.inviteUserByEmail(email, { data: { name, phone, address }, redirectTo })`, lalu profil diatur `aktif` dengan peran (`warga` / `petugas` / `admin`) dan RT. Mengundang ulang email yang belum dikonfirmasi mengirim ulang undangan.
- Tautan atur password untuk user yang sudah ada memakai `resetPasswordForEmail` dari frontend, tanpa Edge Function.

Verifikasi, penolakan, pengaktifan kembali, dan penonaktifan tidak memakai Edge Function, cukup RPC `admin_set_user`.

**`cleanup-photos`** — dipanggil `pg_cron` setiap hari pukul 02.00 WIB lewat `pg_net`, dengan secret di header (bukan JWT user).
1. Hapus file di `bukti-angkut` untuk pengambilan yang `pickup_date` lebih tua dari `photo_retention_days`, lewat Storage API (berkas di storage tidak boleh dihapus dengan `DELETE` SQL langsung). Lalu isi `photo_deleted_at` dan kosongkan `photo_path`. Maksimal 500 file per jalan.
2. Jika ada foto yang akan dihapus dalam `photo_warn_days` hari dan email terakhir sudah lebih dari 7 hari, kirim email ringkasan ke semua admin aktif lewat SMTP yang sama dengan Auth.

## 7. Struktur proyek

```
edu-sampah/
├── docs/                         # prompt.md, SPEC.md, PLAN.md, logo sumber
├── supabase/
│   ├── config.jsonc              # supabase init; auth: signup on, email confirm on, site_url
│   ├── migrations/               # <timestamp>_*.sql: skema, RLS, storage, fungsi, seed konten
│   ├── seed.sql                  # data demo lokal: admin/petugas/warga contoh, jadwal, pengambilan
│   ├── functions/admin-users/    # Edge Function: undang user
│   ├── functions/cleanup-photos/ # Edge Function: hapus foto lewat retensi + email peringatan
│   └── tests/                    # pgTAP: *.test.sql
├── frontend/
│   ├── src/lib/supabase.ts       # klien + helper URL gambar
│   ├── src/lib/auth.ts           # sesi, profil, guard per peran
│   ├── src/lib/labels.json       # label kategori & kesulitan
│   ├── src/lib/image.ts          # resize → webp di browser
│   ├── src/routes/...            # sesuai §5
│   ├── static/logo/
│   └── vercel.json               # SPA fallback, header keamanan, cache aset
├── scripts/check-labels.mjs
└── Makefile                      # dev, test, db-reset, db-push, deploy-fn
```

`backend/`, `deploy/`, `frontend/Dockerfile`, dan `frontend/nginx/` dihapus setelah migrasi selesai. Kode lama tetap ada di branch `backend` dan tag `v5-pocketbase`.

## 8. Perintah

```bash
# lokal (butuh Docker)
npx supabase start               # Postgres, Auth, Storage, Studio lokal (Studio di :54323)
npx supabase db reset            # jalankan ulang migrasi + seed.sql
npx supabase functions serve     # Edge Function lokal
cd frontend && npm run dev       # PUBLIC_SUPABASE_URL / PUBLIC_SUPABASE_ANON_KEY dari .env.local
# test
npx supabase test db             # pgTAP (RLS per peran)
cd frontend && npm run check     # svelte-check
node scripts/check-labels.mjs
# produksi
npx supabase link --project-ref <ref>
npx supabase db push             # terapkan migrasi ke project cloud
npx supabase functions deploy admin-users
# frontend: push ke GitHub → Vercel build otomatis (root: frontend/)
```

## 9. Deploy

Domain belum ditentukan. Selama itu, frontend memakai domain bawaan Vercel (`<project>.vercel.app`), yang sudah HTTPS.

**Supabase (cloud):**
1. Buat project (region Singapore, `ap-southeast-1`), lalu `supabase link` dan `db push`.
2. Auth: email confirm **aktif**, `site_url` = URL Vercel, redirect URL `/akun/password` dan `/masuk`. Template email dalam bahasa Indonesia.
3. SMTP: Gmail SMTP (`smtp.gmail.com:465`) dengan akun Gmail khusus EduSampah + App Password. Ganti ke Resend/Brevo dengan domain sendiri setelah domain ada.
4. Edge Function: `functions deploy admin-users cleanup-photos`; secret `CRON_SECRET` dan kredensial SMTP lewat `supabase secrets set`. Aktifkan `pg_cron` dan `pg_net`.
5. Admin pertama: buat user di dashboard Supabase, lalu jalankan `update profiles set role='admin', status='aktif' where id=...` di SQL editor.
6. Backup: free tier tidak punya backup yang bisa diunduh. Admin mengekspor data secara berkala (`supabase db dump --data-only`), misalnya sebulan sekali.

**Vercel:**
1. Import repo, root directory `frontend`, build `npm run build`, output `build`.
2. Environment: `PUBLIC_SUPABASE_URL`, `PUBLIC_SUPABASE_ANON_KEY` (publishable key; aman di browser karena akses dijaga RLS).
3. Rollback: "Promote to production" pada deployment lama di dashboard Vercel. Migrasi database tidak ikut ter-rollback, jadi migrasi harus bersifat menambah (tidak menghapus kolom yang masih dipakai versi lama).

**Saat domain sudah dipilih:** tambahkan domain di Vercel, buat record DNS sesuai petunjuk Vercel (jika DNS di Cloudflare: mode **DNS only**), lalu ganti `site_url` dan redirect URL di Supabase Auth.

Raspberry Pi: rilis v5 dihentikan 2026-12-18 (`docker compose down`, atas persetujuan user). Alamat `edusampah.zipzip.my.id` sekarang dipakai versi Vercel. Data PocketBase lama masih ada di `/mnt/ssd/edusampah/pb_data`.

## 10. Desain visual

Palet dan aturan logo sama dengan v5:

| Token | Hex | Pemakaian |
|---|---|---|
| `--hijau-50` | `#F1F8E9` | latar section, kartu |
| `--hijau-100` | `#DCEDC8` | latar badge, hover |
| `--hijau-300` | `#AED581` | garis, ilustrasi |
| `--hijau-500` | `#8BC34A` | warna brand: tombol utama, header |
| `--hijau-800` | `#33691E` | link dan teks aksen di latar putih |
| `--hijau-900` | `#1B3D0F` | teks di atas `--hijau-500` |
| `--teks` | `#1F2937` | teks isi |
| `--latar` | `#FFFFFF` | latar halaman |
| `--peringatan` / `--bahaya` | `#F9A825` / `#C62828` | peringatan, sampah B3 |

- Teks di atas `--hijau-500` wajib `--hijau-900`, bukan putih.
- Area logo (header dan footer) berlatar putih karena logo UBK tidak transparan.
- Warna kategori sampah, juga dipakai di grafik Gaslah: organik hijau, anorganik biru `#1E88E5`, B3 merah `--bahaya`, residu abu `#757575`, belum terpilah (campur) cokelat `#8D6E63`.
- Warna kebiasaan rumah di ilustrasi desa: rutin hijau `#7CB342`, kadang kuning `#F9A825`, belum memilah merah `#C62828`, belum ada angkutan abu `#BDBDBD`, selalu dengan legenda teks. Grafik selalu disertai angka kg dan legenda teks, tidak mengandalkan warna saja.
- Halaman petugas dirancang untuk HP satu tangan: tombol besar (tinggi minimal 48 px), input angka `inputmode="decimal"`, tombol kamera `<input type="file" accept="image/*" capture="environment">`.

## 11. Konten contoh (seed)

- Konten edukasi v5 (5 artikel, 8 contoh pengolahan, 4 panduan, 4 kuis, 3 tantangan) dipindah ke migrasi SQL yang hanya mengisi jika tabel kosong. Sumbernya file JSON yang sama (`backend/migrations/data/seed/*.json`), dikonversi sekali. **Admin wajib meninjau isinya sebelum rilis publik**, terutama takaran, waktu fermentasi, dan klaim keamanan.
- `supabase/seed.sql` hanya untuk lokal: 1 admin, 2 petugas, 3 RT, 8 warga (1 menunggu, 1 ditolak), estimasi jam jemput, dan riwayat pengambilan 2 bulan untuk mengisi grafik. Tidak pernah di-push ke produksi.

## 12. Code style

- SQL: nama tabel dan kolom `snake_case` bahasa Inggris (konsisten dengan v5), nilai enum bahasa Indonesia (`menunggu`, `diambil`). Satu migrasi per perubahan. Migrasi yang sudah di-push ke produksi tidak diubah lagi.
- Setiap tabel baru langsung `enable row level security` di migrasi yang sama.
- Svelte: TypeScript, state lokal dulu, teks Indonesia langsung di komponen.
- Edge Function: TypeScript (Deno). Dependency: `@supabase/supabase-js` dan satu library SMTP untuk email peringatan retensi (disetujui user 2026-12-18).

## 13. Strategi testing

- **pgTAP** (`supabase/tests/`), dijalankan sebagai tiap peran (`set local role authenticated` + `request.jwt.claims`):
  - anon hanya melihat konten `published`, tidak bisa menulis apa pun;
  - pendaftar baru `menunggu` dan tidak bisa membaca RT atau pengambilan; mengisi `role` lewat metadata tidak berpengaruh;
  - warga hanya melihat pengambilan rumahnya, tidak bisa mengubah `role` / `status` / `rt_id` / `pickup_eta`;
  - petugas hanya bisa mencatat rumah aktif di RT-nya, tidak melihat pendaftar yang belum diverifikasi, tidak bisa mengubah catatan hari sebelumnya;
  - `admin_fill_eta` membagi jam dengan benar; `photos_expiring` menghitung batas retensi dengan benar;
  - user nonaktif kehilangan semua akses dengan token yang masih berlaku;
  - `pickup_stats` menjumlahkan dengan benar dan mengikuti RLS;
  - slug otomatis dan unik; jumlah seed konten.
- Frontend: `svelte-check`; alur daftar → verifikasi → catat → lihat di dashboard warga diuji di browser (Playwright ad hoc) sebelum rilis.

## 14. Keputusan user (2026-12-18)

| # | Topik | Keputusan |
|---|---|---|
| 1 | Arti "Gaslah" | Petugas angkut sampah yang sudah dipilah warga |
| 2 | Pembagian jadwal | Per RT. Setiap rumah mendapat estimasi jam jemput |
| 3 | Foto bukti | Disimpan di object storage (Supabase Storage) dengan masa simpan. Admin diberi peringatan sebelum foto dihapus. Default 365 hari, peringatan 14 hari sebelumnya; bisa diubah admin |
| 4 | Domain | `edusampah.zipzip.my.id` (2026-12-18), menggantikan situs v5 di Pi pada alamat yang sama |
| 5 | Pendaftar ditolak | Bisa diaktifkan kembali oleh admin dengan email yang sama |
| 6 | Status pilah | 4 kategori tetap, ditambah isian berat "belum terpilah (campur)" |
| 7 | Jadwal di menu Gaslah | Tetap per RT, ditampilkan dikelompokkan per RW; ditambah jadwal timbang & setor (semua RW) yang diatur admin |
| 8 | Akses menu Gaslah | Publik hanya angka gabungan, ilustrasi tanpa nama, grafik, jadwal. Nama rumah dan catat angkut hanya untuk admin/petugas |
| 9 | Warna grafik | Tambah satu warna untuk campur (5 warna) |

## 15. Batasan

Selalu:
- Aktifkan RLS di setiap tabel. Publik hanya melihat konten `published`.
- Batasi tipe dan ukuran file upload.
- Tampilkan alamat dan nomor WA warga hanya ke admin dan petugas RT-nya.

Tanya dulu:
- Menambah dependency di luar SvelteKit, `@supabase/supabase-js`, dan Supabase CLI.
- Mengubah skema setelah data produksi masuk (migrasi baru, bukan mengubah yang lama).
- Menghentikan stack EduSampah di Pi.

Jangan:
- Menaruh service key Supabase di frontend atau di repo.
- Commit `.env`, `.env.local`, atau `supabase/.temp/`.
- Menyentuh service lain di Pi.

## 16. Di luar cakupan v6

- Pembayaran atau iuran
- Peta dan rute GPS petugas
- Notifikasi push / WhatsApp otomatis (tombol WA hanya membuka chat)
- Poin dan leaderboard
- Meta OG server-side per halaman
- Multi-bahasa
