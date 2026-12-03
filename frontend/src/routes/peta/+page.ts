import { loadMapPoints } from '#lib/map.ts';

export async function load({ fetch }) {
	return { points: await loadMapPoints(fetch) };
}
