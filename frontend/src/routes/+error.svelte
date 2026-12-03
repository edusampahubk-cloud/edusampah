<script lang="ts">
	import { page } from '$app/state';
</script>

<main class="container">
	<div class="empty">
		<h1>{page.status === 404 ? 'Halaman tidak ditemukan' : 'Terjadi kesalahan'}</h1>
		<p>{page.status === 404 ? 'Halaman yang kamu cari tidak ada atau sudah dipindahkan.' : 'Coba muat ulang halaman ini beberapa saat lagi.'}</p>
		<a class="btn" href="/">Kembali ke beranda</a>
	</div>
</main>
