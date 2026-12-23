-- 기존 LoAHomeworkCheck DB용: 다중 개최 요일 + 계정 단계 기록. SQL Editor에서 전체 실행.
-- 아래 off를 on으로 바꾸면 기존 요일별 카오스게이트/필드보스도 백업 후 통합합니다.
begin;
set local loa.merge_events = 'off';
set local search_path = public, pg_temp;

-- 기존 일괄 저장 RPC가 없으면 변경 전에 중단합니다.
do $$
begin
  if to_regprocedure('public.create_task_bundle_atomic(boolean,jsonb,uuid[],uuid,uuid)') is null
     or to_regprocedure('public.save_task_settings_atomic(boolean,uuid,uuid,jsonb,jsonb)') is null then
    raise exception '기존 숙제 일괄 관리 SQL이 필요합니다. 20261008_task_batch_workflow.sql 및 20261021_task_uuid_search_path.sql 적용 여부를 확인하세요.';
  end if;
end;
$$;

-- 20261104_task_active_days.sql
alter table public.tasks add column if not exists active_days int[];
alter table public.expedition_tasks add column if not exists active_days int[];
do $$
declare tab text;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    if not exists(select 1 from pg_constraint where conrelid=('public.'||tab)::regclass and conname=tab||'_active_days_check') then
      execute format('alter table public.%I add constraint %I check (active_days is null or (reset_type=''daily'' and cardinality(active_days) between 1 and 7 and array_position(active_days,null) is null and active_days <@ array[0,1,2,3,4,5,6]))',tab,tab||'_active_days_check');
    end if;
  end loop;
end;
$$;
create or replace function task_shared_config(p_row jsonb)
returns jsonb language sql immutable as $$
  select coalesce(jsonb_object_agg(key,value), '{}'::jsonb) from jsonb_each(p_row)
  where key = any(array['name','icon_url','reset_type','reset_day','activate_day','active_days',
    'count_max','count_daily_limit','rest_enabled','rest_max','rest_charge',
    'rest_consume','rest_threshold','rest_daily_limit']);
$$;

-- 20261223_account_progress_records.sql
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

-- 선택: 20261104_merge_account_event_tasks_optional.sql
-- 단순 체크형 계정 숙제(예: 카오스게이트 (목))만 처리. 남은 항목은 삭제하지 않고 일시중지.
do $$
declare
  family record;
  keeper uuid;
  completion timestamptz;
  boundary timestamptz := (date_trunc('day',now() at time zone 'Asia/Seoul' - interval '6 hours') + interval '6 hours') at time zone 'Asia/Seoul';
  converted int := 0;
  paused int := 0;
begin
  if not current_setting('loa.merge_events')::boolean then return; end if;
  lock table public.expedition_tasks in share row exclusive mode;
  create table if not exists public.account_event_task_backup_20261104 (
    task_id uuid primary key,
    original_row jsonb not null,
    backed_up_at timestamptz not null default now()
  );
  revoke all on public.account_event_task_backup_20261104 from public, anon, authenticated;

  for family in
    select t.account_id,
      case when t.name ~ '^카오스' then '카오스게이트' else '필드보스' end as label,
      array_agg(t.id order by t.sort_order nulls last,t.created_at,t.id) as ids
    from public.expedition_tasks t
    where t.account_id is not null and t.parent_id is null
      and not coalesce(t.is_paused,false) and not coalesce(t.rest_enabled,false)
      and t.count_max is null and t.active_days is null
      and t.reset_type in ('daily','weekly')
      and t.name ~ '^(카오스[[:space:]]*게이트|필드[[:space:]]*보스)[[:space:]]*\([월화수목금토일](요일)?\)$'
      and not exists(select 1 from public.expedition_tasks child where child.parent_id=t.id)
      and not exists(select 1 from public.account_event_task_backup_20261104 backup where backup.task_id=t.id)
      and not exists(
        select 1 from public.expedition_tasks other
        where other.account_id=t.account_id and other.active_days is not null
          and regexp_replace(other.name,'[[:space:]]','','g')=case when t.name ~ '^카오스' then '카오스게이트' else '필드보스' end
      )
    group by t.account_id,case when t.name ~ '^카오스' then '카오스게이트' else '필드보스' end
  loop
    keeper:=family.ids[1];
    insert into public.account_event_task_backup_20261104(task_id,original_row)
      select id,to_jsonb(t) from public.expedition_tasks t where id=any(family.ids)
      on conflict do nothing;
    select max(last_completed_at) into completion from public.expedition_tasks
      where id=any(family.ids) and is_completed and last_completed_at>=boundary and last_completed_at<=now();
    update public.expedition_tasks
      set name=family.label,reset_type='daily',activate_day=null,
        active_days=case when family.label='카오스게이트' then array[1,4,6,0] else array[2,5,0] end,
        is_completed=completion is not null,last_completed_at=completion,
        count_current=0
      where id=keeper;
    update public.expedition_tasks set is_paused=true
      where id=any(family.ids) and id<>keeper;
    converted := converted + 1;
    paused := paused + cardinality(family.ids) - 1;
  end loop;
  perform set_config('loa.converted',converted::text,true);
  perform set_config('loa.paused',paused::text,true);
end;
$$;

notify pgrst,'reload schema';
select '적용 완료' as status,
       current_setting('loa.merge_events')::boolean as merge_enabled,
       coalesce(nullif(current_setting('loa.converted',true),''),'0')::int as converted_tasks,
       coalesce(nullif(current_setting('loa.paused',true),''),'0')::int as paused_tasks;
commit;
