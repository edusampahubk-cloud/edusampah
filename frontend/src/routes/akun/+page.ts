import { redirect } from '@sveltejs/kit';
import { currentProfile } from '#lib/auth.ts';

export async function load({ url }) {
	const me = await currentProfile();
	if (!me) redirect(307, `/masuk?lanjut=${encodeURIComponent(url.pathname)}`);
	return { me };
}
