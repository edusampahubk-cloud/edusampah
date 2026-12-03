import { pb } from '#lib/pb.ts';
import { pageParam } from '#lib/url.ts';
import { loadMapPoints } from '#lib/map.ts';

export async function load({ url, fetch }) {
	const p = url.searchParams;
	const f = {
		q: p.get('q') ?? '',
		jenis: p.get('jenis') ?? '',
		aspek: p.get('aspek') ?? '',
		wilayah: p.get('wilayah') ?? '',
		kecamatan: p.get('kecamatan') ?? '',
		pts: p.get('pts') ?? '',
		pemenang: p.get('pemenang') ?? ''
	};
	const parts = [];
	if (f.q) parts.push(pb.filter('title ~ {:v}', { v: f.q }));
	if (f.jenis) parts.push(pb.filter('types:each ?= {:v}', { v: f.jenis }));
	if (f.aspek) parts.push(pb.filter('aspects:each ?= {:v}', { v: f.aspek }));
	if (f.wilayah) parts.push(pb.filter('regency = {:v}', { v: f.wilayah }));
	if (f.kecamatan) parts.push(pb.filter('district = {:v}', { v: f.kecamatan }));
	if (f.pts) parts.push(pb.filter('institution.name = {:v}', { v: f.pts }));
	if (f.pemenang) parts.push('award != ""');

	// The API rule already limits public reads to status = "terbit".
	const [list, points] = await Promise.all([
		pb.collection('innovations').getList(pageParam(url), 12, {
			filter: parts.join(' && '),
			sort: '-award,-featured,title',
			expand: 'institution',
			fields: 'id,collectionId,title,slug,types,district,regency,award,photos,expand.institution.name'
		}),
		loadMapPoints(fetch)
	]);
	const uniq = (xs: string[]) => [...new Set(xs.filter(Boolean))].sort((a, b) => a.localeCompare(b, 'id'));
	return {
		list,
		f,
		districts: uniq(points.filter((x) => !f.wilayah || x.regency === f.wilayah).map((x) => x.district)),
		institutions: uniq(points.map((x) => x.institution))
	};
}
