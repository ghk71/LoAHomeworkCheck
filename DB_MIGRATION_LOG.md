# DB Migration Log

## 2026-12-25 - 가디언 이름·아이콘 공통 설정

- 기존 프론티어 환경은 `supabase/migrations/20261225_guardian_catalog.sql`을 SQL Editor에서 실행 후 HTML을 배포한다. Edge Function 변경은 없다.
- guardian_catalog 단일 행에 3개 슬롯의 이름·아이콘을 저장한다. 첫 실행 시 슬롯 순서대로 기본 이름을 제외한 최빈 이름을 채택하고 동률은 이름 순으로 정한다. 재실행 시 기존 공통 설정 및 개인 기록을 변경하지 않는다.
- save_guardian_catalog_atomic은 공통 설정과 선택 캐릭터의 진행 변경을 한 트랜잭션으로 저장하고, 이전 값이 다르면 취소한다.

## 2026-12-24 - 가디언 프론티어와 지정일 숙제

- 기존 다중 개최 요일 SQL 적용 후 `supabase/migrations/20261224_guardian_frontier_dates.sql` 전체를 한 번 실행하고 HTML을 배포한다. 미적용 환경에서는 먼저 `supabase/20261223_homework_update.sql`을 실행한다. 과거 SQL을 나중에 다시 실행했다면 이 마이그레이션을 마지막에 재실행한다.
- characters.show_guardian_frontier, guardian_frontier(jsonb)와 두 숙제 테이블의 active_dates(date[])를 추가하고 task_shared_config 허용 목록을 갱신한다. currencies 및 계정 기록은 변경하지 않는다.
- 지정일 및 휴식 충전을 알림에도 적용하려면 `send-homework-discord`를 재배포한다. 별도 주간 초기화 cron은 필요 없다.

## 기존 DB용 통합 실행: 다중 개최 요일 + 계정 기록

- 숙제 일괄 관리 RPC가 있는 기존 DB는 아래 두 개별 필수 SQL 대신 `supabase/20261223_homework_update.sql` 하나를 SQL Editor에서 실행할 수 있다. 신규 DB 설치용 schema.sql과는 별개다.
- 기본 `loa.merge_events = 'off'`는 기존 숙제를 그대로 유지한다. `'on'`으로 바꿔 실행하면 아래 선택 통합도 같은 트랜잭션에서 수행한다. 결과의 converted_tasks는 전환된 대표 숙제 수, paused_tasks는 일시중지된 수다. Discord 반영은 별도 재배포가 필요하다.

## 2026-12-23 - 계정 단계 기록

- 기록 탭은 `supabase/migrations/20261223_account_progress_records.sql` 전체 실행 필요. 기존 accounts를 참조하는 account_progress_records에 현재 단계, 목표, 이전 시즌 내역 및 동시 편집 확인용 revision을 저장한다. 계정 삭제 시 소속 기록도 삭제된다.
- 일일/주간 상단의 계정 숙제는 기존 expedition_tasks를 재사용한다. 데이터 이동, 재등록 또는 Edge Function 재배포는 필요 없다.

## 2026-11-04 - 여러 개최 요일 숙제

- 필수: `supabase/migrations/20261104_task_active_days.sql` 전체 실행. 기존 숙제 일괄 관리(20261008) SQL 적용 환경 기준이며 tasks/expedition_tasks에 nullable int[] `active_days`를 추가하고 공통 설정 RPC의 허용 컬럼을 확장합니다. null은 기존 활성화 규칙 유지, 배열은 일일 초기화에만 사용합니다.
- 선택: `supabase/migrations/20261104_merge_account_event_tasks_optional.sql` 실행. 계정별 `카오스게이트 (목)` / `필드보스 (금요일)`처럼 요일 접미사가 있는 단순 루트 체크 숙제만 통합합니다. `account_event_task_backup_20261104`에 원본 전체를 백업하고 대표 행은 다중 요일로 변경, 나머지는 일시중지합니다. 영구 삭제하지 않습니다.
- 통합은 오늘 06:00 이후 완료 이력을 대표 행으로 보존합니다. 하위/휴식/횟수/이미 중지한 숙제와 이미 다중 요일로 전환한 계정의 같은 이벤트는 제외합니다. 이름 형식이 다른 항목은 직접 수정해야 합니다. 반복 실행 시 이미 백업된 행을 재처리하지 않습니다.
- `send-homework-discord`를 재배포해야 Discord 집계도 개최 요일을 따릅니다. 운영 DB 적용/배포는 에이전트가 수행하지 않았습니다.

Supabase 스키마 변경 이력을 기록한다.

## 작성 규칙

스키마를 바꿀 때마다 아래 형식으로 추가한다.

```md
## YYYY-MM-DD - 제목

### 변경
- 추가/수정한 테이블 또는 컬럼

### SQL
```sql
ALTER TABLE ...
```

### 적용 여부
- Supabase SQL Editor 실행 여부

### 관련 기능
- 어떤 기능 때문에 필요한지
```

---

## 2026-04-28 - currencies.icon_url 추가

### 변경

