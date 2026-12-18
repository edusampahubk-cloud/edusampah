-- Menu Gaslah (SPEC §3.6): berat campur, kebiasaan memilah, ringkasan publik, jadwal setor.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

create function pg_temp.as_user(uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;
create function pg_temp.as_anon() returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
end $$;

-- RT C (petugas P), RT D (petugas Q).
insert into public.rts (id, rt, rw, kelurahan, days, start_time, end_time) values
  ('88888888-0000-0000-0000-00000000000c', '81', '81', 'Uji C', '{1,2,3,4,5,6,7}', '07:00', '09:00'),
  ('88888888-0000-0000-0000-00000000000d', '82', '81', 'Uji D', '{1,2,3,4,5,6,7}', '07:00', '09:00');

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('88888888-0000-0000-0000-000000000001', 'admin@pilah.local', 'authenticated', 'authenticated', '{"name":"Admin Pilah"}'),
  ('88888888-0000-0000-0000-000000000011', 'p@pilah.local', 'authenticated', 'authenticated', '{"name":"Petugas P"}'),
  ('88888888-0000-0000-0000-000000000012', 'q@pilah.local', 'authenticated', 'authenticated', '{"name":"Petugas Q"}'),
  ('88888888-0000-0000-0000-000000000101', 'r@pilah.local', 'authenticated', 'authenticated', '{"name":"Rumah Rutin","rt_id":"88888888-0000-0000-0000-00000000000c"}'),
  ('88888888-0000-0000-0000-000000000102', 'k@pilah.local', 'authenticated', 'authenticated', '{"name":"Rumah Kadang","rt_id":"88888888-0000-0000-0000-00000000000c"}'),
  ('88888888-0000-0000-0000-000000000103', 'b@pilah.local', 'authenticated', 'authenticated', '{"name":"Rumah Belum","rt_id":"88888888-0000-0000-0000-00000000000c"}'),
  ('88888888-0000-0000-0000-000000000104', 'x@pilah.local', 'authenticated', 'authenticated', '{"name":"Rumah Kosong","rt_id":"88888888-0000-0000-0000-00000000000d"}');

update public.profiles set role = 'admin', status = 'aktif' where id = '88888888-0000-0000-0000-000000000001';
update public.profiles set role = 'petugas', status = 'aktif' where id in ('88888888-0000-0000-0000-000000000011', '88888888-0000-0000-0000-000000000012');
update public.profiles set status = 'aktif', pickup_order = right(id::text, 1)::smallint where id::text like '88888888-0000-0000-0000-0000000001%';
update public.rts set petugas_id = '88888888-0000-0000-0000-000000000011' where id = '88888888-0000-0000-0000-00000000000c';
update public.rts set petugas_id = '88888888-0000-0000-0000-000000000012' where id = '88888888-0000-0000-0000-00000000000d';

-- 4 angkutan per rumah di RT C (hari ke-1..4 lalu): Rutin 0 campur, Kadang 1 campur, Belum 2 campur (= separuh).
-- Satu angkutan Kadang 40 hari lalu (di luar 4 minggu) juga campur dan tidak boleh dihitung.
insert into public.pickups (household_id, rt_id, petugas_id, pickup_date, organik_kg, anorganik_kg, campur_kg, photo_path)
select h, '88888888-0000-0000-0000-00000000000c', '88888888-0000-0000-0000-000000000011', public.today_jakarta() - n,
       case when c then 0.5 else 2 end, 1, case when c then 3 else 0 end, 'x/' || h || n || '.webp'
from (values
  ('88888888-0000-0000-0000-000000000101'::uuid, 1, false), ('88888888-0000-0000-0000-000000000101', 2, false),
  ('88888888-0000-0000-0000-000000000101', 3, false), ('88888888-0000-0000-0000-000000000101', 4, false),
  ('88888888-0000-0000-0000-000000000102', 1, true), ('88888888-0000-0000-0000-000000000102', 2, false),
  ('88888888-0000-0000-0000-000000000102', 3, false), ('88888888-0000-0000-0000-000000000102', 4, false),
  ('88888888-0000-0000-0000-000000000102', 40, true),
  ('88888888-0000-0000-0000-000000000103', 1, true), ('88888888-0000-0000-0000-000000000103', 2, true),
  ('88888888-0000-0000-0000-000000000103', 3, false), ('88888888-0000-0000-0000-000000000103', 4, false)
) v(h, n, c);

select throws_ok(
  $$insert into public.pickups (household_id, status, campur_kg) values ('88888888-0000-0000-0000-000000000104', 'tidak_ada', 1)$$,
  '23514', null, '"tidak ada sampah" tidak boleh punya berat campur');

select is(public.habit_of(0, 0), 'kosong', 'habit_of: tanpa angkutan = kosong');
select is(public.habit_of(4, 1), 'kadang', 'habit_of: kurang dari separuh campur = kadang');
select is(public.habit_of(4, 2), 'belum', 'habit_of: separuh campur = belum (perlu didampingi)');

-- ---------------------------------------------------------------- anon
select pg_temp.as_anon();
select lives_ok($$select public.gaslah_public()$$, 'anon bisa membuka ringkasan Gaslah');
select is(
  (select r -> 'houses' from jsonb_array_elements(public.gaslah_public() -> 'rts') r where r ->> 'kelurahan' = 'Uji C'),
  '["rutin", "kadang", "belum"]'::jsonb, 'warna rumah urut jemput: rutin, kadang, belum (angkutan > 4 minggu diabaikan)');
select is(
  (select r -> 'houses' from jsonb_array_elements(public.gaslah_public() -> 'rts') r where r ->> 'kelurahan' = 'Uji D'),
  '["kosong"]'::jsonb, 'rumah tanpa angkutan = kosong');
select is(
  (select (r ->> 'sorted') || '/' || (r ->> 'pickups') from jsonb_array_elements(public.gaslah_public() -> 'rts') r where r ->> 'kelurahan' = 'Uji C'),
  '9/12', 'angkutan terpilah per RT dihitung dalam 4 minggu');
select ok(public.gaslah_public()::text not like '%Rumah %' and public.gaslah_public()::text not like '%@pilah%'
  and public.gaslah_public()::text not like '%Petugas P%',
  'ringkasan publik tidak memuat nama rumah, email, atau petugas');
select throws_ok($$select * from public.household_habits()$$, '42501', null, 'anon tidak bisa membaca kebiasaan per rumah');
select throws_ok($$select * from public.pickup_stats(current_date - 7, current_date)$$, '42501', null, 'anon tidak bisa memanggil pickup_stats');

-- ---------------------------------------------------------------- warga
select pg_temp.as_user('88888888-0000-0000-0000-000000000101');
select is((select count(*)::int from public.household_habits()), 0, 'warga tidak melihat kebiasaan rumah lain');

-- ---------------------------------------------------------------- petugas
select pg_temp.as_user('88888888-0000-0000-0000-000000000012');
select is((select array_agg(habit) from public.household_habits()), array['kosong'], 'petugas hanya melihat rumah di RT-nya');
select pg_temp.as_user('88888888-0000-0000-0000-000000000011');
select is(
  (select array_agg(name || ':' || habit || ':' || campur || '/' || total order by pickup_order) from public.household_habits()),
  array['Rumah Rutin:rutin:0/4', 'Rumah Kadang:kadang:1/4', 'Rumah Belum:belum:2/4'], 'household_habits menghitung campur 4 minggu');
update public.settings set setor_days = '{1}';
select is((select count(*)::int from public.settings), 0, 'petugas tidak bisa membaca atau mengubah pengaturan setor');

-- ---------------------------------------------------------------- admin
select pg_temp.as_user('88888888-0000-0000-0000-000000000001');
select is(
  (select sum(campur) from public.pickup_stats(public.today_jakarta() - 6, public.today_jakarta(), 'week', '88888888-0000-0000-0000-00000000000c')),
  9.00::numeric, 'pickup_stats menjumlah berat campur');
select is(
  (select total_kg from public.route_for() where name = 'Rumah Kadang'), null,
  'route_for tetap jalan (belum ada catatan hari ini)');
update public.settings set setor_days = '{6}', setor_time = '09:30';
select is((public.gaslah_public() -> 'setor' ->> 'time'), '09:30:00', 'admin mengatur jadwal setor, tampil di ringkasan publik');

select * from finish();
rollback;
