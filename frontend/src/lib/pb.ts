import PocketBase, { type RecordModel } from 'pocketbase';

// Same origin: Vite proxies /api in dev, nginx in production.
export const pb = new PocketBase('/');
pb.autoCancellation(false);

export function fileUrl(record: RecordModel, filename: string, thumb?: string): string {
	return filename ? pb.files.getURL(record, filename, thumb ? { thumb } : undefined) : '';
}
