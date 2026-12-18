-- Menu Gaslah (SPEC §3.6): berat "belum terpilah (campur)", kebiasaan memilah per rumah,
-- ringkasan publik tanpa nama, dan jadwal timbang & setor ke bank sampah.

-- ---------------------------------------------------------------------------
-- Berat campur
-- ---------------------------------------------------------------------------
alter table public.pickups
  add column campur_kg numeric(6, 2) not null default 0 check (campur_kg >= 0);

alter table public.pickups drop constraint pickups_check;
alter table public.pickups add constraint pickups_tidak_ada_kosong check (
  status = 'diambil'
  or (organik_kg = 0 and anorganik_kg = 0 and b3_kg = 0 and residu_kg = 0 and campur_kg = 0 and photo_path is null)
);

grant update (campur_kg) on public.pickups to authenticated;

-- ---------------------------------------------------------------------------
-- Jadwal timbang & setor ke bank sampah (berlaku untuk semua RW). Kosong = tidak ditampilkan.
-- ---------------------------------------------------------------------------
alter table public.settings
  add column setor_days smallint[] not null default '{}' check (setor_days <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]),
  add column setor_time time not null default '08:00',
  add column setor_note text not null default 'Timbang dan setor ke bank sampah' check (char_length(setor_note) <= 200);

grant update (setor_days, setor_time, setor_note) on public.settings to authenticated;

-- ---------------------------------------------------------------------------
-- Statistik: tambah kolom campur (tipe hasil berubah, jadi drop dulu)
-- ---------------------------------------------------------------------------
drop function public.pickup_stats(date, date, text, uuid, uuid);
create function public.pickup_stats(
  p_from date, p_to date, p_bucket text default 'week', p_rt uuid default null, p_petugas uuid default null
)
returns table (
  bucket date, organik numeric, anorganik numeric, b3 numeric, residu numeric, campur numeric,
  pickups int, households int
)
language sql
stable
set search_path = ''
as $$
  select date_trunc(case when p_bucket in ('day', 'week', 'month') then p_bucket else 'week' end, pk.pickup_date)::date,
         sum(pk.organik_kg), sum(pk.anorganik_kg), sum(pk.b3_kg), sum(pk.residu_kg), sum(pk.campur_kg),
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

-- Rute petugas: total kg ikut menghitung campur.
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
         pk.id, pk.status, pk.organik_kg + pk.anorganik_kg + pk.b3_kg + pk.residu_kg + pk.campur_kg
  from d
  join public.rts r on r.active and extract(isodow from d.day)::smallint = any (r.days)
  join public.profiles h on h.rt_id = r.id and h.role = 'warga' and h.status = 'aktif'
  left join public.pickups pk on pk.household_id = h.id and pk.pickup_date = d.day
  where r.id in (select public.my_rt_ids())
     or (select public.app_role()) = 'admin'
  order by r.start_time, r.id, h.pickup_eta nulls last, h.pickup_order, h.name;
$$;

-- ---------------------------------------------------------------------------
-- Kebiasaan memilah, 4 minggu terakhir (28 hari termasuk hari ini).
-- Angkutan "campur" = status diambil dengan campur_kg > 0.
--   rutin  : tidak ada angkutan campur
--   kadang : ada yang campur, tapi kurang dari separuh
--   belum  : separuh atau lebih campur (perlu didampingi)
--   kosong : belum ada angkutan dalam 4 minggu
-- ---------------------------------------------------------------------------
create or replace function public.habit_of(p_total int, p_campur int)
returns text
language sql
immutable
as $$
  select case
    when coalesce(p_total, 0) = 0 then 'kosong'
    when p_campur * 2 >= p_total then 'belum'
    when p_campur > 0 then 'kadang'
    else 'rutin'
  end;
$$;

-- Untuk admin dan petugas: kebiasaan tiap rumah aktif yang boleh dilihat pemanggil.
-- security invoker: petugas hanya melihat rumah dan catatan di RT yang dipegangnya.
create or replace function public.household_habits()
returns table (
  household_id uuid, name text, address text, phone text, rt_id uuid, rt text, rw text, kelurahan text,
  pickup_order smallint, total int, campur int, last_date date, last_campur boolean, habit text
)
language sql
stable
set search_path = ''
as $$
  select h.id, h.name, h.address, h.phone, r.id, r.rt, r.rw, r.kelurahan, h.pickup_order,
         coalesce(s.total, 0), coalesce(s.campur, 0), s.last_date, s.last_campur,
         public.habit_of(s.total, s.campur)
  from public.profiles h
  join public.rts r on r.id = h.rt_id
  left join lateral (
    select count(*)::int as total,
           count(*) filter (where pk.campur_kg > 0)::int as campur,
           max(pk.pickup_date) as last_date,
           (array_agg(pk.campur_kg > 0 order by pk.pickup_date desc))[1] as last_campur
    from public.pickups pk
    where pk.household_id = h.id and pk.status = 'diambil'
      and pk.pickup_date > public.today_jakarta() - 28
  ) s on true
  where h.role = 'warga' and h.status = 'aktif'
    and (select public.app_role()) in ('admin', 'petugas')
  order by r.rw, r.rt, h.pickup_order, h.name;
