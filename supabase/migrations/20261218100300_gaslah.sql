-- SB-4, SB-6, SB-7: akun (pendaftaran, verifikasi) dan Gaslah (RT, pengambilan, foto bukti).
-- SPEC §4.2–§4.5.

-- ---------------------------------------------------------------------------
-- RT (sekaligus jadwal angkutnya)
-- ---------------------------------------------------------------------------
create table public.rts (
  id uuid primary key default gen_random_uuid(),
  rt text not null check (rt ~ '^[0-9]{1,3}$'),
  rw text not null check (rw ~ '^[0-9]{1,3}$'),
  kelurahan text not null check (char_length(kelurahan) between 1 and 100),
  kecamatan text not null default '' check (char_length(kecamatan) <= 100),
  days smallint[] not null check (cardinality(days) >= 1 and days <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]),
  start_time time not null default '07:00',
  end_time time not null default '10:00',
  petugas_id uuid references public.profiles (id) on delete set null,
  active boolean not null default true,
  note text not null default '' check (char_length(note) <= 300),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (rt, rw, kelurahan),
  check (end_time > start_time)
);
create index rts_petugas_id_idx on public.rts (petugas_id);
create trigger rts_updated_at before update on public.rts
  for each row execute function public.set_updated_at();

-- Label RT untuk tampilan, contoh "RT 03 / RW 05, Cipadung".
create or replace function public.rt_label(r public.rts)
returns text
language sql
immutable
as $$
  select 'RT ' || lpad(r.rt, 2, '0') || ' / RW ' || lpad(r.rw, 2, '0') || ', ' || r.kelurahan;
$$;

-- ---------------------------------------------------------------------------
-- Kolom rumah di profil
-- ---------------------------------------------------------------------------
alter table public.profiles
  add column rt_id uuid references public.rts (id) on delete set null,
  add column pickup_order smallint not null default 0,
  add column pickup_eta time;
create index profiles_rt_id_idx on public.profiles (rt_id);

-- Nomor WA: buang selain angka, 08xx → 628xx, 8xx → 628xx.
create or replace function public.normalize_phone(p text)
returns text
language sql
immutable
as $$
  select case
    when d = '' then null
    when d like '0%' then '62' || substr(d, 2)
    when d like '8%' then '62' || d
    else d
  end
  from (select regexp_replace(coalesce(p, ''), '[^0-9]', '', 'g') as d) s;
$$;

create or replace function public.profiles_normalize()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.phone := public.normalize_phone(new.phone);
  new.name := btrim(new.name);
  new.address := nullif(btrim(new.address), '');
  return new;
end;
$$;
create trigger profiles_normalize before insert or update on public.profiles
  for each row execute function public.profiles_normalize();

-- Profil dibuat saat user Auth dibuat. Pendaftaran sendiri selalu warga/menunggu:
-- raw_user_meta_data bisa diisi siapa saja, jadi hanya dipakai untuk nama, WA, alamat, RT.
-- Peran user undangan diatur Edge Function admin-users setelah undangan dibuat.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  v_phone text := public.normalize_phone(meta ->> 'phone');
  v_rt uuid;
begin
  if v_phone !~ '^62[0-9]{8,13}$' then
    v_phone := null;
  end if;
  begin
    v_rt := (meta ->> 'rt_id')::uuid;
  exception when others then
    v_rt := null;
  end;
  if v_rt is not null and not exists (select 1 from public.rts where id = v_rt and active) then
    v_rt := null;
  end if;
  insert into public.profiles (id, role, status, name, phone, address, rt_id)
  values (new.id, 'warga', 'menunggu', left(coalesce(meta ->> 'name', ''), 100), v_phone, left(meta ->> 'address', 300), v_rt);
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- RT yang dipegang petugas yang sedang login (dipakai policy; security definer agar tidak rekursif).
create or replace function public.my_rt_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select r.id from public.rts r
  where r.petugas_id = (select auth.uid())
    and (select public.app_role()) = 'petugas';
$$;
revoke all on function public.my_rt_ids() from public, anon;
grant execute on function public.my_rt_ids() to authenticated;

-- Profil: petugas melihat warga aktif di RT yang dipegangnya.
create policy "profil: petugas lihat warga di RT-nya"
  on public.profiles for select
  to authenticated
  using (role = 'warga' and status = 'aktif' and rt_id in (select public.my_rt_ids()));

-- User hanya boleh mengubah nama, WA, alamat miliknya. Sisanya lewat admin_update_user().
create policy "profil: ubah diri sendiri"
  on public.profiles for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));
