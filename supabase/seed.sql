-- Data demo LOKAL (supabase db reset). Tidak pernah di-push ke produksi.
-- Semua akun memakai password: edusampah123
--   admin@edusampah.local            admin
--   petugas1@edusampah.local         petugas RT 01 & RT 02 / RW 05 Cipadung
--   petugas2@edusampah.local         petugas RT 03 / RW 07 Cibiru
--   warga1..6@edusampah.local        warga aktif
--   warga7@edusampah.local           menunggu verifikasi
--   warga8@edusampah.local           ditolak

insert into public.rts (id, rt, rw, kelurahan, kecamatan, days, start_time, end_time, note) values
  ('11111111-0000-0000-0000-000000000001', '01', '05', 'Cipadung', 'Cibiru', '{1,2,3,4,5,6}', '07:00', '08:30', 'Titik kumpul di depan pos ronda'),
  ('11111111-0000-0000-0000-000000000002', '02', '05', 'Cipadung', 'Cibiru', '{2,5}', '08:30', '10:00', ''),
  ('11111111-0000-0000-0000-000000000003', '03', '07', 'Cibiru Wetan', 'Cileunyi', '{3,6}', '07:00', '09:00', '');

do $$
declare
  u record;
begin
  for u in
    select * from (values
      ('22222222-0000-0000-0000-000000000001'::uuid, 'admin@edusampah.local', 'Admin EduSampah', '081200000001', null::text, null::uuid, 'admin', 'aktif'),
      ('22222222-0000-0000-0000-000000000011', 'petugas1@edusampah.local', 'Pak Ujang', '081200000011', null, null, 'petugas', 'aktif'),
      ('22222222-0000-0000-0000-000000000012', 'petugas2@edusampah.local', 'Pak Dedi', '081200000012', null, null, 'petugas', 'aktif'),
      ('22222222-0000-0000-0000-000000000101', 'warga1@edusampah.local', 'Keluarga Ahmad', '081300000101', 'Jl. Cipadung Indah No. 1', '11111111-0000-0000-0000-000000000001', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000102', 'warga2@edusampah.local', 'Keluarga Budi', '081300000102', 'Jl. Cipadung Indah No. 4', '11111111-0000-0000-0000-000000000001', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000103', 'warga3@edusampah.local', 'Keluarga Citra', '081300000103', 'Jl. Cipadung Indah No. 9', '11111111-0000-0000-0000-000000000001', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000104', 'warga4@edusampah.local', 'Keluarga Dewi', '081300000104', 'Gg. Mawar No. 2', '11111111-0000-0000-0000-000000000002', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000105', 'warga5@edusampah.local', 'Keluarga Eko', '081300000105', 'Gg. Mawar No. 7', '11111111-0000-0000-0000-000000000002', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000106', 'warga6@edusampah.local', 'Keluarga Fajar', '081300000106', 'Jl. Cibiru Wetan No. 12', '11111111-0000-0000-0000-000000000003', 'warga', 'aktif'),
      ('22222222-0000-0000-0000-000000000107', 'warga7@edusampah.local', 'Keluarga Gita', '081300000107', 'Jl. Cipadung Indah No. 15', '11111111-0000-0000-0000-000000000001', 'warga', 'menunggu'),
      ('22222222-0000-0000-0000-000000000108', 'warga8@edusampah.local', 'Keluarga Hadi', '081300000108', 'Gg. Melati No. 3', '11111111-0000-0000-0000-000000000002', 'warga', 'ditolak')
    ) as t(id, email, name, phone, address, rt_id, role, status)
  loop
    insert into auth.users (
      instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, recovery_token, email_change_token_new, email_change
    ) values (
      '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated', u.email,
      extensions.crypt('edusampah123', extensions.gen_salt('bf')), now(),
      '{"provider":"email","providers":["email"]}',
      jsonb_build_object('name', u.name, 'phone', u.phone, 'address', u.address, 'rt_id', u.rt_id),
      now() - interval '400 days', now(), '', '', '', ''
    );
    insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (u.id::text, u.id, jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true), 'email', now(), now(), now());
    -- Trigger membuat profil warga/menunggu; atur peran dan status seperti yang dilakukan admin.
    update public.profiles set role = u.role, status = u.status where id = u.id;
  end loop;