`currencies` 테이블에 이미지 아이콘 URL 저장 컬럼 추가.

### SQL

```sql
ALTER TABLE currencies ADD COLUMN IF NOT EXISTS icon_url TEXT;
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- 재화별 이미지 아이콘 표시

---

## 2026-04-28 - raid_tasks.receive_bound 추가

### 변경

`raid_tasks` 테이블에 귀속골드 수령 여부 컬럼 추가.

### SQL

```sql
ALTER TABLE raid_tasks ADD COLUMN IF NOT EXISTS receive_bound BOOLEAN DEFAULT TRUE;
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- index.html 레이드 숙제의 귀속골드 토글

---

## 2026-04-29 - tasks.clone_group_id / expedition_tasks.clone_group_id 추가

### 변경

복제된 숙제 묶음을 이름이 아니라 안정적인 그룹 ID로 추적하기 위해 컬럼과 인덱스 추가.

### SQL

```sql
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS clone_group_id UUID;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS clone_group_id UUID;
CREATE INDEX IF NOT EXISTS idx_tasks_clone_group ON tasks(clone_group_id);
CREATE INDEX IF NOT EXISTS idx_expedition_tasks_clone_group ON expedition_tasks(clone_group_id);
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- 일일/주간 숙제 복제본 일괄 삭제 대상 조회
- 원정대 숙제 복제본 일괄 삭제 대상 조회

## 2026-04-29 - tasks / expedition_tasks 휴식 게이지 컬럼 추가

### 변경
일반 숙제와 원정대 숙제에 휴식 게이지 설정과 현재 상태를 저장하는 컬럼을 추가.

### SQL

```sql
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_enabled BOOLEAN DEFAULT FALSE;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_current INT DEFAULT 0;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_max INT DEFAULT 200;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_charge INT DEFAULT 20;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_consume INT DEFAULT 40;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_threshold INT DEFAULT 40;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_daily_limit INT DEFAULT 1;
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_last_processed_at TIMESTAMPTZ;

ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_enabled BOOLEAN DEFAULT FALSE;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_current INT DEFAULT 0;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_max INT DEFAULT 200;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_charge INT DEFAULT 20;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_consume INT DEFAULT 40;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_threshold INT DEFAULT 40;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_daily_limit INT DEFAULT 1;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_last_processed_at TIMESTAMPTZ;
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- 휴식 게이지 기반 숙제 활성화/비활성화
- 리셋 시 미완료 충전, 완료 시 충분한 게이지에 한해 소모

## 2026-04-29 - raid_notice_comments 추가

### 변경

주차별 공지 아래 댓글을 저장하기 위한 `raid_notice_comments` 테이블과 주차/작성일 인덱스 추가.

### SQL

```sql
CREATE TABLE IF NOT EXISTS raid_notice_comments(
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  week_start_date TEXT NOT NULL,
  author_name TEXT DEFAULT '익명',
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE raid_notice_comments DISABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS idx_raid_notice_comments_week_created
ON raid_notice_comments(week_start_date, created_at);
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- `raid.html` 주간 공지 아래 주차별 댓글 표시
- 공유 링크 뷰어에서도 댓글 작성 가능
- 미래 주차 공지/일정으로 이동해 미리 댓글 작성 가능

## 2026-04-29 - characters 섹션 표시 설정 컬럼 추가

### 변경

캐릭터별로 `index.html`의 레이드 숙제, 재화 현황, 커스텀 노트 섹션 표시 여부를 저장하는 컬럼 추가.

### SQL

```sql
ALTER TABLE characters ADD COLUMN IF NOT EXISTS show_raid_tasks BOOLEAN DEFAULT TRUE;
ALTER TABLE characters ADD COLUMN IF NOT EXISTS show_currencies BOOLEAN DEFAULT TRUE;
ALTER TABLE characters ADD COLUMN IF NOT EXISTS show_custom_notes BOOLEAN DEFAULT TRUE;
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- 캐릭터별 레이드 숙제 섹션 숨김/표시
- 캐릭터별 재화 현황 섹션 숨김/표시
- 캐릭터별 커스텀 노트 섹션 숨김/표시

## 2026-04-29 - raid_group_settings 추가

### 변경

`raid.html`의 레이드 그룹 아이콘과 색상을 브라우저 `localStorage`가 아니라 Supabase DB에 저장하기 위한 테이블 추가.

### SQL

```sql
CREATE TABLE IF NOT EXISTS raid_group_settings(
  name TEXT PRIMARY KEY,
  icon_url TEXT,
  color TEXT DEFAULT '#4caf50',
  updated_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE raid_group_settings DISABLE ROW LEVEL SECURITY;
```

### 적용 여부

수동 확인 필요.

### 관련 기능

- 레이드 그룹명 앞 아이콘을 모든 컴퓨터에서 동일하게 표시
- 레이드 그룹 색상 DB 저장
- 기존 `la_gicon_*`, `la_gc_*`, `la_raid_groups` localStorage 값의 DB 이전
## 2026-04-30 - characters 전투력 컬럼 추가

