-- ============================================================
-- 로스트아크 숙제 트래커 전체 SQL (중복 실행 안전)
-- Supabase SQL Editor에서 전체 복사 후 실행하세요
-- ============================================================

create extension if not exists "uuid-ossp";

-- 계정
create table if not exists accounts(
  id uuid default uuid_generate_v4() primary key,
  name text not null,
  sort_order int default 0,
  hide_from_filters boolean default false,
  created_at timestamptz default now()
);

-- 캐릭터
create table if not exists characters(
  id uuid default uuid_generate_v4() primary key,
  account_id uuid references accounts(id) on delete cascade,
  name text not null,
  class_name text default '',
  short_name text,
  item_level numeric default 0,
  combat_power numeric default 0,
  azena_blessing boolean default false,
  show_raid_tasks boolean default true,
  show_currencies boolean default true,
  show_custom_notes boolean default true,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 일반 숙제
create table if not exists tasks(
  id uuid default uuid_generate_v4() primary key,
  character_id uuid references characters(id) on delete cascade,
  parent_id uuid references tasks(id) on delete cascade,
  name text not null,
  reset_type text default 'weekly',
  reset_day int default 3,
  activate_day int default null,   -- ★ 활성화 요일 (0=일~6=토), null=항상 활성
  is_paused boolean default false,
  is_completed boolean default false,
  last_completed_at timestamptz,
  count_current int default 0,
  count_max int default null,
  count_daily_current int default 0,
  count_daily_limit int default null,
  count_daily_last_reset_at timestamptz,
  rest_enabled boolean default false,
  rest_current int default 0,
  rest_max int default 200,
  rest_charge int default 20,
  rest_consume int default 40,
  rest_threshold int default 40,
  rest_daily_limit int default 1,
  rest_last_processed_at timestamptz,
  rest_consumed_current_cycle int default 0,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 원정대 숙제
create table if not exists expedition_tasks(
  id uuid default uuid_generate_v4() primary key,
  account_id uuid references accounts(id) on delete cascade,
  parent_id uuid references expedition_tasks(id) on delete cascade,
  name text not null,
  reset_type text default 'weekly',
  reset_day int default 3,
  activate_day int default null,
  is_paused boolean default false,
  is_completed boolean default false,
  last_completed_at timestamptz,
  count_current int default 0,
  count_max int default null,
  count_daily_current int default 0,
  count_daily_limit int default null,
  count_daily_last_reset_at timestamptz,
  rest_enabled boolean default false,
  rest_current int default 0,
  rest_max int default 200,
  rest_charge int default 20,
  rest_consume int default 40,
  rest_threshold int default 40,
  rest_daily_limit int default 1,
  rest_last_processed_at timestamptz,
  rest_consumed_current_cycle int default 0,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- One-time checklist tasks for index.html right-side panels.
create table if not exists one_time_tasks(
  id uuid default uuid_generate_v4() primary key,
  owner_type text not null check (owner_type in ('character','account')),
  owner_id uuid not null,
  name text not null,
  is_completed boolean default false,
  completed_at timestamptz,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 레이드 숙제 (index.html 용 — 캐릭터별 체크리스트)
create table if not exists raid_tasks(
  id uuid default uuid_generate_v4() primary key,
  character_id uuid references characters(id) on delete cascade,
  name text not null,
  difficulty text default '',
  short_name text,
  entry_level numeric default 0,
  clear_gold numeric default 0,
  bound_gold numeric default 0,
  is_completed boolean default false,
  last_completed_at timestamptz,
  reset_day int default 3,
  temp_week_start_date text,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 재화
create table if not exists currencies(
  id uuid default uuid_generate_v4() primary key,
  character_id uuid references characters(id) on delete cascade,
  name text not null,
  amount bigint default 0,
  icon text default '💰',
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 커스텀 팝업
create table if not exists custom_popups(
  id uuid default uuid_generate_v4() primary key,
  character_id uuid references characters(id) on delete cascade,
  title text not null,
  icon text default '📋',
  content jsonb default '[]'::jsonb,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 코어정수 (core.html 용)
create table if not exists character_cores(
  id uuid default uuid_generate_v4() primary key,
  character_id uuid references characters(id) on delete cascade unique,
  cores jsonb default '{}'::jsonb,   -- { "order_sun_1": { "grade": "ancient", "priority": true }, ... }
  updated_at timestamptz default now()
);

-- 레이드 프리셋 (레이드 정보 마스터)
create table if not exists raid_presets(
  id uuid default uuid_generate_v4() primary key,
  name text not null,
  difficulty text default '',
  entry_level numeric default 0,
  clear_gold numeric default 0,
  bound_gold numeric default 0,
  sort_order int default 0,
  hidden boolean default false,
  created_at timestamptz default now()
);

-- 레이드 그룹 표시 설정
create table if not exists raid_group_settings(
  name text primary key,
  icon_url text,
  color text default '#4caf50',
  hidden boolean default false,
  sort_order int default 0,
  updated_at timestamptz default now()
);

-- 레이드 파티 (raid_presets에 종속)
create table if not exists raid_parties(
  id uuid default uuid_generate_v4() primary key,
  preset_id uuid references raid_presets(id) on delete cascade,
  name text default '파티',
  party_size int default 4,
  is_temporary boolean default false,
  temp_week_start_date text,
  temp_task_changes jsonb default '{"added":{},"removed":{}}'::jsonb,
  sort_order int default 0,
  created_at timestamptz default now()
);

-- 파티 멤버
create table if not exists raid_party_members(
  id uuid default uuid_generate_v4() primary key,
  party_id uuid references raid_parties(id) on delete cascade,
  character_id uuid references characters(id) on delete set null,
  slot_index int not null,
  created_at timestamptz default now()
);

-- 레이드 일정
create table if not exists raid_schedules(
  id uuid default uuid_generate_v4() primary key,
  party_id uuid references raid_parties(id) on delete cascade,
  day_of_week int not null,
  time_str text default '',
  is_fixed boolean default false,
  week_start_date text,
  created_at timestamptz default now()
);

-- 주차별 일정 오버라이드 (임시 파티 변경 + 완료 여부)
create table if not exists raid_schedule_overrides(
  id uuid default uuid_generate_v4() primary key,
  schedule_id uuid references raid_schedules(id) on delete cascade,
  week_start_date text not null,
  slot_overrides jsonb default '{}'::jsonb,
  schedule_overrides jsonb default '{}'::jsonb,
  is_completed boolean default false,
  completed_at timestamptz,
  created_at timestamptz default now(),
  unique(schedule_id, week_start_date)
);

-- 주차별 공지
create table if not exists raid_notices(
  id uuid default uuid_generate_v4() primary key,
  week_start_date text not null unique,
  content text default '',
  updated_at timestamptz default now()
);

-- 주차별 공지 댓글
create table if not exists raid_notice_comments(
  id uuid default uuid_generate_v4() primary key,
  week_start_date text not null,
  author_name text default '익명',
  content text not null,
  created_at timestamptz default now()
);

-- 파티 생성 작업안
create table if not exists party_generation_drafts(
  id uuid default uuid_generate_v4() primary key,
  name text default '기본 파티 생성안',
  data jsonb default '{}'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 짧은 공유 링크
create table if not exists share_links(
  token text primary key,
  payload jsonb not null,
  created_at timestamptz default now(),
  expires_at timestamptz not null default (now() + interval '30 days'),
  revoked_at timestamptz
);

-- Discord Webhook 전송 메시지 삭제 예약
create table if not exists discord_sent_messages(
  id uuid default uuid_generate_v4() primary key,
  kind text not null,
  week_start_date text,
  webhook_env text not null,
  message_id text not null,
  delete_after timestamptz not null,
  deleted_at timestamptz,
  delete_attempts int default 0,
  last_error text,
  content_preview text,
  created_at timestamptz default now()
);

alter table accounts          disable row level security;
alter table characters        disable row level security;
alter table tasks             disable row level security;
alter table expedition_tasks  disable row level security;
alter table one_time_tasks    disable row level security;
alter table raid_tasks        disable row level security;
alter table currencies        disable row level security;
alter table custom_popups     disable row level security;
alter table character_cores   disable row level security;
alter table raid_presets      disable row level security;
alter table raid_group_settings disable row level security;
alter table raid_parties      disable row level security;
alter table raid_party_members disable row level security;
alter table raid_schedules    disable row level security;
alter table raid_schedule_overrides disable row level security;
alter table raid_notices      disable row level security;
alter table raid_notice_comments disable row level security;
alter table party_generation_drafts disable row level security;
alter table discord_sent_messages disable row level security;

-- ★ 기존 설치 업데이트용 (이미 있는 DB에서 실행 시)
alter table accounts         add column if not exists sort_order int default 0;
alter table accounts         add column if not exists hide_from_filters boolean default false;
alter table tasks            add column if not exists count_current int default 0;
alter table tasks            add column if not exists is_paused boolean default false;
alter table tasks            add column if not exists count_max int default null;
alter table tasks            add column if not exists count_daily_current int default 0;
alter table tasks            add column if not exists count_daily_limit int default null;
alter table tasks            add column if not exists count_daily_last_reset_at timestamptz;
alter table tasks            add column if not exists parent_id uuid references tasks(id) on delete cascade;
alter table tasks            add column if not exists activate_day int default null;
alter table tasks            add column if not exists clone_group_id uuid;
alter table tasks            add column if not exists rest_enabled boolean default false;
alter table tasks            add column if not exists rest_current int default 0;
alter table tasks            add column if not exists rest_max int default 200;
alter table tasks            add column if not exists rest_charge int default 20;
alter table tasks            add column if not exists rest_consume int default 40;
alter table tasks            add column if not exists rest_threshold int default 40;
alter table tasks            add column if not exists rest_daily_limit int default 1;
alter table tasks            add column if not exists rest_last_processed_at timestamptz;
alter table tasks            add column if not exists rest_consumed_current_cycle int default 0;
alter table expedition_tasks add column if not exists parent_id uuid references expedition_tasks(id) on delete cascade;
alter table expedition_tasks add column if not exists is_paused boolean default false;
alter table expedition_tasks add column if not exists count_current int default 0;
alter table expedition_tasks add column if not exists count_max int default null;
alter table expedition_tasks add column if not exists count_daily_current int default 0;
alter table expedition_tasks add column if not exists count_daily_limit int default null;
alter table expedition_tasks add column if not exists count_daily_last_reset_at timestamptz;
alter table expedition_tasks add column if not exists activate_day int default null;
alter table expedition_tasks add column if not exists clone_group_id uuid;
alter table expedition_tasks add column if not exists rest_enabled boolean default false;
alter table expedition_tasks add column if not exists rest_current int default 0;
alter table expedition_tasks add column if not exists rest_max int default 200;
alter table expedition_tasks add column if not exists rest_charge int default 20;
alter table expedition_tasks add column if not exists rest_consume int default 40;
alter table expedition_tasks add column if not exists rest_threshold int default 40;
alter table expedition_tasks add column if not exists rest_daily_limit int default 1;
alter table expedition_tasks add column if not exists rest_last_processed_at timestamptz;
alter table expedition_tasks add column if not exists rest_consumed_current_cycle int default 0;
-- raid_parties 기존 설치 업데이트
create table if not exists one_time_tasks(
  id uuid default uuid_generate_v4() primary key,
  owner_type text not null check (owner_type in ('character','account')),
  owner_id uuid not null,
  name text not null,
  is_completed boolean default false,
  completed_at timestamptz,
  sort_order int default 0,
  created_at timestamptz default now()
);
alter table one_time_tasks add column if not exists owner_type text default 'character';
alter table one_time_tasks add column if not exists owner_id uuid;
alter table one_time_tasks add column if not exists name text;
alter table one_time_tasks add column if not exists is_completed boolean default false;
alter table one_time_tasks add column if not exists completed_at timestamptz;
alter table one_time_tasks add column if not exists sort_order int default 0;
alter table one_time_tasks disable row level security;

-- polymorphic owner_id는 FK를 직접 걸 수 없으므로 소유자 삭제 트리거로 정리
create or replace function cleanup_character_one_time_tasks()
returns trigger
language plpgsql
as $$
begin
  delete from one_time_tasks where owner_type = 'character' and owner_id = old.id;
  return old;
end;
$$;

drop trigger if exists trg_cleanup_character_one_time_tasks on characters;
create trigger trg_cleanup_character_one_time_tasks
after delete on characters
for each row execute function cleanup_character_one_time_tasks();

create or replace function cleanup_account_one_time_tasks()
returns trigger
language plpgsql
as $$
begin
  delete from one_time_tasks where owner_type = 'account' and owner_id = old.id;
  return old;
end;
$$;

drop trigger if exists trg_cleanup_account_one_time_tasks on accounts;
create trigger trg_cleanup_account_one_time_tasks
after delete on accounts
for each row execute function cleanup_account_one_time_tasks();

-- 이미 남아 있는 orphan 데이터도 전체 schema 적용 시 한 번 정리
delete from one_time_tasks t
where t.owner_type = 'character'
  and not exists (select 1 from characters c where c.id = t.owner_id);
delete from one_time_tasks t
where t.owner_type = 'account'
  and not exists (select 1 from accounts a where a.id = t.owner_id);

alter table raid_tasks       add column if not exists temp_week_start_date text;
alter table raid_parties     add column if not exists preset_id uuid references raid_presets(id) on delete cascade;
alter table raid_parties     add column if not exists is_temporary boolean default false;
alter table raid_parties     add column if not exists temp_week_start_date text;
alter table raid_parties     add column if not exists temp_task_changes jsonb default '{"added":{},"removed":{}}'::jsonb;
alter table raid_schedules   add column if not exists week_start_date text;
alter table raid_group_settings add column if not exists sort_order int default 0;

-- 비고정 일정은 생성 시각이 아니라 명시적인 게임 주차에 귀속한다.
with schedule_weeks as (
  select id,
    ((created_at at time zone 'Asia/Seoul' - interval '6 hours')::date
      - mod(extract(dow from (created_at at time zone 'Asia/Seoul' - interval '6 hours')::date)::int - 3 + 7, 7)) as week_date
  from raid_schedules
  where not coalesce(is_fixed, false) and week_start_date is null
)
update raid_schedules s
set week_start_date = to_char(w.week_date, 'YYYY-MM-DD')
from schedule_weeks w
where s.id = w.id;
-- raid_schedule_overrides 기존 설치 업데이트
alter table raid_schedule_overrides add column if not exists is_completed boolean default false;
alter table raid_schedule_overrides add column if not exists completed_at timestamptz;
alter table raid_schedule_overrides add column if not exists schedule_overrides jsonb default '{}';
-- raid_tasks에 preset 연동 컬럼 추가
alter table raid_tasks add column if not exists preset_id uuid references raid_presets(id) on delete set null;
-- 더보기 골드 컬럼 추가
alter table raid_tasks    add column if not exists bonus_gold numeric default 0;
alter table raid_presets  add column if not exists bonus_gold numeric default 0;
-- 일정 순서 정렬용
alter table raid_schedules add column if not exists sort_order int default 0;

-- ★ 신규 기능 업데이트 (현재 HTML 코드 호환)
-- 부계정
alter table accounts add column if not exists parent_account_id uuid references accounts(id) on delete set null;

-- 레이드/파티 색상
alter table raid_presets add column if not exists color text;
alter table raid_parties add column if not exists color text;

-- 레이드 숙제 골드 수령 여부 (초기화 안됨, 영구 설정)
alter table raid_tasks add column if not exists receive_gold boolean default true;
alter table raid_tasks add column if not exists receive_bound boolean default true;
alter table raid_tasks add column if not exists receive_bonus boolean default true;

-- 이미지 아이콘 URL
alter table characters add column if not exists icon_url text;
alter table characters add column if not exists short_name text;
alter table characters add column if not exists combat_power numeric default 0;
alter table characters add column if not exists azena_blessing boolean default false;
alter table characters add column if not exists show_raid_tasks boolean default true;
alter table characters add column if not exists show_currencies boolean default true;
alter table characters add column if not exists show_custom_notes boolean default true;
alter table characters add column if not exists skill_settings jsonb not null default '[]'::jsonb;
alter table raid_presets add column if not exists icon_url text;
alter table raid_presets add column if not exists short_name text;
alter table raid_presets add column if not exists hidden boolean default false;
alter table expedition_tasks add column if not exists icon_url text;
alter table tasks add column if not exists icon_url text;
alter table currencies add column if not exists icon_url text;

-- 레이드 그룹 표시 설정
create table if not exists raid_group_settings(
  name text primary key,
  icon_url text,
  color text default '#4caf50',
  hidden boolean default false,
  sort_order int default 0,
  updated_at timestamptz default now()
);
alter table raid_group_settings disable row level security;
alter table raid_group_settings add column if not exists hidden boolean default false;
alter table raid_group_settings add column if not exists sort_order int default 0;

-- 재화 마지막 수정일
alter table currencies add column if not exists updated_at timestamptz;

-- 임시 파티 변경사항 추적 (주 초기화 시 복원용)
alter table raid_schedule_overrides add column if not exists temp_changes jsonb default '{}';

-- 파티 생성 작업안
create table if not exists party_generation_drafts(
  id uuid default uuid_generate_v4() primary key,
  name text default '기본 파티 생성안',
  data jsonb default '{}'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table party_generation_drafts disable row level security;

-- Discord Webhook 전송 메시지 삭제 예약
create table if not exists discord_sent_messages(
  id uuid default uuid_generate_v4() primary key,
  kind text not null,
  week_start_date text,
  webhook_env text not null,
  message_id text not null,
  delete_after timestamptz not null,
  deleted_at timestamptz,
  delete_attempts int default 0,
  last_error text,
  content_preview text,
  created_at timestamptz default now()
);
alter table discord_sent_messages add column if not exists week_start_date text;
alter table discord_sent_messages disable row level security;

-- 공유 링크 만료 및 철회
alter table share_links add column if not exists expires_at timestamptz;
alter table share_links add column if not exists revoked_at timestamptz;
update share_links
set expires_at = coalesce(expires_at, created_at + interval '30 days', now() + interval '30 days')
where expires_at is null;
alter table share_links alter column expires_at set default (now() + interval '30 days');
alter table share_links alter column expires_at set not null;

-- 숙제 일시중지/재활성화의 관련 행들을 한 트랜잭션으로 저장
create or replace function apply_task_pause_atomic(
  p_is_expedition boolean,
  p_changes jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_change jsonb;
  v_update jsonb;
  v_id uuid;
  v_count int := 0;
  v_changed_ids uuid[] := '{}'::uuid[];
  v_parent_ids uuid[] := '{}'::uuid[];
  v_parent_id uuid;
  v_parent_done boolean;
  v_parent_completed_at timestamptz;
  v_parent_rows jsonb := '[]'::jsonb;
begin
  if jsonb_typeof(coalesce(p_changes, '[]'::jsonb)) <> 'array' then
    raise exception 'p_changes must be a JSON array';
  end if;

  for v_change in select value from jsonb_array_elements(coalesce(p_changes, '[]'::jsonb))
  loop
    v_id := nullif(v_change->>'id', '')::uuid;
    v_update := coalesce(v_change->'update', '{}'::jsonb);
    if v_id is null then raise exception 'task id is required'; end if;

    if p_is_expedition then
      update expedition_tasks set
        is_paused = case when v_update ? 'is_paused' then (v_update->>'is_paused')::boolean else is_paused end,
        rest_current = case when v_update ? 'rest_current' then (v_update->>'rest_current')::int else rest_current end,
        rest_last_processed_at = case when v_update ? 'rest_last_processed_at' then nullif(v_update->>'rest_last_processed_at', '')::timestamptz else rest_last_processed_at end,
        count_daily_current = case when v_update ? 'count_daily_current' then (v_update->>'count_daily_current')::int else count_daily_current end,
        count_daily_last_reset_at = case when v_update ? 'count_daily_last_reset_at' then nullif(v_update->>'count_daily_last_reset_at', '')::timestamptz else count_daily_last_reset_at end,
        is_completed = case when v_update ? 'is_completed' then (v_update->>'is_completed')::boolean else is_completed end,
        last_completed_at = case when v_update ? 'last_completed_at' then nullif(v_update->>'last_completed_at', '')::timestamptz else last_completed_at end,
        count_current = case when v_update ? 'count_current' then (v_update->>'count_current')::int else count_current end,
        rest_consumed_current_cycle = case when v_update ? 'rest_consumed_current_cycle' then (v_update->>'rest_consumed_current_cycle')::int else rest_consumed_current_cycle end
      where id = v_id;
    else
      update tasks set
        is_paused = case when v_update ? 'is_paused' then (v_update->>'is_paused')::boolean else is_paused end,
        rest_current = case when v_update ? 'rest_current' then (v_update->>'rest_current')::int else rest_current end,
        rest_last_processed_at = case when v_update ? 'rest_last_processed_at' then nullif(v_update->>'rest_last_processed_at', '')::timestamptz else rest_last_processed_at end,
        count_daily_current = case when v_update ? 'count_daily_current' then (v_update->>'count_daily_current')::int else count_daily_current end,
        count_daily_last_reset_at = case when v_update ? 'count_daily_last_reset_at' then nullif(v_update->>'count_daily_last_reset_at', '')::timestamptz else count_daily_last_reset_at end,
        is_completed = case when v_update ? 'is_completed' then (v_update->>'is_completed')::boolean else is_completed end,
        last_completed_at = case when v_update ? 'last_completed_at' then nullif(v_update->>'last_completed_at', '')::timestamptz else last_completed_at end,
        count_current = case when v_update ? 'count_current' then (v_update->>'count_current')::int else count_current end,
        rest_consumed_current_cycle = case when v_update ? 'rest_consumed_current_cycle' then (v_update->>'rest_consumed_current_cycle')::int else rest_consumed_current_cycle end
      where id = v_id;
    end if;

    if not found then raise exception 'task not found: %', v_id; end if;
    v_changed_ids := array_append(v_changed_ids, v_id);
    v_count := v_count + 1;
  end loop;

  if cardinality(v_changed_ids) > 0 then
    if p_is_expedition then
      with recursive seed(id, depth) as (
        select task.id, 0
        from expedition_tasks task
        where task.id = any(v_changed_ids)
          and exists(select 1 from expedition_tasks child where child.parent_id = task.id)
        union
        select task.parent_id, 1
        from expedition_tasks task
        where task.id = any(v_changed_ids) and task.parent_id is not null
      ), affected(id, depth) as (
        select id, depth from seed
        union all
        select task.parent_id, affected.depth + 1
        from affected
        join expedition_tasks task on task.id = affected.id
        where task.parent_id is not null
      )
      select coalesce(array_agg(id order by depth, id), '{}'::uuid[])
      into v_parent_ids
      from (
        select id, min(depth) as depth
        from affected
        where id is not null
        group by id
      ) ordered_parents;

      if cardinality(v_parent_ids) > 0 then
        perform 1
        from expedition_tasks
        where id = any(v_parent_ids)
        order by id
        for update;

        foreach v_parent_id in array v_parent_ids
        loop
          select count(*) > 0 and coalesce(bool_and(coalesce(is_completed, false)), false)
          into v_parent_done
          from expedition_tasks
          where parent_id = v_parent_id and not coalesce(is_paused, false);

          update expedition_tasks
          set is_completed = v_parent_done,
              last_completed_at = case
                when v_parent_done then case
                  when is_completed and last_completed_at is not null then last_completed_at
                  else now()
                end
                else null
              end
          where id = v_parent_id
          returning last_completed_at into v_parent_completed_at;

          if found then
            v_parent_rows := v_parent_rows || jsonb_build_array(jsonb_build_object(
              'id', v_parent_id,
              'is_completed', v_parent_done,
              'last_completed_at', v_parent_completed_at
            ));
          end if;
        end loop;
      end if;
    else
      with recursive seed(id, depth) as (
        select task.id, 0
        from tasks task
        where task.id = any(v_changed_ids)
          and exists(select 1 from tasks child where child.parent_id = task.id)
        union
        select task.parent_id, 1
        from tasks task
        where task.id = any(v_changed_ids) and task.parent_id is not null
      ), affected(id, depth) as (
        select id, depth from seed
        union all
        select task.parent_id, affected.depth + 1
        from affected
        join tasks task on task.id = affected.id
        where task.parent_id is not null
      )
      select coalesce(array_agg(id order by depth, id), '{}'::uuid[])
      into v_parent_ids
      from (
        select id, min(depth) as depth
        from affected
        where id is not null
        group by id
      ) ordered_parents;

      if cardinality(v_parent_ids) > 0 then
        perform 1
        from tasks
        where id = any(v_parent_ids)
        order by id
        for update;

        foreach v_parent_id in array v_parent_ids
        loop
          select count(*) > 0 and coalesce(bool_and(coalesce(is_completed, false)), false)
          into v_parent_done
          from tasks
          where parent_id = v_parent_id and not coalesce(is_paused, false);

          update tasks
          set is_completed = v_parent_done,
              last_completed_at = case
                when v_parent_done then case
                  when is_completed and last_completed_at is not null then last_completed_at
                  else now()
                end
                else null
              end
          where id = v_parent_id
          returning last_completed_at into v_parent_completed_at;

          if found then
            v_parent_rows := v_parent_rows || jsonb_build_array(jsonb_build_object(
              'id', v_parent_id,
              'is_completed', v_parent_done,
              'last_completed_at', v_parent_completed_at
            ));
          end if;
        end loop;
      end if;
    end if;
  end if;

  return jsonb_build_object('updated', v_count, 'parents', v_parent_rows);
end;
$$;

-- Run after 20261001_task_group_settings.sql. All DDL/backfill is transactional.
begin;

create table if not exists task_batch_requests (
  id uuid primary key,
  payload jsonb not null,
  result jsonb,
  created_at timestamptz not null default now()
);
create table if not exists task_lineage_backup_20261008 (
  table_name text not null,
  task_id uuid not null,
  original_row jsonb not null,
  primary key(table_name, task_id)
);

create or replace function task_shared_config(p_row jsonb)
returns jsonb language sql immutable as $$
  select coalesce(jsonb_object_agg(key,value), '{}'::jsonb) from jsonb_each(p_row)
  where key = any(array['name','icon_url','reset_type','reset_day','activate_day',
    'count_max','count_daily_limit','rest_enabled','rest_max','rest_charge',
    'rest_consume','rest_threshold','rest_daily_limit']);
$$;

-- Preserve every original row before assigning identities. Never merge root tasks by name.
do $$
declare tab text; item record; group_id uuid; signature jsonb; duplicate_owner boolean;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    execute format('lock table %I in share row exclusive mode',tab);
    execute format('insert into task_lineage_backup_20261008 select %L,id,to_jsonb(t) from %I t on conflict do nothing',tab,tab);
    execute format('update %I set clone_group_id=pg_catalog.gen_random_uuid() where parent_id is null and clone_group_id is null',tab);
    -- Only unambiguous children under an already-linked parent family can share an identity.
    loop
      execute format('select t.id, t.parent_id, p.clone_group_id as parent_group, to_jsonb(t) as doc from %I t join %I p on p.id=t.parent_id where t.clone_group_id is null and p.clone_group_id is not null order by t.created_at,t.id limit 1',tab,tab) into item;
      exit when item.id is null;
      signature := task_shared_config(item.doc);
      execute format('select exists(select 1 from %I t join %I p on p.id=t.parent_id where p.clone_group_id=$1 and task_shared_config(to_jsonb(t))=$2 group by t.%I having count(*)>1)',tab,tab,case when tab='tasks' then 'character_id' else 'account_id' end)
        into duplicate_owner using item.parent_group,signature;
      group_id := pg_catalog.gen_random_uuid();
      if duplicate_owner then
        execute format('update %I set clone_group_id=$1 where id=$2',tab) using group_id,item.id;
      else
        -- Existing explicit child identities are authoritative; do not merge into them by name.
        execute format('update %I t set clone_group_id=$1 from %I p where p.id=t.parent_id and p.clone_group_id=$2 and t.clone_group_id is null and task_shared_config(to_jsonb(t))=$3',tab,tab)
          using group_id,item.parent_group,signature;
      end if;
    end loop;
    execute format('update %I set clone_group_id=pg_catalog.gen_random_uuid() where clone_group_id is null',tab);
  end loop;
end;
$$;

create or replace function task_insert_node(p_is_expedition boolean,p_owner uuid,p_parent uuid,p_group uuid,p_settings jsonb)
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare
  tab text := case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  owner_col text := case when p_is_expedition then 'account_id' else 'character_id' end;
  doc jsonb; result jsonb; cols text; vals text; next_sort int;
begin
  if p_owner is null then raise exception 'owner required'; end if;
  if coalesce(length(btrim(p_settings->>'name')),0)=0 then raise exception 'task name is required'; end if;
  if coalesce(p_settings->>'reset_type','') not in ('daily','weekly','monthly') then raise exception 'invalid reset type'; end if;
  if p_parent is not null then
    execute format('select to_jsonb(t) from %I t where id=$1 and %I=$2',tab,owner_col) into doc using p_parent,p_owner;
    if doc is null then raise exception 'parent must belong to the same owner'; end if;
  end if;
  execute format('select coalesce(max(sort_order),-1)+1 from %I where %I=$1 and parent_id is not distinct from $2',tab,owner_col) into next_sort using p_owner,p_parent;
  doc := task_shared_config(p_settings) || jsonb_build_object(
    'id',pg_catalog.gen_random_uuid(),owner_col,p_owner,'parent_id',p_parent,'clone_group_id',p_group,'sort_order',next_sort,
    'is_completed',false,'last_completed_at',null,'is_paused',false,'count_current',0,
    'count_daily_current',0,'count_daily_last_reset_at',now(),'rest_consumed_current_cycle',0,
    'rest_current',greatest(0,least(coalesce((p_settings->>'rest_current')::int,0),coalesce((p_settings->>'rest_max')::int,200))),
    'rest_last_processed_at',now());
  select string_agg(format('%I',key),',' order by key),string_agg(format('(jsonb_populate_record(null::%I,$1)).%I',tab,key),',' order by key)
    into cols,vals from jsonb_object_keys(doc) keys(key);
  execute format('insert into %I (%s) select %s returning to_jsonb(%I.*)',tab,cols,vals,tab) into result using doc;
  return result;
end;
$$;

-- Recursively create the ancestor chain, then reuse/move the matching node by identity.
create or replace function task_ensure_copy_node(p_is_expedition boolean,p_source uuid,p_owner uuid,p_path uuid[] default '{}')
returns uuid language plpgsql set search_path=public,pg_temp as $$
declare
  tab text := case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  owner_col text := case when p_is_expedition then 'account_id' else 'character_id' end;
  src jsonb; dst jsonb; group_id uuid; parent_id uuid; matches int;
begin
  if p_owner is null then raise exception 'owner required'; end if;
  if p_source=any(p_path) then raise exception 'cyclic task hierarchy'; end if;
  execute format('select to_jsonb(t) from %I t where id=$1',tab) into src using p_source;
  if src is null then raise exception 'source task not found'; end if;
  group_id := coalesce((src->>'clone_group_id')::uuid,pg_catalog.gen_random_uuid());
  execute format('update %I set clone_group_id=$1 where id=$2 and clone_group_id is null',tab) using group_id,p_source;
  if (src->>'parent_id') is not null then
    execute format('select to_jsonb(t) from %I t where id=$1 and %I=$2',tab,owner_col) into dst using (src->>'parent_id')::uuid,(src->>owner_col)::uuid;
    if dst is null then raise exception 'invalid source parent ownership'; end if;
    parent_id := task_ensure_copy_node(p_is_expedition,(src->>'parent_id')::uuid,p_owner,p_path||p_source);
  end if;
  execute format('select count(*) from %I where %I=$1 and clone_group_id=$2',tab,owner_col) into matches using p_owner,group_id;
  if matches>1 then raise exception 'duplicate task identity for owner %, group %',p_owner,group_id; end if;
  execute format('select to_jsonb(t) from %I t where %I=$1 and clone_group_id=$2',tab,owner_col) into dst using p_owner,group_id;
  if dst is not null then
    if (dst->>'parent_id')::uuid is distinct from parent_id then
      if dst->>'parent_id' is not null or parent_id is null then raise exception 'conflicting task hierarchy'; end if;
      execute format('update %I set parent_id=$1 where id=$2',tab) using parent_id,(dst->>'id')::uuid;
    end if;
    return (dst->>'id')::uuid;
  end if;
  dst := task_insert_node(p_is_expedition,p_owner,parent_id,group_id,src);
  return (dst->>'id')::uuid;
end;
$$;

create or replace function task_refresh_parents(p_is_expedition boolean,p_ids uuid[])
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare tab text := case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  parent_id uuid; changes jsonb; response jsonb; affected uuid[]:='{}'; current_ids uuid[]; rows jsonb;
begin
  -- Recompute each chain separately so overlapping ancestor sets remain bottom-up.
  for parent_id in select distinct id from unnest(p_ids) ids(id) where id is not null order by id loop
    execute format('select jsonb_build_array(jsonb_build_object(''id'',t.id,''update'',case when exists(select 1 from %I c where c.parent_id=t.id) then ''{}''::jsonb else jsonb_build_object(''is_completed'',false,''last_completed_at'',null) end)) from %I t where t.id=$1',tab,tab) into changes using parent_id;
    if changes is null then continue; end if;
    response:=apply_task_pause_atomic(p_is_expedition,changes);
    select array_agg((r->>'id')::uuid) into current_ids from jsonb_array_elements(response->'parents') r;
    affected:=affected||parent_id||coalesce(current_ids,'{}'::uuid[]);
  end loop;
  execute format('select coalesce(jsonb_agg(jsonb_build_object(''id'',id,''is_completed'',is_completed,''last_completed_at'',last_completed_at)),''[]''::jsonb) from %I where id=any($1)',tab) into rows using affected;
  return jsonb_build_object('parents',rows);
end;
$$;

create or replace function clone_task_tree_atomic(p_is_expedition boolean,p_source_id uuid,p_target_owner_ids uuid[])
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare
  tab text := case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  owner_col text := case when p_is_expedition then 'account_id' else 'character_id' end;
  src jsonb; target uuid; node record; rows jsonb; parents uuid[]; before_ids uuid[]; changed_ids uuid[]; before_links jsonb;
begin
  if p_is_expedition is null or coalesce(cardinality(p_target_owner_ids),0)=0 then raise exception 'targets required'; end if;
  execute format('lock table %I in share row exclusive mode',tab);
  execute format('select to_jsonb(t) from %I t where id=$1',tab) into src using p_source_id;
  if src is null then raise exception 'source task not found'; end if;
  execute format('select coalesce(array_agg(id),''{}''::uuid[]) from %I',tab) into before_ids;
  execute format('select coalesce(jsonb_object_agg(id::text,to_jsonb(parent_id)),''{}''::jsonb) from %I',tab) into before_links;
  for target in select distinct id from unnest(p_target_owner_ids) t(id) loop
    for node in execute format('with recursive tree(id) as (select id from %I where id=$1 union select t.id from %I t join tree p on t.parent_id=p.id) select t.id from tree join %I t using(id) order by t.sort_order,t.created_at,t.id',tab,tab,tab) using p_source_id loop
      perform task_ensure_copy_node(p_is_expedition,node.id,target);
    end loop;
  end loop;
  execute format('select coalesce(array_agg(id),''{}''::uuid[]) from %I where not(id=any($1))',tab) into changed_ids using before_ids;
  execute format('select array_agg(distinct parent_id) from %I where parent_id is not null and (id=any($1) or (to_jsonb(parent_id) is distinct from ($2->id::text)))',tab) into parents using changed_ids,before_links;
  perform task_refresh_parents(p_is_expedition,parents);
  execute format('select coalesce(jsonb_agg(to_jsonb(t)),''[]''::jsonb) from %I t where %I=any($1)',tab,owner_col) into rows using array_append(p_target_owner_ids,(src->>owner_col)::uuid);
  execute format('select clone_group_id from %I where id=$1',tab) into target using p_source_id;
  return jsonb_build_object('rows',rows,'cloneGroupId',target,'created',cardinality(changed_ids),'copiedTargets',cardinality(p_target_owner_ids));
end;
$$;

create or replace function create_task_bundle_atomic(p_is_expedition boolean,p_nodes jsonb,p_target_owner_ids uuid[],p_request_id uuid,p_parent_source_id uuid default null)
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare
  tab text := case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  owner_col text := case when p_is_expedition then 'account_id' else 'character_id' end;
  payload jsonb; prior task_batch_requests%rowtype; node jsonb; item jsonb; rows jsonb:='[]'; mapping jsonb;
  target uuid; parent_id uuid; base_parent uuid; parents uuid[]:='{}'; keys uuid[]:='{}'; key_id uuid; source_owner uuid; already_exists boolean;
begin
  if p_is_expedition is null or p_request_id is null or coalesce(cardinality(p_target_owner_ids),0)=0 or jsonb_typeof(p_nodes) is distinct from 'array' or jsonb_array_length(p_nodes)=0 then raise exception 'nodes and targets required'; end if;
  if jsonb_array_length(p_nodes)>500 then raise exception 'too many task nodes'; end if;
  payload:=jsonb_build_object('expedition',p_is_expedition,'nodes',p_nodes,'targets',p_target_owner_ids,'parent',p_parent_source_id);
  insert into task_batch_requests(id,payload) values(p_request_id,payload) on conflict do nothing;
  select * into prior from task_batch_requests where id=p_request_id for update;
  if prior.payload<>payload then raise exception 'request payload changed; reopen the editor'; end if;
  if prior.result is not null then return prior.result; end if;
  execute format('lock table %I in share row exclusive mode',tab);
  for node in select value from jsonb_array_elements(p_nodes) loop
    key_id:=(node->>'key')::uuid;
    if key_id is null or key_id=any(keys) then raise exception 'duplicate node key'; end if;
    if node->>'parentKey' is not null and not((node->>'parentKey')::uuid=any(keys)) then raise exception 'parent must precede child'; end if;
    keys:=keys||key_id;
  end loop;
  for target in select distinct id from unnest(p_target_owner_ids) t(id) loop
    execute format('select exists(select 1 from %I where %I=$1 and clone_group_id=any($2))',tab,owner_col) into already_exists using target,keys;
    if already_exists then raise exception 'this task bundle already exists; refresh before creating another'; end if;
    mapping:='{}';base_parent:=null;
    if p_parent_source_id is not null then base_parent:=task_ensure_copy_node(p_is_expedition,p_parent_source_id,target); end if;
    for node in select value from jsonb_array_elements(p_nodes) loop
      parent_id:=case when node->>'parentKey' is null then base_parent else (mapping->>(node->>'parentKey'))::uuid end;
      item:=task_insert_node(p_is_expedition,target,parent_id,(node->>'key')::uuid,node->'settings');
      if (node->'settings'->>'count_daily_limit') is not null then
        execute format('update %I set count_current=greatest(0,least(count_max,coalesce(($1->>''count_current'')::int,0))),count_daily_current=greatest(0,least(count_daily_limit,coalesce(($1->>''count_daily_current'')::int,0),coalesce(($1->>''count_current'')::int,0))),is_completed=coalesce(($1->>''count_current'')::int,0)>=count_max,last_completed_at=case when coalesce(($1->>''count_current'')::int,0)>0 then now() else null end where id=$2',tab) using node->'settings',(item->>'id')::uuid;
      end if;
      mapping:=mapping||jsonb_build_object(node->>'key',item->>'id');
      if parent_id is not null then parents:=parents||parent_id; end if;
    end loop;
  end loop;
  perform task_refresh_parents(p_is_expedition,parents);
  if p_parent_source_id is not null then
    execute format('select %I from %I where id=$1',owner_col,tab) into source_owner using p_parent_source_id;
  end if;
  execute format('select coalesce(jsonb_agg(to_jsonb(t)),''[]''::jsonb) from %I t where %I=any($1)',tab,owner_col) into rows using array_append(p_target_owner_ids,source_owner);
  prior.result:=jsonb_build_object('rows',rows,'targets',cardinality(p_target_owner_ids));
  update task_batch_requests set result=prior.result where id=p_request_id;
  return prior.result;
end;
$$;

create or replace function delete_task_selection_atomic(p_is_expedition boolean,p_source_id uuid,p_group_id uuid,p_target_ids uuid[])
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare tab text:=case when p_is_expedition then 'expedition_tasks' else 'tasks' end; ids uuid[]; parents uuid[]; n int;
begin
  if p_is_expedition is null or p_source_id is null then raise exception 'source required'; end if;
  execute format('lock table %I in share row exclusive mode',tab);
  select array_agg(distinct id) into ids from unnest(p_target_ids) t(id) where id is not null;
  if coalesce(cardinality(ids),0)=0 then raise exception 'targets required'; end if;
  execute format('select count(*) from %I where id=$1 and clone_group_id is not distinct from $2',tab) into n using p_source_id,p_group_id;
  if n<>1 then raise exception 'source group changed'; end if;
  execute format('select count(*) from %I where id=any($1) and (clone_group_id=$2 or ($2 is null and id=$3))',tab) into n using ids,p_group_id,p_source_id;
  if n<>cardinality(ids) then raise exception 'selected task group changed'; end if;
  execute format('with recursive tree(id) as (select id from %I where id=any($1) union select t.id from %I t join tree p on t.parent_id=p.id) select array_agg(id) from tree',tab,tab) into ids using ids;
  execute format('select array_agg(distinct parent_id) from %I where id=any($1) and parent_id is not null and not(parent_id=any($1))',tab) into parents using ids;
  execute format('delete from %I where id=any($1)',tab) using ids;
  return jsonb_build_object('deletedIds',ids,'completion',task_refresh_parents(p_is_expedition,parents));
end;
$$;

-- Allow editing selected copies without forcing a write to the source.
create or replace function update_task_group_settings_atomic(p_is_expedition boolean,p_source_id uuid,p_group_id uuid,p_target_ids uuid[],p_settings jsonb)
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare tab text:=case when p_is_expedition then 'expedition_tasks' else 'tasks' end; ids uuid[]; n int; assignments text;
begin
  if p_is_expedition is null or p_source_id is null then raise exception 'source required'; end if;
  if p_settings is null or p_settings='{}'::jsonb or task_shared_config(p_settings)<>p_settings then raise exception 'only shared settings allowed'; end if;
  if p_settings ? 'name' and coalesce(length(btrim(p_settings->>'name')),0)=0 then raise exception 'task name is required'; end if;
  if p_settings ? 'reset_type' and coalesce(p_settings->>'reset_type','') not in ('daily','weekly','monthly') then raise exception 'invalid reset type'; end if;
  execute format('lock table %I in share row exclusive mode',tab);
  select array_agg(distinct id order by id) into ids from unnest(p_target_ids) t(id) where id is not null;
  if coalesce(cardinality(ids),0)=0 then raise exception 'targets required'; end if;
  execute format('select id from %I where id=any($1) or id=$2 order by id for update',tab) using ids,p_source_id;
  execute format('select count(*) from %I where id=$1 and clone_group_id is not distinct from $2',tab) into n using p_source_id,p_group_id;
  if n<>1 then raise exception 'source group changed'; end if;
  execute format('select count(*) from %I where id=any($1) and (clone_group_id=$2 or ($2 is null and id=$3))',tab) into n using ids,p_group_id,p_source_id;
  if n<>cardinality(ids) then raise exception 'selected task group changed'; end if;
  select string_agg(format('%1$I=(jsonb_populate_record(null::%2$I,$1)).%1$I',key,tab),',') into assignments from jsonb_object_keys(p_settings) keys(key);
  execute format('update %I set %s where id=any($2)',tab,assignments) using p_settings,ids;
  return jsonb_build_object('updated',n);
end;
$$;

create or replace function repair_task_parent_links_atomic(p_is_expedition boolean,p_apply boolean default false,p_target_ids uuid[] default null)
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare
  tab text:=case when p_is_expedition then 'expedition_tasks' else 'tasks' end;
  owner_col text:=case when p_is_expedition then 'account_id' else 'character_id' end;
  candidates jsonb; item jsonb; result jsonb:='[]'; parent_id uuid; parents uuid[]:='{}';
begin
  execute format('lock table %I in share row exclusive mode',tab);
  execute format('with anchors as (
    select c.clone_group_id, min(c.id::text)::uuid source_id
    from %I c join %I p on p.id=c.parent_id and p.%I=c.%I
    where c.clone_group_id is not null and p.clone_group_id is not null
    group by c.clone_group_id having count(distinct p.clone_group_id)=1
  ) select coalesce(jsonb_agg(jsonb_build_object(''id'',t.id,''ownerId'',t.%I,''name'',t.name,''sourceId'',a.source_id)),''[]''::jsonb)
    from %I t join anchors a on a.clone_group_id=t.clone_group_id
    where t.parent_id is null and (select count(*) from %I x where x.%I=t.%I and x.clone_group_id=t.clone_group_id)=1',tab,tab,owner_col,owner_col,owner_col,tab,tab,owner_col,owner_col)
    into candidates;
  if not p_apply then return jsonb_build_object('candidates',candidates); end if;
  if p_target_ids is not null then
    if exists(select 1 from unnest(p_target_ids) t(id) where not exists(select 1 from jsonb_array_elements(candidates) c where (c->>'id')::uuid=t.id)) then raise exception 'repair candidates changed; refresh the preview'; end if;
    select coalesce(jsonb_agg(c),'[]'::jsonb) into candidates from jsonb_array_elements(candidates) c where (c->>'id')::uuid=any(p_target_ids);
  end if;
  for item in select value from jsonb_array_elements(candidates) loop
    perform task_ensure_copy_node(p_is_expedition,(item->>'sourceId')::uuid,(item->>'ownerId')::uuid);
    execute format('select parent_id from %I where id=$1',tab) into parent_id using (item->>'id')::uuid;
    parents:=parents||parent_id;
  end loop;
  perform task_refresh_parents(p_is_expedition,parents);
  return jsonb_build_object('repaired',jsonb_array_length(candidates),'candidates',candidates);
end;
$$;

create or replace function save_task_settings_atomic(p_is_expedition boolean,p_id uuid,p_group_id uuid,p_settings jsonb,p_progress jsonb default '{}')
returns jsonb language plpgsql set search_path=public,pg_temp as $$
declare tab text:=case when p_is_expedition then 'expedition_tasks' else 'tasks' end; assignments text; result jsonb;
begin
  perform update_task_group_settings_atomic(p_is_expedition,p_id,p_group_id,array[p_id],p_settings);
  if exists(select 1 from jsonb_object_keys(p_progress) keys(key) where key<>all(array['rest_current','count_current','count_daily_current','count_daily_last_reset_at','is_completed','last_completed_at'])) then raise exception 'invalid progress fields'; end if;
  if p_progress<>'{}'::jsonb then
    select string_agg(format('%1$I=(jsonb_populate_record(null::%2$I,$1)).%1$I',key,tab),',') into assignments from jsonb_object_keys(p_progress) keys(key);
    execute format('update %I set %s where id=$1',tab,replace(assignments,'$1','$2')) using p_id,p_progress;
  end if;
  perform apply_task_pause_atomic(p_is_expedition,jsonb_build_array(jsonb_build_object('id',p_id)));
  execute format('select to_jsonb(t) from %I t where id=$1',tab) into result using p_id;
  return result;
end;
$$;

grant select,insert,update on task_batch_requests to anon,authenticated;
grant execute on function create_task_bundle_atomic(boolean,jsonb,uuid[],uuid,uuid) to anon,authenticated;
grant execute on function clone_task_tree_atomic(boolean,uuid,uuid[]) to anon,authenticated;
grant execute on function delete_task_selection_atomic(boolean,uuid,uuid,uuid[]) to anon,authenticated;
grant execute on function update_task_group_settings_atomic(boolean,uuid,uuid,uuid[],jsonb) to anon,authenticated;
grant execute on function repair_task_parent_links_atomic(boolean,boolean,uuid[]) to anon,authenticated;
grant execute on function save_task_settings_atomic(boolean,uuid,uuid,jsonb,jsonb) to anon,authenticated;

notify pgrst,'reload schema';
commit;

-- 한 raid_task를 참조하는 주차별 임시 변경 기록 수.
create or replace function raid_task_temp_reference_count(p_task_id uuid)
returns int
language sql
stable
as $$
  select count(*)::int
  from (
    select 1
    from raid_schedule_overrides o
    cross join lateral jsonb_each(coalesce(o.temp_changes->'added', '{}'::jsonb)) e
    where not coalesce((o.temp_changes->>'_restored')::boolean, false)
      and coalesce(e.value->>'taskId', e.value->>'task_id') = p_task_id::text
    union all
    select 1
    from raid_schedule_overrides o
    cross join lateral jsonb_each(coalesce(o.temp_changes->'removed', '{}'::jsonb)) e
    where not coalesce((o.temp_changes->>'_restored')::boolean, false)
      and coalesce(e.value->>'taskId', e.value->>'task_id') = p_task_id::text
    union all
    select 1
    from raid_parties p
    cross join lateral jsonb_each(coalesce(p.temp_task_changes->'added', '{}'::jsonb)) e
    where not coalesce((p.temp_task_changes->>'_restored')::boolean, false)
      and coalesce(e.value->>'taskId', e.value->>'task_id') = p_task_id::text
    union all
    select 1
    from raid_parties p
    cross join lateral jsonb_each(coalesce(p.temp_task_changes->'removed', '{}'::jsonb)) e
    where not coalesce((p.temp_task_changes->>'_restored')::boolean, false)
      and coalesce(e.value->>'taskId', e.value->>'task_id') = p_task_id::text
  ) refs;
$$;

-- 임시 멤버 변경을 원래 raid_tasks 상태로 되돌리는 내부 공통 함수
create or replace function restore_raid_temp_changes(
  p_temp_changes jsonb,
  p_preset_id uuid
)
returns jsonb
language plpgsql
as $$
declare
  v_entry record;
  v_info jsonb;
  v_task_id uuid;
  v_was_new boolean;
  v_had_preset boolean;
  v_allowed_references int;
  v_restored int := 0;
  v_skipped int := 0;
begin
  v_allowed_references := case
    when coalesce((p_temp_changes->>'_restored')::boolean, false) then 0
    else 1
  end;
  for v_entry in select * from jsonb_each(coalesce(p_temp_changes->'added', '{}'::jsonb))
  loop
    v_info := v_entry.value;
    v_task_id := nullif(coalesce(v_info->>'taskId', v_info->>'task_id'), '')::uuid;
    v_was_new := coalesce(nullif(coalesce(v_info->>'wasNew', v_info->>'was_new'), '')::boolean, false);
    v_had_preset := coalesce(nullif(coalesce(v_info->>'hadPreset', v_info->>'had_preset'), '')::boolean, false);
    if v_task_id is null then continue; end if;

    if v_was_new then
      if raid_task_temp_reference_count(v_task_id) <= v_allowed_references then
        delete from raid_tasks where id = v_task_id;
      else
        v_skipped := v_skipped + 1;
        continue;
      end if;
    elsif v_had_preset and p_preset_id is not null then
      if raid_task_temp_reference_count(v_task_id) <= v_allowed_references then
        update raid_tasks set preset_id = p_preset_id where id = v_task_id;
      else
        v_skipped := v_skipped + 1;
        continue;
      end if;
    else
      if raid_task_temp_reference_count(v_task_id) <= v_allowed_references then
        update raid_tasks set preset_id = null where id = v_task_id;
      else
        v_skipped := v_skipped + 1;
        continue;
      end if;
    end if;
    v_restored := v_restored + 1;
  end loop;

  for v_entry in select * from jsonb_each(coalesce(p_temp_changes->'removed', '{}'::jsonb))
  loop
    v_info := v_entry.value;
    v_task_id := nullif(coalesce(v_info->>'taskId', v_info->>'task_id'), '')::uuid;
    v_had_preset := coalesce(nullif(coalesce(v_info->>'hadPreset', v_info->>'had_preset'), '')::boolean, false);
    if v_task_id is not null and v_had_preset and p_preset_id is not null then
      if raid_task_temp_reference_count(v_task_id) <= v_allowed_references then
        update raid_tasks set preset_id = p_preset_id where id = v_task_id;
        v_restored := v_restored + 1;
      else
        v_skipped := v_skipped + 1;
      end if;
    end if;
  end loop;

  return jsonb_build_object('restored', v_restored, 'sharedReferencesKept', v_skipped);
end;
$$;

-- 지난 주 표시용 기록은 유지하면서 전역 raid_tasks 연결만 원상태로 되돌린다.
-- 임시로 새로 만든 숙제는 해당 주차 조회를 위해 보존 기간 동안 남겨 둔다.
create or replace function restore_raid_temp_links_only(
  p_temp_changes jsonb,
  p_preset_id uuid
)
returns jsonb
language plpgsql
as $$
declare
  v_entry record;
  v_info jsonb;
  v_task_id uuid;
  v_was_new boolean;
  v_had_preset boolean;
  v_restored int := 0;
  v_skipped int := 0;
begin
  for v_entry in select * from jsonb_each(coalesce(p_temp_changes->'added', '{}'::jsonb))
  loop
    v_info := v_entry.value;
    v_task_id := nullif(coalesce(v_info->>'taskId', v_info->>'task_id'), '')::uuid;
    v_was_new := coalesce(nullif(coalesce(v_info->>'wasNew', v_info->>'was_new'), '')::boolean, false);
    v_had_preset := coalesce(nullif(coalesce(v_info->>'hadPreset', v_info->>'had_preset'), '')::boolean, false);
    if v_task_id is null or v_was_new then continue; end if;
    if (not v_had_preset or p_preset_id is not null)
       and raid_task_temp_reference_count(v_task_id) <= 1 then
      update raid_tasks
      set preset_id = case when v_had_preset then p_preset_id else null end
      where id = v_task_id;
      v_restored := v_restored + 1;
    else
      v_skipped := v_skipped + 1;
    end if;
  end loop;

  for v_entry in select * from jsonb_each(coalesce(p_temp_changes->'removed', '{}'::jsonb))
  loop
    v_info := v_entry.value;
    v_task_id := nullif(coalesce(v_info->>'taskId', v_info->>'task_id'), '')::uuid;
    v_had_preset := coalesce(nullif(coalesce(v_info->>'hadPreset', v_info->>'had_preset'), '')::boolean, false);
    if v_task_id is null or not v_had_preset or p_preset_id is null then continue; end if;
    if raid_task_temp_reference_count(v_task_id) <= 1 then
      update raid_tasks set preset_id = p_preset_id where id = v_task_id;
      v_restored := v_restored + 1;
    else
      v_skipped := v_skipped + 1;
    end if;
  end loop;

  return jsonb_build_object('restored', v_restored, 'sharedReferencesKept', v_skipped);
end;
$$;

create or replace function restore_raid_schedule_override_atomic(
  p_override_id uuid,
  p_mode text default 'clear_all'
)
returns jsonb
language plpgsql
as $$
declare
  v_temp_changes jsonb;
  v_preset_id uuid;
  v_result jsonb;
begin
  if p_mode not in ('clear_temp', 'clear_all', 'delete') then
    raise exception 'invalid restore mode: %', p_mode;
  end if;

  select coalesce(o.temp_changes, '{}'::jsonb), p.preset_id
    into v_temp_changes, v_preset_id
  from raid_schedule_overrides o
  join raid_schedules s on s.id = o.schedule_id
  join raid_parties p on p.id = s.party_id
  where o.id = p_override_id
  for update of o;
  if not found then raise exception 'schedule override not found: %', p_override_id; end if;

  v_result := restore_raid_temp_changes(v_temp_changes, v_preset_id);
  if p_mode = 'delete' then
    delete from raid_schedule_overrides where id = p_override_id;
  elsif p_mode = 'clear_all' then
    update raid_schedule_overrides
    set slot_overrides = '{}'::jsonb,
        temp_changes = jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb),
        schedule_overrides = '{}'::jsonb
    where id = p_override_id;
  else
    update raid_schedule_overrides
    set temp_changes = jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb)
    where id = p_override_id;
  end if;

  return v_result || jsonb_build_object('mode', p_mode);
end;
$$;

create or replace function delete_raid_schedule_atomic(p_schedule_id uuid)
returns jsonb
language plpgsql
as $$
declare
  v_override record;
  v_preset_id uuid;
  v_restored int := 0;
begin
  select p.preset_id into v_preset_id
  from raid_schedules s
  join raid_parties p on p.id = s.party_id
  where s.id = p_schedule_id
  for update of s;
  if not found then raise exception 'schedule not found: %', p_schedule_id; end if;

  for v_override in
    select id, coalesce(temp_changes, '{}'::jsonb) as temp_changes
    from raid_schedule_overrides
    where schedule_id = p_schedule_id
    for update
  loop
    perform restore_raid_temp_changes(v_override.temp_changes, v_preset_id);
    delete from raid_schedule_overrides where id = v_override.id;
    v_restored := v_restored + 1;
  end loop;

  delete from raid_schedules where id = p_schedule_id;
  return jsonb_build_object('deleted', true, 'restoredOverrides', v_restored);
end;
$$;

-- 여러 화면에서 공통으로 사용하는 raid_tasks 변경 묶음.
-- 외부 RPC가 이 함수를 호출하면 하나라도 실패할 때 전체 트랜잭션이 롤백된다.
create or replace function apply_raid_task_mutations(p_mutations jsonb)
returns int
language plpgsql
as $$
declare
  v_item jsonb;
  v_patch jsonb;
  v_record jsonb;
  v_id uuid;
  v_op text;
  v_count int := 0;
begin
  if jsonb_typeof(coalesce(p_mutations, '[]'::jsonb)) <> 'array' then
    raise exception 'p_mutations must be a JSON array';
  end if;

  for v_item in select value from jsonb_array_elements(coalesce(p_mutations, '[]'::jsonb))
  loop
    v_op := coalesce(v_item->>'op', '');
    v_id := nullif(v_item->>'id', '')::uuid;
    if v_op = 'delete' then
      if v_id is null then raise exception 'delete task id is required'; end if;
      if raid_task_temp_reference_count(v_id) > 0 then
        raise exception 'raid task still has temporary references: %', v_id;
      end if;
      delete from raid_tasks where id = v_id;
      if not found then raise exception 'raid task not found: %', v_id; end if;
    elsif v_op = 'update' then
      if v_id is null then raise exception 'update task id is required'; end if;
      v_patch := coalesce(v_item->'patch', '{}'::jsonb);
      if v_patch ? 'temp_week_start_date'
         and coalesce(v_patch->>'temp_week_start_date', '') <> ''
         and (v_patch->>'temp_week_start_date') !~ '^\d{4}-\d{2}-\d{2}$' then
        raise exception 'invalid temp_week_start_date';
      end if;
      update raid_tasks set
        preset_id = case when v_patch ? 'preset_id' then nullif(v_patch->>'preset_id', '')::uuid else preset_id end,
        name = case when v_patch ? 'name' then v_patch->>'name' else name end,
        difficulty = case when v_patch ? 'difficulty' then coalesce(v_patch->>'difficulty', '') else difficulty end,
        entry_level = case when v_patch ? 'entry_level' then coalesce((v_patch->>'entry_level')::numeric, 0) else entry_level end,
        clear_gold = case when v_patch ? 'clear_gold' then coalesce((v_patch->>'clear_gold')::numeric, 0) else clear_gold end,
        bound_gold = case when v_patch ? 'bound_gold' then coalesce((v_patch->>'bound_gold')::numeric, 0) else bound_gold end,
        bonus_gold = case when v_patch ? 'bonus_gold' then coalesce((v_patch->>'bonus_gold')::numeric, 0) else bonus_gold end,
        reset_day = case when v_patch ? 'reset_day' then coalesce((v_patch->>'reset_day')::int, 3) else reset_day end,
        temp_week_start_date = case when v_patch ? 'temp_week_start_date' then nullif(v_patch->>'temp_week_start_date', '') else temp_week_start_date end,
        sort_order = case when v_patch ? 'sort_order' then coalesce((v_patch->>'sort_order')::int, 0) else sort_order end,
        receive_gold = case when v_patch ? 'receive_gold' then coalesce((v_patch->>'receive_gold')::boolean, true) else receive_gold end,
        receive_bound = case when v_patch ? 'receive_bound' then coalesce((v_patch->>'receive_bound')::boolean, true) else receive_bound end,
        receive_bonus = case when v_patch ? 'receive_bonus' then coalesce((v_patch->>'receive_bonus')::boolean, true) else receive_bonus end,
        is_completed = case when v_patch ? 'is_completed' then coalesce((v_patch->>'is_completed')::boolean, false) else is_completed end,
        last_completed_at = case when v_patch ? 'last_completed_at' then nullif(v_patch->>'last_completed_at', '')::timestamptz else last_completed_at end
      where id = v_id;
      if not found then raise exception 'raid task not found: %', v_id; end if;
    elsif v_op = 'insert' then
      v_record := coalesce(v_item->'record', '{}'::jsonb);
      if coalesce(v_record->>'temp_week_start_date', '') <> ''
         and (v_record->>'temp_week_start_date') !~ '^\d{4}-\d{2}-\d{2}$' then
        raise exception 'invalid temp_week_start_date';
      end if;
      v_id := coalesce(nullif(v_record->>'id', '')::uuid, uuid_generate_v4());
      insert into raid_tasks(
        id, character_id, preset_id, name, difficulty, entry_level,
        clear_gold, bound_gold, bonus_gold, reset_day, temp_week_start_date, sort_order,
        receive_gold, receive_bound, receive_bonus, is_completed, last_completed_at
      ) values (
        v_id,
        nullif(v_record->>'character_id', '')::uuid,
        nullif(v_record->>'preset_id', '')::uuid,
        coalesce(nullif(v_record->>'name', ''), '레이드'),
        coalesce(v_record->>'difficulty', ''),
        coalesce((v_record->>'entry_level')::numeric, 0),
        coalesce((v_record->>'clear_gold')::numeric, 0),
        coalesce((v_record->>'bound_gold')::numeric, 0),
        coalesce((v_record->>'bonus_gold')::numeric, 0),
        coalesce((v_record->>'reset_day')::int, 3),
        nullif(v_record->>'temp_week_start_date', ''),
        coalesce((v_record->>'sort_order')::int, 0),
        coalesce((v_record->>'receive_gold')::boolean, true),
        coalesce((v_record->>'receive_bound')::boolean, true),
        coalesce((v_record->>'receive_bonus')::boolean, true),
        coalesce((v_record->>'is_completed')::boolean, false),
        nullif(v_record->>'last_completed_at', '')::timestamptz
      );
    else
      raise exception 'invalid raid task mutation: %', v_op;
    end if;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create or replace function apply_raid_override_changes_atomic(
  p_overrides jsonb,
  p_task_mutations jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_item jsonb;
  v_row raid_schedule_overrides%rowtype;
  v_result jsonb := '{}'::jsonb;
  v_task_count int;
begin
  if jsonb_typeof(coalesce(p_overrides, '[]'::jsonb)) <> 'array' then
    raise exception 'p_overrides must be a JSON array';
  end if;
  for v_item in select value from jsonb_array_elements(coalesce(p_overrides, '[]'::jsonb))
  loop
    if coalesce(v_item->>'week_start_date', '') !~ '^\d{4}-\d{2}-\d{2}$' then
      raise exception 'invalid override week_start_date';
    end if;
    insert into raid_schedule_overrides(
      schedule_id, week_start_date, slot_overrides, temp_changes,
      schedule_overrides, is_completed, completed_at
    ) values (
      nullif(v_item->>'schedule_id', '')::uuid,
      v_item->>'week_start_date',
      coalesce(v_item->'slot_overrides', '{}'::jsonb),
      coalesce(v_item->'temp_changes', jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb)),
      coalesce(v_item->'schedule_overrides', '{}'::jsonb),
      coalesce((v_item->>'is_completed')::boolean, false),
      nullif(v_item->>'completed_at', '')::timestamptz
    )
    on conflict(schedule_id, week_start_date) do update set
      slot_overrides = excluded.slot_overrides,
      temp_changes = excluded.temp_changes,
      schedule_overrides = excluded.schedule_overrides,
      is_completed = excluded.is_completed,
      completed_at = excluded.completed_at
    returning * into v_row;
    v_result := v_result || jsonb_build_object(v_row.schedule_id::text || '_' || v_row.week_start_date, v_row.id);
  end loop;
  v_task_count := apply_raid_task_mutations(p_task_mutations);
  return jsonb_build_object('overrides', v_result, 'taskMutations', v_task_count);
end;
$$;

create or replace function delete_raid_task_and_links_atomic(p_task_id uuid)
returns jsonb
language plpgsql
as $$
declare
  v_character_id uuid;
  v_preset_id uuid;
  v_temp_week text;
  v_party_ids uuid[];
  v_schedule_ids uuid[];
  v_row record;
  v_slot record;
  v_slots jsonb;
  v_temp jsonb;
  v_info jsonb;
  v_member_count int := 0;
  v_override_count int := 0;
  v_party_change_count int := 0;
begin
  select character_id, preset_id, temp_week_start_date into v_character_id, v_preset_id, v_temp_week
  from raid_tasks where id = p_task_id for update;
  if not found then raise exception 'raid task not found: %', p_task_id; end if;

  if v_preset_id is not null then
    select coalesce(array_agg(id), '{}'::uuid[]) into v_party_ids
    from raid_parties where preset_id = v_preset_id;
    with deleted as (
      delete from raid_party_members m
      using raid_parties p
      where m.party_id = p.id
        and p.preset_id = v_preset_id
        and m.character_id = v_character_id
        and (v_temp_week is null or (coalesce(p.is_temporary, false) and p.temp_week_start_date = v_temp_week))
      returning m.id
    ) select count(*) into v_member_count from deleted;
    select coalesce(array_agg(id), '{}'::uuid[]) into v_schedule_ids
    from raid_schedules where party_id = any(v_party_ids);

    for v_row in
      select id, coalesce(slot_overrides, '{}'::jsonb) as slot_overrides,
        coalesce(temp_changes, jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb)) as temp_changes
      from raid_schedule_overrides
      where schedule_id = any(v_schedule_ids)
        and (v_temp_week is null or week_start_date = v_temp_week)
      for update
    loop
      v_slots := v_row.slot_overrides;
      v_temp := v_row.temp_changes;
      for v_slot in select key, value from jsonb_each(v_slots)
      loop
        if v_slot.value#>>'{}' = v_character_id::text then
          v_slots := jsonb_set(v_slots, array[v_slot.key], 'null'::jsonb, true);
        end if;
      end loop;
      v_info := coalesce(v_temp->'added'->v_character_id::text, '{}'::jsonb);
      if v_temp->'added' ? v_character_id::text
         and (coalesce(v_info->>'taskId', v_info->>'task_id', '') in ('', p_task_id::text)) then
        v_temp := jsonb_set(v_temp, '{added}', coalesce(v_temp->'added', '{}'::jsonb) - v_character_id::text, true);
      end if;
      v_info := coalesce(v_temp->'removed'->v_character_id::text, '{}'::jsonb);
      if v_temp->'removed' ? v_character_id::text
         and (coalesce(v_info->>'taskId', v_info->>'task_id', '') in ('', p_task_id::text)) then
        v_temp := jsonb_set(v_temp, '{removed}', coalesce(v_temp->'removed', '{}'::jsonb) - v_character_id::text, true);
      end if;
      if v_slots is distinct from v_row.slot_overrides or v_temp is distinct from v_row.temp_changes then
        update raid_schedule_overrides set slot_overrides = v_slots, temp_changes = v_temp where id = v_row.id;
        v_override_count := v_override_count + 1;
      end if;
    end loop;
  end if;

  for v_row in
    select id, coalesce(temp_task_changes, jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb)) as temp_task_changes
    from raid_parties
    where coalesce(is_temporary, false)
      and (v_temp_week is null or temp_week_start_date = v_temp_week)
    for update
  loop
    v_temp := v_row.temp_task_changes;
    v_info := coalesce(v_temp->'added'->v_character_id::text, '{}'::jsonb);
    if v_temp->'added' ? v_character_id::text
       and coalesce(v_info->>'taskId', v_info->>'task_id', '') in ('', p_task_id::text) then
      v_temp := jsonb_set(v_temp, '{added}', coalesce(v_temp->'added', '{}'::jsonb) - v_character_id::text, true);
    end if;
    v_info := coalesce(v_temp->'removed'->v_character_id::text, '{}'::jsonb);
    if v_temp->'removed' ? v_character_id::text
       and coalesce(v_info->>'taskId', v_info->>'task_id', '') in ('', p_task_id::text) then
      v_temp := jsonb_set(v_temp, '{removed}', coalesce(v_temp->'removed', '{}'::jsonb) - v_character_id::text, true);
    end if;
    if v_temp is distinct from v_row.temp_task_changes then
      update raid_parties set temp_task_changes = v_temp where id = v_row.id;
      v_party_change_count := v_party_change_count + 1;
    end if;
  end loop;

  delete from raid_tasks where id = p_task_id;
  return jsonb_build_object('deleted', true, 'membersRemoved', v_member_count, 'overridesUpdated', v_override_count, 'tempPartiesUpdated', v_party_change_count);
end;
$$;

create or replace function reorder_sort_order_atomic(
  p_entity text,
  p_ids uuid[]
)
returns int
language plpgsql
as $$
declare
  v_item record;
  v_count int := 0;
begin
  if p_entity not in (
    'accounts', 'characters', 'tasks', 'expedition_tasks', 'one_time_tasks',
    'raid_tasks', 'currencies', 'custom_popups', 'raid_presets', 'raid_parties'
  ) then
    raise exception 'unsupported reorder entity: %', p_entity;
  end if;
  for v_item in select id, ordinality from unnest(coalesce(p_ids, '{}'::uuid[])) with ordinality as x(id, ordinality)
  loop
    if p_entity = 'accounts' then
      update accounts set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'characters' then
      update characters set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'tasks' then
      update tasks set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'expedition_tasks' then
      update expedition_tasks set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'one_time_tasks' then
      update one_time_tasks set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'raid_tasks' then
      update raid_tasks set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'currencies' then
      update currencies set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'custom_popups' then
      update custom_popups set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'raid_presets' then
      update raid_presets set sort_order = v_item.ordinality - 1 where id = v_item.id;
    elsif p_entity = 'raid_parties' then
      update raid_parties set sort_order = v_item.ordinality - 1 where id = v_item.id;
    end if;
    if not found then raise exception '% row not found: %', p_entity, v_item.id; end if;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create or replace function save_character_cores_atomic(p_rows jsonb)
returns jsonb
language plpgsql
as $$
declare
  v_item jsonb;
  v_character_id uuid;
  v_row character_cores%rowtype;
  v_result jsonb := '{}'::jsonb;
begin
  if jsonb_typeof(coalesce(p_rows, '[]'::jsonb)) <> 'array' then
    raise exception 'p_rows must be a JSON array';
  end if;
  for v_item in select value from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb))
  loop
    v_character_id := nullif(v_item->>'character_id', '')::uuid;
    if v_character_id is null then raise exception 'character_id is required'; end if;
    insert into character_cores(character_id, cores, updated_at)
    values(v_character_id, coalesce(v_item->'cores', '{}'::jsonb), now())
    on conflict(character_id) do update set
      cores = excluded.cores,
      updated_at = now()
    returning * into v_row;
    v_result := v_result || jsonb_build_object(v_character_id::text, v_row.id);
  end loop;
  return v_result;
end;
$$;

create or replace function save_raid_group_order_atomic(p_names text[])
returns int
language plpgsql
as $$
declare
  v_item record;
  v_count int := 0;
begin
  for v_item in select name, ordinality from unnest(coalesce(p_names, '{}'::text[])) with ordinality as x(name, ordinality)
  loop
    insert into raid_group_settings(name, sort_order)
    values(v_item.name, v_item.ordinality - 1)
    on conflict(name) do update set sort_order = excluded.sort_order;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

create or replace function save_raid_group_atomic(
  p_old_name text,
  p_name text,
  p_color text,
  p_icon_url text,
  p_hidden boolean,
  p_sort_order int
)
returns jsonb
language plpgsql
as $$
declare
  v_row raid_group_settings%rowtype;
  v_entry record;
  v_task_id uuid;
begin
  if coalesce(trim(p_name), '') = '' then raise exception 'raid group name is required'; end if;
  if coalesce(p_old_name, '') <> '' and p_old_name <> p_name
     and (exists(select 1 from raid_group_settings where name = p_name)
       or exists(select 1 from raid_presets where name = p_name)) then
    raise exception 'raid group already exists: %', p_name;
  end if;
  insert into raid_group_settings(name, icon_url, color, hidden, sort_order, updated_at)
  values(p_name, p_icon_url, coalesce(p_color, '#4caf50'), coalesce(p_hidden, false), coalesce(p_sort_order, 0), now())
  on conflict(name) do update set
    icon_url = excluded.icon_url,
    color = excluded.color,
    hidden = excluded.hidden,
    sort_order = excluded.sort_order,
    updated_at = now()
  returning * into v_row;
  if coalesce(p_old_name, '') <> '' and p_old_name <> p_name then
    update raid_presets set name = p_name where name = p_old_name;
    update raid_tasks t set name = p_name
    where exists(select 1 from raid_presets p where p.id = t.preset_id and p.name = p_name);
    for v_entry in
      select e.value
      from raid_schedule_overrides o
      join raid_schedules s on s.id = o.schedule_id
      join raid_parties p on p.id = s.party_id
      join raid_presets r on r.id = p.preset_id
      cross join lateral jsonb_each(coalesce(o.temp_changes->'removed', '{}'::jsonb)) e
      where r.name = p_name
    loop
      v_task_id := nullif(coalesce(v_entry.value->>'taskId', v_entry.value->>'task_id'), '')::uuid;
      if v_task_id is not null then update raid_tasks set name = p_name where id = v_task_id; end if;
    end loop;
    delete from raid_group_settings where name = p_old_name;
  end if;
  return to_jsonb(v_row);
end;
$$;

create or replace function save_raid_preset_atomic(
  p_preset_id uuid,
  p_name text,
  p_difficulty text,
  p_short_name text,
  p_entry_level numeric,
  p_clear_gold numeric,
  p_bound_gold numeric,
  p_bonus_gold numeric,
  p_sort_order int
)
returns jsonb
language plpgsql
as $$
declare
  v_row raid_presets%rowtype;
  v_entry record;
  v_task_id uuid;
begin
  if p_preset_id is null then
    insert into raid_presets(name, difficulty, short_name, entry_level, clear_gold, bound_gold, bonus_gold, sort_order)
    values(p_name, p_difficulty, nullif(p_short_name, ''), coalesce(p_entry_level, 0), coalesce(p_clear_gold, 0), coalesce(p_bound_gold, 0), coalesce(p_bonus_gold, 0), coalesce(p_sort_order, 0))
    returning * into v_row;
  else
    update raid_presets set
      name = p_name,
      difficulty = p_difficulty,
      short_name = nullif(p_short_name, ''),
      entry_level = coalesce(p_entry_level, 0),
      clear_gold = coalesce(p_clear_gold, 0),
      bound_gold = coalesce(p_bound_gold, 0),
      bonus_gold = coalesce(p_bonus_gold, 0),
      sort_order = coalesce(p_sort_order, sort_order)
    where id = p_preset_id returning * into v_row;
    if not found then raise exception 'raid preset not found: %', p_preset_id; end if;
  end if;
  update raid_tasks set
    name = v_row.name,
    difficulty = coalesce(v_row.difficulty, ''),
    entry_level = coalesce(v_row.entry_level, 0),
    clear_gold = coalesce(v_row.clear_gold, 0),
    bound_gold = coalesce(v_row.bound_gold, 0),
    bonus_gold = coalesce(v_row.bonus_gold, 0)
  where preset_id = v_row.id;
  for v_entry in
    select e.value
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    cross join lateral jsonb_each(coalesce(o.temp_changes->'removed', '{}'::jsonb)) e
    where p.preset_id = v_row.id
  loop
    v_task_id := nullif(coalesce(v_entry.value->>'taskId', v_entry.value->>'task_id'), '')::uuid;
    if v_task_id is not null then
      update raid_tasks set
        name = v_row.name,
        difficulty = coalesce(v_row.difficulty, ''),
        entry_level = coalesce(v_row.entry_level, 0),
        clear_gold = coalesce(v_row.clear_gold, 0),
        bound_gold = coalesce(v_row.bound_gold, 0),
        bonus_gold = coalesce(v_row.bonus_gold, 0)
      where id = v_task_id;
    end if;
  end loop;
  return to_jsonb(v_row);
end;
$$;

create or replace function delete_raid_preset_atomic(p_preset_id uuid)
returns jsonb
language plpgsql
as $$
declare
  v_override record;
begin
  if not exists(select 1 from raid_presets where id = p_preset_id) then
    raise exception 'raid preset not found: %', p_preset_id;
  end if;
  for v_override in
    select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    where p.preset_id = p_preset_id for update of o
  loop
    perform restore_raid_temp_changes(v_override.temp_changes, p_preset_id);
    delete from raid_schedule_overrides where id = v_override.id;
  end loop;
  delete from raid_tasks where preset_id = p_preset_id;
  delete from raid_presets where id = p_preset_id;
  return jsonb_build_object('deleted', true);
end;
$$;

create or replace function delete_raid_group_atomic(p_name text)
returns jsonb
language plpgsql
as $$
declare
  v_preset record;
  v_count int := 0;
begin
  for v_preset in select id from raid_presets where name = p_name for update
  loop
    perform delete_raid_preset_atomic(v_preset.id);
    v_count := v_count + 1;
  end loop;
  delete from raid_group_settings where name = p_name;
  return jsonb_build_object('deletedPresets', v_count);
end;
$$;

create or replace function delete_raid_party_atomic(p_party_id uuid)
returns jsonb
language plpgsql
as $$
declare
  v_preset_id uuid;
  v_is_temporary boolean;
  v_temp_task_changes jsonb;
  v_char_ids uuid[];
  v_override record;
  v_task record;
  v_deleted_tasks int := 0;
begin
  select preset_id, coalesce(is_temporary, false), coalesce(temp_task_changes, '{}'::jsonb)
    into v_preset_id, v_is_temporary, v_temp_task_changes
  from raid_parties where id = p_party_id for update;
  if not found then raise exception 'raid party not found: %', p_party_id; end if;
  select coalesce(array_agg(character_id), '{}'::uuid[]) into v_char_ids
  from raid_party_members where party_id = p_party_id and character_id is not null;
  for v_override in
    select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    where s.party_id = p_party_id for update of o
  loop
    perform restore_raid_temp_changes(v_override.temp_changes, v_preset_id);
    delete from raid_schedule_overrides where id = v_override.id;
  end loop;
  if v_is_temporary then
    perform restore_raid_temp_changes(v_temp_task_changes, v_preset_id);
  end if;
  delete from raid_parties where id = p_party_id;
  if v_is_temporary then
    return jsonb_build_object('deleted', true, 'deletedTasks', 0);
  end if;
  for v_task in select id, character_id from raid_tasks where preset_id = v_preset_id and character_id = any(v_char_ids) and temp_week_start_date is null
  loop
    if not exists(
      select 1 from raid_party_members m
      join raid_parties p on p.id = m.party_id
      where p.preset_id = v_preset_id and m.character_id = v_task.character_id
    ) and not exists(
      select 1 from raid_schedule_overrides o
      cross join lateral jsonb_each(coalesce(o.temp_changes->'added', '{}'::jsonb)) e
      where coalesce(e.value->>'taskId', e.value->>'task_id') = v_task.id::text
    ) then
      delete from raid_tasks where id = v_task.id;
      v_deleted_tasks := v_deleted_tasks + 1;
    end if;
  end loop;
  return jsonb_build_object('deleted', true, 'deletedTasks', v_deleted_tasks);
end;
$$;

create or replace function save_raid_party_atomic(
  p_party_id uuid,
  p_preset_id uuid,
  p_name text,
  p_party_size int,
  p_color text,
  p_sort_order int
)
returns jsonb
language plpgsql
as $$
declare
  v_row raid_parties%rowtype;
begin
  if p_preset_id is null then raise exception 'preset_id is required'; end if;
  if p_party_size not in (4, 8) then raise exception 'party_size must be 4 or 8'; end if;
  if p_party_id is null then
    insert into raid_parties(preset_id, name, party_size, color, sort_order, is_temporary, temp_week_start_date)
    values(p_preset_id, coalesce(nullif(trim(p_name), ''), '파티'), p_party_size, p_color, coalesce(p_sort_order, 0), false, null)
    returning * into v_row;
  else
    update raid_parties set
      preset_id = p_preset_id,
      name = coalesce(nullif(trim(p_name), ''), '파티'),
      party_size = p_party_size,
      color = p_color
    where id = p_party_id and not coalesce(is_temporary, false)
    returning * into v_row;
    if not found then raise exception 'raid party not found or temporary: %', p_party_id; end if;
    delete from raid_party_members where party_id = p_party_id and slot_index >= p_party_size;
  end if;
  return to_jsonb(v_row);
end;
$$;

create or replace function save_raid_schedule_order_atomic(
  p_changes jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_change jsonb;
  v_schedule raid_schedules%rowtype;
  v_override_id uuid;
  v_week text;
  v_day int;
  v_sort int;
  v_count int := 0;
  v_overrides jsonb := '{}'::jsonb;
begin
  if jsonb_typeof(coalesce(p_changes, '[]'::jsonb)) <> 'array' then
    raise exception 'p_changes must be a JSON array';
  end if;
  for v_change in select value from jsonb_array_elements(coalesce(p_changes, '[]'::jsonb))
  loop
    v_week := v_change->>'week_start_date';
    v_day := (v_change->>'day_of_week')::int;
    v_sort := (v_change->>'sort_order')::int;
    if coalesce(v_week, '') !~ '^\d{4}-\d{2}-\d{2}$' then raise exception 'invalid week_start_date'; end if;
    if v_day < 0 or v_day > 6 then raise exception 'invalid day_of_week'; end if;
    select * into v_schedule
    from raid_schedules
    where id = nullif(v_change->>'schedule_id', '')::uuid
    for update;
    if not found and coalesce((v_change->>'create')::boolean, false) then
      insert into raid_schedules(
        id, party_id, day_of_week, time_str, is_fixed,
        week_start_date, sort_order, created_at
      ) values (
        nullif(v_change->>'schedule_id', '')::uuid,
        nullif(v_change->>'party_id', '')::uuid,
        v_day,
        coalesce(v_change->>'time_str', ''),
        coalesce((v_change->>'is_fixed')::boolean, false),
        case when coalesce((v_change->>'is_fixed')::boolean, false) then null else v_week end,
        v_sort,
        coalesce(nullif(v_change->>'created_at', '')::timestamptz, now())
      ) returning * into v_schedule;
    elsif not found then
      raise exception 'schedule not found: %', v_change->>'schedule_id';
    end if;
    if coalesce(v_schedule.is_fixed, false) then
      insert into raid_schedule_overrides(
        schedule_id, week_start_date, slot_overrides, temp_changes,
        schedule_overrides, is_completed
      ) values (
        v_schedule.id, v_week, '{}'::jsonb,
        jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb),
        jsonb_build_object('day_of_week', v_day, 'sort_order', v_sort), false
      )
      on conflict(schedule_id, week_start_date) do update set
        schedule_overrides = coalesce(raid_schedule_overrides.schedule_overrides, '{}'::jsonb)
          || excluded.schedule_overrides
      returning id into v_override_id;
      v_overrides := v_overrides || jsonb_build_object(v_schedule.id::text || '_' || v_week, v_override_id);
    else
      update raid_schedules set
        day_of_week = v_day,
        sort_order = v_sort,
        week_start_date = v_week
      where id = v_schedule.id;
    end if;
    v_count := v_count + 1;
  end loop;
  return jsonb_build_object('count', v_count, 'overrides', v_overrides);
end;
$$;

create or replace function filter_raid_temp_changes_for_tasks(
  p_temp_changes jsonb,
  p_skip_task_ids uuid[]
)
returns jsonb
language plpgsql
immutable
as $$
declare
  v_result jsonb := coalesce(p_temp_changes, jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb));
  v_entry record;
  v_task_id uuid;
begin
  for v_entry in select key, value from jsonb_each(coalesce(v_result->'added', '{}'::jsonb))
  loop
    v_task_id := nullif(coalesce(v_entry.value->>'taskId', v_entry.value->>'task_id'), '')::uuid;
    if v_task_id is not null and v_task_id = any(coalesce(p_skip_task_ids, '{}'::uuid[])) then
      v_result := jsonb_set(v_result, '{added}', coalesce(v_result->'added', '{}'::jsonb) - v_entry.key, true);
    end if;
  end loop;
  for v_entry in select key, value from jsonb_each(coalesce(v_result->'removed', '{}'::jsonb))
  loop
    v_task_id := nullif(coalesce(v_entry.value->>'taskId', v_entry.value->>'task_id'), '')::uuid;
    if v_task_id is not null and v_task_id = any(coalesce(p_skip_task_ids, '{}'::uuid[])) then
      v_result := jsonb_set(v_result, '{removed}', coalesce(v_result->'removed', '{}'::jsonb) - v_entry.key, true);
    end if;
  end loop;
  return v_result;
end;
$$;

create or replace function apply_party_generation_atomic(
  p_parties jsonb,
  p_delete_party_ids uuid[] default '{}'::uuid[],
  p_task_mutations jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_party jsonb;
  v_slot record;
  v_override record;
  v_party_id uuid;
  v_existing_preset_id uuid;
  v_mutated_task_ids uuid[];
  v_count int := 0;
  v_task_count int;
begin
  if jsonb_typeof(coalesce(p_parties, '[]'::jsonb)) <> 'array' then
    raise exception 'p_parties must be a JSON array';
  end if;
  select coalesce(array_agg(task_id), '{}'::uuid[]) into v_mutated_task_ids
  from (
    select nullif(coalesce(value->>'id', value->'record'->>'id'), '')::uuid as task_id
    from jsonb_array_elements(coalesce(p_task_mutations, '[]'::jsonb))
  ) x where task_id is not null;
  for v_party in select value from jsonb_array_elements(coalesce(p_parties, '[]'::jsonb))
  loop
    v_party_id := nullif(v_party->>'id', '')::uuid;
    if v_party_id is null then
      insert into raid_parties(preset_id, name, party_size, sort_order, is_temporary, temp_week_start_date)
      values(
        nullif(v_party->>'preset_id', '')::uuid,
        coalesce(nullif(v_party->>'name', ''), '파티'),
        greatest(1, coalesce((v_party->>'party_size')::int, 4)),
        coalesce((v_party->>'sort_order')::int, 0),
        false,
        null
      ) returning id into v_party_id;
    else
      select preset_id into v_existing_preset_id
      from raid_parties where id = v_party_id and not coalesce(is_temporary, false) for update;
      if not found then raise exception 'party not found or temporary: %', v_party_id; end if;
      for v_override in
        select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes
        from raid_schedule_overrides o
        join raid_schedules s on s.id = o.schedule_id
        where s.party_id = v_party_id for update of o
      loop
        perform restore_raid_temp_changes(filter_raid_temp_changes_for_tasks(v_override.temp_changes, v_mutated_task_ids), v_existing_preset_id);
        update raid_schedule_overrides
        set slot_overrides = '{}'::jsonb,
            temp_changes = jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb)
        where id = v_override.id;
      end loop;
      update raid_parties set
        preset_id = nullif(v_party->>'preset_id', '')::uuid,
        name = coalesce(nullif(v_party->>'name', ''), '파티'),
        party_size = greatest(1, coalesce((v_party->>'party_size')::int, 4)),
        sort_order = coalesce((v_party->>'sort_order')::int, 0)
      where id = v_party_id and not coalesce(is_temporary, false);
      delete from raid_party_members where party_id = v_party_id;
    end if;
    for v_slot in
      select value, ordinality from jsonb_array_elements(coalesce(v_party->'slots', '[]'::jsonb)) with ordinality
    loop
      if nullif(v_slot.value#>>'{}', '') is not null then
        insert into raid_party_members(party_id, character_id, slot_index)
        values(v_party_id, nullif(v_slot.value#>>'{}', '')::uuid, v_slot.ordinality - 1);
      end if;
    end loop;
    v_count := v_count + 1;
  end loop;

  if coalesce(array_length(p_delete_party_ids, 1), 0) > 0 then
    for v_party_id, v_existing_preset_id in
      select id, preset_id from raid_parties
      where id = any(p_delete_party_ids) and not coalesce(is_temporary, false)
      for update
    loop
      for v_override in
        select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes
        from raid_schedule_overrides o
        join raid_schedules s on s.id = o.schedule_id
        where s.party_id = v_party_id for update of o
      loop
        perform restore_raid_temp_changes(filter_raid_temp_changes_for_tasks(v_override.temp_changes, v_mutated_task_ids), v_existing_preset_id);
        delete from raid_schedule_overrides where id = v_override.id;
      end loop;
    end loop;
    delete from raid_parties where id = any(p_delete_party_ids) and not coalesce(is_temporary, false);
  end if;
  v_task_count := apply_raid_task_mutations(p_task_mutations);
  return jsonb_build_object('parties', v_count, 'taskMutations', v_task_count);
end;
$$;

create or replace function update_raid_schedule_atomic(
  p_schedule_id uuid,
  p_party_id uuid,
  p_day_of_week int,
  p_time_str text,
  p_is_fixed boolean,
  p_week_start_date text
)
returns jsonb
language plpgsql
as $$
declare
  v_old_party_id uuid;
  v_old_fixed boolean;
  v_old_preset_id uuid;
  v_override record;
  v_row raid_schedules%rowtype;
begin
  if p_day_of_week < 0 or p_day_of_week > 6 then raise exception 'invalid day_of_week'; end if;
  if not p_is_fixed and coalesce(p_week_start_date, '') !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'week_start_date is required for non-fixed schedule';
  end if;

  select s.party_id, coalesce(s.is_fixed, false), p.preset_id
    into v_old_party_id, v_old_fixed, v_old_preset_id
  from raid_schedules s
  join raid_parties p on p.id = s.party_id
  where s.id = p_schedule_id
  for update of s;
  if not found then raise exception 'schedule not found: %', p_schedule_id; end if;

  if v_old_party_id is distinct from p_party_id or v_old_fixed is distinct from p_is_fixed then
    for v_override in
      select id, coalesce(temp_changes, '{}'::jsonb) as temp_changes
      from raid_schedule_overrides where schedule_id = p_schedule_id for update
    loop
      perform restore_raid_temp_changes(v_override.temp_changes, v_old_preset_id);
      delete from raid_schedule_overrides where id = v_override.id;
    end loop;
  end if;

  update raid_schedules set
    party_id = p_party_id,
    day_of_week = p_day_of_week,
    time_str = coalesce(p_time_str, ''),
    is_fixed = p_is_fixed,
    week_start_date = case when p_is_fixed then null else p_week_start_date end
  where id = p_schedule_id
  returning * into v_row;
  return to_jsonb(v_row);
end;
$$;

create or replace function create_raid_temp_party_atomic(
  p_preset_id uuid,
  p_name text,
  p_party_size int,
  p_week_start_date text,
  p_slots jsonb,
  p_temp_task_changes jsonb,
  p_task_mutations jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_party raid_parties%rowtype;
  v_slot record;
begin
  if coalesce(p_week_start_date, '') !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'invalid temporary party week_start_date';
  end if;
  insert into raid_parties(
    preset_id, name, party_size, sort_order, is_temporary,
    temp_week_start_date, temp_task_changes
  ) values (
    p_preset_id,
    coalesce(nullif(p_name, ''), '임시 파티'),
    greatest(1, p_party_size),
    (select count(*) from raid_parties where preset_id = p_preset_id),
    true,
    p_week_start_date,
    coalesce(p_temp_task_changes, jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb))
  ) returning * into v_party;

  for v_slot in select value, ordinality from jsonb_array_elements(coalesce(p_slots, '[]'::jsonb)) with ordinality
  loop
    if nullif(v_slot.value#>>'{}', '') is not null then
      insert into raid_party_members(party_id, character_id, slot_index)
      values(v_party.id, nullif(v_slot.value#>>'{}', '')::uuid, v_slot.ordinality - 1);
    end if;
  end loop;
  perform apply_raid_task_mutations(p_task_mutations);
  return to_jsonb(v_party);
end;
$$;

drop function if exists set_raid_party_member_atomic(uuid, int, uuid, uuid[], jsonb, jsonb);
create or replace function set_raid_party_member_atomic(
  p_party_id uuid,
  p_slot_index int,
  p_character_id uuid,
  p_duplicate_member_ids uuid[] default '{}'::uuid[],
  p_task_mutations jsonb default '[]'::jsonb,
  p_temp_task_changes jsonb default null,
  p_other_temp_party_changes jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
as $$
declare
  v_is_temporary boolean;
  v_other jsonb;
begin
  select coalesce(is_temporary, false) into v_is_temporary
  from raid_parties where id = p_party_id for update;
  if not found then raise exception 'party not found: %', p_party_id; end if;
  if coalesce(array_length(p_duplicate_member_ids, 1), 0) > 0 then
    delete from raid_party_members where id = any(p_duplicate_member_ids);
  end if;
  delete from raid_party_members where party_id = p_party_id and slot_index = p_slot_index;
  if p_character_id is not null then
    insert into raid_party_members(party_id, character_id, slot_index)
    values(p_party_id, p_character_id, p_slot_index);
  end if;
  if v_is_temporary and p_temp_task_changes is not null then
    update raid_parties set temp_task_changes = p_temp_task_changes where id = p_party_id;
  end if;
  for v_other in select value from jsonb_array_elements(coalesce(p_other_temp_party_changes, '[]'::jsonb))
  loop
    update raid_parties
    set temp_task_changes = coalesce(v_other->'temp_task_changes', jsonb_build_object('added', '{}'::jsonb, 'removed', '{}'::jsonb))
    where id = nullif(v_other->>'party_id', '')::uuid and coalesce(is_temporary, false);
    if not found then raise exception 'other temporary party not found: %', v_other->>'party_id'; end if;
  end loop;
  perform apply_raid_task_mutations(p_task_mutations);
  return jsonb_build_object('ok', true);
end;
$$;

create or replace function cleanup_raid_week_rollover_atomic()
returns jsonb
language plpgsql
as $$
declare
  v_game_date date;
  v_current_week text;
  v_keep_week text;
  v_override record;
  v_party record;
  v_restored int := 0;
  v_marked_parties int := 0;
  v_deleted_schedules int := 0;
  v_deleted_parties int := 0;
begin
  perform pg_advisory_xact_lock(hashtext('loa_cleanup_raid_week_rollover'));
  v_game_date := (timezone('Asia/Seoul', now()) - interval '6 hours')::date;
  v_current_week := to_char(v_game_date - mod(extract(dow from v_game_date)::int - 3 + 7, 7), 'YYYY-MM-DD');
  v_keep_week := to_char((v_current_week::date - 14), 'YYYY-MM-DD');

  -- 지난 주 표시 데이터는 유지하되 전역 숙제 연결은 주차가 바뀌는 즉시 복원한다.
  for v_override in
    select o.id, o.schedule_id, o.week_start_date, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes, p.preset_id
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    where o.week_start_date < v_current_week
      and not coalesce((o.temp_changes->>'_restored')::boolean, false)
    for update of o
  loop
    if exists(select 1 from jsonb_object_keys(coalesce(v_override.temp_changes->'added', '{}'::jsonb)))
       or exists(select 1 from jsonb_object_keys(coalesce(v_override.temp_changes->'removed', '{}'::jsonb))) then
      perform restore_raid_temp_links_only(v_override.temp_changes, v_override.preset_id);
      v_restored := v_restored + 1;
    end if;
    update raid_schedule_overrides
    set temp_changes = jsonb_set(v_override.temp_changes, '{_restored}', 'true'::jsonb, true)
    where id = v_override.id;
  end loop;

  for v_party in
    select id, preset_id, coalesce(temp_task_changes, '{}'::jsonb) as temp_task_changes
    from raid_parties
    where coalesce(is_temporary, false)
      and temp_week_start_date is not null
      and temp_week_start_date < v_current_week
      and not coalesce((temp_task_changes->>'_restored')::boolean, false)
    for update
  loop
    perform restore_raid_temp_links_only(v_party.temp_task_changes, v_party.preset_id);
    update raid_parties
    set temp_task_changes = jsonb_set(v_party.temp_task_changes, '{_restored}', 'true'::jsonb, true)
    where id = v_party.id;
    v_marked_parties := v_marked_parties + 1;
  end loop;

  -- 현재 주차와 이전 두 주는 조회용으로 보존하고, 그보다 오래된 기록만 제거한다.
  for v_override in
    select o.id, coalesce(o.temp_changes, '{}'::jsonb) as temp_changes, p.preset_id
    from raid_schedule_overrides o
    join raid_schedules s on s.id = o.schedule_id
    join raid_parties p on p.id = s.party_id
    where o.week_start_date < v_keep_week
    for update of o
  loop
    perform restore_raid_temp_changes(v_override.temp_changes, v_override.preset_id);
    delete from raid_schedule_overrides where id = v_override.id;
  end loop;

  for v_party in
    select id, preset_id, coalesce(temp_task_changes, '{}'::jsonb) as temp_task_changes
    from raid_parties
    where coalesce(is_temporary, false)
      and temp_week_start_date is not null
      and temp_week_start_date < v_keep_week
    for update
  loop
    perform restore_raid_temp_changes(v_party.temp_task_changes, v_party.preset_id);
    delete from raid_parties where id = v_party.id;
    v_deleted_parties := v_deleted_parties + 1;
  end loop;

  delete from raid_tasks
  where temp_week_start_date is not null
    and temp_week_start_date < v_keep_week
    and raid_task_temp_reference_count(id) = 0;

  with deleted as (
    delete from raid_schedules
    where not coalesce(is_fixed, false)
      and coalesce(week_start_date, '') <> ''
      and week_start_date < v_keep_week
    returning id
  ) select count(*) into v_deleted_schedules from deleted;

  delete from share_links
  where expires_at < now() - interval '30 days'
     or (revoked_at is not null and revoked_at < now() - interval '30 days');

  return jsonb_build_object(
    'currentWeek', v_current_week,
    'restoredOverrides', v_restored,
    'restoredTempParties', v_marked_parties,
    'deletedSchedules', v_deleted_schedules,
    'deletedTempParties', v_deleted_parties
  );
end;
$$;

grant execute on function apply_task_pause_atomic(boolean, jsonb) to anon, authenticated;
grant execute on function clone_task_tree_atomic(boolean, uuid, uuid[]) to anon, authenticated;
grant execute on function raid_task_temp_reference_count(uuid) to anon, authenticated;
grant execute on function restore_raid_temp_changes(jsonb, uuid) to anon, authenticated;
grant execute on function restore_raid_temp_links_only(jsonb, uuid) to anon, authenticated;
grant execute on function restore_raid_schedule_override_atomic(uuid, text) to anon, authenticated;
grant execute on function delete_raid_schedule_atomic(uuid) to anon, authenticated;
grant execute on function apply_raid_task_mutations(jsonb) to anon, authenticated;
grant execute on function apply_raid_override_changes_atomic(jsonb, jsonb) to anon, authenticated;
grant execute on function delete_raid_task_and_links_atomic(uuid) to anon, authenticated;
grant execute on function reorder_sort_order_atomic(text, uuid[]) to anon, authenticated;
grant execute on function save_character_cores_atomic(jsonb) to anon, authenticated;
grant execute on function save_raid_group_order_atomic(text[]) to anon, authenticated;
grant execute on function save_raid_group_atomic(text, text, text, text, boolean, int) to anon, authenticated;
grant execute on function save_raid_preset_atomic(uuid, text, text, text, numeric, numeric, numeric, numeric, int) to anon, authenticated;
grant execute on function delete_raid_preset_atomic(uuid) to anon, authenticated;
grant execute on function delete_raid_group_atomic(text) to anon, authenticated;
grant execute on function delete_raid_party_atomic(uuid) to anon, authenticated;
grant execute on function save_raid_party_atomic(uuid, uuid, text, int, text, int) to anon, authenticated;
grant execute on function save_raid_schedule_order_atomic(jsonb) to anon, authenticated;
grant execute on function apply_party_generation_atomic(jsonb, uuid[], jsonb) to anon, authenticated;
grant execute on function update_raid_schedule_atomic(uuid, uuid, int, text, boolean, text) to anon, authenticated;
grant execute on function create_raid_temp_party_atomic(uuid, text, int, text, jsonb, jsonb, jsonb) to anon, authenticated;
grant execute on function set_raid_party_member_atomic(uuid, int, uuid, uuid[], jsonb, jsonb, jsonb) to anon, authenticated;
grant execute on function cleanup_raid_week_rollover_atomic() to anon, authenticated;

-- 성능 최적화용 인덱스 (중복 실행 안전)
create index if not exists idx_characters_account_sort on characters(account_id, sort_order, created_at);
create index if not exists idx_tasks_character_parent_sort on tasks(character_id, parent_id, sort_order, created_at);
create index if not exists idx_tasks_clone_group on tasks(clone_group_id);
create index if not exists idx_expedition_tasks_account_parent_sort on expedition_tasks(account_id, parent_id, sort_order, created_at);
create index if not exists idx_expedition_tasks_clone_group on expedition_tasks(clone_group_id);
create index if not exists idx_one_time_tasks_owner_sort on one_time_tasks(owner_type, owner_id, sort_order, created_at);
create index if not exists idx_one_time_tasks_completed on one_time_tasks(is_completed, completed_at);
create index if not exists idx_share_links_expires on share_links(expires_at) where revoked_at is null;
create index if not exists idx_raid_tasks_character_sort on raid_tasks(character_id, sort_order, created_at);
create index if not exists idx_raid_tasks_character_preset on raid_tasks(character_id, preset_id);
create index if not exists idx_raid_tasks_temp_week on raid_tasks(temp_week_start_date) where temp_week_start_date is not null;
create index if not exists idx_currencies_character_sort on currencies(character_id, sort_order, created_at);
create index if not exists idx_custom_popups_character_sort on custom_popups(character_id, sort_order, created_at);
create index if not exists idx_character_cores_character on character_cores(character_id);
create index if not exists idx_raid_presets_name_sort on raid_presets(name, sort_order, created_at);
create index if not exists idx_raid_parties_preset_sort on raid_parties(preset_id, sort_order, created_at);
create index if not exists idx_raid_party_members_party_slot on raid_party_members(party_id, slot_index);
create index if not exists idx_raid_schedules_party_day_sort on raid_schedules(party_id, day_of_week, sort_order, created_at);
create index if not exists idx_raid_schedules_week on raid_schedules(week_start_date, is_fixed, day_of_week, sort_order);
create index if not exists idx_raid_schedule_overrides_week on raid_schedule_overrides(week_start_date);
create index if not exists idx_raid_notice_comments_week_created on raid_notice_comments(week_start_date, created_at);
create index if not exists idx_party_generation_drafts_updated on party_generation_drafts(updated_at desc);
create index if not exists idx_discord_sent_messages_due on discord_sent_messages(kind, delete_after) where deleted_at is null;
create index if not exists idx_discord_sent_messages_week on discord_sent_messages(kind, week_start_date, created_at);

-- Multiple opening weekdays; legacy activate_day and existing progress stay untouched.
begin;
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
notify pgrst,'reload schema';
commit;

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

-- Requires 20261104_task_active_days.sql (included in 20261223_homework_update.sql).
begin;
alter table public.characters add column if not exists show_guardian_frontier boolean not null default true;
alter table public.characters add column if not exists guardian_frontier jsonb not null default '{}';
alter table public.tasks add column if not exists active_dates date[];
alter table public.expedition_tasks add column if not exists active_dates date[];
do $$
declare tab text;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    if not exists(select 1 from pg_constraint where conrelid=('public.'||tab)::regclass and conname=tab||'_active_dates_check') then
      execute format('alter table public.%I add constraint %I check (active_dates is null or
        (reset_type=''daily'' and active_days is null and activate_day is null and
         cardinality(active_dates)>0 and array_ndims(active_dates)=1 and array_position(active_dates,null) is null))',tab,tab||'_active_dates_check');
    end if;
  end loop;
end;
$$;
create or replace function public.task_shared_config(p_row jsonb)
returns jsonb language sql immutable as $$
  select coalesce(jsonb_object_agg(key,value), '{}'::jsonb) from jsonb_each(p_row)
  where key = any(array['name','icon_url','reset_type','reset_day','activate_day','active_days','active_dates',
    'count_max','count_daily_limit','rest_enabled','rest_max','rest_charge',
    'rest_consume','rest_threshold','rest_daily_limit']);
$$;
notify pgrst,'reload schema';
commit;

-- Shared labels are keyed by slot, not by the character's selected main.
begin;
alter table public.characters add column if not exists guardian_frontier jsonb not null default '{}';
alter table public.characters add column if not exists show_guardian_frontier boolean not null default true;
create table if not exists public.guardian_catalog (
  id integer primary key check (id=1),
  slots jsonb not null check (jsonb_typeof(slots)='array' and jsonb_array_length(slots)=3),
  revision integer not null default 0
);

-- Prefer a custom name over placeholders; never overwrite an edited catalog on rerun.
insert into public.guardian_catalog(id,slots)
select 1,jsonb_agg(jsonb_build_object(
  'name',coalesce(picked.label,'가디언 '||(slot+1)), 'icon_url',null
) order by slot)
from generate_series(0,2) as s(slot)
left join lateral (
  select btrim(c.guardian_frontier->'rows'->slot->>'name') as label
  from public.characters c
  where nullif(btrim(c.guardian_frontier->'rows'->slot->>'name'),'') <> '가디언 '||(slot+1)
  group by 1 order by count(*) desc,1 limit 1
) picked on true
on conflict(id) do nothing;

-- A shared edit and an optional character edit must succeed together.
create or replace function public.save_guardian_catalog_atomic(
  p_revision integer, p_slots jsonb, p_character_id uuid,
  p_original jsonb, p_progress jsonb
) returns integer language plpgsql set search_path=public,pg_temp as $$
declare next_revision integer;
begin
  if exists(select 1 from jsonb_array_elements(p_slots) as entry
    where coalesce(length(btrim(entry->>'name')),0) not between 1 and 40
       or jsonb_typeof(entry->'name') <> 'string'
       or (entry->>'icon_url' is not null and entry->>'icon_url' not like 'images/%'))
  then raise exception 'Invalid guardian catalog'; end if;
  update public.guardian_catalog set slots=p_slots,revision=revision+1
    where id=1 and revision=p_revision returning revision into next_revision;
  if not found then raise exception 'Guardian catalog changed' using errcode='40001'; end if;
  if p_progress is not null then
    update public.characters set guardian_frontier=p_progress
      where id=p_character_id and guardian_frontier=p_original;
    if not found then raise exception 'Guardian progress changed' using errcode='40001'; end if;
  end if;
  return next_revision;
end;
$$;
grant select,update on public.guardian_catalog to anon,authenticated;
grant execute on function public.save_guardian_catalog_atomic(integer,jsonb,uuid,jsonb,jsonb) to anon,authenticated;
notify pgrst,'reload schema';
commit;

-- https://cdn-lostark.game.onstove.com/uploadfiles/97f8fbe1de1f40a4ad8fd25d347c96f4.html
-- Prerequisite: 20260813_raid_integrity_followup.sql. Totals cover both gates.
begin;
alter table public.raid_presets add column if not exists min_combat_power numeric not null default 0 check (min_combat_power >= 0);

-- Keep the old RPC available to older clients. The preset owns the power requirement.
create or replace function public.save_raid_entry_atomic(
  p_preset_id uuid, p_name text, p_difficulty text, p_short_name text,
  p_entry_level numeric, p_min_combat_power numeric, p_clear_gold numeric,
  p_bound_gold numeric, p_bonus_gold numeric, p_sort_order int
) returns jsonb language plpgsql as $$
declare
  saved jsonb;
begin
  if p_entry_level < 0 or p_min_combat_power < 0 then raise exception 'Invalid raid requirement'; end if;
  if p_difficulty like '동료 %' and exists(select 1 from public.raid_parties where preset_id=p_preset_id) then
    raise exception '파티가 연결된 난이도는 동료 전용으로 변경할 수 없습니다';
  end if;
  saved := public.save_raid_preset_atomic(p_preset_id,p_name,p_difficulty,p_short_name,
    p_entry_level,p_clear_gold,p_bound_gold,p_bonus_gold,p_sort_order);
  update public.raid_presets r set min_combat_power=coalesce(p_min_combat_power,0)
    where r.id=(saved->>'id')::uuid returning to_jsonb(r) into saved;
  return saved;
end;
$$;
grant execute on function public.save_raid_entry_atomic(uuid,text,text,text,numeric,numeric,numeric,numeric,numeric,int) to anon,authenticated;

-- Party mode keeps the existing difficulty labels. Companion mode is never a party slot.
-- Match legacy presets in place so parties, schedules, hidden flags and short names survive.
lock table public.raid_presets in share row exclusive mode;
do $$
declare
  s record;
  old public.raid_presets%rowtype;
  rid uuid;
begin
  for s in select * from (values
    ('지평의 성당','마스터',     '3단계',1740,3900,50000,50000,16000,0),
    ('지평의 성당','하드',       '2단계',1715,2350,40000,40000,12800,1),
    ('지평의 성당','동료 마스터',null,  1740,3900,50000,50000,16000,2),
    ('지평의 성당','동료 하드',  null,  1715,2350,40000,40000,12800,3),
    ('지평의 성당','동료 노말',  '1단계',1700,1000,30000,30000, 9600,4),
    ('세르카','나이트메어',null,1765,6900,64000,16000,20480,0),
    ('세르카','마스터',    null,1740,4400,50000,25000,16000,1),
    ('세르카','하드',      null,1715,2650,42000,31500,13440,2),
    ('세르카','동료 마스터',null,1740,4400,50000,50000,16000,3),
    ('세르카','동료 하드',  null,1715,2650,42000,42000,13440,4),
    ('세르카','동료 노말','노말',1700,1250,30000,30000, 9600,5),
    ('벨가르딘','나이트메어',null,1790,8800,75000,    0,24000,0),
    ('벨가르딘','마스터',    null,1765,5700,62000,15500,19840,1),
    ('벨가르딘','하드',      null,1740,3400,50000,25000,16000,2),
    ('벨가르딘','동료 마스터',null,1765,5700,62000,62000,19840,3),
    ('벨가르딘','동료 하드',  null,1740,3400,50000,50000,16000,4),
    ('벨가르딘','동료 노말','노말',1715,2000,40000,40000,12800,5)
  ) as v(raid,diff,legacy,lv,power,total,bound,bonus,pos)
  loop
    if (select count(*) from public.raid_presets where name=s.raid and difficulty in (s.diff,s.legacy))>1 then
      raise exception '중복 난이도 확인 필요: % %',s.raid,s.diff;
    end if;
    select * into old from public.raid_presets where name=s.raid and difficulty in (s.diff,s.legacy);
    if old.id is not null and s.diff like '동료 %' and exists(select 1 from public.raid_parties where preset_id=old.id) then
      raise exception '기존 파티 확인 필요: % %',s.raid,old.difficulty;
    end if;
    rid:=coalesce(old.id,pg_catalog.gen_random_uuid());
    insert into public.raid_presets(id,name,difficulty,entry_level,min_combat_power,clear_gold,bound_gold,bonus_gold,sort_order)
      values(rid,s.raid,s.diff,s.lv,s.power,s.total,s.bound,s.bonus,s.pos)
      on conflict(id) do update set difficulty=excluded.difficulty,entry_level=excluded.entry_level,
        min_combat_power=excluded.min_combat_power,clear_gold=excluded.clear_gold,
        bound_gold=excluded.bound_gold,bonus_gold=excluded.bonus_gold,sort_order=excluded.sort_order;
    update public.raid_tasks t set name=s.raid,difficulty=s.diff,entry_level=s.lv,
      clear_gold=s.total,bound_gold=s.bound,bonus_gold=s.bonus
    where t.preset_id=rid or (t.preset_id is null and exists(
      select 1 from public.raid_schedule_overrides o
      join public.raid_schedules sch on sch.id=o.schedule_id
      join public.raid_parties p on p.id=sch.party_id
      cross join lateral jsonb_each(o.temp_changes->'removed') e
      where p.preset_id=rid and coalesce(e.value->>'taskId',e.value->>'task_id')=t.id::text
        and t.difficulty in (s.diff,s.legacy)
    ));
  end loop;
end;
$$;
notify pgrst,'reload schema';
commit;

-- Allow multiple event days within one weekly completion cycle.
begin;
do $$
declare tab text;
begin
  foreach tab in array array['tasks','expedition_tasks'] loop
    execute format('alter table public.%I drop constraint if exists %I',tab,tab||'_active_days_check');
    execute format('alter table public.%I add constraint %I check (
      active_days is null or (
        reset_type in (''daily'',''weekly'') and cardinality(active_days) between 1 and 7
        and array_position(active_days,null) is null and active_days <@ array[0,1,2,3,4,5,6]
      )
    )',tab,tab||'_active_days_check');
  end loop;
end;
$$;
commit;

-- Requires 20261226_raid_entry_requirements.sql and the existing raid integrity RPCs.
begin;
create or replace function public.edit_character_raid_atomic(
  p_task_id uuid, p_character_id uuid, p_previous_preset_id uuid, p_preset_id uuid
) returns jsonb language plpgsql security invoker set search_path=public,pg_temp as $$
declare
  t public.raid_tasks%rowtype;
  target public.raid_presets%rowtype;
  previous_name text;
  power numeric;
  cid text := p_character_id::text;
  draft public.party_generation_drafts%rowtype;
  choices jsonb;
  parties jsonb;
  detached int;
begin
  select combat_power into power from public.characters where id=p_character_id for update;
  if not found then raise exception '캐릭터를 찾지 못했습니다'; end if;
  select * into t from public.raid_tasks where id=p_task_id and character_id=p_character_id for update;
  if not found or t.preset_id is distinct from p_previous_preset_id then
    raise exception '레이드가 변경됐습니다. 새로고침 후 다시 시도하세요';
  end if;
  if t.temp_week_start_date is not null or public.raid_task_temp_reference_count(t.id)>0 then
    raise exception '임시 배치 또는 해제를 먼저 원복해주세요';
  end if;
  select * into target from public.raid_presets where id=p_preset_id for share;
  if not found then raise exception '난이도를 찾지 못했습니다'; end if;
  if coalesce(power,0)<target.min_combat_power then raise exception '전투력이 부족합니다'; end if;
  if target.id=t.preset_id then raise exception '현재 선택한 난이도입니다'; end if;
  if exists(
    select 1 from public.raid_tasks other left join public.raid_presets r on r.id=other.preset_id
    where other.character_id=p_character_id and other.id<>t.id and other.temp_week_start_date is null
      and (r.name=target.name or (other.preset_id is null and
        (other.name=target.name or other.name=target.name||' '||other.difficulty)))
  ) then raise exception '이미 등록된 레이드입니다'; end if;
  select name into previous_name from public.raid_presets where id=t.preset_id;
  previous_name:=coalesce(previous_name,t.name);

  -- Only free this character's old permanent slot. Never delete the party or the schedule.
  delete from public.raid_party_members m using public.raid_parties p
    where p.id=m.party_id and not coalesce(p.is_temporary,false)
      and m.character_id=p_character_id and p.preset_id=t.preset_id;
  get diagnostics detached = row_count;
  update public.raid_tasks set preset_id=target.id, name=target.name, difficulty=target.difficulty,
    entry_level=0,clear_gold=target.clear_gold,bound_gold=target.bound_gold,bonus_gold=target.bonus_gold
    where id=t.id returning * into t;

  -- Patch only the affected groups in the active workbench, preserving unrelated edits.
  select * into draft from public.party_generation_drafts order by updated_at desc limit 1 for update;
  if not found then
    insert into public.party_generation_drafts(id,data) values(gen_random_uuid(),'{}'::jsonb)
      returning * into draft;
  end if;
  choices:=coalesce(draft.data->'candidateMap'->cid,'{}'::jsonb);
  if previous_name<>target.name then
    choices:=choices||jsonb_build_object(previous_name,jsonb_build_object(
      'checked',false,'manual',true,'presetId',p_previous_preset_id));
  end if;
  choices:=choices||jsonb_build_object(target.name,jsonb_build_object(
    'checked',true,'manual',true,'presetId',target.id));
  select coalesce(jsonb_agg(
    case when r.name in (previous_name,target.name) and r.id<>target.id then
      jsonb_set(item,'{slots}',coalesce((select jsonb_agg(
        case when slot=to_jsonb(cid) then 'null'::jsonb else slot end order by n)
        from jsonb_array_elements(item->'slots') with ordinality as s(slot,n)),'[]'::jsonb))
    else item end order by pos),'[]'::jsonb) into parties
  from jsonb_array_elements(draft.data->'parties') with ordinality as d(item,pos)
  left join public.raid_presets r on r.id::text=item->>'preset_id';
  update public.party_generation_drafts set updated_at=clock_timestamp(),
    data=coalesce(draft.data,'{}'::jsonb)||jsonb_build_object(
      'candidateMap',coalesce(draft.data->'candidateMap','{}'::jsonb)||jsonb_build_object(cid,choices),
      'candidateChanges',coalesce(draft.data->'candidateChanges','{}'::jsonb)
        #- array[cid,previous_name] #- array[cid,target.name],
      'parties',parties)
  where id=draft.id;
  return jsonb_build_object('task',to_jsonb(t),'previousName',previous_name,'detached',detached,'draftId',draft.id);
end;
$$;
grant execute on function public.edit_character_raid_atomic(uuid,uuid,uuid,uuid) to anon,authenticated;
notify pgrst,'reload schema';
commit;

-- Growth checklists and extended skill settings. NULL uses the initial checklist; [] stays empty.
begin;
alter table public.characters add column if not exists skill_settings jsonb not null default '[]'::jsonb;
alter table public.characters add column if not exists growth_items jsonb;
alter table public.accounts add column if not exists skill_settings jsonb not null default '[]'::jsonb;
alter table public.accounts add column if not exists growth_items jsonb;

-- Compare in the request body rather than sending long skill codes in a URL filter.
create or replace function public.save_growth_list_atomic(
  p_scope text, p_owner_id uuid, p_field text, p_before jsonb, p_after jsonb
) returns void language plpgsql security invoker set search_path=public,pg_temp as $$
begin
  if jsonb_typeof(p_after) is distinct from 'array' then
    raise exception '목록 형식이 올바르지 않습니다';
  end if;
  if p_scope='character' and p_field='growth_items' then
    update public.characters set growth_items=p_after
    where id=p_owner_id and growth_items is not distinct from p_before;
  elsif p_scope='character' and p_field='skill_settings' then
    update public.characters set skill_settings=p_after
    where id=p_owner_id and skill_settings=p_before;
  elsif p_scope='account' and p_field='growth_items' then
    update public.accounts set growth_items=p_after
    where id=p_owner_id and growth_items is not distinct from p_before;
  elsif p_scope='account' and p_field='skill_settings' then
    update public.accounts set skill_settings=p_after
    where id=p_owner_id and skill_settings=p_before;
  else
    raise exception '저장 대상이 올바르지 않습니다';
  end if;
  if not found then
    raise exception '다른 창에서 변경된 목록입니다. 새로고침 후 다시 시도해주세요.';
  end if;
end;
$$;
grant execute on function public.save_growth_list_atomic(text,uuid,text,jsonb,jsonb) to anon,authenticated;
notify pgrst,'reload schema';
commit;

-- Run after 20261229_growth_notes.sql. No task or legacy growth data is deleted.
begin;
create table if not exists public.tracker_preferences (
  key text primary key,
  value text,
  revision bigint not null default 1
);
grant select,insert,update on public.tracker_preferences to anon,authenticated;

-- Tombstones prevent another browser importing obsolete settings after a reset.
create or replace function public.save_tracker_preference(p_key text,p_value text,p_revision bigint)
returns bigint language plpgsql security invoker set search_path=public,pg_temp as $$
declare result bigint;
begin
  if p_revision=0 then
    insert into public.tracker_preferences(key,value) values(p_key,p_value)
      on conflict do nothing returning revision into result;
  else
    update public.tracker_preferences set value=p_value,revision=revision+1
      where key=p_key and revision=p_revision returning revision into result;
  end if;
  if result is null then raise exception '다른 기기에서 설정이 변경되었습니다. 새로고침 후 다시 시도하세요.'; end if;
  return result;
end;
$$;
grant execute on function public.save_tracker_preference(text,text,bigint) to anon,authenticated;
notify pgrst,'reload schema';
commit;

-- Project-wide reference notes. Text and screenshots are saved as one row.
begin;
create table if not exists public.info_notes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(btrim(title)) between 1 and 120),
  category text not null default '' check (char_length(category)<=32),
  paragraphs text[] not null default array['']::text[],
  images text[] not null default '{}'::text[],
  revision integer not null default 1,
  updated_at timestamptz not null default now(),
  check (cardinality(paragraphs)=cardinality(images)+1),
  check (cardinality(images)<=10 and octet_length(array_to_string(images,''))<=4194304),
  check (octet_length(array_to_string(paragraphs,''))<=200000)
);
grant select,insert,update,delete on public.info_notes to anon,authenticated;

create or replace function public.info_notes_revision()
returns trigger language plpgsql set search_path=public,pg_temp as $$
begin
  new.revision:=old.revision+1;
  new.updated_at:=now();
  return new;
end;
$$;
drop trigger if exists info_notes_before_update on public.info_notes;
create trigger info_notes_before_update before update on public.info_notes
  for each row execute function public.info_notes_revision();
notify pgrst,'reload schema';
commit;
