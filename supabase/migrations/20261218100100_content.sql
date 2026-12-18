-- Konten edukasi (SPEC §4.1): articles, guides, methods, quizzes, quiz_questions, challenges.
-- Publik membaca yang published; admin aktif membaca dan menulis semuanya.

-- Kode select. Label tampilan ada di labels.json; scripts/check-labels.mjs mencocokkan keduanya.
create domain public.category as text
  check (value in ('organik', 'anorganik', 'b3', 'residu', 'umum'));
create domain public.difficulty as text
  check (value in ('mudah', 'sedang', 'sulit'));

-- Slug dari judul jika kosong: huruf kecil, selain a-z0-9 jadi "-", maks 80 karakter,
-- akhiran -2, -3, ... jika sudah dipakai (sama dengan hook Go v5).
create or replace function public.set_slug()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  base text;
  candidate text;
  n int := 1;
  taken boolean;
begin
  if coalesce(new.slug, '') <> '' then
    return new;
  end if;
  base := trim(both '-' from regexp_replace(lower(new.title), '[^a-z0-9]+', '-', 'g'));
  if char_length(base) > 80 then
    base := rtrim(left(base, 80), '-');
  end if;
  if base = '' then
    base := 'item';
  end if;
  candidate := base;
  loop
    execute format('select exists (select 1 from %I.%I where slug = $1 and id <> $2)', tg_table_schema, tg_table_name)
      into taken
      using candidate, new.id;
    exit when not taken;
    n := n + 1;
    candidate := base || '-' || n;
  end loop;
  new.slug := candidate;
  return new;
end;
$$;

create table public.articles (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  slug text not null unique check (char_length(slug) <= 220),
  excerpt text not null default '' check (char_length(excerpt) <= 300),
  body text not null default '' check (octet_length(body) <= 1048576),
  cover text, -- path di bucket konten
  category public.category not null,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.guides (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  slug text not null unique check (char_length(slug) <= 220),
  summary text not null default '' check (char_length(summary) <= 300),
  cover text,
  category public.category not null,
  materials text[] not null default '{}',
  steps jsonb not null default '[]' check (jsonb_typeof(steps) = 'array' and octet_length(steps::text) <= 200000),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.methods (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  slug text not null unique check (char_length(slug) <= 220),
  summary text not null default '' check (char_length(summary) <= 300),
  cover text,
  category public.category not null,
  inputs text[] not null default '{}',
  outputs text[] not null default '{}',
  benefits text[] not null default '{}',
  difficulty public.difficulty,
  duration text not null default '' check (char_length(duration) <= 100),
  body text not null default '' check (octet_length(body) <= 1048576),
  guide_id uuid references public.guides (id) on delete set null,
  sort_order int not null default 0,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index methods_guide_id_idx on public.methods (guide_id);

create table public.quizzes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  slug text not null unique check (char_length(slug) <= 220),
  description text not null default '' check (char_length(description) <= 500),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.quiz_questions (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes (id) on delete cascade,
  sort_order int not null default 0,
  question text not null check (char_length(question) between 1 and 1000),
  options text[] not null check (cardinality(options) between 2 and 5),
  answer smallint not null check (answer >= 0 and answer < cardinality(options)),
  explanation text not null default '' check (char_length(explanation) <= 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index quiz_questions_quiz_id_idx on public.quiz_questions (quiz_id, sort_order);

create table public.challenges (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  slug text not null unique check (char_length(slug) <= 220),
  description text not null default '' check (char_length(description) <= 1000),
  duration_days int not null check (duration_days between 1 and 30),
  daily_tasks text[] not null default '{}',
  badge_name text not null default '' check (char_length(badge_name) <= 100),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Trigger, RLS, dan grant yang sama untuk tabel konten ber-slug.
do $$
declare
  t text;
begin
  foreach t in array array['articles', 'guides', 'methods', 'quizzes', 'challenges'] loop
    execute format('create trigger %1$s_slug before insert or update of slug on public.%1$I for each row execute function public.set_slug()', t);
    execute format('create trigger %1$s_updated_at before update on public.%1$I for each row execute function public.set_updated_at()', t);
    execute format('alter table public.%I enable row level security', t);
    execute format($p$create policy "konten: baca terbit atau admin" on public.%I for select to anon, authenticated using (published or (select public.app_role()) = 'admin')$p$, t);
    execute format($p$create policy "konten: admin tambah" on public.%I for insert to authenticated with check ((select public.app_role()) = 'admin')$p$, t);
    execute format($p$create policy "konten: admin ubah" on public.%I for update to authenticated using ((select public.app_role()) = 'admin') with check ((select public.app_role()) = 'admin')$p$, t);
    execute format($p$create policy "konten: admin hapus" on public.%I for delete to authenticated using ((select public.app_role()) = 'admin')$p$, t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select on public.%I to anon, authenticated', t);
    execute format('grant insert, update, delete on public.%I to authenticated', t);
  end loop;
end;
$$;

create trigger quiz_questions_updated_at
  before update on public.quiz_questions
  for each row execute function public.set_updated_at();

alter table public.quiz_questions enable row level security;

create policy "soal: baca jika kuis terbit atau admin"
  on public.quiz_questions for select
  to anon, authenticated
  using (
    (select public.app_role()) = 'admin'
    or exists (select 1 from public.quizzes q where q.id = quiz_id and q.published)
  );
create policy "soal: admin tambah"
  on public.quiz_questions for insert
  to authenticated
  with check ((select public.app_role()) = 'admin');
create policy "soal: admin ubah"
  on public.quiz_questions for update
  to authenticated
  using ((select public.app_role()) = 'admin')
  with check ((select public.app_role()) = 'admin');
create policy "soal: admin hapus"
  on public.quiz_questions for delete
  to authenticated
  using ((select public.app_role()) = 'admin');

revoke all on public.quiz_questions from anon, authenticated;
grant select on public.quiz_questions to anon, authenticated;
grant insert, update, delete on public.quiz_questions to authenticated;

-- Bucket gambar konten: publik baca (URL langsung), tulis hanya admin. Path: <tabel>/<id>/<file>.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('konten', 'konten', true, 2097152, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "konten: admin lihat daftar file"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'konten' and (select public.app_role()) = 'admin');
create policy "konten: admin unggah"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'konten' and (select public.app_role()) = 'admin');
create policy "konten: admin ganti"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'konten' and (select public.app_role()) = 'admin')
  with check (bucket_id = 'konten' and (select public.app_role()) = 'admin');
create policy "konten: admin hapus file"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'konten' and (select public.app_role()) = 'admin');
