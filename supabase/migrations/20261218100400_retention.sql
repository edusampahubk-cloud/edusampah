-- SB-8: retensi foto bukti. Edge Function cleanup-photos dipanggil pg_cron setiap hari 02.00 WIB.
-- URL project dan secret disimpan di Vault per environment (bukan di migrasi):
--   select vault.create_secret('https://<ref>.supabase.co', 'project_url');
--   select vault.create_secret('<CRON_SECRET yang sama dengan secret Edge Function>', 'cron_secret');
-- Selama dua secret itu belum ada, job tidak mengirim apa-apa.

create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;

-- Email admin aktif, untuk email peringatan. Hanya service_role (Edge Function).
create or replace function public.admin_emails()
returns setof text
language sql
stable
security definer
set search_path = ''
as $$
  select u.email::text
  from public.profiles p
  join auth.users u on u.id = p.id
  where p.role = 'admin' and p.status = 'aktif' and u.email is not null;
$$;
revoke all on function public.admin_emails() from public, anon, authenticated;
grant execute on function public.admin_emails() to service_role;

select cron.schedule(
  'gaslah-cleanup-photos',
  '0 19 * * *', -- 19.00 UTC = 02.00 WIB
  $job$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/cleanup-photos',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')
    ),
    body := '{}'::jsonb,
    timeout_milliseconds := 60000
  )
  where exists (select 1 from vault.decrypted_secrets where name = 'project_url')
    and exists (select 1 from vault.decrypted_secrets where name = 'cron_secret');
  $job$
);