grant update (name, phone, address) on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- Pengambilan
-- ---------------------------------------------------------------------------
create or replace function public.today_jakarta()
returns date
language sql
stable
as $$
  select (now() at time zone 'Asia/Jakarta')::date;
$$;

create table public.pickups (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.profiles (id) on delete cascade,
  rt_id uuid not null references public.rts (id) on delete restrict,
  petugas_id uuid references public.profiles (id) on delete set null,
  pickup_date date not null default public.today_jakarta(),
  status text not null default 'diambil' check (status in ('diambil', 'tidak_ada')),
  organik_kg numeric(6, 2) not null default 0 check (organik_kg >= 0),
  anorganik_kg numeric(6, 2) not null default 0 check (anorganik_kg >= 0),
  b3_kg numeric(6, 2) not null default 0 check (b3_kg >= 0),
  residu_kg numeric(6, 2) not null default 0 check (residu_kg >= 0),
  photo_path text,
  photo_deleted_at timestamptz,
  note text not null default '' check (char_length(note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, pickup_date),
  check (status = 'diambil' or (organik_kg = 0 and anorganik_kg = 0 and b3_kg = 0 and residu_kg = 0 and photo_path is null))
);
create index pickups_rt_date_idx on public.pickups (rt_id, pickup_date);
create index pickups_date_idx on public.pickups (pickup_date);
create index pickups_petugas_idx on public.pickups (petugas_id);
create index pickups_photo_idx on public.pickups (pickup_date) where photo_path is not null;
create trigger pickups_updated_at before update on public.pickups
  for each row execute function public.set_updated_at();

-- Isi otomatis rt_id dari rumah; petugas selalu mencatat atas namanya sendiri untuk hari ini
-- (admin dan proses server boleh mengisi petugas_id dan tanggal).
-- Foto wajib saat status "diambil" (kecuali foto sudah dihapus karena retensi).
create or replace function public.pickups_before_write()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    select p.rt_id into new.rt_id from public.profiles p where p.id = new.household_id and p.role = 'warga';
    if new.rt_id is null then
      raise exception 'Rumah ini belum terdaftar di RT mana pun' using errcode = '23514';
    end if;
    if (select public.app_role()) = 'petugas' then
      new.petugas_id := (select auth.uid());
      new.pickup_date := public.today_jakarta();
    end if;
  end if;
  if new.status = 'diambil' and new.photo_path is null and new.photo_deleted_at is null then
    raise exception 'Foto bukti wajib diisi' using errcode = '23514';
  end if;
  return new;
end;
$$;
create trigger pickups_before_write before insert or update on public.pickups
  for each row execute function public.pickups_before_write();

-- ---------------------------------------------------------------------------
-- Pengaturan (satu baris)
-- ---------------------------------------------------------------------------
create table public.settings (
  id boolean primary key default true check (id),
  photo_retention_days int not null default 365 check (photo_retention_days between 30 and 3650),
  photo_warn_days int not null default 14 check (photo_warn_days between 1 and 90),
  last_warn_email_at timestamptz,
  updated_at timestamptz not null default now()
);
insert into public.settings (id) values (true) on conflict do nothing;
create trigger settings_updated_at before update on public.settings
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.rts enable row level security;
alter table public.pickups enable row level security;
alter table public.settings enable row level security;

create policy "rt: admin atau petugas RT itu"
  on public.rts for select to authenticated
  using ((select public.app_role()) = 'admin' or id in (select public.my_rt_ids()));
create policy "rt: admin tambah" on public.rts for insert to authenticated
  with check ((select public.app_role()) = 'admin');
create policy "rt: admin ubah" on public.rts for update to authenticated
  using ((select public.app_role()) = 'admin') with check ((select public.app_role()) = 'admin');
create policy "rt: admin hapus" on public.rts for delete to authenticated
  using ((select public.app_role()) = 'admin');

create policy "angkut: baca sesuai peran"
  on public.pickups for select to authenticated
  using (
    (select public.app_role()) = 'admin'
    or rt_id in (select public.my_rt_ids())
    or (household_id = (select auth.uid()) and (select public.app_role()) = 'warga')
  );
create policy "angkut: admin tambah" on public.pickups for insert to authenticated
  with check ((select public.app_role()) = 'admin');
create policy "angkut: petugas tambah untuk warga aktif di RT-nya"
  on public.pickups for insert to authenticated
  with check (
    rt_id in (select public.my_rt_ids())
    and exists (
      select 1 from public.profiles p
      where p.id = household_id and p.role = 'warga' and p.status = 'aktif'
    )
  );
create policy "angkut: admin ubah" on public.pickups for update to authenticated
  using ((select public.app_role()) = 'admin') with check ((select public.app_role()) = 'admin');
create policy "angkut: petugas ubah catatannya hari ini"
  on public.pickups for update to authenticated
  using (petugas_id = (select auth.uid()) and pickup_date = public.today_jakarta() and rt_id in (select public.my_rt_ids()))
  with check (petugas_id = (select auth.uid()) and pickup_date = public.today_jakarta());
create policy "angkut: admin hapus" on public.pickups for delete to authenticated
  using ((select public.app_role()) = 'admin');

create policy "pengaturan: admin baca" on public.settings for select to authenticated
  using ((select public.app_role()) = 'admin');
create policy "pengaturan: admin ubah" on public.settings for update to authenticated
  using ((select public.app_role()) = 'admin') with check ((select public.app_role()) = 'admin');

revoke all on public.rts, public.pickups, public.settings from anon, authenticated;
grant select, insert, update, delete on public.rts to authenticated;
grant select, insert, delete on public.pickups to authenticated;
grant update (status, organik_kg, anorganik_kg, b3_kg, residu_kg, photo_path, note) on public.pickups to authenticated;
grant select on public.settings to authenticated;
grant update (photo_retention_days, photo_warn_days) on public.settings to authenticated;

-- ---------------------------------------------------------------------------
-- Storage: foto bukti (privat). Path: <household_id>/<tanggal>-<acak>.webp
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('bukti-angkut', 'bukti-angkut', false, 307200, array['image/webp', 'image/jpeg'])
on conflict (id) do nothing;

-- Rumah (folder pertama path) adalah warga aktif di RT yang dipegang petugas yang login.
create or replace function public.can_petugas_access_household(p_folder text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id::text = p_folder
      and p.role = 'warga'
      and p.rt_id in (select public.my_rt_ids())
  );
$$;
revoke all on function public.can_petugas_access_household(text) from public, anon;
grant execute on function public.can_petugas_access_household(text) to authenticated;

create policy "bukti: baca sesuai peran"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'bukti-angkut'
    and (
      (select public.app_role()) = 'admin'
      or public.can_petugas_access_household((storage.foldername(name))[1])
      or ((storage.foldername(name))[1] = (select auth.uid())::text and (select public.app_role()) = 'warga')
    )
  );
