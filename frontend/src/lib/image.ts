// Kompres gambar di browser sebelum diunggah (SPEC §4.6): canvas → WebP, tanpa library.
// Menggambar ulang lewat canvas juga membuang EXIF (termasuk lokasi GPS dari kamera HP).

export type CompressOptions = { maxSide: number; targetBytes: number; startQuality: number };

export const FOTO_BUKTI: CompressOptions = { maxSide: 1024, targetBytes: 60 * 1024, startQuality: 0.6 };
export const GAMBAR_KONTEN: CompressOptions = { maxSide: 1600, targetBytes: 250 * 1024, startQuality: 0.8 };

const MIN_QUALITY = 0.4;

function encode(bmp: ImageBitmap, side: number, quality: number): Promise<Blob | null> {
	const scale = Math.min(1, side / Math.max(bmp.width, bmp.height));
	const canvas = document.createElement('canvas');
	canvas.width = Math.max(1, Math.round(bmp.width * scale));
	canvas.height = Math.max(1, Math.round(bmp.height * scale));
	canvas.getContext('2d')!.drawImage(bmp, 0, 0, canvas.width, canvas.height);
	return new Promise((resolve) => canvas.toBlob(resolve, 'image/webp', quality));
}

/** Turunkan kualitas 0.1 per percobaan sampai minimal 0.4; jika masih besar, kecilkan sisi 20%. */
export async function compressImage(file: File, opt: CompressOptions): Promise<File> {
	const bmp = await createImageBitmap(file, { imageOrientation: 'from-image' });
	let side = opt.maxSide;
	let quality = opt.startQuality;
	let blob = await encode(bmp, side, quality);
	for (let i = 0; blob && blob.size > opt.targetBytes && i < 12; i++) {
		if (quality - 0.1 >= MIN_QUALITY - 1e-9) quality = Math.round((quality - 0.1) * 10) / 10;
		else side = Math.round(side * 0.8);
		blob = await encode(bmp, side, quality);
	}
	bmp.close();
	if (!blob) throw new Error('Browser tidak bisa memproses gambar ini');
	const base = file.name.replace(/\.[^.]+$/, '') || 'gambar';
	return new File([blob], `${base}.webp`, { type: 'image/webp' });
}

export function kb(bytes: number): string {
	return `${Math.round(bytes / 1024)} KB`;
}
