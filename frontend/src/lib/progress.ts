// Quiz scores and challenge progress live only in this browser (no visitor accounts).
const KEY = 'edusampah:progress';

export type ChallengeProgress = { start: string; done: number[] };
export type Progress = { quiz: Record<string, number>; challenge: Record<string, ChallengeProgress> };

export function load(): Progress {
	try {
		const p = JSON.parse(localStorage.getItem(KEY) ?? '');
		return { quiz: p.quiz ?? {}, challenge: p.challenge ?? {} };
	} catch {
		return { quiz: {}, challenge: {} };
	}
}

export function save(p: Progress) {
	localStorage.setItem(KEY, JSON.stringify(p));
}

/** Day number (1-based) of today within a challenge started on `start` (YYYY-MM-DD, local time). */
export function dayOf(start: string, today = new Date()): number {
	const [y, m, d] = start.split('-').map(Number);
	const ms = new Date(today.getFullYear(), today.getMonth(), today.getDate()).getTime() - new Date(y, m - 1, d).getTime();
	return Math.round(ms / 86_400_000) + 1;
}

export function todayISO(now = new Date()): string {
	const p = (n: number) => String(n).padStart(2, '0');
	return `${now.getFullYear()}-${p(now.getMonth() + 1)}-${p(now.getDate())}`;
}