create policy "bukti: petugas unggah"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'bukti-angkut'
    and public.can_petugas_access_household((storage.foldername(name))[1])
  );
create policy "bukti: hapus milik sendiri atau admin"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'bukti-angkut'
    and ((select public.app_role()) = 'admin' or (owner_id = (select auth.uid())::text and (select public.app_role()) = 'petugas'))
  );

-- ---------------------------------------------------------------------------
-- RPC
-- ---------------------------------------------------------------------------

-- Daftar RT aktif untuk form pendaftaran (tanpa data petugas).
create or replace function public.public_rts()
returns table (id uuid, label text, rt text, rw text, kelurahan text, kecamatan text)
language sql
stable
security definer
set search_path = ''
as $$
  select r.id, public.rt_label(r), r.rt, r.rw, r.kelurahan, r.kecamatan
  from public.rts r
  where r.active
  order by r.kelurahan, r.rw, r.rt;
$$;
revoke all on function public.public_rts() from public;
grant execute on function public.public_rts() to anon, authenticated;

-- Jadwal rumah warga yang login + kontak petugasnya.
create or replace function public.my_gaslah()
returns table (
  rt_id uuid, rt_label text, days smallint[], start_time time, end_time time, note text,
  pickup_eta time, petugas_name text, petugas_phone text
)
language sql
stable
security definer
set search_path = ''
as $$
  select r.id, public.rt_label(r), r.days, r.start_time, r.end_time, r.note,
         me.pickup_eta, pt.name, pt.phone
  from public.profiles me
  join public.rts r on r.id = me.rt_id
  left join public.profiles pt on pt.id = r.petugas_id and pt.status = 'aktif'
  where me.id = (select auth.uid())
    and (select public.app_role()) = 'warga';
$$;
revoke all on function public.my_gaslah() from public, anon;
grant execute on function public.my_gaslah() to authenticated;