$$;
revoke all on function public.household_habits() from public, anon;
grant execute on function public.household_habits() to authenticated;

-- Ringkasan publik menu Gaslah. Hanya angka gabungan dan warna kebiasaan rumah (urut jemput),
-- tanpa nama, alamat, nomor WA, atau nama petugas. security definer agar bisa dibaca tanpa login.
create or replace function public.gaslah_public()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with
  d as (
    select public.today_jakarta() as today,
           date_trunc('week', public.today_jakarta())::date as wk
  ),
  rt_on as (select * from public.rts where active),
  pk as (
    select p.* from public.pickups p, d
    where p.status = 'diambil' and p.pickup_date >= d.wk - 28 and p.pickup_date <= d.today
      and p.rt_id in (select id from rt_on)
  ),
  -- rumah per minggu: sudah memilah jika semua angkutannya minggu itu tanpa campur
  hh_week as (
    select date_trunc('week', pickup_date)::date as wk, household_id, bool_and(campur_kg = 0) as sorted
    from pk group by 1, 2
  ),
  week_hh as (
    select wk, count(*)::int as households, count(*) filter (where sorted)::int as households_sorted
    from hh_week group by wk
  ),
  weeks as (
    select g::date as wk from d, generate_series(d.wk - 28, d.wk, interval '7 day') g
  ),
  week_kg as (
    select w.wk,
           coalesce(sum(p.organik_kg), 0) as organik, coalesce(sum(p.anorganik_kg), 0) as anorganik,
           coalesce(sum(p.b3_kg), 0) as b3, coalesce(sum(p.residu_kg), 0) as residu,
           coalesce(sum(p.campur_kg), 0) as campur, count(p.id)::int as pickups
    from weeks w
    left join pk p on date_trunc('week', p.pickup_date)::date = w.wk
    group by w.wk
  ),
  -- kebiasaan rumah: 4 minggu terakhir (28 hari termasuk hari ini)
  habit as (
    select h.id, h.rt_id, h.pickup_order, h.name,
           public.habit_of(count(p.id)::int, count(p.id) filter (where p.campur_kg > 0)::int) as habit
    from public.profiles h
    left join pk p on p.household_id = h.id and p.pickup_date > (select today from d) - 28
    where h.role = 'warga' and h.status = 'aktif' and h.rt_id in (select id from rt_on)
    group by h.id
  ),
  rt_stat as (
    select r.id,
           count(p.id)::int as pickups,
           count(p.id) filter (where p.campur_kg = 0)::int as sorted,
           coalesce(sum(p.organik_kg + p.anorganik_kg + p.b3_kg + p.residu_kg), 0) as terpilah_kg
    from rt_on r
    left join pk p on p.rt_id = r.id and p.pickup_date > (select today from d) - 28
    group by r.id
  ),
  s as (select setor_days, setor_time, setor_note from public.settings limit 1)
  select jsonb_build_object(
    'today', d.today,
    'week_start', d.wk,
    'weeks', (
      select jsonb_agg(jsonb_build_object(
        'week', k.wk, 'organik', k.organik, 'anorganik', k.anorganik, 'b3', k.b3, 'residu', k.residu,
        'campur', k.campur, 'pickups', k.pickups,
        'households', coalesce(w.households, 0), 'households_sorted', coalesce(w.households_sorted, 0)
      ) order by k.wk)
      from week_kg k left join week_hh w on w.wk = k.wk
    ),
    'rts', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', r.id, 'rt', r.rt, 'rw', r.rw, 'kelurahan', r.kelurahan, 'kecamatan', r.kecamatan,
        'days', r.days, 'start_time', r.start_time, 'end_time', r.end_time, 'note', r.note,
        'pickups', st.pickups, 'sorted', st.sorted, 'terpilah_kg', st.terpilah_kg,
        'houses', coalesce((
          select jsonb_agg(hb.habit order by hb.pickup_order, hb.name, hb.id) from habit hb where hb.rt_id = r.id
        ), '[]'::jsonb)
      ) order by r.kelurahan, r.rw, r.rt)
      from rt_on r join rt_stat st on st.id = r.id
    ), '[]'::jsonb),
    'setor', (select jsonb_build_object('days', s.setor_days, 'time', s.setor_time, 'note', s.setor_note) from s)
  )
  from d;
$$;
revoke all on function public.gaslah_public() from public;
grant execute on function public.gaslah_public() to anon, authenticated;
