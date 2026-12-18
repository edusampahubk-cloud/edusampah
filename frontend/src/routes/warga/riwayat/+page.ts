import { sb, paged, range } from '#lib/supabase.ts';
import { pageParam } from '#lib/url.ts';
import { photoUrls } from '#lib/gaslah.ts';

const PER_PAGE = 20;

export async function load({ url, parent }) {
	const { me } = await parent();
	const page = pageParam(url);
	const { data, count } = await sb
		.from('pickups')
		.select('*, rt:rts(rt, rw, kelurahan)', { count: 'exact' })
		.eq('household_id', me.id)
		.order('pickup_date', { ascending: false })
		.range(...range(page, PER_PAGE));
	const list = paged(data, count, page, PER_PAGE);
	const photos = await photoUrls(list.items.map((p) => p.photo_path));
	return { list, photos };
}