### 목적
- 캐릭터 정보에 아이템 레벨/직업/캐릭터명 외 전투력 값을 저장하고, 파티 구성/주간 일정/현황 화면에서 함께 표시하기 위함.

### SQL
```sql
alter table characters add column if not exists combat_power numeric default 0;
```

### 적용 파일
- `schema.sql`
- `index.html` 내부 초기 SQL

## 2026-05-04 - accounts 필터 숨김 컬럼 추가

### 목적
- 특정 계정을 코어/레이드 현황/파티 현황/공유 링크의 캐릭터 필터에서 제외하되, 파티 구성과 주간 일정 구성 데이터에는 그대로 남기기 위함.

### SQL
```sql
alter table accounts add column if not exists hide_from_filters boolean default false;
```

### 적용 파일
- `schema.sql`
- `index.html`
- `core.html`
- `overview.html`
- `raid.html`
- `parties.html`

## 2026-05-04 - characters 아제나의 축복 컬럼 추가

### 목적
- 캐릭터별 아제나의 축복 적용 여부를 저장하고 `index.html` 캐릭터 카드에 아이콘 배지로 표시하기 위함.

### SQL
```sql
alter table characters add column if not exists azena_blessing boolean default false;
```

### 적용 파일
- `schema.sql`
- `index.html`
## 2026-05-06 - share_links 짧은 공유 링크 테이블 추가

### 목적
- 기존 `?viewer=` 공유 링크에 Supabase URL/key payload가 포함되어 길어지는 문제를 줄이기 위해 짧은 토큰 기반 공유 링크를 저장.

### SQL
```sql
create table if not exists share_links(
  token text primary key,
  payload jsonb not null,
  created_at timestamptz default now()
);
```

## 2026-05-07 - 휴식 게이지 현재 사이클 소모량 컬럼 추가

휴식 게이지 숙제 완료 시 즉시 소모하고, 완료 체크 해제 시 정확히 소모량을 반납하기 위한 컬럼입니다.

```sql
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_consumed_current_cycle INT DEFAULT 0;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_consumed_current_cycle INT DEFAULT 0;
```

## 2026-05-10 - 주차 전용 임시 파티 컬럼 추가

주간 일정의 미배치 파티 패널에서 이번 주에만 쓰는 임시 파티를 만들기 위한 컬럼입니다.

```sql
ALTER TABLE raid_parties ADD COLUMN IF NOT EXISTS is_temporary BOOLEAN DEFAULT FALSE;
ALTER TABLE raid_parties ADD COLUMN IF NOT EXISTS temp_week_start_date TEXT;
```

## 2026-05-10 - 고정 일정 주차별 위치 오버라이드 컬럼 추가

고정 일정의 원본 요일/시간은 유지하면서 특정 주에만 드래그 위치를 바꾸기 위한 컬럼입니다.

```sql
ALTER TABLE raid_schedule_overrides ADD COLUMN IF NOT EXISTS schedule_overrides JSONB DEFAULT '{}';
```

### 적용 파일
- `schema.sql`
- `raid.html`
- `supabase/functions/create-share-link/index.ts`
- `supabase/functions/resolve-share/index.ts`

## 2026-05-26 - 미완료 숙제 Discord 자동 전송 Cron

### 목적
- 매주 화요일 오후 8시(KST)에 `send-homework-discord` Edge Function을 호출해 미완료 캐릭터 숙제 / 주간·월간 숙제 / 계정 숙제 요약을 Discord Webhook으로 전송.

### 사전 준비
- `supabase/functions/send-homework-discord/index.ts` 배포.
- Supabase Edge Function Secret 설정:
  - `DISCORD_HOMEWORK_WEBHOOK_URL` 또는 기존 `DISCORD_RAID_WEBHOOK_URL`
  - `SUPABASE_SERVICE_ROLE_KEY`
- Supabase Vault Secret 설정:

```sql
select vault.create_secret('https://프로젝트-ref.supabase.co', 'project_url');
select vault.create_secret('프로젝트 anon/publishable key', 'publishable_key');
```

### SQL

```sql
create extension if not exists pg_cron with schema extensions;
create extension if not exists pg_net with schema extensions;

select cron.schedule(
  'send-homework-discord-tue-20-kst',
  '0 11 * * 2',
  $$
  select
    net.http_post(
      url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/send-homework-discord',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'publishable_key')
      ),
      body := '{"source":"cron","includeFilterHidden":false}'::jsonb
    ) as request_id;
  $$
);
```

### 적용 여부
- 수동 확인 필요.

## 2026-06-24 - index 일회용 숙제 테이블

### 목적
- `index.html`의 캐릭터 숙제, 주간/월간 숙제, 계정 숙제 카드 우측에 표시되는 일회용 체크리스트를 저장합니다.
- 완료 체크한 항목은 즉시 숨기고, 다음 일일 초기화 시각(대한민국 기준 오전 6시) 이후 로드 시 DB에서 삭제합니다.

### SQL

```sql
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

alter table one_time_tasks disable row level security;

create index if not exists idx_one_time_tasks_owner_sort
on one_time_tasks(owner_type, owner_id, sort_order, created_at);

create index if not exists idx_one_time_tasks_completed
on one_time_tasks(is_completed, completed_at);
```

