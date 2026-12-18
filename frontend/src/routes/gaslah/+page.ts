import { loadHabits, type HouseHabit } from '#lib/gaslah-menu.ts';

export async function load({ parent }) {
	const { staff } = await parent();
	return { habits: staff ? await loadHabits() : ([] as HouseHabit[]) };
}
