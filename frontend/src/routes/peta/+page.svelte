<script lang="ts">
	import 'leaflet/dist/leaflet.css';
	import L from 'leaflet';
	import { page } from '$app/state';
	import type { MapPoint } from '#lib/map.ts';

	let { data } = $props();

	type Group = { key: string; district: string; regency: string; lat: number; lng: number; items: MapPoint[] };

	// One marker per kecamatan, placed at the mean of its points. No cluster plugin needed.
	const groups = $derived.by(() => {
		const m = new Map<string, Group>();
		for (const p of data.points) {
			if (!p.lat && !p.lng) continue;
			const key = `${p.regency}|${p.district}`;
			const g = m.get(key) ?? { key, district: p.district, regency: p.regency, lat: 0, lng: 0, items: [] };
			g.items.push(p);
			m.set(key, g);
		}
		for (const g of m.values()) {
			g.lat = g.items.reduce((s, p) => s + p.lat, 0) / g.items.length;
			g.lng = g.items.reduce((s, p) => s + p.lng, 0) / g.items.length;
		}
		return [...m.values()];
	});

	const esc = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

	function popup(g: Group) {
		const items = g.items
			.map((p) => `<li><a href="/inovasi/${encodeURIComponent(p.slug)}">${esc(p.title)}</a>${p.award ? ' 🏆' : ''}<br><small>${esc(p.institution)}</small></li>`)
			.join('');
		return `<strong>Kec. ${esc(g.district)}</strong><br><small>${esc(g.regency)} · ${g.items.length} inovasi</small><ul class="map-list">${items}</ul>`;
	}

	function mapAction(node: HTMLElement) {
		const map = L.map(node, { scrollWheelZoom: false }).setView([-6.92, 107.65], 10); // Bandung Raya
		L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
			maxZoom: 18,
			attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
		}).addTo(map);

		const focus = page.url.searchParams.get('fokus');
		const layer = L.featureGroup().addTo(map);
		for (const g of groups) {
			const n = g.items.length;
			const size = n > 9 ? 44 : 36;
			const icon = L.divIcon({
				className: '',
				html: `<div class="map-pin${g.items.some((p) => p.award) ? ' award' : ''}" style="width:${size}px;height:${size}px">${n}</div>`,
				iconSize: [size, size]
			});
			const marker = L.marker([g.lat, g.lng], { icon, title: `Kecamatan ${g.district}: ${n} inovasi` }).bindPopup(popup(g)).addTo(layer);
			if (focus && g.items.some((p) => p.slug === focus)) {
				map.setView([g.lat, g.lng], 13);
				marker.openPopup();
			}
		}
		if (!focus && groups.length > 1) map.fitBounds(layer.getBounds(), { padding: [30, 30], maxZoom: 12 });

		return { destroy: () => map.remove() };
	}
</script>

<svelte:head><title>Peta Inovasi · EduSampah</title></svelte:head>

<main class="container">
	<h1>Peta inovasi</h1>
	<p class="muted">
		{data.points.length} inovasi di {groups.length} kecamatan. Angka pada lingkaran = jumlah inovasi di kecamatan itu. Klik untuk melihat daftarnya.
		Inovasi tanpa titik lokasi ditempatkan di titik tengah kecamatan.
	</p>
	<div class="map" use:mapAction aria-label="Peta inovasi pengelolaan sampah di Bandung Raya"></div>
	<p class="muted small">Lingkaran emas menandakan ada inovasi pemenang. <a href="/inovasi">Lihat dalam bentuk daftar →</a></p>
</main>

<style>
	.map { height: min(70vh, 640px); border-radius: var(--radius); border: 1px solid var(--garis); z-index: 0; }
	.small { font-size: 0.9rem; }
	:global(.map-pin) {
		display: grid; place-items: center; border-radius: 50%; font-weight: 800; font-size: 0.95rem;
		background: var(--hijau-500); color: var(--hijau-900); border: 3px solid #fff; box-shadow: 0 2px 6px rgb(0 0 0 / 0.35);
	}
	:global(.map-pin.award) { background: var(--emas); color: #3e2c00; }
	:global(.map-list) { padding-left: 1rem; margin: 0.4rem 0 0; max-height: 220px; overflow: auto; }
	:global(.map-list li) { margin-bottom: 0.4rem; }
</style>