### 적용 파일
- `schema.sql`
- `index.html`

### 적용 여부
- 수동 확인 필요.

## 2026-05-26 - 레이드 디스코드 전송 줄임말 및 Cron Vault 점검

### 변경
- `raid_group_settings.short_name` 컬럼을 추가했습니다.
- `raid.html` 레이드 그룹 추가/수정 모달에서 디스코드 전송용 줄임말을 직접 입력할 수 있습니다.
- `send-raid-discord`는 레이드 그룹의 `short_name`을 우선 사용하고, 값이 없으면 기존 레이드명을 사용합니다.

```sql
alter table raid_group_settings add column if not exists short_name text;
```

### Cron 장애 확인
- `send-homework-discord-tue-20-kst` Cron 실패 원인은 JWT 체크보다 먼저 `project_url`, `publishable_key` Vault Secret 조회 결과가 `null`인 것입니다.
- `pg_net` 오류의 핵심은 `url := null` 및 `Authorization := null`입니다.
- Supabase SQL Editor 또는 Vault 화면에서 아래 두 Secret을 먼저 채워야 합니다.

```sql
-- 값은 실제 프로젝트 값으로 교체해서 적용
select vault.create_secret('https://wmritejklhggnzcwoxse.supabase.co', 'project_url');
select vault.create_secret('<legacy anon key 또는 publishable key>', 'publishable_key');
```

### JWT 설정 메모
- Edge Function의 `Verify JWT with legacy secret`을 끄면 Cron 요청에서 Authorization 헤더가 없어도 호출은 가능해질 수 있습니다.
- 다만 현재 실패는 URL 자체가 `null`이라서, JWT 설정을 바꾸기 전에 `project_url` Vault Secret은 반드시 필요합니다.
- JWT를 끈 상태로 운영하려면 공개 호출 가능성이 생기므로, 별도 Cron Secret 헤더 검증을 추가하는 것이 더 안전합니다.

### 적용 여부
- `raid_group_settings.short_name`은 이후 난이도 기준 줄임말로 대체되어 현재 기능에서는 사용하지 않습니다.
- Vault Secret 적용 필요.

## 2026-05-27 - 디스코드 전송 줄임말 기준 변경

### 변경
- 레이드 디스코드 전송 줄임말 기준을 레이드 그룹(`raid_group_settings`)이 아니라 난이도(`raid_presets`) 기준으로 변경했습니다.
- 캐릭터별 디스코드 전송 줄임말을 `characters.short_name`에 저장합니다.
- 줄임말이 없으면 기존 이름을 그대로 사용합니다.

```sql
alter table raid_presets add column if not exists short_name text;
alter table characters add column if not exists short_name text;
```

### 메모
- 이전에 `raid_group_settings.short_name`을 적용했다면 남아 있어도 현재 기능에서는 사용하지 않습니다.
- 새 메시지 생성은 `raid_presets.short_name`을 우선 사용하고, 없으면 `레이드명 + 난이도`를 사용합니다.

## 2026-05-26 - Discord 전송 메시지 예약 삭제

### 목적
- `send-raid-discord`로 보낸 레이드 일정 메시지는 매주 화요일 22:00(KST)에 삭제.
- `send-homework-discord`로 보낸 미완료 숙제 메시지는 매주 수요일 06:00(KST)에 삭제.
- Discord Webhook 메시지 삭제를 위해 전송 시 message id를 저장.

### SQL

```sql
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

alter table discord_sent_messages disable row level security;

create index if not exists idx_discord_sent_messages_due
on discord_sent_messages(kind, delete_after)
where deleted_at is null;

create index if not exists idx_discord_sent_messages_week
on discord_sent_messages(kind, week_start_date, created_at);
```

### Cron SQL

```sql
create extension if not exists pg_cron with schema extensions;
create extension if not exists pg_net with schema extensions;

-- 화요일 22:00 KST = 화요일 13:00 UTC
select cron.schedule(
  'delete-raid-discord-messages-tue-22-kst',
  '0 13 * * 2',
  $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/delete-discord-messages',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'publishable_key')
    ),
    body := '{"kind":"raid"}'::jsonb
  ) as request_id;
  $$
);

-- 수요일 06:00 KST = 화요일 21:00 UTC
select cron.schedule(
  'delete-homework-discord-messages-wed-06-kst',
  '0 21 * * 2',
  $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/delete-discord-messages',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'publishable_key')
    ),
    body := '{"kind":"homework"}'::jsonb
  ) as request_id;
  $$
);
```

### 적용 파일
- `schema.sql`
- `supabase/functions/send-raid-discord/index.ts`
- `supabase/functions/send-homework-discord/index.ts`
- `supabase/functions/delete-discord-messages/index.ts`
- `supabase/functions/delete-discord-messages/cron.sql`

### 적용 여부
- 수동 확인 필요.

## 2026-05-26 - 레이드 일정 자동 전송 체크 Cron

