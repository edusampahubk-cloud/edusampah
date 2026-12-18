<svelte:head><title>Tentang · EduSampah</title></svelte:head>

<main class="container prose">
	<h1>Tentang EduSampah</h1>
	<p>
		EduSampah adalah website edukasi pengelolaan sampah untuk masyarakat. Di sini kamu bisa mengenal jenis-jenis sampah, belajar cara
		memilah, melihat contoh pengolahan sampah seperti kompos, eco-enzyme, dan maggot BSF, lalu mempraktikkannya lewat panduan langkah demi
		langkah, kuis, dan tantangan aksi sederhana.
	</p>

	<h2>Mengapa edukasi sampah?</h2>
	<p>
		Sebagian besar sampah rumah tangga sebenarnya bisa dipilah dan diolah sendiri. Sisa dapur bisa menjadi kompos atau eco-enzyme, dan
		kemasan bersih bisa ditabung di bank sampah. Semakin banyak yang diolah dari rumah, semakin sedikit sampah yang menumpuk di TPS.
	</p>

	<h2>Program KKN Tematik Sampah Tuntas 2026</h2>
	<p>
		EduSampah dikembangkan dalam rangka KKN Tematik Sampah Tuntas 2026 bersama perguruan tinggi di bawah LLDIKTI Wilayah IV, untuk warga
		Kota Bandung, Kabupaten Bandung, Kabupaten Bandung Barat, Kota Cimahi, dan Kabupaten Sumedang.
	</p>

	<h2>Didukung oleh</h2>
	<div class="logos">
		<figure>
			<img src="/logo/ubk.jpg" alt="Universitas Bhakti Kencana" height="80" width="102" />
			<figcaption>Universitas Bhakti Kencana</figcaption>
		</figure>
		<figure>
			<img src="/logo/lldikti4.webp" alt="LLDIKTI Wilayah IV" height="80" width="177" />
			<figcaption>LLDIKTI Wilayah IV</figcaption>
		</figure>
	</div>

	<h2>Layanan Gaslah</h2>
	<p>
		Gaslah adalah petugas angkut sampah yang sudah dipilah dari rumah warga. Jadwal dibagi per RT, dan setiap rumah mendapat estimasi jam
		jemput. Petugas mencatat berat sampah organik, anorganik, B3, residu, dan sampah yang masih campur, beserta foto bukti, sehingga warga bisa
		melihat berapa banyak sampah yang sudah terkumpul dan sudah terpilah. Ringkasannya bisa dilihat siapa saja di menu
		<a href="/gaslah">Gaslah</a>. <a href="/daftar">Daftar layanan Gaslah</a>.
	</p>

	<h2 id="privasi">Privasi</h2>
	<p>
		Materi, kuis, dan tantangan bisa dipakai tanpa mendaftar. Skor kuis dan progres tantangan hanya disimpan di browser perangkatmu dan
		tidak dikirim ke server.
	</p>
	<p>Jika kamu mendaftar layanan Gaslah, kami menyimpan:</p>
	<ul>
		<li>nama kepala keluarga, email, nomor WhatsApp, alamat rumah, dan RT;</li>
		<li>catatan pengambilan sampah: tanggal, berat per kategori, catatan petugas, dan foto bukti.</li>
	</ul>
	<p>
		Alamat dan nomor WA hanya bisa dilihat admin dan petugas Gaslah yang melayani RT-mu. Foto bukti hanya bisa dilihat olehmu, petugas RT-mu,
		dan admin. Foto dihapus otomatis setelah masa simpan (standar 1 tahun); data beratnya tetap disimpan untuk rekap. Lokasi GPS di foto
		kamera dibuang sebelum diunggah. Menu Gaslah yang terbuka untuk umum hanya menampilkan angka gabungan dan warna kebiasaan memilah tiap
		rumah tanpa nama, alamat, atau nomor WA; daftar nama rumah yang perlu didampingi hanya terlihat oleh admin dan petugas. Untuk mengubah atau menghapus datamu, hubungi admin EduSampah.
	</p>
</main>

<style>
	.logos { display: flex; flex-wrap: wrap; gap: 2rem; align-items: flex-end; }
	.logos img { height: 80px; width: auto; }
	figure { margin: 0; }
	figcaption { font-size: 0.9rem; color: var(--teks-lembut); margin-top: 0.4rem; }
</style>