end;
$$;

update public.rts set petugas_id = '22222222-0000-0000-0000-000000000011' where rt in ('01', '02');
update public.rts set petugas_id = '22222222-0000-0000-0000-000000000012' where rt = '03';

-- Urutan dan estimasi jam jemput dibagi rata dalam rentang jam tiap RT.
with ordered as (
  select h.id, r.start_time, r.end_time,
         row_number() over (partition by h.rt_id order by h.name) - 1 as i,
         count(*) over (partition by h.rt_id) as n
  from public.profiles h join public.rts r on r.id = h.rt_id
  where h.role = 'warga' and h.status = 'aktif'
)
update public.profiles p
set pickup_order = o.i + 1,
    pickup_eta = date_trunc('minute', o.start_time + (o.end_time - o.start_time) * o.i / o.n)::time
from ordered o where p.id = o.id;

-- Riwayat 70 hari terakhir (kecuali hari ini, supaya rute hari ini masih bisa dicoba), sesuai hari angkut tiap RT.
-- Berat acak tapi stabil (berdasarkan tanggal dan rumah). Sebagian kecil "tidak ada sampah".
insert into public.pickups (household_id, rt_id, petugas_id, pickup_date, status, organik_kg, anorganik_kg, b3_kg, residu_kg, photo_path)
select h.id, r.id, r.petugas_id, d::date,
       s.status, 0, 0, 0, 0,
       case when s.status = 'diambil' then h.id::text || '/' || d::date::text || '-demo.webp' end
from public.profiles h
join public.rts r on r.id = h.rt_id
cross join generate_series(public.today_jakarta() - 70, public.today_jakarta() - 1, interval '1 day') d
cross join lateral (
  select case when abs(hashtext(h.id::text || d::text)) % 13 = 0 then 'tidak_ada' else 'diambil' end as status
) s
where h.role = 'warga' and h.status = 'aktif'
  and extract(isodow from d)::smallint = any (r.days);

update public.pickups set
  organik_kg = round((1.0 + (abs(hashtext(id::text || 'o')) % 300) / 100.0)::numeric, 2),
  anorganik_kg = round((0.3 + (abs(hashtext(id::text || 'a')) % 150) / 100.0)::numeric, 2),
  b3_kg = case when abs(hashtext(id::text || 'b')) % 9 = 0 then 0.20 else 0 end,
  residu_kg = round((0.1 + (abs(hashtext(id::text || 'r')) % 60) / 100.0)::numeric, 2)
where status = 'diambil';

-- Sebagian angkutan masih campur (belum dipilah), supaya menu Gaslah punya rumah
-- "rutin", "kadang", dan "belum memilah": Eko sering campur, Citra dan Fajar kadang-kadang.
update public.pickups set
  campur_kg = round((organik_kg + anorganik_kg) * 0.8, 2),
  organik_kg = round(organik_kg * 0.2, 2),
  anorganik_kg = 0
where status = 'diambil'
  and (
    (household_id = '22222222-0000-0000-0000-000000000105' and abs(hashtext(id::text || 'c')) % 4 <> 0)
    or (household_id in ('22222222-0000-0000-0000-000000000103', '22222222-0000-0000-0000-000000000106')
        and abs(hashtext(id::text || 'c')) % 5 = 0)
  );

-- Jadwal timbang & setor ke bank sampah: setiap Sabtu 08.00.
update public.settings set setor_days = '{6}', setor_time = '08:00';

-- Tiga catatan lama yang fotonya masuk masa peringatan retensi (365 hari, peringatan 14 hari).
insert into public.pickups (household_id, rt_id, petugas_id, pickup_date, status, organik_kg, anorganik_kg, residu_kg, photo_path)
select h.id, h.rt_id, r.petugas_id, public.today_jakarta() - 358 + n, 'diambil', 2.10, 0.80, 0.30,
       h.id::text || '/' || (public.today_jakarta() - 358 + n)::text || '-demo.webp'
from public.profiles h join public.rts r on r.id = h.rt_id
cross join generate_series(0, 2) n
where h.id = '22222222-0000-0000-0000-000000000101';
