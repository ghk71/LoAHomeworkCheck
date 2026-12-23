-- Independent of recurring tasks. Season history and the current stage change in one row.
begin;
create table if not exists public.account_progress_records (
  id uuid primary key default pg_catalog.gen_random_uuid(),
  account_id uuid not null references public.accounts(id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 80),
  kind text not null check (kind in ('dispatch','frontier','custom')),
  stage int not null default 0,
  goal int not null default 100 check (goal between 1 and 99999),
  check (stage between 0 and goal),
  check (kind <> 'dispatch' or goal = 100),
  history jsonb not null default '[]'::jsonb check (jsonb_typeof(history)='array'),
  revision int not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists idx_account_progress_owner on public.account_progress_records(account_id,created_at,id);
grant select,insert,update,delete on public.account_progress_records to anon,authenticated;
notify pgrst,'reload schema';
commit;