-- Rute petugas pada tanggal tertentu (default hari ini): rumah urut estimasi jam jemput
-- + catatan pada tanggal itu. security invoker: dibatasi RLS.
create or replace function public.route_for(p_date date default null)
returns table (
  rt_id uuid, rt_label text, start_time time, end_time time, rt_note text,
  household_id uuid, name text, address text, phone text, pickup_order smallint, pickup_eta time,
  pickup_id uuid, pickup_status text, total_kg numeric
)
language sql
stable
set search_path = ''
as $$
  with d as (select coalesce(p_date, public.today_jakarta()) as day)
  select r.id, public.rt_label(r), r.start_time, r.end_time, r.note,
         h.id, h.name, h.address, h.phone, h.pickup_order, h.pickup_eta,
         pk.id, pk.status, pk.organik_kg + pk.anorganik_kg + pk.b3_kg + pk.residu_kg
  from d
  join public.rts r on r.active and extract(isodow from d.day)::smallint = any (r.days)
  join public.profiles h on h.rt_id = r.id and h.role = 'warga' and h.status = 'aktif'
  left join public.pickups pk on pk.household_id = h.id and pk.pickup_date = d.day
  where r.id in (select public.my_rt_ids())
     or (select public.app_role()) = 'admin'
  order by r.start_time, r.id, h.pickup_eta nulls last, h.pickup_order, h.name;
$$;
revoke all on function public.route_for(date) from public, anon;
grant execute on function public.route_for(date) to authenticated;

-- Total kg per kategori per periode (day | week | month). security invoker: hasil mengikuti RLS
-- (warga = rumahnya, petugas = RT yang dipegangnya, admin = semua, bisa difilter per RT/petugas).
create or replace function public.pickup_stats(
  p_from date, p_to date, p_bucket text default 'week', p_rt uuid default null, p_petugas uuid default null
)
returns table (
  bucket date, organik numeric, anorganik numeric, b3 numeric, residu numeric,
  pickups int, households int
)
language sql
stable
set search_path = ''
as $$
  select date_trunc(case when p_bucket in ('day', 'week', 'month') then p_bucket else 'week' end, pk.pickup_date)::date,
         sum(pk.organik_kg), sum(pk.anorganik_kg), sum(pk.b3_kg), sum(pk.residu_kg),
         count(*) filter (where pk.status = 'diambil')::int,
         count(distinct pk.household_id)::int
  from public.pickups pk
  where pk.pickup_date between p_from and p_to
    and (p_rt is null or pk.rt_id = p_rt)
    and (p_petugas is null or pk.petugas_id = p_petugas)
  group by 1
  order by 1;
$$;
revoke all on function public.pickup_stats(date, date, text, uuid, uuid) from public, anon;
grant execute on function public.pickup_stats(date, date, text, uuid, uuid) to authenticated;

-- Ringkasan dashboard admin.
create or replace function public.admin_overview()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  s public.settings;
  today date := public.today_jakarta();
  result jsonb;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  select * into s from public.settings;
  select jsonb_build_object(
    'warga_aktif', (select count(*) from public.profiles where role = 'warga' and status = 'aktif'),
    'warga_menunggu', (select count(*) from public.profiles where role = 'warga' and status = 'menunggu'),
    'petugas_aktif', (select count(*) from public.profiles where role = 'petugas' and status = 'aktif'),
    'rt_aktif', (select count(*) from public.rts where active),
    'hari_ini_terjadwal', (
      select count(*) from public.profiles h join public.rts r on r.id = h.rt_id
      where h.role = 'warga' and h.status = 'aktif' and r.active
        and extract(isodow from today)::smallint = any (r.days)),
    'hari_ini_tercatat', (select count(*) from public.pickups where pickup_date = today),
    'foto_akan_dihapus', (
      select count(*) from public.pickups
      where photo_path is not null
        and pickup_date < today - (s.photo_retention_days - s.photo_warn_days)),
    'foto_hapus_berikutnya', (
      select min(pickup_date) + s.photo_retention_days from public.pickups where photo_path is not null),
    'retensi_hari', s.photo_retention_days,
    'peringatan_hari', s.photo_warn_days
  ) into result;
  return result;
end;
$$;
revoke all on function public.admin_overview() from public, anon;
grant execute on function public.admin_overview() to authenticated;

