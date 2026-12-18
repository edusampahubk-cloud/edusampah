import { sb, must } from '#lib/supabase.ts';
import type { AdminUser } from '#lib/gaslah.ts';

export async function load({ parent }) {
	await parent(); // guard peran di +layout.ts selesai dulu
	const [users, rts] = await Promise.all([
		sb.rpc('admin_list_users', { p_role: 'petugas' }).then((r) => must(r) as AdminUser[]),
		Promise.resolve([] as { id: string; label: string }[])
	]);
	return { users, rts };
}
