alter table public.stories
  add column if not exists deleted_at timestamptz;

create index if not exists stories_deleted_at_idx
  on public.stories (deleted_at)
  where deleted_at is not null;

create extension if not exists pg_cron with schema pg_catalog;

grant usage on schema cron to postgres;
grant all privileges on all tables in schema cron to postgres;

select cron.schedule(
  'story-trash-purge',
  '0 * * * *',
  $job$
    delete from public.stories
    where deleted_at is not null
      and deleted_at <= now() - interval '30 days';
  $job$
);
