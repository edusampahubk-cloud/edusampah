import { labels } from '#lib/labels.ts';

export type FieldKind = 'text' | 'textarea' | 'rich' | 'select' | 'list' | 'number' | 'image' | 'guide' | 'steps';
export type Field = { name: string; label: string; kind: FieldKind; options?: Record<string, string>; help?: string; required?: boolean };
export type Section = { collection: string; title: string; singular: string; publicPath: string; fields: Field[]; listExtra?: string };

const title: Field = { name: 'title', label: 'Judul', kind: 'text', required: true };
const category: Field = { name: 'category', label: 'Kategori sampah', kind: 'select', options: labels.category, required: true };
const cover: Field = { name: 'cover', label: 'Gambar sampul', kind: 'image', help: 'Opsional. Otomatis diperkecil sebelum diunggah.' };

/** Bagian konten edukasi di dashboard admin, dengan kunci segmen URL /admin/<key>. `collection` = nama tabel. */
export const sections: Record<string, Section> = {
	materi: {
		collection: 'articles',
		title: 'Materi',
		singular: 'materi',
		publicPath: '/materi',
		listExtra: 'category',
		fields: [title, category, { name: 'excerpt', label: 'Ringkasan', kind: 'textarea', help: 'Maksimum 300 karakter. Tampil di kartu daftar.' }, cover, { name: 'body', label: 'Isi', kind: 'rich' }]
	},
	pengolahan: {
		collection: 'methods',
		title: 'Contoh Pengolahan',
		singular: 'contoh pengolahan',
		publicPath: '/pengolahan',
		listExtra: 'category',
		fields: [
			title,
			category,
			{ name: 'summary', label: 'Ringkasan', kind: 'textarea', help: 'Maksimum 300 karakter.' },
			{ name: 'difficulty', label: 'Tingkat kesulitan', kind: 'select', options: labels.difficulty },
			{ name: 'duration', label: 'Durasi', kind: 'text', help: 'Contoh: ±3 bulan fermentasi' },
			{ name: 'inputs', label: 'Sampah yang bisa diolah', kind: 'list' },
			{ name: 'outputs', label: 'Hasil', kind: 'list' },
			{ name: 'benefits', label: 'Manfaat', kind: 'list' },
			{ name: 'guide_id', label: 'Panduan terkait', kind: 'guide' },
			{ name: 'sort_order', label: 'Urutan tampil', kind: 'number', help: 'Angka kecil tampil lebih dulu.' },
			cover,
			{ name: 'body', label: 'Penjelasan lengkap', kind: 'rich' }
		]
	},
	panduan: {
		collection: 'guides',
		title: 'Panduan',
		singular: 'panduan',
		publicPath: '/panduan',
		listExtra: 'category',
		fields: [
			title,
			category,
			{ name: 'summary', label: 'Ringkasan', kind: 'textarea' },
			cover,
			{ name: 'materials', label: 'Alat dan bahan', kind: 'list' },
			{ name: 'steps', label: 'Langkah-langkah', kind: 'steps' }
		]
	},
	kuis: {
		collection: 'quizzes',
		title: 'Kuis',
		singular: 'kuis',
		publicPath: '/kuis',
		fields: [title, { name: 'description', label: 'Deskripsi', kind: 'textarea' }]
	},
	tantangan: {
		collection: 'challenges',
		title: 'Tantangan',
		singular: 'tantangan',
		publicPath: '/tantangan',
		fields: [
			title,
			{ name: 'description', label: 'Deskripsi', kind: 'textarea' },
			{ name: 'duration_days', label: 'Durasi (hari)', kind: 'number', required: true, help: '1 sampai 30 hari.' },
			{ name: 'daily_tasks', label: 'Tugas harian', kind: 'list' },
			{ name: 'badge_name', label: 'Nama badge', kind: 'text' }
		]
	}
};
