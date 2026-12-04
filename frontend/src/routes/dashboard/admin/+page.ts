import { pb } from '#lib/pb.ts';

export async function load({ depends }) {
	depends('app:users');
	const users = await pb.collection('users').getFullList({ sort: 'created', fields: 'id,email,name,active,created' });
	return { users };
}
