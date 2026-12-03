export type MapPoint = {
	slug: string;
	title: string;
	institution: string;
	regency: string;
	district: string;
	lat: number;
	lng: number;
	award: string;
};

export async function loadMapPoints(fetch: typeof globalThis.fetch): Promise<MapPoint[]> {
	const r = await fetch('/api/edusampah/map');
	return r.ok ? r.json() : [];
}