### 목적
- 매주 수요일 10:00(KST)에 이번 주 레이드 일정 메시지를 보냈는지 확인.
- 아직 보내지 않았고, `raid.html` 우측 `미배치 파티` 목록이 비어 있으면 `send-raid-discord` 자동 호출.
- 10:00에 미배치 파티가 하나라도 있으면 보내지 않고, 수요일 18:00(KST)에 같은 조건을 다시 확인.

### 판정 기준
- `raid.html`의 `unplacedPartiesForWeek()`와 같은 기준입니다.
- 이번 주에 유효한 `raid_parties` 중 `raid_schedules`에 배치되지 않은 파티가 1개라도 있으면 전송하지 않습니다.
- 임시 파티는 `temp_week_start_date = 이번 주`인 경우만 이번 주 파티로 봅니다.
- 고정 일정은 항상 배치된 일정으로 봅니다.
- 비고정 일정은 이번 주 생성된 일정만 배치된 일정으로 봅니다.

### 추가/변경
- `discord_sent_messages.week_start_date` 컬럼으로 이번 주 레이드 메시지를 이미 보냈는지 판정합니다.

```sql
alter table discord_sent_messages add column if not exists week_start_date text;

create index if not exists idx_discord_sent_messages_week
on discord_sent_messages(kind, week_start_date, created_at);
```

### Cron SQL

```sql
create extension if not exists pg_cron with schema extensions;
create extension if not exists pg_net with schema extensions;

-- 수요일 10:00 KST = 수요일 01:00 UTC
select cron.schedule(
  'auto-send-raid-discord-wed-10-kst',
  '0 1 * * 3',
  $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/auto-send-raid-discord',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'publishable_key')
    ),
    body := '{"source":"cron-wed-10"}'::jsonb
  ) as request_id;
  $$
);

-- 수요일 18:00 KST = 수요일 09:00 UTC
select cron.schedule(
  'auto-send-raid-discord-wed-18-kst',
  '0 9 * * 3',
  $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/auto-send-raid-discord',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'publishable_key')
    ),
    body := '{"source":"cron-wed-18"}'::jsonb
  ) as request_id;
  $$
);
```

### 적용 파일
- `schema.sql`
- `supabase/functions/auto-send-raid-discord/index.ts`
- `supabase/functions/auto-send-raid-discord/cron.sql`
- `supabase/functions/send-raid-discord/index.ts`
- `supabase/functions/send-homework-discord/index.ts`

### 적용 여부
- 수동 확인 필요.

## 2026-06-23 - 파티 생성 작업안 저장 테이블

### 목적
- `party_generation.html`에서 raid.html 파티 구성을 불러와 수동 배치 작업안을 만들고, 적용 전 작업안을 DB에 저장/불러오기 위해 사용합니다.
- 실제 raid/preset 삭제가 아니라 파티 생성 화면의 작업안 JSON만 저장합니다.

### SQL

```sql
create table if not exists party_generation_drafts(
  id uuid default uuid_generate_v4() primary key,
  name text default '기본 파티 생성안',
  data jsonb default '{}'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table party_generation_drafts disable row level security;

create index if not exists idx_party_generation_drafts_updated
on party_generation_drafts(updated_at desc);
```

### 적용 파일
- `schema.sql`
- `party_generation.html`

### 적용 여부
- 수동 확인 필요.

## 2026-06-24 - 레이드/난이도 숨김 컬럼

### 목적
- `raid.html` 파티 구성의 레이드 목록에서 레이드 그룹 또는 특정 난이도를 삭제하지 않고 숨김/표시 전환하기 위해 사용합니다.
- 숨김은 목록 표시만 제어하며, 기존 파티/일정/레이드 숙제 데이터는 삭제하지 않습니다.

### SQL

```sql
alter table raid_presets add column if not exists hidden boolean default false;
alter table raid_group_settings add column if not exists hidden boolean default false;
```

### 적용 파일
- `schema.sql`
- `raid.html`

### 적용 여부
- 수동 확인 필요.

## 2026-06-28 - 주간 누적 / 일일 제한 숙제 컬럼

### 목적
- `index.html` 숙제 타입에 “주간 총 목표 횟수”와 “일일 최대 횟수”를 함께 관리하는 타입을 추가하기 위해 사용합니다.
- 예: 주간 총 9회, 하루 최대 3회인 숙제를 3일에 나누어 채울 수 있습니다.

### SQL

```sql
alter table tasks add column if not exists count_daily_current int default 0;
alter table tasks add column if not exists count_daily_limit int default null;
alter table tasks add column if not exists count_daily_last_reset_at timestamptz;

alter table expedition_tasks add column if not exists count_current int default 0;
alter table expedition_tasks add column if not exists count_max int default null;
alter table expedition_tasks add column if not exists count_daily_current int default 0;
alter table expedition_tasks add column if not exists count_daily_limit int default null;
alter table expedition_tasks add column if not exists count_daily_last_reset_at timestamptz;
```

### 적용 파일
- `schema.sql`
- `index.html`

### 적용 여부
- 수동 확인 필요.

## 2026-08-13 - 숙제 일시중지 컬럼