-- Foto yang akan dihapus dalam masa peringatan (paling dekat lebih dulu).
create or replace function public.photos_expiring()
returns table (
  pickup_id uuid, pickup_date date, delete_on date, photo_path text,
  household_name text, rt_label text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  s public.settings;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  select * into s from public.settings;
  return query
    select pk.id, pk.pickup_date, pk.pickup_date + s.photo_retention_days, pk.photo_path, h.name, public.rt_label(r)
    from public.pickups pk
    join public.profiles h on h.id = pk.household_id
    join public.rts r on r.id = pk.rt_id
    where pk.photo_path is not null
      and pk.pickup_date < public.today_jakarta() - (s.photo_retention_days - s.photo_warn_days)
    order by pk.pickup_date, h.name;
end;
$$;
revoke all on function public.photos_expiring() from public, anon;
grant execute on function public.photos_expiring() to authenticated;

-- Admin mengubah user. Hanya kunci yang ada di p_changes yang diubah:
-- role, status, name, phone, address, rt_id, pickup_order, pickup_eta.
create or replace function public.admin_update_user(p_id uuid, p_changes jsonb)
returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  result public.profiles;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  if p_id = (select auth.uid()) and (p_changes ? 'role' or p_changes ? 'status') then
    raise exception 'Admin tidak bisa mengubah peran atau status akunnya sendiri' using errcode = '42501';
  end if;
  update public.profiles set
    role = case when p_changes ? 'role' then p_changes ->> 'role' else role end,
    status = case when p_changes ? 'status' then p_changes ->> 'status' else status end,
    name = case when p_changes ? 'name' then coalesce(p_changes ->> 'name', '') else name end,
    phone = case when p_changes ? 'phone' then p_changes ->> 'phone' else phone end,
    address = case when p_changes ? 'address' then p_changes ->> 'address' else address end,
    rt_id = case when p_changes ? 'rt_id' then (p_changes ->> 'rt_id')::uuid else rt_id end,
    pickup_order = case when p_changes ? 'pickup_order' then coalesce((p_changes ->> 'pickup_order')::smallint, 0) else pickup_order end,
    pickup_eta = case when p_changes ? 'pickup_eta' then (p_changes ->> 'pickup_eta')::time else pickup_eta end
  where id = p_id
  returning * into result;
  if result.id is null then
    raise exception 'User tidak ditemukan' using errcode = 'P0002';
  end if;
  return result;
end;
$$;
revoke all on function public.admin_update_user(uuid, jsonb) from public, anon;
grant execute on function public.admin_update_user(uuid, jsonb) to authenticated;

-- Bagi rentang jam RT merata ke rumah aktif sesuai urutan jemput. Mengembalikan jumlah rumah.
create or replace function public.admin_fill_eta(p_rt_id uuid)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.rts;
  n int;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  select * into r from public.rts where id = p_rt_id;
  if r.id is null then
    raise exception 'RT tidak ditemukan' using errcode = 'P0002';
  end if;
  select count(*) into n from public.profiles where rt_id = p_rt_id and role = 'warga' and status = 'aktif';
  with ordered as (
    select id, row_number() over (order by pickup_order, name, id) - 1 as i
    from public.profiles
    where rt_id = p_rt_id and role = 'warga' and status = 'aktif'
  )
  update public.profiles p
  set pickup_order = o.i + 1,
      pickup_eta = date_trunc('minute', r.start_time + (r.end_time - r.start_time) * o.i / greatest(n, 1))::time
  from ordered o
  where p.id = o.id;
  return n;
end;
$$;
revoke all on function public.admin_fill_eta(uuid) from public, anon;
grant execute on function public.admin_fill_eta(uuid) to authenticated;

-- Daftar user untuk halaman admin, termasuk email dari auth.users.
create or replace function public.admin_list_users(p_role text default null)
returns table (
  id uuid, email text, email_confirmed boolean, role text, status text, name text, phone text, address text,
  rt_id uuid, rt_label text, pickup_order smallint, pickup_eta time, created_at timestamptz, last_sign_in_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = '42501';
  end if;
  return query
    select p.id, u.email::text, u.email_confirmed_at is not null, p.role, p.status, p.name, p.phone, p.address,
           p.rt_id, case when r.id is null then null else public.rt_label(r) end, p.pickup_order, p.pickup_eta,
           p.created_at, u.last_sign_in_at
    from public.profiles p
    join auth.users u on u.id = p.id
    left join public.rts r on r.id = p.rt_id
    where p_role is null or p.role = p_role
    order by case p.status when 'menunggu' then 0 else 1 end, p.created_at desc;
end;
$$;
revoke all on function public.admin_list_users(text) from public, anon;
grant execute on function public.admin_list_users(text) to authenticated;
