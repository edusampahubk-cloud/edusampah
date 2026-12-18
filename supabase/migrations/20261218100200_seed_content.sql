-- SB-3: konten contoh v5 (dikonversi dari backend/migrations/data/seed/*.json).
-- Hanya mengisi tabel yang masih kosong, jadi aman dijalankan di database yang sudah berisi konten.
-- Admin wajib meninjau isinya sebelum rilis publik (takaran, waktu fermentasi, klaim keamanan).

insert into public.articles (title, slug, excerpt, body, category, published)
select x.title, x.slug, x.excerpt, x.body, x.category, true
from jsonb_to_recordset($seed$[
 {
  "title": "Mengenal 4 Jenis Sampah: Organik, Anorganik, B3, dan Residu",
  "slug": "mengenal-4-jenis-sampah-organik-anorganik-b3-dan-residu",
  "excerpt": "Sampah rumah tangga bisa dikelompokkan menjadi empat jenis. Kenali ciri-cirinya agar memilah di rumah jadi lebih mudah dan tepat.",
  "category": "umum",
  "body": "<p>Setiap hari, rumah kita menghasilkan sampah: sisa sayur dari dapur, bungkus makanan, botol minuman, sampai baterai bekas remote TV. Kalau semuanya dicampur dalam satu kantong, sampah itu akan sulit diolah dan akhirnya menumpuk di tempat pembuangan akhir. Langkah pertama untuk mengelola sampah dengan baik adalah mengenal jenis-jenisnya. Secara sederhana, sampah rumah tangga bisa dibagi menjadi empat kelompok: <strong>organik</strong>, <strong>anorganik</strong>, <strong>B3</strong>, dan <strong>residu</strong>.</p><h2>1. Sampah Organik</h2><p>Sampah organik adalah sampah yang berasal dari makhluk hidup dan bisa membusuk secara alami. Di rumah, sampah organik biasanya menjadi bagian terbesar dari seluruh sampah yang kita buang. Contohnya:</p><ul><li>Sisa sayuran, kulit buah, dan sisa makanan</li><li>Ampas kopi dan ampas teh</li><li>Daun kering, rumput, dan ranting kecil dari halaman</li><li>Kulit telur dan tulang ikan</li></ul><p>Karena mudah membusuk, sampah organik yang tercampur dengan sampah lain akan menimbulkan bau, mengundang lalat dan tikus, serta membuat sampah lain menjadi kotor dan sulit didaur ulang. Kabar baiknya, sampah organik bisa diolah sendiri di rumah menjadi <strong>kompos</strong>, pakan <strong>maggot BSF</strong>, atau <strong>eco-enzyme</strong>. Dengan mengolah sampah organik, volume sampah yang dibuang bisa berkurang sangat banyak.</p><h2>2. Sampah Anorganik</h2><p>Sampah anorganik adalah sampah yang tidak mudah membusuk dan umumnya berasal dari bahan buatan atau hasil tambang. Banyak sampah anorganik yang masih punya nilai jual dan bisa didaur ulang, asalkan dalam keadaan bersih dan kering. Contohnya:</p><ul><li>Botol dan gelas plastik bekas minuman</li><li>Kardus, kertas, koran, dan majalah bekas</li><li>Kaleng minuman dan kaleng makanan</li><li>Botol kaca dan toples kaca</li></ul><p>Sebelum dikumpulkan, bilas sebentar botol atau kemasan yang bekas makanan, lalu keringkan. Kardus sebaiknya dilipat agar tidak memakan tempat. Sampah anorganik yang bersih bisa disetor ke <strong>bank sampah</strong> atau diberikan kepada pengepul, sehingga kembali menjadi bahan baku industri.</p><h2>3. Sampah B3 (Bahan Berbahaya dan Beracun)</h2><p>Sampah B3 adalah sampah yang mengandung zat berbahaya bagi kesehatan manusia dan lingkungan. Meskipun jumlahnya di rumah tangga relatif sedikit, sampah jenis ini perlu perhatian khusus. Contohnya:</p><ul><li>Baterai bekas dan aki</li><li>Lampu neon atau lampu hemat energi yang rusak</li><li>Obat-obatan kedaluwarsa</li><li>Kemasan pembasmi serangga, cairan pembersih lantai keras, dan cat</li><li>Barang elektronik rusak seperti ponsel, charger, dan kabel</li></ul><p>Sampah B3 <strong>tidak boleh dicampur</strong> dengan sampah lain, dibakar, atau dibuang ke saluran air. Zat berbahaya di dalamnya bisa mencemari tanah dan air tanah. Simpan sampah B3 di wadah tertutup yang diberi label, lalu serahkan ke titik pengumpulan khusus yang tersedia di wilayah Anda.</p><h2>4. Sampah Residu</h2><p>Sampah residu adalah sampah yang sulit didaur ulang dan tidak bisa diolah di rumah. Inilah sampah yang memang harus berakhir di tempat pembuangan akhir. Contohnya:</p><ul><li>Popok dan pembalut sekali pakai</li><li>Tisu bekas dan masker bekas</li><li>Bungkus makanan berlapis aluminium foil, seperti bungkus mi instan dan kemasan saset</li><li>Puntung rokok dan styrofoam yang kotor</li></ul><p>Tujuan memilah sampah adalah membuat jumlah sampah residu sekecil mungkin. Semakin sedikit residu yang kita hasilkan, semakin ringan beban tempat pembuangan akhir.</p><h2>Mulai dari Mana?</h2><p>Tidak perlu langsung sempurna. Cara paling mudah untuk memulai adalah menyiapkan tiga wadah di rumah: satu untuk <strong>organik</strong>, satu untuk <strong>anorganik</strong>, dan satu untuk <strong>residu</strong>. Sampah B3 cukup dikumpulkan di kotak kecil tertutup karena jumlahnya sedikit. Tempelkan label atau gambar di setiap wadah agar seluruh anggota keluarga, termasuk anak-anak, tahu ke mana sampah harus dibuang.</p><p>Berikut beberapa tips agar kebiasaan ini bertahan:</p><ol><li>Letakkan wadah organik di dapur, dekat tempat memasak dan mencuci piring.</li><li>Pastikan sampah anorganik dalam keadaan kering supaya tidak bau saat disimpan.</li><li>Ajak seluruh anggota keluarga dan jelaskan alasannya dengan bahasa sederhana.</li><li>Jika ragu, tanyakan pada pengurus bank sampah atau kader lingkungan di RW Anda.</li></ol><p>Dengan mengenal empat jenis sampah ini, Anda sudah selangkah lebih maju. Memilah sampah adalah kebiasaan kecil yang dampaknya besar, baik untuk kebersihan rumah maupun untuk lingkungan Bandung Raya yang kita tinggali bersama.</p>"
 },
 {
  "title": "Kenapa Memilah Sampah Harus Dimulai dari Rumah",
  "slug": "kenapa-memilah-sampah-harus-dimulai-dari-rumah",
  "excerpt": "Sampah yang sudah tercampur sulit dipisahkan lagi. Itulah sebabnya pemilahan paling efektif dilakukan di rumah, tempat sampah pertama kali dihasilkan.",
  "category": "umum",
  "body": "<p>Banyak orang berpikir bahwa urusan sampah selesai begitu kantong sampah diletakkan di depan rumah. Padahal, perjalanan sampah baru saja dimulai. Sampah diangkut ke tempat penampungan sementara, lalu dibawa ke tempat pembuangan akhir (TPA). Jika semua sampah dibuang tercampur, hampir semuanya akan berakhir menumpuk di TPA. Di sinilah peran rumah tangga menjadi sangat penting.</p><h2>Sampah Tercampur Sulit Dipisahkan Lagi</h2><p>Bayangkan kantong berisi sisa nasi bercampur kuah sayur, kertas, botol plastik, dan popok bekas. Setelah beberapa jam, semuanya basah dan berbau. Kertas tidak bisa didaur ulang lagi karena basah dan kotor. Botol plastik harus dicuci ulang sebelum bisa dijual. Sisa makanan yang sebenarnya bisa dijadikan kompos ikut tercemar oleh sampah lain.</p><p>Memisahkan sampah yang sudah tercampur membutuhkan tenaga, waktu, dan biaya yang jauh lebih besar dibandingkan memilahnya sejak awal. Petugas kebersihan dan pemulung sering harus memilah sampah kotor dengan tangan, yang berisiko bagi kesehatan mereka. Sebaliknya, ketika sampah sudah dipilah di rumah, setiap jenis sampah bisa langsung dikirim ke tempat yang tepat.</p><h2>Rumah adalah Sumber Sampah Terbesar</h2><p>Sebagian besar sampah di perkotaan berasal dari rumah tangga, dan sebagian besar sampah rumah tangga adalah sampah organik dari dapur. Artinya, keputusan kecil di dapur setiap hari punya pengaruh besar terhadap jumlah sampah yang harus diangkut dan dibuang. Kawasan Bandung Raya pun pernah mengalami masa-masa ketika sampah menumpuk di jalan karena kapasitas tempat pembuangan terbatas. Pengalaman itu mengingatkan kita bahwa TPA bukan solusi yang bisa diandalkan selamanya.</p><h2>Manfaat Memilah Sampah dari Rumah</h2><p>Memilah sampah bukan sekadar membantu pemerintah atau petugas kebersihan. Banyak manfaat yang bisa dirasakan langsung oleh keluarga:</p><ul><li><strong>Rumah lebih bersih dan tidak bau.</strong> Sampah organik yang dipisahkan bisa segera diolah, sehingga tidak membusuk di tempat sampah bersama barang lain.</li><li><strong>Ada nilai ekonomi.</strong> Sampah anorganik yang bersih dan kering bisa ditabung di bank sampah atau dijual ke pengepul.</li><li><strong>Pupuk gratis untuk tanaman.</strong> Sampah organik bisa diolah menjadi kompos untuk menyuburkan tanaman di halaman atau pot.</li><li><strong>Lebih aman.</strong> Sampah B3 seperti baterai dan lampu bekas tidak tercampur dan tidak membahayakan petugas kebersihan.</li><li><strong>Mendidik anak.</strong> Anak-anak belajar tanggung jawab dan kepedulian terhadap lingkungan dari kebiasaan sehari-hari di rumah.</li></ul><h2>Mengurangi Beban TPA dan Mencegah Masalah Lingkungan</h2><p>Sampah organik yang menumpuk di TPA tanpa udara akan membusuk dan menghasilkan gas metana, yaitu gas rumah kaca yang ikut memicu perubahan iklim. Gas ini juga mudah terbakar dan bisa menyebabkan kebakaran di TPA. Selain itu, air lindi dari tumpukan sampah bisa merembes ke tanah dan mencemari sumber air di sekitarnya.</p><p>Ketika sampah organik diolah di rumah dan sampah anorganik dikirim ke daur ulang, jumlah sampah yang masuk ke TPA bisa berkurang sangat banyak. Yang tersisa hanyalah sampah residu yang memang tidak bisa diolah.</p><h2>Langkah Sederhana untuk Memulai</h2><p>Memilah sampah tidak harus rumit atau mahal. Berikut langkah yang bisa langsung dicoba minggu ini:</p><ol><li>Siapkan tiga wadah: organik, anorganik, dan residu. Ember bekas atau kardus pun bisa digunakan.</li><li>Beri label yang jelas, misalnya dengan tulisan besar atau gambar contoh sampah.</li><li>Sepakati aturan bersama keluarga dan tempelkan daftar contoh sampah di dekat wadah.</li><li>Tentukan ke mana setiap jenis sampah akan pergi: organik untuk kompos, anorganik untuk bank sampah, residu untuk petugas kebersihan.</li><li>Evaluasi setelah satu minggu. Wadah mana yang paling cepat penuh? Dari situ Anda bisa melihat jenis sampah apa yang paling banyak dihasilkan keluarga.</li></ol><h2>Satu Rumah, Satu Langkah</h2><p>Perubahan besar dimulai dari kebiasaan kecil. Jika satu rumah memilah sampah, dampaknya mungkin terasa kecil. Namun, jika satu RT, satu RW, hingga satu kelurahan melakukannya bersama, jumlah sampah yang terselamatkan dari TPA akan sangat besar. Ajak tetangga, diskusikan di pertemuan warga, dan dukung kegiatan bank sampah di lingkungan Anda. Memilah sampah dari rumah adalah cara paling nyata untuk menjaga lingkungan tempat kita tinggal.</p>"
 },
 {
  "title": "Bahaya Membakar Sampah bagi Kesehatan dan Lingkungan",
  "slug": "bahaya-membakar-sampah-bagi-kesehatan-dan-lingkungan",
  "excerpt": "Membakar sampah memang terasa praktis, tetapi asapnya mengandung zat berbahaya yang bisa merusak paru-paru dan mencemari lingkungan sekitar rumah.",
  "category": "residu",
  "body": "<p>Di banyak lingkungan, membakar sampah di halaman atau lahan kosong masih dianggap cara cepat untuk menyingkirkan sampah. Sampah hilang dalam hitungan jam dan tidak perlu menunggu petugas datang. Namun, di balik kepraktisan itu, ada bahaya besar yang sering tidak disadari. Asap pembakaran sampah tidak hanya mengganggu, tetapi juga mengandung zat beracun yang bisa merugikan kesehatan keluarga dan tetangga.</p><h2>Apa yang Terjadi Saat Sampah Dibakar?</h2><p>Sampah rumah tangga terdiri dari berbagai bahan: plastik, kertas, kain, karet, sisa makanan, bahkan kadang baterai atau kaleng semprot. Pembakaran di tempat terbuka tidak pernah mencapai suhu yang cukup tinggi dan stabil untuk menghancurkan semua bahan itu dengan sempurna. Akibatnya, pembakaran menghasilkan asap pekat yang membawa berbagai zat berbahaya, antara lain:</p><ul><li><strong>Partikel halus (debu sangat kecil)</strong> yang bisa masuk jauh ke dalam paru-paru</li><li><strong>Dioksin dan furan</strong>, zat beracun yang terbentuk terutama saat plastik dibakar</li><li><strong>Karbon monoksida</strong>, gas tidak berbau yang mengganggu pengangkutan oksigen dalam darah</li><li><strong>Logam berat</strong> dari baterai, cat, atau bahan elektronik yang ikut terbakar</li></ul><h2>Dampak bagi Kesehatan</h2><p>Orang yang paling berisiko adalah mereka yang berada di dekat sumber asap, seperti anggota keluarga sendiri dan tetangga di sekitar rumah. Kelompok yang paling rentan adalah <strong>anak-anak, lansia, ibu hamil</strong>, serta orang dengan penyakit asma atau gangguan jantung.</p><p>Dalam jangka pendek, asap pembakaran sampah dapat menyebabkan:</p><ul><li>Batuk, sesak napas, dan iritasi tenggorokan</li><li>Mata perih dan berair</li><li>Sakit kepala dan pusing</li><li>Kambuhnya serangan asma</li></ul><p>Dalam jangka panjang, menghirup asap pembakaran secara berulang dapat meningkatkan risiko penyakit saluran pernapasan, gangguan paru-paru, dan penyakit jantung. Zat seperti dioksin juga dapat menumpuk di dalam tubuh dan dikaitkan dengan gangguan hormon serta kanker.</p><h2>Dampak bagi Lingkungan</h2><p>Bahaya pembakaran sampah tidak berhenti di udara. Abu sisa pembakaran mengandung zat beracun yang bisa terbawa air hujan ke tanah, selokan, dan sumur. Zat beracun yang jatuh ke tanah dapat terserap oleh tanaman sayur di kebun dan rumput yang dimakan ternak, lalu masuk kembali ke tubuh manusia melalui makanan.</p><p>Pembakaran sampah juga menambah polusi udara di kawasan permukiman yang padat. Di daerah cekungan seperti Bandung Raya, udara kotor bisa tertahan lebih lama terutama pada pagi dan malam hari. Selain itu, api dari pembakaran sampah bisa merambat dan menyebabkan kebakaran lahan atau rumah, terutama di musim kemarau.</p><h2>Membakar Sampah Bukan Solusi</h2><p>Membakar sampah hanya memindahkan masalah dari tanah ke udara yang kita hirup bersama. Aturan pengelolaan sampah di Indonesia juga melarang pembakaran sampah secara terbuka karena dampaknya yang merugikan. Lalu, apa yang bisa dilakukan sebagai gantinya?</p><ol><li><strong>Pilah sampah sejak dari rumah.</strong> Pisahkan sampah organik, anorganik, B3, dan residu.</li><li><strong>Olah sampah organik.</strong> Daun kering dan sisa dapur bisa dijadikan kompos, bukan dibakar.</li><li><strong>Setor sampah anorganik ke bank sampah.</strong> Plastik, kertas, dan kaleng yang bersih punya nilai jual.</li><li><strong>Serahkan sampah residu ke petugas kebersihan.</strong> Jika layanan pengangkutan belum ada, diskusikan bersama pengurus RT/RW untuk mencari solusi bersama.</li><li><strong>Kurangi sampah dari awal.</strong> Bawa tas belanja dan wadah sendiri untuk mengurangi kemasan sekali pakai.</li></ol><h2>Bagaimana dengan Daun Kering?</h2><p>Banyak warga membakar tumpukan daun kering karena dianggap tidak berbahaya. Padahal, asap dari daun yang dibakar tetap mengandung partikel halus yang mengganggu pernapasan. Daun kering justru merupakan bahan yang sangat baik untuk kompos karena menjadi sumber karbon yang menyeimbangkan sisa dapur yang basah. Cukup kumpulkan di satu sudut halaman atau masukkan ke dalam karung berlubang, dan dalam beberapa bulan daun itu akan berubah menjadi pupuk.</p><h2>Ajak Lingkungan Sekitar</h2><p>Mengubah kebiasaan membakar sampah tidak bisa dilakukan sendirian. Bicarakan dengan tetangga secara baik-baik, sampaikan dampaknya bagi kesehatan anak-anak, dan tawarkan alternatif yang lebih aman. Kegiatan warga seperti kerja bakti, pembuatan kompos bersama, atau pendirian bank sampah bisa menjadi langkah awal untuk menciptakan lingkungan yang bebas asap pembakaran sampah.</p>"
 },
 {
  "title": "Sampah B3 Rumah Tangga: Contoh dan Cara Membuangnya",
  "slug": "sampah-b3-rumah-tangga-contoh-dan-cara-membuangnya",
  "excerpt": "Baterai, lampu, obat kedaluwarsa, dan kemasan pembasmi serangga termasuk sampah B3. Begini cara mengenali dan menanganinya dengan aman.",
  "category": "b3",
  "body": "<p>Saat mendengar istilah limbah berbahaya, kebanyakan orang membayangkan pabrik atau rumah sakit. Padahal, rumah kita juga menghasilkan sampah berbahaya, meskipun jumlahnya kecil. Sampah ini disebut <strong>sampah B3</strong>, singkatan dari Bahan Berbahaya dan Beracun. Jika dibuang sembarangan, sampah B3 bisa membahayakan kesehatan keluarga, petugas kebersihan, dan lingkungan.</p><h2>Ciri-ciri Sampah B3</h2><p>Sebuah barang termasuk sampah B3 jika memiliki satu atau lebih sifat berikut: mudah terbakar, mudah meledak, beracun, korosif (bisa merusak kulit atau logam), atau dapat menyebabkan infeksi. Cara mudah mengenalinya adalah dengan membaca label kemasan. Jika ada simbol peringatan seperti api, tengkorak, atau tanda seru, atau tulisan seperti \"jauhkan dari jangkauan anak-anak\" dan \"berbahaya bila tertelan\", kemasan bekasnya kemungkinan besar termasuk sampah B3.</p><h2>Contoh Sampah B3 di Rumah</h2><ul><li><strong>Baterai bekas</strong>, baik baterai kecil untuk remote dan jam maupun baterai isi ulang dari ponsel dan laptop</li><li><strong>Lampu neon dan lampu hemat energi</strong> yang rusak, karena sebagian mengandung merkuri</li><li><strong>Obat-obatan kedaluwarsa</strong> atau obat yang sudah tidak dipakai</li><li><strong>Kemasan pembasmi serangga</strong>, racun tikus, dan pestisida tanaman</li><li><strong>Kaleng semprot (aerosol)</strong> seperti pengharum ruangan dan obat nyamuk semprot</li><li><strong>Sisa cat, tiner, dan lem</strong></li><li><strong>Oli bekas</strong> kendaraan</li><li><strong>Cairan pembersih keras</strong>, misalnya pembersih kerak kamar mandi dan pemutih</li><li><strong>Barang elektronik rusak</strong> seperti ponsel, charger, kabel, dan perangkat kecil lainnya</li><li><strong>Termometer air raksa</strong> yang pecah</li></ul><h2>Mengapa Sampah B3 Tidak Boleh Dicampur?</h2><p>Ketika sampah B3 dibuang bersama sampah biasa, zat berbahaya di dalamnya bisa bocor dan mencemari sampah lain. Baterai yang rusak dapat mengeluarkan cairan logam berat yang meresap ke tanah dan air tanah. Lampu yang pecah dapat melepaskan uap merkuri. Kaleng aerosol bisa meledak jika terkena panas atau terhimpit di truk sampah. Petugas kebersihan yang memilah sampah dengan tangan juga berisiko terluka atau keracunan.</p><p>Sampah B3 juga <strong>tidak boleh dibakar</strong>, karena pembakaran justru melepaskan zat beracun ke udara. Jangan pula membuang cairan kimia atau oli bekas ke wastafel, selokan, atau sungai.</p><h2>Cara Menyimpan Sampah B3 di Rumah</h2><p>Karena jumlahnya sedikit, sampah B3 bisa dikumpulkan dulu di rumah sebelum diserahkan ke tempat yang tepat. Ikuti langkah berikut:</p><ol><li>Siapkan <strong>kotak atau wadah khusus yang tertutup rapat</strong>, misalnya toples plastik bekas atau kotak kardus yang kokoh.</li><li>Beri <strong>label yang jelas</strong>, seperti \"SAMPAH B3 - JANGAN DIBUKA ANAK-ANAK\".</li><li>Simpan di tempat yang <strong>kering, sejuk, dan jauh dari jangkauan anak-anak</strong>, serta jauh dari sumber api.</li><li>Untuk baterai, tutup bagian kutubnya dengan selotip agar tidak terjadi korsleting.</li><li>Bungkus lampu yang pecah dengan kertas atau kardus tebal agar pecahannya tidak melukai siapa pun.</li><li>Biarkan sisa cairan kimia tetap di <strong>kemasan aslinya</strong> dan tutup rapat agar isinya tetap jelas.</li></ol><h2>Ke Mana Sampah B3 Diserahkan?</h2><p>Penanganan akhir sampah B3 sebaiknya dilakukan oleh pihak yang memiliki fasilitas khusus. Beberapa pilihan yang bisa dicek di wilayah Anda:</p><ul><li><strong>Titik pengumpulan (dropbox) khusus</strong> untuk baterai, lampu, atau sampah elektronik yang kadang tersedia di kantor pemerintahan, pusat perbelanjaan, atau toko elektronik</li><li><strong>Program pengumpulan dari dinas lingkungan hidup setempat</strong> atau dari kelurahan</li><li><strong>Bank sampah</strong> yang memiliki program penerimaan sampah elektronik atau B3</li><li><strong>Apotek atau fasilitas kesehatan</strong> yang menerima obat-obatan tidak terpakai</li><li><strong>Bengkel</strong> yang menampung oli bekas untuk diserahkan ke pengolah resmi</li></ul><p>Jika belum ada tempat pengumpulan di sekitar Anda, simpan dulu dengan aman di rumah dan tanyakan kepada pengurus RT/RW atau kader lingkungan. Mengumpulkan sampah B3 bersama satu lingkungan juga memudahkan penyerahannya.</p><h2>Tips Khusus untuk Obat Kedaluwarsa</h2><p>Jika tidak ada fasilitas yang menerima obat bekas, obat bisa dibuang dengan cara yang lebih aman: keluarkan obat dari kemasannya, campurkan dengan tanah atau ampas kopi, masukkan ke dalam plastik tertutup, lalu buang bersama sampah residu. Rusak atau sobek label pada kemasannya agar tidak disalahgunakan. Untuk obat cair, jangan dibuang ke saluran air.</p><h2>Kurangi dari Sumbernya</h2><p>Cara terbaik menangani sampah B3 adalah dengan mengurangi jumlahnya. Gunakan baterai isi ulang, pilih lampu LED yang lebih awet, beli obat dan cairan pembersih secukupnya, dan pertimbangkan bahan pembersih alami seperti eco-enzyme untuk keperluan tertentu. Dengan begitu, rumah menjadi lebih aman dan lingkungan pun lebih terjaga.</p>"
 },
 {
  "title": "Mengenal Bank Sampah dan TPS3R",
  "slug": "mengenal-bank-sampah-dan-tps3r",
  "excerpt": "Bank sampah dan TPS3R membantu warga mengubah sampah menjadi sesuatu yang bernilai. Kenali cara kerja keduanya dan bagaimana Anda bisa ikut terlibat.",
  "category": "anorganik",
  "body": "<p>Setelah memilah sampah di rumah, pertanyaan berikutnya adalah: ke mana sampah yang sudah dipilah itu dibawa? Dua tempat yang penting untuk dikenal adalah <strong>bank sampah</strong> dan <strong>TPS3R</strong>. Keduanya menjadi jembatan antara rumah tangga dan proses daur ulang, sehingga sampah tidak langsung berakhir di tempat pembuangan akhir.</p><h2>Apa Itu Bank Sampah?</h2><p>Bank sampah adalah tempat warga menabung sampah yang sudah dipilah, terutama sampah anorganik yang masih bernilai jual. Cara kerjanya mirip dengan bank pada umumnya. Warga yang menabung disebut <strong>nasabah</strong>, dan setiap sampah yang disetor dicatat nilainya dalam buku tabungan. Bank sampah biasanya dikelola oleh warga sendiri, misalnya pengurus RW, kader PKK, karang taruna, atau kelompok masyarakat lainnya.</p><h2>Bagaimana Cara Kerja Bank Sampah?</h2><ol><li><strong>Daftar sebagai nasabah.</strong> Warga mendaftar ke pengurus bank sampah dan mendapatkan buku tabungan.</li><li><strong>Pilah sampah di rumah.</strong> Pisahkan sampah anorganik sesuai jenisnya, misalnya plastik, kertas, kardus, logam, dan kaca.</li><li><strong>Bersihkan dan keringkan.</strong> Bilas botol dan kemasan bekas makanan, lalu keringkan agar tidak berbau.</li><li><strong>Setor pada jadwal yang ditentukan.</strong> Bank sampah biasanya buka pada hari tertentu, misalnya seminggu atau dua minggu sekali.</li><li><strong>Sampah ditimbang dan dicatat.</strong> Petugas menimbang sampah sesuai jenisnya, lalu mencatat nilainya berdasarkan harga yang berlaku.</li><li><strong>Tabungan bisa diambil.</strong> Saldo bisa diambil dalam bentuk uang, ditukar dengan sembako, atau dipakai untuk membayar kebutuhan tertentu sesuai kesepakatan pengelola.</li></ol><p>Harga setiap jenis sampah berbeda-beda dan bisa berubah mengikuti harga di pengepul. Umumnya, sampah yang bersih, kering, dan sudah dipilah per jenis akan dihargai lebih baik.</p><h2>Sampah Apa Saja yang Diterima?</h2><p>Setiap bank sampah bisa memiliki daftar yang berbeda, tetapi yang umum diterima antara lain:</p><ul><li>Botol dan gelas plastik bekas minuman</li><li>Kardus, kertas HVS, koran, dan majalah</li><li>Kaleng aluminium dan besi</li><li>Botol kaca</li><li>Plastik kemasan tertentu, seperti plastik bening dan jeriken</li></ul><p>Sebagian bank sampah juga menerima minyak jelantah atau sampah elektronik. Sebaiknya tanyakan langsung kepada pengurus bank sampah di lingkungan Anda.</p><h2>Apa Itu TPS3R?</h2><p><strong>TPS3R</strong> adalah singkatan dari Tempat Pengolahan Sampah Reduce, Reuse, Recycle. Berbeda dengan tempat penampungan sementara biasa yang hanya mengumpulkan sampah sebelum diangkut ke TPA, TPS3R adalah fasilitas untuk <strong>mengolah sampah di tingkat kawasan</strong>, misalnya satu kelurahan, desa, atau beberapa RW.</p><p>Di TPS3R, sampah dari rumah-rumah warga dikumpulkan, lalu dipilah dan diolah. Kegiatan yang biasanya dilakukan di TPS3R antara lain:</p><ul><li>Memilah sampah yang masuk menjadi organik, anorganik, dan residu</li><li>Mengolah sampah organik menjadi kompos atau pakan maggot</li><li>Mengumpulkan sampah anorganik yang bernilai untuk dijual ke pengepul atau industri daur ulang</li><li>Mengirim hanya sampah residu ke tempat pembuangan akhir</li></ul><p>Dengan adanya TPS3R, jumlah sampah yang harus diangkut ke TPA bisa berkurang. TPS3R biasanya dikelola oleh kelompok masyarakat dan bekerja sama dengan pemerintah desa atau kelurahan.</p><h2>Perbedaan Bank Sampah dan TPS3R</h2><p>Bank sampah lebih berfokus pada <strong>sampah anorganik bernilai</strong> yang disetor langsung oleh warga, dengan sistem tabungan. TPS3R mengelola <strong>seluruh aliran sampah</strong> dari kawasan, termasuk sampah organik dan residu, dengan proses pemilahan dan pengolahan yang lebih lengkap. Keduanya saling melengkapi, dan di beberapa tempat bank sampah bahkan menjadi bagian dari kegiatan TPS3R.</p><h2>Peran Warga Sangat Penting</h2><p>Bank sampah dan TPS3R hanya bisa berjalan baik jika warga ikut berperan. Sampah yang sudah dipilah dari rumah membuat pekerjaan pengelola jauh lebih ringan dan hasil olahannya lebih berkualitas. Berikut hal-hal yang bisa Anda lakukan:</p><ul><li>Cari tahu apakah sudah ada bank sampah atau TPS3R di lingkungan Anda melalui pengurus RT/RW atau kelurahan.</li><li>Daftar menjadi nasabah dan rutin menyetor sampah anorganik.</li><li>Pilah sampah sesuai aturan yang diminta pengelola TPS3R.</li><li>Jika belum ada, ajak tetangga dan pengurus RW untuk merintis bank sampah bersama.</li></ul><p>Mendirikan bank sampah tidak harus dimulai secara besar. Cukup dengan beberapa keluarga, timbangan, buku catatan, dan kerja sama dengan pengepul. Dari langkah kecil itu, sampah yang tadinya dianggap tidak berguna bisa menjadi tabungan, sekaligus menjaga lingkungan tetap bersih.</p>"
 }
]$seed$::jsonb) as x(title text, slug text, excerpt text, body text, category text)
where not exists (select 1 from public.articles);

insert into public.guides (title, slug, summary, category, materials, steps, published)
select x.title, x.slug, x.summary, x.category,
  array(select jsonb_array_elements_text(x.materials)), x.steps, true
from jsonb_to_recordset($seed$[
 {
  "title": "Memilah Sampah dengan 3 Wadah di Rumah",
  "slug": "memilah-sampah-dengan-3-wadah-di-rumah",
  "summary": "Cara praktis memulai pemilahan sampah di rumah dengan tiga wadah: organik, anorganik, dan residu, ditambah kotak kecil untuk sampah B3.",
  "category": "umum",
  "materials": [
   "3 wadah atau ember bertutup (boleh memakai ember atau kardus bekas)",
   "1 kotak kecil bertutup untuk sampah B3",
   "Kertas, spidol, dan selotip untuk label",
   "Kantong atau karung bekas untuk menyimpan sampah anorganik"
  ],
  "steps": [
   {
    "title": "Siapkan tiga wadah",
    "body": "Sediakan tiga wadah untuk sampah organik, anorganik, dan residu. Wadah organik sebaiknya bertutup dan berukuran kecil agar cepat dikosongkan."
   },
   {
    "title": "Beri label yang jelas",
    "body": "Tulis nama jenis sampah dengan huruf besar di setiap wadah, lalu tambahkan contoh atau gambar. Label bergambar membantu anak-anak dan lansia memahami aturannya."
   },
   {
    "title": "Letakkan di tempat yang tepat",
    "body": "Simpan wadah organik di dapur, dekat tempat memasak dan mencuci piring. Wadah anorganik dan residu bisa diletakkan di dekat pintu belakang atau di tempat yang mudah dijangkau."
   },
   {
    "title": "Siapkan kotak B3",
    "body": "Gunakan kotak kecil bertutup untuk baterai bekas, lampu rusak, dan obat kedaluwarsa. Simpan kotak ini jauh dari jangkauan anak-anak dan sumber api."
   },
   {
    "title": "Bersihkan sampah anorganik",
    "body": "Bilas sebentar botol dan kemasan bekas makanan atau minuman, lalu keringkan sebelum dimasukkan ke wadah anorganik. Sampah yang bersih tidak berbau dan lebih mudah disetor ke bank sampah."
   },
   {
    "title": "Ajak seluruh keluarga",
    "body": "Jelaskan aturan pemilahan kepada semua anggota keluarga dan tempelkan daftar contoh sampah di dekat wadah. Tunjuk satu orang sebagai pengingat pada minggu pertama."
   },
   {
    "title": "Tentukan tujuan setiap wadah",
    "body": "Olah sampah organik menjadi kompos atau pakan maggot, setor sampah anorganik ke bank sampah, dan serahkan sampah residu kepada petugas kebersihan. Dengan tujuan yang jelas, pemilahan tidak berhenti di tengah jalan."
   },
   {
    "title": "Evaluasi setiap minggu",
    "body": "Perhatikan wadah mana yang paling cepat penuh dan sampah apa yang paling sering salah tempat. Gunakan hasil pengamatan ini untuk memperbaiki kebiasaan dan mengurangi sampah residu."
   }
  ]
 },
 {
  "title": "Membuat Kompos Takakura",
  "slug": "membuat-kompos-takakura",
  "summary": "Takakura adalah cara membuat kompos dalam keranjang berlubang yang cocok untuk rumah dengan lahan sempit. Tidak berbau jika dirawat dengan benar.",
  "category": "organik",
  "materials": [
   "1 keranjang plastik berlubang (keranjang cucian) dengan tutup",
   "Kardus bekas seukuran bagian dalam keranjang",
   "2 bantal sekam (karung kain atau kain jaring berisi sekam padi)",
   "Kompos jadi atau starter kompos secukupnya",
   "Kain penutup berpori (misalnya kain bekas)",
   "Sampah organik dapur yang sudah dicacah kecil",
   "Sekop kecil atau pengaduk"
  ],
  "steps": [
   {
    "title": "Lapisi keranjang dengan kardus",
    "body": "Masukkan kardus ke dalam keranjang sehingga melapisi dinding dan dasarnya. Kardus berfungsi menjaga kelembapan dan menyerap kelebihan air."
   },
   {
    "title": "Letakkan bantal sekam di dasar",
    "body": "Taruh satu bantal sekam di dasar keranjang. Bantal sekam membantu sirkulasi udara dan menjadi tempat berkembangnya mikroba pengurai."
   },
   {
    "title": "Isi dengan kompos jadi",
    "body": "Masukkan kompos jadi atau starter kompos hingga kira-kira setengah sampai dua pertiga tinggi keranjang. Kompos ini berisi mikroba yang akan mengurai sampah baru."
   },
   {
    "title": "Masukkan sampah organik yang sudah dicacah",
    "body": "Cacah sisa sayur dan kulit buah menjadi potongan kecil, lalu masukkan ke tengah kompos dan aduk hingga tertutup. Potongan kecil akan terurai lebih cepat."
   },
   {
    "title": "Tutup dengan bantal sekam dan kain",
    "body": "Letakkan bantal sekam kedua di bagian atas, tutup dengan kain, lalu pasang tutup keranjang. Simpan keranjang di tempat teduh yang tidak terkena hujan dan sinar matahari langsung."
   },
   {
    "title": "Ulangi setiap hari dan jaga kelembapan",
    "body": "Tambahkan sampah organik setiap hari sambil diaduk. Jika terlalu kering, percikkan sedikit air; jika terlalu basah atau berbau, tambahkan sekam, serbuk gergaji, atau daun kering."
   },
   {
    "title": "Hindari bahan tertentu",
    "body": "Jangan masukkan sisa makanan berminyak, daging, tulang besar, atau sampah anorganik dalam jumlah banyak. Bahan-bahan ini memperlambat proses dan bisa menimbulkan bau."
   },
   {
    "title": "Panen kompos",
    "body": "Jika keranjang sudah hampir penuh, ambil sebagian kompos dari atas, lalu diamkan di wadah terpisah sekitar satu sampai dua minggu hingga matang, berwarna gelap, dan berbau seperti tanah. Sisakan sebagian kompos di keranjang sebagai starter untuk siklus berikutnya."
   }
  ]
 },
 {
  "title": "Budidaya Maggot BSF Skala Rumah Tangga",
  "slug": "budidaya-maggot-bsf-skala-rumah-tangga",
  "summary": "Larva lalat Black Soldier Fly (maggot BSF) mampu menghabiskan sisa makanan dengan cepat. Hasilnya bisa menjadi pakan ternak dan pupuk.",
  "category": "organik",
  "materials": [
   "Wadah plastik atau ember lebar dengan tutup berlubang kecil",
   "Bibit maggot muda (baby maggot) atau telur BSF dari pembudidaya",
   "Sisa makanan dan sampah organik dapur",
   "Media awal seperti dedak, ampas tahu, atau sisa sayur yang dihaluskan",
   "Kain kasa atau jaring untuk penutup",
   "Wadah kecil untuk menampung maggot hasil panen"
  ],
  "steps": [
   {
    "title": "Siapkan wadah",
    "body": "Gunakan wadah plastik lebar yang dangkal dan beri lubang kecil di tutupnya untuk sirkulasi udara. Letakkan di tempat teduh, terlindung dari hujan, dan jauh dari jangkauan ayam atau kucing."
   },
   {
    "title": "Siapkan media awal",
    "body": "Isi dasar wadah dengan media lembap seperti dedak yang dicampur sedikit air atau ampas tahu. Media ini menjadi makanan pertama bagi maggot yang masih kecil."
   },
   {
    "title": "Masukkan bibit maggot",
    "body": "Tebarkan bibit maggot muda di atas media secara merata. Bibit bisa diperoleh dari pembudidaya maggot atau bank sampah yang mengelola maggot."
   },
   {
    "title": "Beri makan sisa dapur setiap hari",
    "body": "Tambahkan sisa makanan, sayur, dan buah yang sudah dicacah kecil sedikit demi sedikit. Sesuaikan jumlahnya dengan kemampuan maggot menghabiskannya agar tidak menumpuk dan membusuk."
   },
   {
    "title": "Jaga kelembapan dan hindari bahan tertentu",
    "body": "Media harus lembap tetapi tidak tergenang air; buang kelebihan cairan jika terlalu basah. Hindari memberi banyak minyak, makanan sangat pedas atau asin, serta bahan anorganik."
   },
   {
    "title": "Pisahkan maggot saat panen",
    "body": "Setelah sekitar dua sampai tiga minggu, maggot sudah cukup besar untuk dipanen. Pisahkan maggot dari sisa media dengan ayakan atau dengan membiarkannya merayap keluar menuju tempat yang lebih kering."
   },
   {
    "title": "Manfaatkan hasilnya",
    "body": "Maggot segar bisa menjadi pakan ayam, bebek, atau ikan karena kaya protein. Sisa media dan kotoran maggot (kasgot) bisa dimanfaatkan sebagai pupuk tanaman setelah dikeringkan."
   },
   {
    "title": "Lanjutkan siklus",
    "body": "Sisakan sebagian maggot hingga berubah menjadi pupa dan lalat dewasa di kandang khusus jika ingin menghasilkan telur sendiri. Untuk skala rumah tangga, membeli bibit secara berkala juga merupakan pilihan yang lebih sederhana."
   }
  ]
 },
 {
  "title": "Membuat Eco-Enzyme dari Kulit Buah",
  "slug": "membuat-eco-enzyme-dari-kulit-buah",
  "summary": "Eco-enzyme adalah cairan hasil fermentasi kulit buah, gula, dan air. Bisa dimanfaatkan sebagai pembersih alami dan penyubur tanaman setelah diencerkan.",
  "category": "organik",
  "materials": [
   "Wadah plastik bertutup rapat dengan mulut lebar (jangan wadah kaca)",
   "Gula merah atau molase, 1 bagian",
   "Kulit buah dan sisa sayur segar, 3 bagian",
   "Air bersih, 10 bagian",
   "Pisau dan talenan",
   "Kain saring dan botol untuk menyimpan hasil",
   "Kertas dan spidol untuk label tanggal"
  ],
  "steps": [
   {
    "title": "Siapkan perbandingan bahan",
    "body": "Gunakan perbandingan 1 bagian gula, 3 bagian kulit buah, dan 10 bagian air. Contohnya, 100 gram gula merah, 300 gram kulit buah, dan 1 liter air."
   },
   {
    "title": "Potong kulit buah",
    "body": "Potong kecil kulit buah dan sisa sayur yang masih segar, seperti kulit jeruk, nanas, pepaya, atau semangka. Hindari bahan yang sudah busuk, berminyak, atau bekas dimasak."
   },
   {
    "title": "Larutkan gula dalam air",
    "body": "Masukkan air ke dalam wadah, lalu larutkan gula merah hingga tercampur rata. Isi wadah hanya sekitar 60–80 persen agar ada ruang untuk gas hasil fermentasi."
   },
   {
    "title": "Masukkan kulit buah",
    "body": "Masukkan potongan kulit buah ke dalam larutan gula dan pastikan semuanya terendam. Tutup wadah rapat dan tempelkan label tanggal pembuatan."
   },
   {
    "title": "Buang gas secara berkala",
    "body": "Pada minggu-minggu awal, buka tutup wadah sebentar setiap satu atau dua hari untuk membuang gas, lalu tutup kembali. Tekan bahan yang mengapung agar tetap terendam."
   },
   {
    "title": "Diamkan selama tiga bulan",
    "body": "Simpan wadah di tempat sejuk, gelap, dan tidak terkena sinar matahari langsung selama sekitar tiga bulan. Jika muncul lapisan putih di permukaan, itu umumnya wajar; jika muncul belatung atau bau busuk menyengat, tambahkan sedikit gula dan tutup lebih rapat."
   },
   {
    "title": "Saring dan simpan",
    "body": "Setelah tiga bulan, saring cairannya dan simpan di botol bertutup. Eco-enzyme yang baik berwarna cokelat dan beraroma asam segar seperti buah fermentasi."
   },
   {
    "title": "Gunakan setelah diencerkan",
    "body": "Encerkan eco-enzyme dengan air sebelum dipakai untuk membersihkan lantai, mencuci peralatan, atau menyiram tanaman. Ampas sisa saringan bisa dimasukkan ke kompos atau dipakai lagi untuk fermentasi berikutnya."
   }
  ]
 }
]$seed$::jsonb) as x(title text, slug text, summary text, category text, materials jsonb, steps jsonb)
where not exists (select 1 from public.guides);

insert into public.methods (title, slug, summary, category, inputs, outputs, benefits, difficulty, duration, body, guide_id, sort_order, published)
select x.title, x.slug, x.summary, x.category,
  array(select jsonb_array_elements_text(x.inputs)),
  array(select jsonb_array_elements_text(x.outputs)),
  array(select jsonb_array_elements_text(x.benefits)),
  x.difficulty, coalesce(x.duration, ''), x.body,
  (select g.id from public.guides g where g.slug = x.guide_slug),
  e.ord::int, true
from jsonb_array_elements($seed$[
 {
  "title": "Eco-Enzyme",
  "slug": "eco-enzyme",
  "category": "organik",
  "summary": "Cairan hasil fermentasi kulit buah dan sayur segar, gula merah, dan air selama sekitar tiga bulan. Setelah diencerkan, bisa dipakai untuk membersihkan rumah dan menyiram tanaman.",
  "inputs": [
   "Kulit jeruk, lemon, dan jeruk nipis",
   "Kulit nanas",
   "Kulit pepaya, semangka, dan melon",
   "Kulit apel, pir, dan buah naga",
   "Sisa sayuran segar yang belum dimasak",
   "Gula merah atau molase sebagai pakan mikroba"
  ],
  "outputs": [
   "Cairan eco-enzyme berwarna cokelat beraroma asam segar",
   "Ampas kulit buah untuk bahan kompos atau starter berikutnya"
  ],
  "benefits": [
   "Mengurangi sampah kulit buah yang dibuang",
   "Menjadi cairan pembersih serbaguna setelah diencerkan",
   "Membantu menyuburkan tanaman bila dipakai sangat encer",
   "Murah dan bisa dibuat dengan wadah bekas"
  ],
  "difficulty": "mudah",
  "duration": "±3 bulan fermentasi",
  "body": "<p><strong>Eco-enzyme</strong> adalah cairan hasil fermentasi kulit buah dan sisa sayur segar yang dicampur gula merah dan air. Selama sekitar tiga bulan, ragi dan bakteri baik memakan gula dan mengurai kulit buah sehingga terbentuk cairan cokelat yang bersifat asam dan beraroma segar. Cara ini cocok untuk rumah yang setiap hari menghasilkan kulit buah, karena hanya butuh wadah bertutup dan sedikit kesabaran.</p><h2>Cara singkat</h2><p>Gunakan perbandingan berat <strong>1 : 3 : 10</strong>, yaitu 1 bagian gula merah atau molase, 3 bagian kulit buah atau sayur segar, dan 10 bagian air. Contohnya 100 gram gula merah, 300 gram kulit buah, dan 1 liter air.</p><ol><li>Larutkan gula merah di dalam air pada wadah plastik bertutup rapat yang bermulut lebar.</li><li>Masukkan potongan kecil kulit buah dan pastikan semuanya terendam.</li><li>Isi wadah hanya sekitar 60–80 persen agar ada ruang untuk gas.</li><li>Tutup rapat, beri label tanggal, lalu simpan di tempat sejuk dan teduh.</li><li>Pada minggu-minggu awal, buka tutup sebentar setiap satu atau dua hari untuk membuang gas.</li><li>Setelah sekitar tiga bulan, saring dan simpan cairannya di botol bertutup.</li></ol><h2>Tips agar berhasil</h2><ul><li>Pakai wadah plastik, bukan kaca. Gas fermentasi bisa membuat wadah kaca retak atau pecah.</li><li>Gunakan kulit buah yang masih segar dan sudah dicuci. Campuran beberapa jenis buah biasanya menghasilkan aroma yang lebih enak.</li><li>Tekan bahan yang mengapung agar tetap terendam.</li><li>Jika wadah mulai penuh gas lebih jarang, buka tutupnya cukup seminggu sekali.</li><li>Ampas hasil saringan bisa dimasukkan ke kompos atau dipakai lagi untuk fermentasi berikutnya.</li></ul><h2>Tanda berhasil dan gagal</h2><p>Eco-enzyme yang berhasil berwarna cokelat dan beraroma asam segar, mirip buah fermentasi atau cuka. Lapisan atau selaput <strong>putih</strong> di permukaan umumnya wajar. Sebaliknya, <strong>jamur hitam</strong>, belatung, atau bau busuk menyengat menandakan ada yang salah. Coba tambahkan sedikit gula, tekan bahan agar terendam, lalu tutup lebih rapat. Jika jamur hitam terus meluas dan bau busuk tidak hilang, sebaiknya cairan tidak dipakai dan mulai lagi dengan bahan baru.</p><h2>Kesalahan yang sering terjadi</h2><ul><li>Memasukkan daging, ikan, minyak, atau makanan matang. Bahan ini mudah busuk dan mengundang belatung.</li><li>Memakai buah yang sudah busuk atau berjamur.</li><li>Mengisi wadah sampai penuh sehingga tutup menggembung atau bocor.</li><li>Lupa membuang gas di minggu-minggu awal.</li><li>Menjemur wadah di bawah sinar matahari langsung.</li><li>Memakai cairan sebelum fermentasi selesai.</li></ul><h2>Cara memakai</h2><p>Selalu encerkan eco-enzyme sebelum dipakai, dan mulailah dari campuran yang sangat encer. Sebagai gambaran umum, untuk mengepel lantai cukup sekitar satu sampai dua sendok makan dalam satu ember air. Untuk menyiram tanaman, pakai jauh lebih encer, misalnya sekitar satu sendok teh untuk 3–5 liter air, karena cairan yang terlalu pekat dan asam bisa merusak daun dan akar. Coba dulu di area kecil atau pada satu tanaman sebelum dipakai lebih luas.</p><h2>Aman atau tidak?</h2><ul><li>Eco-enzyme <strong>bukan obat</strong>. Jangan diminum, jangan dioleskan ke luka, dan jauhkan dari mata.</li><li>Jangan mencampurnya dengan cairan pemutih atau pembersih kimia lain.</li><li>Hindari memakai cairan pekat pada permukaan batu alam seperti marmer, karena sifat asamnya bisa membuat permukaan kusam.</li><li>Beri label yang jelas pada botol dan simpan jauh dari jangkauan anak-anak agar tidak tertukar dengan minuman.</li></ul>",
  "guide_slug": "membuat-eco-enzyme-dari-kulit-buah"
 },
 {
  "title": "Kompos Takakura",
  "slug": "kompos-takakura",
  "category": "organik",
  "summary": "Mengompos sisa dapur di dalam keranjang berlubang dengan bantal sekam. Cocok untuk rumah dengan lahan sempit dan tidak berbau jika dirawat dengan benar.",
  "inputs": [
   "Sisa sayuran dan kulit buah",
   "Sisa nasi dan lauk tanpa minyak berlebih",
   "Ampas kopi dan ampas teh",
   "Kulit telur yang dihancurkan",
   "Daun kering dalam jumlah sedikit"
  ],
  "outputs": [
   "Kompos matang berwarna gelap dan gembur",
   "Starter kompos untuk siklus berikutnya"
  ],
  "benefits": [
   "Mengurangi sampah dapur setiap hari",
   "Tidak butuh lahan luas",
   "Menghasilkan pupuk untuk tanaman di rumah",
   "Bisa dibuat dari keranjang dan kardus bekas"
  ],
  "difficulty": "mudah",
  "duration": "±1–2 bulan hingga keranjang penuh, ditambah 1–2 minggu pematangan",
  "body": "<p><strong>Kompos Takakura</strong> adalah cara membuat kompos di dalam keranjang berlubang, misalnya keranjang cucian, yang dilapisi kardus dan diberi bantal sekam di bagian bawah dan atas. Di dalamnya ada kompos jadi yang berisi mikroba pengurai. Setiap hari sampah dapur yang sudah dicacah dimasukkan dan diaduk, lalu mikroba akan mengurainya menjadi kompos. Lubang keranjang dan bantal sekam menjaga udara tetap mengalir sehingga proses berjalan tanpa bau busuk.</p><p>Metode ini cocok untuk keluarga yang tinggal di rumah kecil atau perumahan padat, karena keranjang bisa diletakkan di teras, dapur belakang, atau garasi. Satu keranjang biasanya cukup untuk menampung sampah dapur sebuah keluarga kecil dalam waktu beberapa minggu.</p><h2>Cara singkat</h2><ol><li>Lapisi dinding dan dasar keranjang dengan kardus.</li><li>Letakkan satu bantal sekam di dasar keranjang.</li><li>Isi kompos jadi atau starter kompos hingga setengah sampai dua pertiga tinggi keranjang.</li><li>Masukkan sampah dapur yang sudah dicacah ke tengah kompos, lalu aduk hingga tertutup.</li><li>Tutup dengan bantal sekam kedua, kain berpori, dan tutup keranjang.</li><li>Ulangi setiap hari. Jika keranjang hampir penuh, ambil sebagian kompos dari atas dan matangkan di wadah lain selama satu sampai dua minggu.</li></ol><h2>Tips agar berhasil</h2><ul><li>Cacah sampah sekecil mungkin. Potongan kecil terurai jauh lebih cepat.</li><li>Jaga kelembapan seperti spons yang diperas: lembap, tetapi tidak meneteskan air.</li><li>Jika terlalu kering, percikkan sedikit air. Jika terlalu basah, tambahkan sekam, serbuk gergaji, atau daun kering.</li><li>Simpan keranjang di tempat teduh yang tidak terkena hujan dan sinar matahari langsung.</li><li>Keranjang yang terasa hangat saat diaduk menandakan mikroba sedang bekerja.</li><li>Sisakan sebagian kompos di keranjang sebagai starter untuk siklus berikutnya.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Memasukkan sisa makanan berminyak, daging, atau tulang besar sehingga muncul bau dan belatung.</li><li>Memasukkan sampah dalam potongan besar tanpa dicacah.</li><li>Membiarkan kompos terlalu basah, misalnya karena memasukkan sisa kuah atau air cucian.</li><li>Lupa mengaduk sehingga bagian tengah menjadi padat dan kekurangan udara.</li><li>Menaruh keranjang di tempat terbuka yang terkena hujan.</li></ul><h2>Aman atau tidak?</h2><p>Takakura tergolong aman untuk rumah tangga. Gunakan sarung tangan atau cuci tangan dengan sabun setelah mengaduk kompos. Jika muncul banyak lalat atau belatung, periksa apakah ada bahan berminyak atau daging yang masuk, lalu tutup permukaan dengan kompos kering dan sekam. Kompos sebaiknya benar-benar matang sebelum dipakai: berwarna gelap, gembur, dan berbau seperti tanah. Kompos yang belum matang bisa membuat akar tanaman \"terbakar\". Untuk tanaman sayur, aduk kompos dengan tanah terlebih dahulu dan cuci hasil panen sebelum dimasak.</p>",
  "guide_slug": "membuat-kompos-takakura"
 },
 {
  "title": "Budidaya Maggot BSF",
  "slug": "budidaya-maggot-bsf",
  "category": "organik",
  "summary": "Memanfaatkan larva lalat Black Soldier Fly untuk menghabiskan sisa makanan dengan cepat. Maggot bisa menjadi pakan ternak dan sisa medianya menjadi pupuk.",
  "inputs": [
   "Sisa nasi dan makanan",
   "Sisa sayuran dan buah",
   "Ampas tahu dan dedak",
   "Kulit buah yang lunak",
   "Sisa lauk dalam jumlah sedikit"
  ],
  "outputs": [
   "Maggot segar sebagai pakan ayam, bebek, atau ikan",
   "Kasgot (bekas media dan kotoran maggot) untuk pupuk"
  ],
  "benefits": [
   "Mengurai sisa makanan dengan cepat",
   "Menghasilkan pakan ternak kaya protein",
   "Mengurangi bau sampah dapur",
   "Sisa media bisa dipakai sebagai pupuk"
  ],
  "difficulty": "sedang",
  "duration": "±2–3 minggu dari bibit hingga panen",
  "body": "<p><strong>Maggot BSF</strong> adalah larva dari lalat Black Soldier Fly. Larva ini sangat rakus memakan bahan organik, termasuk sisa makanan yang biasanya cepat busuk. Dalam beberapa minggu, sisa dapur berubah menjadi tubuh maggot yang kaya protein dan sisa media yang bisa dipakai sebagai pupuk. Lalat BSF dewasa berbeda dengan lalat rumah: lalat dewasa umumnya tidak makan dan tidak suka hinggap di makanan manusia, sehingga budidayanya relatif bersih jika dikelola dengan baik.</p><p>Metode ini cocok untuk rumah yang menghasilkan banyak sisa makanan, misalnya keluarga besar, warung, atau rumah yang memelihara ayam dan ikan. Maggot bisa langsung diberikan sebagai pakan sehingga biaya pakan ikut berkurang.</p><h2>Cara singkat</h2><ol><li>Siapkan wadah plastik lebar dan dangkal dengan tutup berlubang kecil atau kain kasa.</li><li>Isi dasar wadah dengan media awal yang lembap, seperti dedak yang dicampur sedikit air atau ampas tahu.</li><li>Tebarkan bibit maggot muda yang diperoleh dari pembudidaya.</li><li>Beri sisa dapur yang sudah dicacah sedikit demi sedikit setiap hari.</li><li>Setelah sekitar dua sampai tiga minggu, pisahkan maggot dari sisa media dengan ayakan.</li><li>Manfaatkan maggot sebagai pakan dan sisa media sebagai pupuk setelah dikeringkan.</li></ol><h2>Tips agar berhasil</h2><ul><li>Sesuaikan jumlah makanan dengan kemampuan maggot. Makanan yang menumpuk akan membusuk dan berbau.</li><li>Cacah atau haluskan sisa makanan agar maggot muda mudah memakannya.</li><li>Jaga media tetap lembap, tetapi tidak tergenang. Buang kelebihan cairan bila terlalu basah.</li><li>Letakkan wadah di tempat teduh, terlindung dari hujan, dan jauh dari jangkauan ayam atau kucing.</li><li>Untuk skala rumah tangga, membeli bibit secara berkala lebih sederhana daripada memelihara lalat dewasa sendiri.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Memberi makan terlalu banyak sekaligus sehingga sisa makanan membusuk.</li><li>Memberi banyak minyak, makanan sangat pedas, atau sangat asin.</li><li>Media terlalu basah sehingga maggot berusaha kabur dari wadah.</li><li>Wadah tidak ditutup kasa sehingga lalat rumah ikut bertelur di dalamnya.</li><li>Mencampur plastik atau sampah anorganik ke dalam media.</li></ul><h2>Aman atau tidak?</h2><p>Budidaya maggot cukup aman jika wadah tertutup kasa dan rutin dibersihkan. Gunakan sarung tangan saat memanen dan cuci tangan dengan sabun sesudahnya. Maggot sebaiknya hanya diberi sisa makanan dan bahan organik yang tidak tercampur bahan kimia, karena maggot akan menjadi pakan hewan. Jika rumah berdekatan dengan tetangga, beri tahu mereka lebih dulu dan pastikan tidak ada bau yang mengganggu. Kasgot sebaiknya dikeringkan atau dikomposkan lagi sebelum dipakai untuk tanaman.</p>",
  "guide_slug": "budidaya-maggot-bsf-skala-rumah-tangga"
 },
 {
  "title": "Lubang Resapan Biopori",
  "slug": "lubang-resapan-biopori",
  "category": "organik",
  "summary": "Lubang kecil di tanah yang diisi sampah organik. Membantu air hujan meresap ke dalam tanah sekaligus mengubah sampah menjadi kompos.",
  "inputs": [
   "Daun kering dan rumput",
   "Sisa sayuran dan kulit buah",
   "Ampas kopi dan ampas teh",
   "Ranting kecil yang sudah dipotong",
   "Sisa makanan tanpa minyak dalam jumlah sedikit"
  ],
  "outputs": [
   "Kompos di dalam lubang yang bisa dipanen",
   "Tanah yang lebih gembur dan mudah menyerap air"
  ],
  "benefits": [
   "Mengurangi genangan air saat hujan",
   "Menambah cadangan air tanah",
   "Mengolah sampah organik tanpa wadah khusus",
   "Menyuburkan tanah di sekitar lubang"
  ],
  "difficulty": "mudah",
  "duration": "±2–3 bulan hingga kompos bisa dipanen",
  "body": "<p><strong>Lubang resapan biopori</strong> adalah lubang silinder kecil yang dibuat tegak lurus ke dalam tanah, lalu diisi sampah organik. Sampah di dalam lubang menjadi makanan bagi cacing, rayap, dan mikroba tanah. Hewan-hewan kecil ini membuat pori-pori atau saluran halus di dinding lubang sehingga air hujan lebih mudah meresap ke dalam tanah. Sambil membantu peresapan air, sampah organik di dalamnya perlahan berubah menjadi kompos.</p><p>Biopori cocok untuk rumah yang masih memiliki sedikit tanah terbuka, misalnya halaman depan atau taman kecil. Selain di rumah, biopori juga sering dibuat bersama di lingkungan RT, halaman sekolah, atau tempat ibadah untuk mengurangi genangan saat musim hujan.</p><h2>Cara singkat</h2><ol><li>Pilih lokasi tanah terbuka, misalnya di halaman, pinggir taman, atau dekat saluran air hujan.</li><li>Buat lubang dengan diameter sekitar 10 cm dan kedalaman sekitar 80–100 cm memakai bor biopori atau linggis.</li><li>Jika tanah mudah longsor, perkuat mulut lubang dengan potongan pipa pendek.</li><li>Isi lubang dengan sampah organik, terutama daun kering dan sisa sayur.</li><li>Tutup mulut lubang dengan penutup berlubang atau kawat ram agar aman diinjak.</li><li>Tambahkan sampah setiap kali isinya menyusut, dan panen kompos dari dasar lubang setelah sekitar dua sampai tiga bulan.</li></ol><h2>Tips agar berhasil</h2><ul><li>Buat beberapa lubang dengan jarak sekitar 50–100 cm agar sampah bisa diisikan bergiliran.</li><li>Campur sampah dapur dengan daun kering supaya tidak terlalu basah.</li><li>Cacah sampah sebelum dimasukkan agar lebih cepat terurai.</li><li>Lubang yang dibuat di dekat talang atau aliran air hujan akan lebih bermanfaat untuk mengurangi genangan.</li><li>Setelah dipanen, isi kembali lubang dengan sampah baru.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Memasukkan plastik, kaca, atau sampah anorganik lain ke dalam lubang.</li><li>Membiarkan lubang kosong sehingga dindingnya cepat runtuh dan pori-pori tanah tertutup.</li><li>Memasukkan banyak sisa makanan berminyak atau daging sehingga mengundang tikus dan bau.</li><li>Membuat lubang di tanah yang selalu tergenang atau di atas permukaan semen.</li><li>Tidak memasang penutup sehingga lubang berbahaya bagi anak-anak.</li></ul><h2>Aman atau tidak?</h2><p>Biopori aman bila mulut lubang selalu ditutup sehingga tidak ada kaki yang terperosok. Sebelum menggali, pastikan tidak ada pipa air, kabel listrik, atau saluran gas di bawah tanah. Hindari membuat lubang terlalu dekat dengan fondasi rumah, sumur, atau tangki septik, karena air yang meresap bisa membawa kotoran ke sumber air atau melemahkan tanah di dekat bangunan. Gunakan sarung tangan saat memanen kompos dari dalam lubang.</p>",
  "guide_slug": ""
 },
 {
  "title": "Pupuk Organik Cair (POC) dari Sisa Dapur",
  "slug": "pupuk-organik-cair-poc-dari-sisa-dapur",
  "category": "organik",
  "summary": "Fermentasi sisa sayur dan buah dengan air dan gula selama beberapa minggu. Hasilnya pupuk cair yang diencerkan untuk menyiram tanaman.",
  "inputs": [
   "Sisa sayuran segar seperti batang kangkung dan bayam",
   "Kulit dan sisa buah",
   "Air cucian beras",
   "Ampas kelapa atau ampas tahu dalam jumlah sedikit",
   "Gula merah atau molase sebagai pakan mikroba"
  ],
  "outputs": [
   "Pupuk organik cair untuk menyiram tanaman",
   "Ampas fermentasi untuk bahan kompos"
  ],
  "benefits": [
   "Mengolah sisa dapur menjadi pupuk",
   "Membantu menyuburkan tanaman pot dan kebun kecil",
   "Murah dan mudah dibuat dengan ember bekas",
   "Ampasnya masih bisa dikomposkan"
  ],
  "difficulty": "mudah",
  "duration": "±2–3 minggu fermentasi",
  "body": "<p><strong>Pupuk organik cair</strong> atau POC adalah cairan hasil fermentasi bahan organik seperti sisa sayur, buah, dan air cucian beras. Mikroba mengurai bahan-bahan tersebut sehingga zat hara di dalamnya larut ke dalam air. Cairan inilah yang dipakai sebagai pupuk setelah diencerkan. Berbeda dengan eco-enzyme yang difermentasi sekitar tiga bulan dan dipakai untuk berbagai keperluan, POC dibuat lebih singkat dan memang ditujukan untuk tanaman.</p><p>POC cocok untuk keluarga yang gemar menanam di pot, pekarangan, atau kebun sayur kecil. Bahan bakunya tersedia hampir setiap hari di dapur, seperti batang sayur, kulit buah, dan air bekas mencuci beras.</p><h2>Cara singkat</h2><ol><li>Cacah halus sekitar 1 kg sisa sayur dan buah yang masih segar.</li><li>Masukkan ke ember atau jeriken plastik bertutup, lalu tambahkan sekitar 2–3 liter air atau air cucian beras.</li><li>Larutkan beberapa sendok makan gula merah atau molase, lalu aduk rata. Bila ada, tambahkan sedikit bioaktivator cair dari toko pertanian untuk mempercepat proses.</li><li>Tutup wadah, tetapi buka sebentar setiap hari atau dua hari untuk membuang gas dan mengaduk.</li><li>Setelah sekitar dua sampai tiga minggu, saring cairannya dan simpan di botol bertutup.</li><li>Masukkan ampasnya ke kompos atau lubang biopori.</li></ol><h2>Tips agar berhasil</h2><ul><li>POC yang jadi biasanya beraroma asam seperti tapai, bukan bau busuk.</li><li>Simpan wadah di tempat teduh dan tidak terkena hujan.</li><li>Sisakan ruang kosong di bagian atas wadah agar gas tidak membuat tutup terlepas.</li><li>Encerkan sebelum dipakai, misalnya sekitar satu gelas POC untuk satu ember air. Siram ke tanah di sekitar tanaman, bukan langsung ke daun muda.</li><li>Pakai POC secara berkala, misalnya seminggu sekali, dan perhatikan respons tanaman.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Memasukkan daging, ikan, atau makanan bersantan dan berminyak sehingga baunya sangat menyengat.</li><li>Menutup wadah terlalu rapat tanpa pernah membuang gas.</li><li>Memakai POC tanpa diencerkan sehingga daun dan akar tanaman layu.</li><li>Membiarkan wadah terbuka sehingga lalat bertelur di dalamnya.</li><li>Menyiram terlalu sering dengan harapan tanaman cepat besar.</li></ul><h2>Aman atau tidak?</h2><p>POC aman dipakai untuk tanaman jika diencerkan dengan benar. Cairan ini bukan minuman, jadi beri label yang jelas dan simpan jauh dari jangkauan anak-anak. Gunakan sarung tangan saat menyaring dan cuci tangan sesudahnya. Jika muncul bau busuk menyengat atau belatung, kemungkinan ada bahan yang tidak cocok atau wadah kurang rapat; cairan seperti ini lebih baik dituang ke tumpukan kompos daripada disiramkan ke tanaman sayur. Cuci sayuran hasil kebun sebelum dimasak.</p>",
  "guide_slug": ""
 },
 {
  "title": "Bank Sampah",
  "slug": "bank-sampah",
  "category": "anorganik",
  "summary": "Menabung sampah anorganik yang sudah dipilah dan bersih. Sampah ditimbang, dicatat nilainya, lalu disalurkan ke pendaur ulang.",
  "inputs": [
   "Botol dan gelas plastik bekas minuman",
   "Kardus, kertas, koran, dan buku bekas",
   "Kaleng minuman dan kaleng makanan",
   "Botol dan toples kaca",
   "Barang logam kecil seperti panci rusak",
   "Wadah plastik keras seperti ember dan jeriken rusak"
  ],
  "outputs": [
   "Tabungan berupa uang atau catatan saldo",
   "Bahan baku daur ulang bagi industri",
   "Lingkungan rumah yang lebih rapi"
  ],
  "benefits": [
   "Sampah anorganik tidak berakhir di tempat pembuangan",
   "Menambah penghasilan atau tabungan keluarga",
   "Melatih kebiasaan memilah sejak dari rumah",
   "Mempererat kegiatan warga di lingkungan"
  ],
  "difficulty": "mudah",
  "duration": "Setoran rutin sesuai jadwal bank sampah, misalnya dua minggu sekali",
  "body": "<p><strong>Bank sampah</strong> bekerja mirip bank biasa, tetapi yang ditabung adalah sampah anorganik yang sudah dipilah. Warga menyetorkan sampah pada jadwal tertentu, petugas menimbang dan mencatatnya di buku tabungan, lalu nilainya dihitung berdasarkan jenis dan beratnya. Sampah yang terkumpul kemudian dijual ke pengepul atau pendaur ulang sehingga kembali menjadi bahan baku. Bank sampah biasanya dikelola oleh warga di tingkat RT, RW, sekolah, atau komunitas.</p><p>Manfaat terbesar bank sampah bukan hanya uangnya, tetapi kebiasaan memilah yang terbentuk. Sampah yang sudah terpilah dari rumah jauh lebih mudah didaur ulang dibandingkan sampah yang sudah tercampur dan kotor.</p><h2>Cara singkat</h2><ol><li>Cari tahu bank sampah terdekat dengan bertanya kepada pengurus RT atau RW.</li><li>Daftar sebagai nasabah dan tanyakan jenis sampah yang diterima serta jadwal penimbangan.</li><li>Pilah sampah anorganik di rumah sesuai kelompok yang diminta, misalnya botol plastik, gelas plastik, kardus, kertas, dan logam.</li><li>Bilas kemasan bekas makanan atau minuman, lalu keringkan.</li><li>Simpan di karung atau kantong terpisah hingga jadwal setor tiba.</li><li>Setorkan sampah, saksikan penimbangan, dan periksa catatan di buku tabungan.</li></ol><h2>Tips agar berhasil</h2><ul><li>Siapkan karung terpisah untuk setiap jenis sampah sejak awal agar tidak perlu memilah ulang.</li><li>Pipihkan botol plastik dan lipat kardus supaya hemat tempat.</li><li>Pisahkan tutup dan label botol jika bank sampah memintanya, karena bahannya sering berbeda.</li><li>Simpan sampah di tempat kering dan terlindung dari hujan.</li><li>Ajak anggota keluarga dan tetangga ikut menabung agar setoran lebih rutin.</li><li>Tanyakan daftar harga terbaru, karena nilai setiap jenis sampah bisa berubah.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Menyetorkan sampah yang masih kotor, basah, atau berbau sisa makanan.</li><li>Mencampur semua jenis sampah dalam satu karung.</li><li>Membasahi kardus atau kertas agar lebih berat. Ini merugikan bank sampah dan membuat kertas sulit didaur ulang.</li><li>Memasukkan sampah residu seperti popok atau tisu bekas.</li><li>Menyimpan sampah terlalu lama di tempat lembap sehingga menjadi sarang nyamuk dan kecoak.</li></ul><h2>Aman atau tidak?</h2><p>Menabung di bank sampah aman jika sampah ditangani dengan hati-hati. Bungkus pecahan kaca dengan kertas tebal dan beri tanda sebelum disetor. Tekan ke dalam tepi kaleng yang tajam atau gunakan sarung tangan saat menanganinya. Jangan mencampur sampah B3 seperti baterai, lampu, atau kemasan pestisida dengan sampah anorganik biasa, kecuali bank sampah memang menyediakan tempat khusus. Pastikan botol dan wadah tidak menyimpan genangan air agar tidak menjadi tempat berkembang biak nyamuk.</p>",
  "guide_slug": "memilah-sampah-dengan-3-wadah-di-rumah"
 },
 {
  "title": "Ecobrick",
  "slug": "ecobrick",
  "category": "anorganik",
  "summary": "Botol plastik yang dipadatkan dengan plastik bersih dan kering yang sulit didaur ulang. Menahan plastik agar tidak tercecer ke lingkungan, tetapi bukan daur ulang.",
  "inputs": [
   "Bungkus sachet dan kemasan berlapis aluminium",
   "Bungkus mi instan dan makanan ringan",
   "Kantong kresek tipis yang sudah rusak",
   "Plastik pembungkus dan sedotan",
   "Styrofoam kecil yang bersih",
   "Botol plastik bekas sebagai wadahnya"
  ],
  "outputs": [
   "Bata botol yang padat dan keras",
   "Bahan modul untuk bangku, meja kecil, atau pembatas taman"
  ],
  "benefits": [
   "Menahan plastik sulit daur ulang agar tidak tercecer ke selokan dan sungai",
   "Membuat kita sadar berapa banyak plastik yang dipakai",
   "Bisa menjadi kegiatan bersama keluarga atau warga",
   "Memanfaatkan botol bekas"
  ],
  "difficulty": "mudah",
  "duration": "±1–4 minggu per botol, tergantung jumlah plastik di rumah",
  "body": "<p><strong>Ecobrick</strong> adalah botol plastik yang diisi potongan plastik bersih dan kering sampai sangat padat, sehingga keras seperti bata. Beberapa ecobrick bisa disusun dan diikat menjadi bangku, meja kecil, atau pembatas taman. Perlu dipahami dengan jujur: ecobrick <strong>bukan daur ulang</strong>. Plastik di dalamnya tidak diubah menjadi bahan baru, melainkan hanya dikumpulkan dan dikunci agar tidak tercecer ke selokan, sungai, atau dibakar. Karena itu, ecobrick paling tepat untuk plastik yang memang tidak bisa didaur ulang atau tidak diterima bank sampah.</p><p>Urutan yang dianjurkan tetap sama: kurangi pemakaian plastik, gunakan ulang barang yang masih bisa dipakai, setorkan yang bernilai ke bank sampah, dan baru sisanya dijadikan ecobrick.</p><h2>Cara singkat</h2><ol><li>Pilih botol plastik bening berukuran sama, lengkap dengan tutupnya.</li><li>Kumpulkan plastik sulit daur ulang, seperti sachet dan bungkus makanan ringan. Cuci bila kotor, lalu keringkan sampai benar-benar kering.</li><li>Gunting plastik menjadi potongan kecil.</li><li>Masukkan potongan sedikit demi sedikit, lalu tekan dengan tongkat kayu atau bambu hingga padat.</li><li>Ulangi sampai botol penuh, keras, dan tidak penyok saat ditekan kuat.</li><li>Tutup rapat dan simpan sampai cukup banyak untuk dirangkai.</li></ol><h2>Tips agar berhasil</h2><ul><li>Utamakan dulu mengurangi plastik dan menyetorkan plastik bernilai ke bank sampah. Ecobrick adalah pilihan terakhir untuk sisanya.</li><li>Masukkan plastik lunak berwarna sama di dasar botol agar ecobrick terlihat rapi saat disusun.</li><li>Gunakan botol dengan ukuran dan merek yang seragam agar mudah dirangkai.</li><li>Ecobrick yang padat terasa berat dan tidak berubah bentuk saat ditekan.</li><li>Simpan di tempat teduh, jauh dari panas dan api.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Memasukkan botol plastik, gelas plastik, atau kardus yang sebenarnya masih bisa didaur ulang.</li><li>Memasukkan plastik basah atau bekas makanan sehingga berjamur dan berbau di dalam botol.</li><li>Memasukkan kertas, sisa organik, kaca, logam, atau benda tajam.</li><li>Mengisi terlalu longgar sehingga botol mudah penyok.</li><li>Menganggap ecobrick sebagai solusi utama, lalu tetap boros memakai plastik.</li></ul><h2>Aman atau tidak?</h2><p>Ecobrick aman untuk furnitur sederhana seperti bangku rendah atau pembatas taman. Namun ecobrick tidak dirancang untuk menahan beban bangunan, jadi jangan dipakai sebagai dinding atau tiang rumah. Jangan pernah membakar ecobrick, karena plastik yang terbakar menghasilkan asap berbahaya. Hindari meletakkannya di bawah terik matahari terus-menerus karena botol bisa getas. Saat menggunting dan menekan plastik, awasi anak-anak agar tidak terluka.</p>",
  "guide_slug": ""
 },
 {
  "title": "Kerajinan Daur Ulang dari Kemasan Bekas",
  "slug": "kerajinan-daur-ulang-dari-kemasan-bekas",
  "category": "anorganik",
  "summary": "Mengubah kemasan bekas yang bersih menjadi barang yang benar-benar dipakai, seperti pot, tempat alat tulis, atau tas anyaman.",
  "inputs": [
   "Botol dan gelas plastik bekas",
   "Bungkus kopi dan sachet berlapis aluminium",
   "Kaleng bekas makanan atau susu",
   "Kardus dan kertas bekas",
   "Tutup botol plastik",
   "Kain perca"
  ],
  "outputs": [
   "Barang pakai seperti pot, tempat pensil, dan rak kecil",
   "Hiasan atau mainan edukasi",
   "Produk kerajinan yang bisa dijual"
  ],
  "benefits": [
   "Memperpanjang umur pakai kemasan bekas",
   "Mengurangi pembelian barang baru",
   "Melatih kreativitas anak dan keluarga",
   "Berpotensi menjadi usaha kecil"
  ],
  "difficulty": "sedang",
  "duration": "±1–3 jam per karya, tergantung tingkat kerumitan",
  "body": "<p><strong>Kerajinan dari kemasan bekas</strong> adalah cara memberi umur pakai kedua pada barang yang biasanya langsung dibuang. Botol plastik bisa menjadi pot tanaman, kaleng menjadi tempat alat tulis, kardus menjadi rak atau kotak penyimpanan, dan bungkus kopi bisa dianyam menjadi tas atau tikar. Istilah yang lebih tepat sebenarnya <strong>guna ulang kreatif</strong>, karena bahannya tidak diolah ulang di pabrik. Kerajinan paling bermanfaat jika hasilnya benar-benar dipakai dalam waktu lama, bukan hanya menjadi pajangan yang akhirnya dibuang juga.</p><p>Kegiatan ini cocok dilakukan bersama anak-anak di akhir pekan atau sebagai kegiatan ibu-ibu di lingkungan. Selain mengurangi sampah, hasil kerajinan yang rapi bisa dijual dan menjadi tambahan penghasilan keluarga.</p><h2>Cara singkat</h2><ol><li>Tentukan dulu barang yang dibutuhkan di rumah, misalnya pot, tempat sendok, atau kotak mainan.</li><li>Pilih kemasan yang cocok dan cuci sampai bersih, lalu keringkan.</li><li>Siapkan alat seperti gunting, cutter, lem, benang, dan cat.</li><li>Gambar pola atau ukuran di kemasan, lalu potong dengan hati-hati.</li><li>Rapikan tepi potongan, rangkai, dan hias sesuai selera.</li><li>Pakai hasilnya, dan rawat agar awet.</li></ol><h2>Contoh yang mudah dicoba</h2><ul><li>Pot gantung dari botol plastik yang dipotong miring dan diberi lubang air di bagian bawah.</li><li>Tempat pensil dari kaleng susu yang dibalut kain perca atau tali.</li><li>Organizer laci dari kardus bekas yang dilapisi kertas kado bekas.</li><li>Anyaman tas atau taplak dari bungkus kopi yang dilipat memanjang.</li><li>Mainan hitung untuk anak dari tutup botol warna-warni.</li></ul><h2>Tips agar berhasil</h2><ul><li>Kumpulkan bahan sejenis dalam jumlah cukup sebelum mulai, terutama untuk anyaman.</li><li>Pilih desain sederhana untuk percobaan pertama.</li><li>Gunakan lem dan cat yang sesuai bahan agar tidak mudah lepas.</li><li>Jika ingin dijual, perhatikan kerapian dan kekuatan hasilnya.</li></ul><h2>Kesalahan yang sering terjadi</h2><ul><li>Membuat banyak hiasan yang tidak dipakai sehingga akhirnya kembali menjadi sampah.</li><li>Memakai kemasan yang belum dicuci sehingga berbau dan berjamur.</li><li>Menyimpan kemasan bekas terlalu banyak tanpa rencana pemakaian.</li><li>Memotong plastik dan kaleng di dekat anak tanpa pengawasan.</li></ul><h2>Aman atau tidak?</h2><p>Kerajinan aman jika dikerjakan dengan hati-hati. Tepi kaleng dan botol yang dipotong bisa sangat tajam, jadi tekuk, kikir, atau lapisi dengan lakban. Pakai gunting dan cutter di bawah pengawasan orang dewasa. Jangan memakai wadah plastik bekas kemasan bahan kimia untuk menyimpan makanan, dan hindari mengisi wadah plastik bekas dengan makanan panas. Kerjakan pengecatan atau pengeleman di ruangan dengan udara yang mengalir baik.</p>",
  "guide_slug": ""
 }
]$seed$::jsonb) with ordinality as e(v, ord)
cross join lateral jsonb_to_record(e.v) as x(title text, slug text, summary text, category text, inputs jsonb, outputs jsonb, benefits jsonb, difficulty text, duration text, body text, guide_slug text)
where not exists (select 1 from public.methods);

with src as (
  select x.title, x.slug, x.description, x.questions
  from jsonb_to_recordset($seed$[
 {
  "title": "Pilah atau Buang?",
  "slug": "pilah-atau-buang",
  "description": "Uji kemampuanmu mengenali jenis sampah rumah tangga: organik, anorganik, B3, atau residu.",
  "questions": [
   {
    "question": "Kulit pisang dan sisa sayur termasuk jenis sampah apa?",
    "options": [
     "Anorganik",
     "Organik",
     "B3",
     "Residu"
    ],
    "answer": 1,
    "explanation": "Kulit pisang dan sisa sayur berasal dari makhluk hidup dan mudah membusuk, sehingga termasuk sampah organik yang bisa dijadikan kompos."
   },
   {
    "question": "Botol plastik bekas air minum sebaiknya dimasukkan ke wadah mana?",
    "options": [
     "Anorganik",
     "Organik",
     "Residu",
     "B3"
    ],
    "answer": 0,
    "explanation": "Botol plastik termasuk sampah anorganik yang bisa didaur ulang. Bilas dan keringkan sebelum disetor ke bank sampah."
   },
   {
    "question": "Baterai bekas remote TV termasuk jenis sampah apa?",
    "options": [
     "Organik",
     "Anorganik",
     "Residu",
     "B3"
    ],
    "answer": 3,
    "explanation": "Baterai mengandung logam berat yang berbahaya bagi lingkungan, sehingga termasuk sampah B3 dan harus dipisahkan."
   },
   {
    "question": "Popok sekali pakai yang sudah dipakai termasuk jenis sampah apa?",
    "options": [
     "Organik",
     "Residu",
     "Anorganik",
     "B3"
    ],
    "answer": 1,
    "explanation": "Popok bekas sulit didaur ulang dan tidak bisa dikompos di rumah, sehingga termasuk sampah residu."
   },
   {
    "question": "Bungkus mi instan berlapis aluminium foil umumnya termasuk...",
    "options": [
     "Organik",
     "Anorganik yang mudah dijual",
     "Residu",
     "B3"
    ],
    "answer": 2,
    "explanation": "Kemasan berlapis campuran plastik dan aluminium sulit didaur ulang sehingga umumnya diperlakukan sebagai residu."
   },
   {
    "question": "Apa yang sebaiknya dilakukan pada kardus bekas sebelum disetor ke bank sampah?",
    "options": [
     "Dibasahi agar lebih berat",
     "Dibakar sebagian",
     "Dicampur dengan sisa makanan",
     "Dilipat dan dijaga tetap kering"
    ],
    "answer": 3,
    "explanation": "Kardus yang kering dan terlipat rapi lebih mudah disimpan dan lebih dihargai oleh bank sampah atau pengepul."
   },
   {
    "question": "Ampas kopi dan ampas teh termasuk jenis sampah apa?",
    "options": [
     "Organik",
     "Anorganik",
     "B3",
     "Residu"
    ],
    "answer": 0,
    "explanation": "Ampas kopi dan teh mudah terurai dan sangat baik untuk bahan kompos."
   },
   {
    "question": "Lampu neon yang pecah sebaiknya ditangani dengan cara...",
    "options": [
     "Dibuang ke selokan",
     "Dibungkus kertas tebal dan dikumpulkan sebagai sampah B3",
     "Dicampur dengan sampah organik",
     "Dibakar bersama daun kering"
    ],
    "answer": 1,
    "explanation": "Sebagian lampu neon mengandung merkuri. Bungkus agar pecahannya aman, lalu kumpulkan bersama sampah B3."
   },
   {
    "question": "Mengapa sampah anorganik sebaiknya dibilas sebelum disimpan?",
    "options": [
     "Agar terlihat baru",
     "Agar bisa dimakan maggot",
     "Agar tidak berbau dan lebih mudah didaur ulang",
     "Agar lebih cepat membusuk"
    ],
    "answer": 2,
    "explanation": "Sisa makanan pada kemasan menimbulkan bau dan menurunkan kualitas bahan daur ulang."
   },
   {
    "question": "Tujuan utama memilah sampah di rumah adalah...",
    "options": [
     "Mengurangi sampah yang berakhir di TPA",
     "Membuat tempat sampah lebih banyak",
     "Agar sampah bisa dibakar",
     "Agar petugas tidak perlu datang"
    ],
    "answer": 0,
    "explanation": "Dengan memilah, sampah organik bisa diolah dan anorganik bisa didaur ulang, sehingga yang dibuang ke TPA hanya residu."
   }
  ]
 },
 {
  "title": "Serba-serbi Kompos dan Sampah Organik",
  "slug": "serba-serbi-kompos-dan-sampah-organik",
  "description": "Seberapa jauh kamu mengenal cara mengolah sampah organik menjadi kompos, pakan maggot, dan eco-enzyme?",
  "questions": [
   {
    "question": "Apa yang dimaksud dengan kompos?",
    "options": [
     "Plastik yang dilelehkan",
     "Pupuk hasil penguraian bahan organik",
     "Abu sisa pembakaran sampah",
     "Cairan pembersih kimia"
    ],
    "answer": 1,
    "explanation": "Kompos adalah pupuk yang terbentuk dari penguraian bahan organik oleh mikroba dan organisme kecil lainnya."
   },
   {
    "question": "Mengapa sampah organik sebaiknya dicacah kecil sebelum dikompos?",
    "options": [
     "Agar lebih berat",
     "Agar tidak terlihat",
     "Agar lebih cepat terurai",
     "Agar bisa dijual"
    ],
    "answer": 2,
    "explanation": "Potongan kecil memiliki permukaan lebih luas sehingga mikroba lebih mudah dan cepat menguraikannya."
   },
   {
    "question": "Jika kompos terlalu basah dan berbau, apa yang sebaiknya ditambahkan?",
    "options": [
     "Air",
     "Minyak goreng",
     "Plastik",
     "Daun kering atau sekam"
    ],
    "answer": 3,
    "explanation": "Bahan kering seperti daun kering, sekam, atau serbuk gergaji menyerap kelebihan air dan menyeimbangkan bahan basah."
   },
   {
    "question": "Bahan berikut sebaiknya TIDAK dimasukkan ke kompos rumah tangga...",
    "options": [
     "Sisa makanan berminyak dan daging",
     "Kulit buah",
     "Ampas teh",
     "Daun kering"
    ],
    "answer": 0,
    "explanation": "Bahan berminyak dan daging lambat terurai, mudah berbau, dan mengundang hewan pengganggu."
   },
   {
    "question": "Ciri kompos yang sudah matang adalah...",
    "options": [
     "Berbau busuk menyengat",
     "Berwarna gelap, gembur, dan berbau seperti tanah",
     "Masih terlihat potongan sayur utuh",
     "Berwarna putih dan keras"
    ],
    "answer": 1,
    "explanation": "Kompos matang berwarna cokelat kehitaman, teksturnya gembur, dan beraroma seperti tanah."
   },
   {
    "question": "Metode Takakura menggunakan wadah berupa...",
    "options": [
     "Drum besi tertutup rapat",
     "Lubang di dalam tanah",
     "Keranjang berlubang dengan bantal sekam",
     "Kantong plastik tertutup"
    ],
    "answer": 2,
    "explanation": "Takakura memakai keranjang berlubang yang dilapisi kardus dan bantal sekam agar udara tetap mengalir."
   },
   {
    "question": "Maggot BSF adalah...",
    "options": [
     "Jenis cacing tanah",
     "Jamur pengurai",
     "Bakteri dalam eco-enzyme",
     "Larva lalat Black Soldier Fly"
    ],
    "answer": 3,
    "explanation": "Maggot BSF adalah larva lalat Black Soldier Fly yang mampu menghabiskan sisa makanan dengan cepat."
   },
   {
    "question": "Perbandingan bahan eco-enzyme yang umum digunakan (gula : kulit buah : air) adalah...",
    "options": [
     "1 : 3 : 10",
     "3 : 1 : 10",
     "1 : 1 : 1",
     "10 : 3 : 1"
    ],
    "answer": 0,
    "explanation": "Resep umum eco-enzyme memakai 1 bagian gula, 3 bagian kulit buah, dan 10 bagian air."
   },
   {
    "question": "Berapa lama waktu fermentasi eco-enzyme yang umum dianjurkan?",
    "options": [
     "1 hari",
     "1 minggu",
     "Sekitar 3 bulan",
     "2 tahun"
    ],
    "answer": 2,
    "explanation": "Eco-enzyme umumnya difermentasi sekitar tiga bulan sebelum disaring dan digunakan."
   },
   {
    "question": "Mengapa sampah organik di TPA menimbulkan masalah?",
    "options": [
     "Karena bisa dijual",
     "Karena membusuk tanpa udara dan menghasilkan gas metana",
     "Karena membuat tanah lebih subur",
     "Karena cepat hilang"
    ],
    "answer": 1,
    "explanation": "Sampah organik yang tertimbun tanpa udara menghasilkan gas metana yang memicu perubahan iklim dan bisa menyebabkan kebakaran."
   }
  ]
 },
 {
  "title": "Waspada Sampah B3",
  "slug": "waspada-sampah-b3",
  "description": "Kenali sampah Bahan Berbahaya dan Beracun di rumah dan cara menanganinya dengan aman.",
  "questions": [
   {
    "question": "B3 adalah singkatan dari...",
    "options": [
     "Bahan Bekas Berguna",
     "Bahan Berbahaya dan Beracun",
     "Barang Buangan Bersama",
     "Bahan Baku Bangunan"
    ],
    "answer": 1,
    "explanation": "B3 adalah singkatan dari Bahan Berbahaya dan Beracun, yaitu bahan yang dapat membahayakan kesehatan dan lingkungan."
   },
   {
    "question": "Manakah yang termasuk sampah B3 rumah tangga?",
    "options": [
     "Kulit telur",
     "Kardus bekas",
     "Kaleng pembasmi serangga",
     "Botol kaca bekas sirup"
    ],
    "answer": 2,
    "explanation": "Kemasan pembasmi serangga masih bisa mengandung sisa racun sehingga termasuk sampah B3."
   },
   {
    "question": "Cara yang benar menangani sampah B3 di rumah adalah...",
    "options": [
     "Dibakar di halaman",
     "Dibuang ke sungai",
     "Dicampur dengan sampah organik",
     "Disimpan di wadah tertutup berlabel, lalu diserahkan ke titik pengumpulan"
    ],
    "answer": 3,
    "explanation": "Sampah B3 perlu dipisahkan, disimpan aman, dan diserahkan ke pihak yang memiliki fasilitas penanganan khusus."
   },
   {
    "question": "Mengapa kaleng aerosol bekas tidak boleh dibakar?",
    "options": [
     "Bisa meledak saat terkena panas",
     "Karena bisa dijual mahal",
     "Karena terlalu ringan",
     "Karena tidak ada alasannya"
    ],
    "answer": 0,
    "explanation": "Kaleng aerosol berisi gas bertekanan yang bisa meledak jika terkena panas atau api."
   },
   {
    "question": "Apa yang sebaiknya dilakukan pada kutub baterai bekas sebelum disimpan?",
    "options": [
     "Dibasahi air",
     "Ditutup dengan selotip",
     "Dipukul agar pipih",
     "Dijemur di bawah matahari"
    ],
    "answer": 1,
    "explanation": "Menutup kutub baterai dengan selotip mencegah korsleting yang bisa memicu panas atau kebakaran."
   },
   {
    "question": "Lampu neon atau lampu hemat energi termasuk B3 karena sebagian mengandung...",
    "options": [
     "Gula",
     "Garam",
     "Merkuri",
     "Air"
    ],
    "answer": 2,
    "explanation": "Sebagian lampu neon mengandung merkuri yang beracun jika terlepas ke udara atau lingkungan."
   },
   {
    "question": "Oli bekas kendaraan sebaiknya...",
    "options": [
     "Dibuang ke selokan",
     "Disiramkan ke tanaman",
     "Dibakar",
     "Ditampung dan diserahkan ke bengkel atau pengumpul resmi"
    ],
    "answer": 3,
    "explanation": "Oli bekas dapat mencemari tanah dan air sehingga harus ditampung dan diserahkan ke pihak yang mengelolanya."
   },
   {
    "question": "Jika tidak ada tempat penerimaan obat bekas, obat kedaluwarsa dapat dibuang dengan cara...",
    "options": [
     "Dikeluarkan dari kemasan, dicampur tanah atau ampas kopi, lalu dimasukkan ke plastik tertutup",
     "Diberikan kepada tetangga",
     "Dibuang utuh ke kloset",
     "Disimpan selamanya di lemari"
    ],
    "answer": 0,
    "explanation": "Mencampur obat dengan bahan lain dan membungkusnya rapat mengurangi risiko disalahgunakan atau tertelan."
   },
   {
    "question": "Tanda pada kemasan yang menunjukkan produk berbahaya adalah...",
    "options": [
     "Gambar buah segar",
     "Simbol peringatan seperti api atau tengkorak",
     "Logo halal",
     "Tanggal produksi"
    ],
    "answer": 1,
    "explanation": "Simbol peringatan dan tulisan seperti \"berbahaya bila tertelan\" menandakan kemasan bekasnya perlu ditangani sebagai sampah B3."
   },
   {
    "question": "Cara terbaik mengurangi sampah B3 di rumah adalah...",
    "options": [
     "Membeli cairan kimia sebanyak-banyaknya",
     "Memakai baterai sekali pakai lebih sering",
     "Memakai baterai isi ulang dan membeli produk kimia secukupnya",
     "Membakar sampah B3 sedikit demi sedikit"
    ],
    "answer": 2,
    "explanation": "Mengurangi dari sumbernya, misalnya dengan baterai isi ulang dan pembelian secukupnya, adalah cara paling efektif."
   }
  ]
 },
 {
  "title": "Mengenal Eco-Enzyme",
  "slug": "mengenal-eco-enzyme",
  "description": "Seberapa paham kamu tentang eco-enzyme? Uji pengetahuanmu mulai dari bahan, cara membuat, sampai cara memakainya dengan aman.",
  "questions": [
   {
    "question": "Eco-enzyme adalah...",
    "options": [
     "Obat herbal dari kulit buah",
     "Cairan hasil fermentasi kulit buah atau sayur segar, gula, dan air",
     "Pupuk kimia buatan pabrik",
     "Sabun cuci yang dibuat dari minyak jelantah"
    ],
    "answer": 1,
    "explanation": "Eco-enzyme dibuat dengan memfermentasi kulit buah atau sayur segar bersama gula merah dan air selama sekitar tiga bulan. Cairan ini bukan obat."
   },
   {
    "question": "Dengan perbandingan 1 : 3 : 10, jika memakai 1 liter air, berapa gula merah dan kulit buah yang dibutuhkan?",
    "options": [
     "100 gram gula dan 300 gram kulit buah",
     "300 gram gula dan 100 gram kulit buah",
     "1 kg gula dan 3 kg kulit buah",
     "10 gram gula dan 30 gram kulit buah"
    ],
    "answer": 0,
    "explanation": "Perbandingannya 1 bagian gula, 3 bagian kulit buah, dan 10 bagian air. Untuk 1 liter air, dibutuhkan sekitar 100 gram gula dan 300 gram kulit buah."
   },
   {
    "question": "Bahan mana yang TIDAK boleh dimasukkan ke dalam eco-enzyme?",
    "options": [
     "Kulit jeruk",
     "Kulit nanas",
     "Sisa ikan goreng",
     "Kulit pepaya"
    ],
    "answer": 2,
    "explanation": "Daging, ikan, minyak, dan makanan matang mudah busuk dan mengundang belatung. Gunakan hanya kulit buah dan sisa sayur yang masih segar."
   },
   {
    "question": "Wadah yang dianjurkan untuk membuat eco-enzyme adalah...",
    "options": [
     "Toples kaca tertutup rapat",
     "Ember tanpa tutup",
     "Kantong kresek",
     "Wadah plastik bertutup rapat dengan mulut lebar"
    ],
    "answer": 3,
    "explanation": "Wadah plastik lebih aman karena gas hasil fermentasi bisa membuat wadah kaca retak atau pecah. Tutup rapat mencegah lalat masuk."
   },
   {
    "question": "Mengapa wadah eco-enzyme hanya diisi sekitar 60–80 persen?",
    "options": [
     "Agar ada ruang untuk gas hasil fermentasi",
     "Agar lebih hemat gula",
     "Agar cairan cepat menguap",
     "Agar mudah dijemur"
    ],
    "answer": 0,
    "explanation": "Fermentasi menghasilkan gas. Ruang kosong di bagian atas mencegah tutup menggembung atau cairan meluap."
   },
   {
    "question": "Apa yang perlu dilakukan pada minggu-minggu awal fermentasi?",
    "options": [
     "Menambahkan air setiap hari",
     "Membuka tutup sebentar untuk membuang gas, lalu menutupnya kembali",
     "Mengaduk dengan tangan tanpa sarung tangan",
     "Menjemur wadah di bawah sinar matahari"
    ],
    "answer": 1,
    "explanation": "Pada minggu-minggu awal gas terbentuk cukup banyak, jadi tutup perlu dibuka sebentar setiap satu atau dua hari agar gas keluar."
   },
   {
    "question": "Di mana sebaiknya wadah eco-enzyme disimpan selama fermentasi?",
    "options": [
     "Di atas kompor agar hangat",
     "Di bawah terik matahari",
     "Di tempat sejuk dan teduh, tidak terkena sinar matahari langsung",
     "Di dalam lemari pendingin"
    ],
    "answer": 2,
    "explanation": "Eco-enzyme sebaiknya disimpan di tempat sejuk, teduh, dan tidak terkena sinar matahari langsung selama sekitar tiga bulan."
   },
   {
    "question": "Muncul lapisan putih tipis di permukaan cairan eco-enzyme. Artinya...",
    "options": [
     "Eco-enzyme pasti gagal dan harus dibuang",
     "Ada racun berbahaya di dalamnya",
     "Gula terlalu sedikit sehingga harus ditambah air",
     "Umumnya wajar dan bagian dari proses fermentasi"
    ],
    "answer": 3,
    "explanation": "Lapisan putih umumnya wajar. Yang perlu diwaspadai adalah jamur hitam, belatung, atau bau busuk menyengat."
   },
   {
    "question": "Ciri eco-enzyme yang berhasil adalah...",
    "options": [
     "Berwarna cokelat dan beraroma asam segar seperti buah fermentasi",
     "Berwarna hitam pekat dan berbau busuk",
     "Penuh jamur hitam di permukaan",
     "Berbau seperti bensin"
    ],
    "answer": 0,
    "explanation": "Eco-enzyme yang baik berwarna cokelat dan beraroma asam segar. Jamur hitam yang terus meluas dan bau busuk menandakan proses tidak berhasil."
   },
   {
    "question": "Cara memakai eco-enzyme yang aman adalah...",
    "options": [
     "Diminum setiap pagi agar sehat",
     "Dioleskan langsung ke luka",
     "Diencerkan dengan air untuk mengepel lantai atau menyiram tanaman",
     "Dicampur dengan cairan pemutih agar lebih kuat"
    ],
    "answer": 2,
    "explanation": "Eco-enzyme selalu diencerkan sebelum dipakai, misalnya untuk mengepel lantai atau menyiram tanaman. Eco-enzyme bukan obat, jangan diminum atau dioleskan ke luka, dan jangan dicampur dengan pemutih."
   }
  ]
 }
]$seed$::jsonb) as x(title text, slug text, description text, questions jsonb)
  where not exists (select 1 from public.quizzes)
), ins as (
  insert into public.quizzes (title, slug, description, published)
  select title, slug, description, true from src
  returning id, slug
)
insert into public.quiz_questions (quiz_id, sort_order, question, options, answer, explanation)
select ins.id, e.ord::int, q.question, array(select jsonb_array_elements_text(q.options)), q.answer, coalesce(q.explanation, '')
from src
join ins on ins.slug = src.slug
cross join lateral jsonb_array_elements(src.questions) with ordinality as e(v, ord)
cross join lateral jsonb_to_record(e.v) as q(question text, options jsonb, answer smallint, explanation text);

insert into public.challenges (title, slug, description, duration_days, daily_tasks, badge_name, published)
select x.title, x.slug, x.description, x.duration_days,
  array(select jsonb_array_elements_text(x.daily_tasks)), coalesce(x.badge_name, ''), true
from jsonb_to_recordset($seed$[
 {
  "title": "7 Hari Pilah Sampah Dapur",
  "slug": "7-hari-pilah-sampah-dapur",
  "description": "Selama tujuh hari, pisahkan sampah dapur menjadi organik, anorganik, dan residu. Tantangan ringan untuk membangun kebiasaan memilah sejak dari dapur.",
  "duration_days": 7,
  "daily_tasks": [
   "Memisahkan sisa makanan dan sayur ke wadah organik",
   "Membilas dan mengeringkan kemasan sebelum masuk wadah anorganik",
   "Memastikan tidak ada sampah yang tercampur di wadah residu"
  ],
  "badge_name": "Jagoan Pilah Dapur"
 },
 {
  "title": "14 Hari Tanpa Kantong Plastik Sekali Pakai",
  "slug": "14-hari-tanpa-kantong-plastik-sekali-pakai",
  "description": "Selama dua minggu, tolak kantong plastik sekali pakai saat belanja dan ganti dengan tas atau wadah yang bisa dipakai berulang kali.",
  "duration_days": 14,
  "daily_tasks": [
   "Membawa tas belanja sendiri saat keluar rumah",
   "Menolak kantong plastik dari penjual atau warung",
   "Membawa wadah atau botol minum sendiri jika membeli makanan atau minuman"
  ],
  "badge_name": "Pahlawan Tas Belanja"
 },
 {
  "title": "30 Hari Kompos Rumah",
  "slug": "30-hari-kompos-rumah",
  "description": "Selama satu bulan, olah sampah organik dapur menjadi kompos di rumah, baik dengan metode Takakura, komposter, maupun lubang tanah.",
  "duration_days": 30,
  "daily_tasks": [
   "Memasukkan sampah organik dapur yang sudah dicacah ke komposter",
   "Mengaduk kompos dan memeriksa kelembapannya",
   "Menambahkan daun kering atau sekam jika kompos terlalu basah atau berbau"
  ],
  "badge_name": "Sahabat Kompos"
 }
]$seed$::jsonb) as x(title text, slug text, description text, duration_days int, daily_tasks jsonb, badge_name text)
where not exists (select 1 from public.challenges);
