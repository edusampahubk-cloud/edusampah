-- SB-4, SB-6, SB-7, SB-8: akun, RT, pengambilan, foto, RPC. Fixture sendiri (id 9999…), terpisah dari seed demo.
begin;
create extension if not exists pgtap with schema extensions;
select plan(44);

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

-- RT A (petugas P1, setiap hari), RT B (petugas P2).
insert into public.rts (id, rt, rw, kelurahan, days, start_time, end_time) values
  ('99999999-0000-0000-0000-00000000000a', '91', '91', 'Uji A', '{1,2,3,4,5,6,7}', '07:00', '08:30'),
  ('99999999-0000-0000-0000-00000000000b', '92', '91', 'Uji B', '{1,2,3,4,5,6,7}', '07:00', '08:00');

-- Pendaftaran lewat trigger auth.users: metadata role=admin harus diabaikan.
insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('99999999-0000-0000-0000-000000000001', 'admin@uji.local', 'authenticated', 'authenticated', '{"name":"Admin"}'),
  ('99999999-0000-0000-0000-000000000011', 'p1@uji.local', 'authenticated', 'authenticated', '{"name":"Petugas 1","phone":"0812 1111 1111"}'),
  ('99999999-0000-0000-0000-000000000012', 'p2@uji.local', 'authenticated', 'authenticated', '{"name":"Petugas 2"}'),
  ('99999999-0000-0000-0000-000000000101', 'w1@uji.local', 'authenticated', 'authenticated',
     '{"name":"Warga 1","role":"admin","status":"aktif","phone":"0813-0000-0101","rt_id":"99999999-0000-0000-0000-00000000000a"}'),
  ('99999999-0000-0000-0000-000000000102', 'w2@uji.local', 'authenticated', 'authenticated', '{"name":"Warga 2","rt_id":"99999999-0000-0000-0000-00000000000a"}'),
  ('99999999-0000-0000-0000-000000000103', 'w3@uji.local', 'authenticated', 'authenticated', '{"name":"Warga 3","rt_id":"99999999-0000-0000-0000-00000000000a"}'),
  ('99999999-0000-0000-0000-000000000104', 'w4@uji.local', 'authenticated', 'authenticated', '{"name":"Warga 4","rt_id":"99999999-0000-0000-0000-00000000000b"}'),
  ('99999999-0000-0000-0000-000000000105', 'w5@uji.local', 'authenticated', 'authenticated', '{"name":"Warga 5","rt_id":"bukan-uuid"}');

select is((select role || '/' || status from public.profiles where id = '99999999-0000-0000-0000-000000000101'),
  'warga/menunggu', 'pendaftar baru selalu warga/menunggu walau metadata berisi role admin');
select is((select phone from public.profiles where id = '99999999-0000-0000-0000-000000000101'),
  '6281300000101', 'nomor WA dinormalisasi ke 62…');
select is((select rt_id from public.profiles where id = '99999999-0000-0000-0000-000000000105'),
  null, 'rt_id tidak valid di metadata diabaikan');

-- Atur peran seperti admin pertama (SQL editor) dan seperti hasil undangan.
update public.profiles set role = 'admin', status = 'aktif' where id = '99999999-0000-0000-0000-000000000001';
update public.profiles set role = 'petugas', status = 'aktif' where id in ('99999999-0000-0000-0000-000000000011', '99999999-0000-0000-0000-000000000012');
update public.profiles set status = 'aktif', pickup_eta = '07:30' where id in ('99999999-0000-0000-0000-000000000102', '99999999-0000-0000-0000-000000000104');
update public.rts set petugas_id = '99999999-0000-0000-0000-000000000011' where id = '99999999-0000-0000-0000-00000000000a';
update public.rts set petugas_id = '99999999-0000-0000-0000-000000000012' where id = '99999999-0000-0000-0000-00000000000b';

-- Riwayat: W2 kemarin (punya foto), W4 kemarin, W2 400 hari lalu (foto lewat retensi), W2 355 hari lalu (masa peringatan).
insert into public.pickups (id, household_id, rt_id, petugas_id, pickup_date, organik_kg, anorganik_kg, photo_path) values
  ('99999999-0000-0000-0000-0000000000f1', '99999999-0000-0000-0000-000000000102', '99999999-0000-0000-0000-00000000000a',
   '99999999-0000-0000-0000-000000000011', public.today_jakarta() - 1, 2.50, 1.00, '99999999-0000-0000-0000-000000000102/kemarin.webp'),
  ('99999999-0000-0000-0000-0000000000f2', '99999999-0000-0000-0000-000000000104', '99999999-0000-0000-0000-00000000000b',
   '99999999-0000-0000-0000-000000000012', public.today_jakarta() - 1, 4.00, 0, '99999999-0000-0000-0000-000000000104/kemarin.webp'),
  ('99999999-0000-0000-0000-0000000000f3', '99999999-0000-0000-0000-000000000102', '99999999-0000-0000-0000-00000000000a',
   '99999999-0000-0000-0000-000000000011', public.today_jakarta() - 355, 1.00, 0, '99999999-0000-0000-0000-000000000102/lama.webp');

