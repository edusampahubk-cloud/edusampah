-- SB-2: akses konten edukasi per peran, slug otomatis, RLS di semua tabel.
begin;
create extension if not exists pgtap with schema extensions;
select plan(21);

-- Data uji (sebagai postgres, melewati RLS).
insert into auth.users (id, email, aud, role) values
  ('00000000-0000-0000-0000-0000000000a1', 'admin@test.local', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a2', 'admin-off@test.local', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000b1', 'warga@test.local', 'authenticated', 'authenticated');
-- Profil dibuat trigger (warga/menunggu); atur peran seperti admin.
update public.profiles set role = 'admin', status = 'aktif' where id = '00000000-0000-0000-0000-0000000000a1';
update public.profiles set role = 'admin', status = 'nonaktif' where id = '00000000-0000-0000-0000-0000000000a2';
update public.profiles set status = 'aktif' where id = '00000000-0000-0000-0000-0000000000b1';

insert into public.articles (title, category, published) values
  ('Terbit', 'organik', true),
  ('Draf', 'organik', false);
insert into public.quizzes (id, title, published) values
  ('00000000-0000-0000-0000-00000000c001', 'Kuis Terbit', true),
  ('00000000-0000-0000-0000-00000000c002', 'Kuis Draf', false);
insert into public.quiz_questions (quiz_id, question, options, answer) values
  ('00000000-0000-0000-0000-00000000c001', 'S1', '{a,b}', 0),
  ('00000000-0000-0000-0000-00000000c002', 'S2', '{a,b}', 1);

-- Semua tabel public wajib RLS.
select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0, 'semua tabel public memakai RLS');

-- Seed konten (SB-3).
select is((select array[(select count(*) from public.articles where published), (select count(*) from public.methods), (select count(*) from public.guides), (select count(*) from public.quizzes), (select count(*) from public.challenges)]::int[]),
  array[6, 8, 4, 6, 3], 'seed konten 5/8/4/4/3 (+ data uji)');

-- Slug.
select is((select slug from public.articles where title = 'Terbit'), 'terbit', 'slug dibuat dari judul');
select is((select count(*)::int from public.articles where slug like 'terbit%'), 1, 'belum ada slug terbit lain');
insert into public.articles (title, category) values ('Terbit!', 'umum');
select is((select slug from public.articles where title = 'Terbit!'), 'terbit-2', 'slug bentrok diberi akhiran -2');
insert into public.articles (title, category) values ('***', 'umum');
select is((select slug from public.articles where title = '***'), 'item', 'judul tanpa huruf memakai slug "item"');
insert into public.articles (title, slug, category) values ('Apa saja', 'slug-manual', 'umum');
select is((select slug from public.articles where title = 'Apa saja'), 'slug-manual', 'slug yang diisi tidak diubah');
select throws_ok($$insert into public.articles (title, category) values ('X', 'kertas')$$,
  '23514', null, 'kategori di luar daftar ditolak');

-- Pengunjung (anon).
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select is((select count(*)::int from public.articles where title in ('Terbit', 'Draf')), 1, 'anon hanya melihat artikel terbit');
select is((select count(*)::int from public.quiz_questions where question in ('S1', 'S2')), 1, 'anon hanya melihat soal dari kuis terbit');
select throws_ok($$insert into public.articles (title, category) values ('Spam', 'umum')$$,
  '42501', null, 'anon tidak bisa menambah artikel');
select is((select public.app_role()), null, 'anon tidak punya peran');

-- Warga aktif: bukan admin.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-0000000000b1","role":"authenticated"}', true);
select is((select count(*)::int from public.articles where title in ('Terbit', 'Draf')), 1, 'warga hanya melihat artikel terbit');
select throws_ok($$insert into public.articles (title, category) values ('Spam', 'umum')$$,
  '42501', null, 'warga tidak bisa menambah artikel');
update public.articles set title = 'Diubah warga' where title = 'Terbit';
select is((select count(*)::int from public.articles where title = 'Diubah warga'), 0, 'warga tidak bisa mengubah artikel');
select is((select count(*)::int from public.profiles), 1, 'warga hanya melihat profilnya sendiri');

-- Admin nonaktif: token masih ada, tapi kehilangan akses admin.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-0000000000a2","role":"authenticated"}', true);
select is((select count(*)::int from public.articles where title = 'Draf'), 0, 'admin nonaktif tidak melihat draf');
select throws_ok($$insert into public.articles (title, category) values ('Lewat', 'umum')$$,
  '42501', null, 'admin nonaktif tidak bisa menambah artikel');

-- Admin aktif.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-0000000000a1","role":"authenticated"}', true);
select is((select count(*)::int from public.articles where title = 'Draf'), 1, 'admin melihat draf');
select lives_ok($$insert into public.articles (title, category) values ('Baru dari admin', 'b3')$$, 'admin bisa menambah artikel');
select is((select count(*)::int from public.quiz_questions where question in ('S1', 'S2')), 2, 'admin melihat semua soal');

select * from finish();
rollback;
