// Label select (kategori, kesulitan). Kodenya dicek terhadap migrasi SQL oleh scripts/check-labels.mjs.
import labels from './labels.json';

export type LabelGroup = keyof typeof labels;
export { labels };

export function label(group: LabelGroup, code: string): string {
	return (labels[group] as Record<string, string>)[code] ?? code;
}
