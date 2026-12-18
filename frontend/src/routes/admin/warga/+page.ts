import { sb, must } from '#lib/supabase.ts';
import type { AdminUser } from '#lib/gaslah.ts';

export async function load({ parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const [users, rts] = await Promise.all([
		sb.rpc('admin_list_users', { p_role: 'warga' }).then((r) => must(r) as AdminUser[]),
		sb.rpc('public_rts').then((r) => (r.data ?? []) as { id: string; label: string }[])
	]);
	return { users, rts };
}
