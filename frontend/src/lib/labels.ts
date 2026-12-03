// Single source of select labels, shared with the Go backend (go:embed). Vite may read it via server.fs.allow.
import labels from '../../../backend/labels.json';

export type LabelGroup = keyof typeof labels;
export { labels };

export function label(group: LabelGroup, code: string): string {
	return (labels[group] as Record<string, string>)[code] ?? code;
}