-- ---------------------------------------------------------------- anon
select pg_temp.as_anon();
select ok((select count(*) from public.public_rts() where label like '%Uji A') = 1, 'anon bisa membaca daftar RT untuk form daftar');
select throws_ok($$select * from public.my_gaslah()$$, '42501', null, 'anon tidak bisa memanggil my_gaslah');
select throws_ok($$select * from public.pickups$$, '42501', null, 'anon tidak bisa membaca pengambilan');
select throws_ok($$select public.admin_update_user('99999999-0000-0000-0000-000000000101', '{"status":"aktif"}')$$, '42501', null,
  'anon tidak bisa memanggil fungsi admin');

-- ---------------------------------------------------------------- warga menunggu (W1)
select pg_temp.as_user('99999999-0000-0000-0000-000000000101');
select is((select count(*)::int from public.profiles), 1, 'pendaftar menunggu hanya melihat profilnya sendiri');
select is((select count(*)::int from public.rts), 0, 'pendaftar menunggu tidak melihat RT');
select is((select count(*)::int from public.my_gaslah()), 0, 'pendaftar menunggu tidak mendapat jadwal');
select throws_ok($$update public.profiles set status = 'aktif' where id = auth.uid()$$, '42501', null,
  'warga tidak bisa mengubah statusnya sendiri');
select throws_ok($$update public.profiles set role = 'admin' where id = auth.uid()$$, '42501', null,
  'warga tidak bisa mengubah perannya sendiri');
select throws_ok($$update public.profiles set rt_id = null where id = auth.uid()$$, '42501', null,
  'warga tidak bisa memindah RT sendiri');
update public.profiles set name = 'Warga Satu' where id = auth.uid();
select is((select name from public.profiles where id = auth.uid()), 'Warga Satu', 'warga bisa mengubah namanya');

-- ---------------------------------------------------------------- warga aktif (W2)
select pg_temp.as_user('99999999-0000-0000-0000-000000000102');
select is((select count(*)::int from public.pickups), 2, 'warga hanya melihat pengambilan rumahnya');
select is((select petugas_phone || ' ' || pickup_eta::text from public.my_gaslah()), '6281211111111 07:30:00',
  'my_gaslah memberi WA petugas dan estimasi jam jemput');
select is((select sum(organik) from public.pickup_stats(public.today_jakarta() - 6, public.today_jakarta(), 'week')), 2.50::numeric,
  'pickup_stats 1 minggu hanya menjumlah rumah sendiri');
select is((select sum(organik) from public.pickup_stats(public.today_jakarta() - 364, public.today_jakarta(), 'month')), 3.50::numeric,
  'pickup_stats 1 tahun ikut menjumlah catatan lama');
select throws_ok($$insert into public.pickups (household_id, status) values (auth.uid(), 'tidak_ada')$$, '42501', null,
  'warga tidak bisa membuat catatan pengambilan');
select throws_ok($$select public.admin_update_user('99999999-0000-0000-0000-000000000101', '{"status":"aktif"}')$$, '42501', null,
  'warga tidak bisa memverifikasi user');
select throws_ok($$select public.admin_emails()$$, '42501', null, 'email admin hanya untuk service_role');

-- ---------------------------------------------------------------- petugas P1 (RT A)
select pg_temp.as_user('99999999-0000-0000-0000-000000000011');
select is((select array_agg(name order by name) from public.profiles where role = 'warga'), array['Warga 2'],
  'petugas hanya melihat warga aktif di RT-nya (bukan pendaftar, bukan RT lain)');
select is((select count(*)::int from public.rts), 1, 'petugas hanya melihat RT yang dipegangnya');
select is((select count(*)::int from public.route_for()), 1, 'rute hari ini berisi rumah aktif di RT-nya');
select throws_ok(
  $$insert into public.pickups (household_id, status) values ('99999999-0000-0000-0000-000000000102', 'diambil')$$,
  '23514', null, 'status diambil tanpa foto ditolak');
select lives_ok(
  $$insert into public.pickups (id, household_id, status, organik_kg, photo_path, pickup_date, petugas_id) values
    ('99999999-0000-0000-0000-0000000000f9', '99999999-0000-0000-0000-000000000102', 'diambil', 1.25,
     '99999999-0000-0000-0000-000000000102/hari-ini.webp', '2000-01-01', '99999999-0000-0000-0000-000000000012')$$,
  'petugas bisa mencatat rumah di RT-nya');
