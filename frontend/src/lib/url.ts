import { goto } from '$app/navigation';
import { page } from '$app/state';

/** Replace query params (empty values removed, page reset) without adding history entries. */
export function setQuery(changes: Record<string, string>) {
	const q = new URLSearchParams(page.url.searchParams.toString());
	for (const [k, v] of Object.entries(changes)) {
		if (v) q.set(k, v);
		else q.delete(k);
	}
	q.delete('hal');
	goto(`?${q}`, { replace: true, reset: false });
}

export function pageParam(url: URL): number {
	return Math.max(1, Number(url.searchParams.get('hal')) || 1);
}
