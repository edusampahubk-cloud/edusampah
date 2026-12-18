-- Fondasi: helper umum, profil user, dan app_role() yang dipakai semua policy (SPEC §4.2, §4.5).

-- updated_at otomatis.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Satu baris per user Auth. Kolom Gaslah (rt_id, pickup_order, pickup_eta) ditambah di migrasi Gaslah.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role text not null default 'warga' check (role in ('admin', 'petugas', 'warga')),
  status text not null default 'menunggu' check (status in ('menunggu', 'aktif', 'ditolak', 'nonaktif')),
  name text not null default '' check (char_length(name) <= 100),
  phone text check (phone ~ '^62[0-9]{8,13}$'),
  address text check (char_length(address) <= 300),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Peran user yang sedang login, hanya jika statusnya aktif; selain itu null.
-- security definer agar bisa membaca profiles tanpa terhalang RLS profiles sendiri.
-- Dibaca ulang di setiap query, jadi menonaktifkan user langsung memutus akses walau token masih berlaku.
create or replace function public.app_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select p.role
  from public.profiles p
  where p.id = (select auth.uid())
    and p.status = 'aktif';
$$;

revoke all on function public.app_role() from public;
grant execute on function public.app_role() to anon, authenticated;

alter table public.profiles enable row level security;

-- Baca: diri sendiri (status apa pun, agar halaman "menunggu verifikasi" bisa tampil) atau admin.
-- Aturan petugas dan tulis ditambah di migrasi akun dan Gaslah.
create policy "profil: baca diri sendiri atau admin"
  on public.profiles for select
  to authenticated
  using (id = (select auth.uid()) or (select public.app_role()) = 'admin');

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