### 목적
- 캐릭터 숙제와 계정 숙제를 삭제하지 않고 수동으로 일시중지합니다.
- 일시중지된 숙제는 화면 표시, 완료 집계, 자동 초기화, 휴식 게이지 처리 및 디스코드 미완료 집계에서 제외합니다.

### SQL

```sql
alter table tasks add column if not exists is_paused boolean default false;
alter table expedition_tasks add column if not exists is_paused boolean default false;
```

### 적용 파일
- `schema.sql`
- `index.html`
- `supabase/functions/send-homework-discord/index.ts`

### 적용 여부
- 2026-08-13 라이브 REST 스키마 조회 결과 두 테이블 모두 아직 컬럼 미적용(HTTP 400).
- Supabase SQL Editor에서 위 SQL을 실행한 뒤 Edge Function `send-homework-discord`를 재배포해야 함.

## 2026-08-13 - 데이터 무결성 RPC / 일회용 숙제 정리 / 공유 링크 수명

### 목적
- 숙제 일시중지와 관련 상위·하위 완료 갱신을 한 트랜잭션으로 처리합니다.
- 레이드 일정 삭제 또는 override 초기화 시 임시 멤버의 `raid_tasks` 복원과 일정 변경을 한 트랜잭션으로 처리합니다.
- 계정/캐릭터 삭제 시 polymorphic `one_time_tasks.owner_id`의 orphan 행을 트리거로 정리합니다.
- 공유 링크에 `expires_at`, `revoked_at`을 추가해 만료와 즉시 철회를 지원합니다.

### SQL
- 전체 실행 SQL: `supabase/migrations/20260813_integrity_and_share_links.sql`
- 같은 정의는 최신 `schema.sql`에도 포함되어 있습니다.
- 기존 orphan 일회용 숙제는 마이그레이션 실행 중 한 번 정리됩니다.

### Edge Function 재배포
- `create-share-link`
- `resolve-share`

### 적용 파일
- `schema.sql`
- `supabase/migrations/20260813_integrity_and_share_links.sql`
- `index.html`
- `raid.html`
- `parties.html`
- `supabase/functions/create-share-link/index.ts`
- `supabase/functions/resolve-share/index.ts`

### 적용 여부
- 수동 적용 및 Edge Function 재배포 필요.

## 2026-08-13 - 레이드/숙제 원자성 및 주차 무결성 후속 마이그레이션

### 목적
- 루트 숙제와 모든 하위 숙제를 한 트랜잭션으로 복제합니다.
- 완료/휴식/일시중지와 상위 숙제 완료 동기화를 한 요청으로 저장합니다.
- 파티 생성 적용, 레이드 그룹/난이도/파티/일정/멤버 변경을 원자적 RPC로 처리합니다.
- 임시 멤버와 임시 파티 기록을 주차별로 분리하고, 과거 기록은 3주 보존하면서 전역 레이드 숙제 연결은 새 주에 즉시 복원합니다.
- 대량 조회를 위한 주차/소유자/정렬 인덱스를 추가합니다.

### 적용 순서
1. `supabase/migrations/20260813_integrity_and_share_links.sql`
2. `supabase/migrations/20260813_raid_integrity_followup.sql`

두 번째 파일은 첫 번째 파일의 함수 일부를 최신 정의로 교체하므로 반드시 위 순서를 지킵니다. 두 파일은 모두 중복 실행 가능한 `if not exists`, `create or replace` 형태입니다.

### 주요 추가 RPC
- `clone_task_tree_atomic`
- `raid_task_temp_reference_count`
- `restore_raid_temp_links_only`
- `apply_raid_task_mutations`
- `apply_raid_override_changes_atomic`
- `delete_raid_task_and_links_atomic`
- `save_raid_group_atomic`, `save_raid_preset_atomic`, `save_raid_party_atomic`
- `apply_party_generation_atomic`
- `update_raid_schedule_atomic`
- `create_raid_temp_party_atomic`, `set_raid_party_member_atomic`
- `cleanup_raid_week_rollover_atomic`

### 적용 여부
- 저장소 SQL 작성 완료.
- 실제 Supabase SQL Editor 적용 및 RPC 수동 검증 필요.

## 2026-08-18 - 하위 숙제 동시 완료 시 상위 완료 일관성

### 목적
- 여러 하위 숙제를 빠르게 완료할 때 서로 다른 요청이 오래된 상위 완료값을 덮어쓰는 경쟁 상태를 방지합니다.
- 변경된 자식 숙제를 저장한 뒤 관련 부모 행을 고정된 순서로 잠그고, 실제 DB의 활성 하위 숙제를 기준으로 모든 조상 완료 상태를 다시 계산합니다.

### 적용 순서
1. `supabase/migrations/20260813_integrity_and_share_links.sql`
2. `supabase/migrations/20260813_raid_integrity_followup.sql`
3. `supabase/migrations/20260818_parent_task_completion_consistency.sql`

### 적용 파일
- `schema.sql`
- `supabase/migrations/20260818_parent_task_completion_consistency.sql`
- `index.html`