select is((select pickup_date = public.today_jakarta() and petugas_id = auth.uid() and rt_id = '99999999-0000-0000-0000-00000000000a'
           from public.pickups where id = '99999999-0000-0000-0000-0000000000f9'), true,
  'tanggal, petugas, dan RT dipaksa sesuai petugas yang login');
select throws_ok(
  $$insert into public.pickups (household_id, status) values ('99999999-0000-0000-0000-000000000104', 'tidak_ada')$$,
  '42501', null, 'petugas tidak bisa mencatat rumah di RT lain');
select throws_ok(
  $$insert into public.pickups (household_id, status) values ('99999999-0000-0000-0000-000000000103', 'tidak_ada')$$,
  '42501', null, 'petugas tidak bisa mencatat rumah yang belum diverifikasi');
update public.pickups set organik_kg = 1.75 where id = '99999999-0000-0000-0000-0000000000f9';
select is((select organik_kg from public.pickups where id = '99999999-0000-0000-0000-0000000000f9'), 1.75::numeric,
  'petugas bisa mengubah catatannya hari ini');
update public.pickups set organik_kg = 9 where id = '99999999-0000-0000-0000-0000000000f1';
select is((select organik_kg from public.pickups where id = '99999999-0000-0000-0000-0000000000f1'), 2.50::numeric,
  'petugas tidak bisa mengubah catatan hari sebelumnya');
select throws_ok($$update public.pickups set pickup_date = '2000-01-01' where id = '99999999-0000-0000-0000-0000000000f9'$$,
  '42501', null, 'petugas tidak bisa mengubah tanggal catatan');
select throws_ok($$select * from public.admin_overview()$$, '42501', null, 'petugas tidak bisa membuka ringkasan admin');

-- Storage: folder rumah di RT sendiri boleh, RT lain tidak.
select lives_ok(
  $$insert into storage.objects (bucket_id, name, owner_id) values ('bukti-angkut', '99999999-0000-0000-0000-000000000102/uji.webp', auth.uid()::text)$$,
  'petugas bisa mengunggah foto untuk rumah di RT-nya');
select throws_ok(
  $$insert into storage.objects (bucket_id, name, owner_id) values ('bukti-angkut', '99999999-0000-0000-0000-000000000104/uji.webp', auth.uid()::text)$$,
  '42501', null, 'petugas tidak bisa mengunggah foto untuk rumah di RT lain');

-- ---------------------------------------------------------------- admin
select pg_temp.as_user('99999999-0000-0000-0000-000000000001');
select lives_ok($$select public.admin_update_user('99999999-0000-0000-0000-000000000103', '{"status":"aktif"}')$$,
  'admin bisa memverifikasi pendaftar');
select lives_ok($$select public.admin_update_user('99999999-0000-0000-0000-000000000103', '{"status":"ditolak"}')$$,
  'admin bisa menolak pendaftar');
select is((public.admin_update_user('99999999-0000-0000-0000-000000000103', '{"status":"aktif","pickup_eta":null}')).status, 'aktif',
  'admin bisa mengaktifkan kembali pendaftar yang ditolak');
select throws_ok($$select public.admin_update_user(auth.uid(), '{"status":"nonaktif"}')$$, '42501', null,
  'admin tidak bisa menonaktifkan dirinya sendiri');
select is(public.admin_fill_eta('99999999-0000-0000-0000-00000000000a'), 2, 'admin_fill_eta menghitung rumah aktif');
select is((select array_agg(pickup_eta::text order by pickup_order) from public.profiles where rt_id = '99999999-0000-0000-0000-00000000000a' and status = 'aktif'),
  array['07:00:00', '07:45:00'], 'estimasi jam dibagi rata dalam rentang jam RT');
select is((select count(*)::int from public.photos_expiring() where photo_path like '99999999%'), 1,
  'foto dalam masa peringatan muncul di photos_expiring');
select is((select count(*)::int from public.admin_list_users('petugas') where email like '%@uji.local'), 2, 'admin melihat daftar petugas beserta email');

-- ---------------------------------------------------------------- petugas dinonaktifkan
reset role;
update public.profiles set status = 'nonaktif' where id = '99999999-0000-0000-0000-000000000011';
select pg_temp.as_user('99999999-0000-0000-0000-000000000011');
select is((select count(*)::int from public.pickups), 0, 'petugas nonaktif tidak melihat catatan lagi walau token masih berlaku');

select * from finish();
rollback;
