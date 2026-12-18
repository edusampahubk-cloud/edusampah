import { requireRole } from '#lib/auth.ts';

export async function load({ url }) {
	return { me: await requireRole('warga', url) };
}