### 적용 여부
- 저장소 SQL 작성 완료.
- 실제 Supabase SQL Editor 적용 및 빠른 연속 완료 수동 검증 필요.

## 2026-10-01 - 같은 복제 그룹 숙제 설정 일괄 수정

- 적용 파일: `supabase/migrations/20261001_task_group_settings.sql` (`schema.sql`에도 동일 함수 반영)
- 추가 RPC: `update_task_group_settings_atomic(boolean, uuid, uuid, uuid[], jsonb)`
- 현재 숙제를 포함한 선택 대상의 `clone_group_id`를 행 잠금 후 확인하고, 허용한 공통 설정만 같은 트랜잭션에서 저장합니다.
- 이름/아이콘/초기화/활성화/유형 설정만 수정하며, 완료 기록/현재 횟수/휴식 게이지/중지 여부/소유자/부모/정렬은 변경할 수 없습니다.
- 미리보기 이후 대상 삭제 또는 그룹 변경 시 일부만 저장하지 않고 전체 요청을 실패시킵니다.
- 기존 테이블/컬럼을 사용하므로 데이터 이관과 Edge Function 배포는 필요하지 않습니다. 기존 2026-08 SQL 적용 환경은 이번 파일만 추가 실행합니다.
- 로컬 PostgreSQL(PGlite)에서 캐릭터/계정 양쪽 테이블, 진행도 보존, 다른 그룹/삭제 대상 차단 및 강제 실패 롤백 검증 통과. 실제 Supabase에는 적용하지 않았습니다.

## 2026-10-08 - 숙제 일괄 구성 및 부모 연결 보정

- 적용 파일: `supabase/migrations/20261008_task_batch_workflow.sql`. `schema.sql`에도 동일 정의 반영.
- 기존 2026-10-01 SQL 이후 실행하고, 성공한 뒤 새 HTML을 배포합니다. 실제 운영 적용은 아직 하지 않았습니다.
- 원본 백업 `task_lineage_backup_20261008`, 중복 요청 방지 `task_batch_requests`를 추가합니다.
- `clone_group_id`를 하위 단계까지 보정하되 기존 행 ID/부모/진행 상태는 유지합니다. 동일 부모 그룹·설정·소유자별 유일성으로 확정할 수 없는 항목은 별도 그룹으로 남깁니다.
- `create_task_bundle_atomic`, `delete_task_selection_atomic`, `save_task_settings_atomic`, `repair_task_parent_links_atomic` 추가. 기존 복제/그룹 설정 RPC를 부모 인식 및 원본 제외 선택 수정 가능 버전으로 교체합니다.
- 모든 생성/삭제/복구는 트랜잭션으로 처리하며, 같은 테이블의 구조 변경은 직렬화합니다. 요청 재시도와 이미 생성된 구성 ID의 중복 삽입을 차단합니다.
- 상세 적용/점검 및 복구 제한: `docs/task_batch_migration.md`.

## 2026-10-21 - 숙제 생성/복제 UUID 함수 검색 경로 복구

- 사용자 오류 `42883: function uuid_generate_v4() does not exist`에 대한 복구 파일: `supabase/migrations/20261021_task_uuid_search_path.sql`.
- 20261008 SQL이 이미 적용된 DB에서는 이번 파일만 추가 실행합니다. `task_insert_node`와 `task_ensure_copy_node`의 UUID 생성을 `pg_catalog.gen_random_uuid()`로 교체합니다. 기존 행/그룹/진행/요청 기록을 변경하지 않습니다.
- 함수 두 개 교체와 PostgREST 캐시 갱신을 한 트랜잭션으로 수행합니다. 선행 RPC 존재 여부를 검사하고 반복 적용 가능합니다.
- 신규 설치용 20261008 SQL과 schema.sql의 동일 함수 및 초기 그룹 UUID 생성도 교체했습니다. 다른 레이드 기능이나 테이블 기본값은 변경하지 않았습니다.
- 로컬 PGlite에서 확장 함수가 public 밖에 있을 때의 생성/복제 오류를 재현하고 복구, 반복 적용, 기존 데이터 보존을 검증했습니다. 운영 Supabase에는 직접 적용하지 않았습니다.

## 2026-11-03 - 캐릭터별 스킬 세팅

- 실행 파일: `supabase/migrations/20261103_character_skill_settings.sql`. 기존 characters 테이블이 있는 프로젝트에서 파일 전체를 SQL Editor로 실행합니다. schema.sql에도 동일 컬럼 정의를 추가했습니다.
- `characters.skill_settings jsonb not null default '[]'::jsonb` 추가. 각 행은 `{id, name, code}`이며 배열 순서가 표시 순서입니다. 기존 캐릭터는 빈 목록에서 시작하고 기존 숙제/레이드/캐릭터 정보는 변경하지 않습니다.
- 설정 목록만 단일 UPDATE로 저장하며 읽었던 JSON과 현재 JSON이 일치할 때만 갱신합니다. 다른 창의 변경 또는 삭제로 일치 행이 없으면 저장을 중단하고 입력을 보존합니다.
- 새 테이블/RPC/Edge Function은 없습니다. 캐릭터 삭제 시 세팅도 같은 행과 함께 제거됩니다. 주기 초기화에 포함하지 않습니다.
- 로컬 PGlite에서 반복 마이그레이션/기존 세팅 보존/조건부 저장을 검증했습니다. 운영 DB에는 직접 적용하지 않았습니다.

