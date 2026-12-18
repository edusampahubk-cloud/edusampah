import { redirect } from '@sveltejs/kit';
import { currentProfile, HOME } from '#lib/auth.ts';

export async function load() {
	const me = await currentProfile();
	if (!me) redirect(307, '/masuk');
	if (me.status === 'aktif') redirect(307, HOME[me.role]);
	return { me };
}
