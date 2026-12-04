import { redirect } from '@sveltejs/kit';
import { pb } from '#lib/pb.ts';

export async function load() {
	if (!pb.authStore.isValid) redirect(307, '/login');
	try {
		// Re-check the account server-side: a deactivated admin is logged out here.
		await pb.collection('users').authRefresh();
	} catch {
		pb.authStore.clear();
		redirect(307, '/login');
	}
	return { me: pb.authStore.record! };
}