## 2026-12-26 - 레이드 입장 조건 및 2부 보상

- 기존 레이드 원자적 RPC가 설치된 프로젝트에서 `supabase/migrations/20261226_raid_entry_requirements.sql` 전체를 SQL Editor로 실행한다. 신규 설치 schema.sql에는 포함되어 있다.
- raid_presets.min_combat_power(기본 0)와 save_raid_entry_atomic 추가. 기존 save_raid_preset_atomic을 호출해 연결된 숙제도 같은 트랜잭션에서 변경한다.
- 지평의 성당 3/2/1단계는 마스터/하드/동료 노말, 세르카와 벨가르딘 노말은 동료 노말로 전환한다. 파티 난이도는 기존 이름 형식, 동료는 '동료 ' 접두사를 쓴다. 공식 17종의 입장 조건, 양 관문 합계, 귀속액, 더보기 비용과 순서를 설정한다. 재실행 시 공식값으로 다시 설정하며 중복 난이도나 동료 전환 대상의 기존 파티가 있으면 전체 롤백한다.
- 프리셋 ID, 줄임말, 숨김, 파티와 숙제 완료 상태는 유지한다. 4막, 종막 등 표에 없는 레이드는 변경하지 않는다.

## 2026-12-27 - 주간 숙제 개최 요일

- 기존 active_days 컬럼이 있는 프로젝트에서 `supabase/migrations/20261227_weekly_active_days.sql` 전체를 실행한다. tasks, expedition_tasks의 요일 제약만 일일 및 주간으로 확장한다. 데이터 수정 없이 반복 실행 가능하다.
- 일반 체크박스의 Discord 개최 요일 필터는 기존 함수로 동작한다. 주간 휴식 게이지 숙제의 충전 예측도 사용하면 send-homework-discord를 재배포한다.

## 2026-12-28 - 캐릭터 레이드 변경

- 기존 레이드 무결성 RPC 및 `20261226_raid_entry_requirements.sql` 적용 후 `supabase/migrations/20261228_edit_character_raid.sql` 전체를 실행한다. 반복 실행 가능하며 설치 시 기존 레이드를 수정하지 않는다.
- `edit_character_raid_atomic`은 레이드 숙제, 기존 고정 파티 멤버, 최신 파티 생성안을 한 트랜잭션으로 변경한다. 기존 entry_level 컬럼은 호환용으로 유지한다.

## 2026-12-29 - 스펙업과 스킬 노트

- `supabase/migrations/20261229_growth_notes.sql` 전체를 Supabase SQL Editor에서 한 번 실행한다. 기존 캐릭터 세팅 컬럼이 없는 경우도 포함하며 반복 실행 가능하다.
- accounts와 characters의 growth_items는 NULL이면 기본값, 빈 배열이면 모두 제거한 상태다. 기존 skill_settings 배열은 그대로 두고 새 기록에 content, phase, combo를 추가한다. save_growth_list_atomic은 이전 목록이 일치할 때만 한 소유자의 한 목록을 갱신한다. 기존 숙제 데이터는 변경하지 않는다.

## 2026-12-30 - 공유 설정

- 기존 설치에서는 `20261229_growth_notes.sql` 적용 후 `supabase/migrations/20261230_tracker_preferences.sql` 전체를 실행한다. 재실행 가능. 기존 숙제, 스킬, 완료 기록은 변경하지 않는다.
- `tracker_preferences(key,value,revision)`는 프로젝트 공용이다. `save_tracker_preference` RPC는 동일 키의 이전 revision 확인 후 저장한다. 초기화한 키는 NULL로 남겨 다른 브라우저의 과거 값이 복원되지 않게 한다.
- 주로 쓰던 브라우저에서 테스트 모드를 끄고 관리자 페이지를 먼저 연다. 이전 값이 없는 키만 이관하고 DB 저장값과 일치하는 로컬 키만 지운다. 다른 기기에서는 다시 열 때 DB 기준으로 불러온다. 공유 링크 진입은 이관하지 않는다.

## 2026-12-31 - 정보 노트

- Supabase SQL Editor에서 `supabase/migrations/20261231_info_notes.sql` 전체를 실행한다. 재실행 가능하며 기존 숙제와 설정은 변경하지 않는다.
- `info_notes`의 paragraphs와 images를 한 행에 저장한다. 글당 이미지 10장, 인코딩 후 총 4 MiB, 본문 200,000바이트로 제한한다. revision 트리거를 사용해 오래된 수정 및 삭제 요청을 구분한다. 별도 Storage 설정은 필요 없다.
- 기존 프로젝트와 같이 anon 키로도 읽기와 쓰기가 가능한 공용 데이터다. 개인 비밀 정보는 저장하지 않는다.
