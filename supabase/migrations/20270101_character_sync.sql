-- Only the scheduled worker may replace the last automatic update report.
begin;
create table if not exists public.character_sync_status (
  id boolean primary key default true check (id),
  run_id uuid,
  started_at timestamptz,
  finished_at timestamptz,
  running boolean not null default false,
  report jsonb
);
insert into public.character_sync_status(id) values(true) on conflict do nothing;
alter table public.character_sync_status enable row level security;
revoke all on public.character_sync_status from public,anon,authenticated;
grant select on public.character_sync_status to anon,authenticated;
grant select,update on public.character_sync_status to service_role;
drop policy if exists read_character_sync_status on public.character_sync_status;
create policy read_character_sync_status on public.character_sync_status
  for select to anon,authenticated using (true);
notify pgrst,'reload schema';
commit;
