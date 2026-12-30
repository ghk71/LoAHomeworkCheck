# Supabase 정리 및 캐릭터 자동 업데이트

이 프로젝트의 서버 함수는 `auto-update-characters` 하나만 유지한다. **기존 운영 DB에 적용할 때는 아래 순서대로** 진행한다. 새 프로젝트는 최신 schema.sql로 시작한 뒤 5번부터 진행한다. 기존 DB에 schema.sql 전체를 다시 실행할 필요는 없다.

## 1. 기존 예약 5개 중단

[SQL Editor](https://supabase.com/dashboard/project/wmritejklhggnzcwoxse/sql)에서 먼저 목록을 확인한다. 아래 삭제 쿼리는 정확히 일치하는 이름만 대상으로 하며 새 자동 업데이트 예약은 건드리지 않는다.

```sql
select jobid, jobname, schedule, active
from cron.job
where command like '%-discord%'
order by jobid;
```

```sql
select jobname, cron.unschedule(jobid) as removed
from cron.job
where jobname in (
  'send-homework-discord-tue-20-kst',
  'delete-raid-discord-messages-tue-22-kst',
  'delete-homework-discord-messages-wed-06-kst',
  'auto-send-raid-discord-wed-10-kst',
  'auto-send-raid-discord-wed-18-kst'
);
```

첫 조회를 다시 실행한다. 다른 이름으로 등록한 작업이 있으면 대상 확인 후 해당 작업만 중단한다. 기존 디스코드 게시물은 그대로 남는다. 자동 삭제도 종료되므로 필요하면 디스코드에서 직접 삭제한다.

## 2. DB와 정적 페이지 업데이트

- [주차 정리 함수 교체 SQL](../../migrations/20270102_raid_rollover_without_links.sql)을 실행한다. **기존 주차 초기화 함수가 share_links를 참조하므로 테이블 정리 전에 필수다.** 이 SQL 자체는 레이드나 링크 데이터를 삭제하지 않는다.
- 기존 `tracker_preferences` 테이블이 없다면 [설정 SQL](../../migrations/20261230_tracker_preferences.sql)을 먼저 적용한다. [자동 갱신 상태 SQL](../../migrations/20270101_character_sync.sql)을 실행한다.
- 최신 `index.html`, `raid.html`, `overview.html`, `party_generation.html`, `shared-settings.js`를 함께 GitHub Pages에 배포하고, 열려 있던 페이지를 새로고침한다. 공지와 댓글은 유지되지만 댓글 알림과 링크 접속은 종료된다.

## 3. 함수 7개와 전용 Secrets 삭제

[Edge Functions](https://supabase.com/dashboard/project/wmritejklhggnzcwoxse/functions)에서 다음 이름만 삭제한다. 목록에 없는 항목은 건너뛴다.

- [ ] `auto-send-raid-discord`
- [ ] `send-raid-discord`
- [ ] `send-homework-discord`
- [ ] `send-notice-comment-discord`
- [ ] `delete-discord-messages`
- [ ] `create-share-link`
- [ ] `resolve-share`

**Edge Functions → Secrets**에서 다른 기능이 쓰지 않는 `DISCORD_RAID_WEBHOOK_URL`, `DISCORD_HOMEWORK_WEBHOOK_URL`, `DISCORD_NOTICE_WEBHOOK_URL`을 삭제한다. `Homework`는 예전 웹훅이 맞을 때만 삭제한다. 웹훅 자체를 폐기하려면 디스코드 서버에서도 전용 웹훅인지 확인한 뒤 삭제한다.

**유지:** Supabase 기본 Secrets, Vault의 `project_url`, `pg_cron`, `pg_net`, `tracker_preferences`, `character_sync_status`, 공지·댓글·레이드 테이블. Vault의 `publishable_key`는 새 예약에서 쓰지 않지만 다른 작업이 사용할 수 있으니 일괄 삭제하지 않는다. 기존 `short_name` 열은 프리셋 저장 RPC 호환을 위해 유지한다.

## 4. 기존 테이블 정리 (선택, 영구 삭제)

백업 후 아래 조회 결과가 **true**이고, 다른 기능에서 쓰지 않을 때만 다음 삭제 쿼리를 별도로 실행한다. false 또는 오류가 나오면 삭제하지 말고 2번부터 확인한다.

```sql
select position('share_links' in lower(pg_get_functiondef(
  'public.cleanup_raid_week_rollover_atomic()'::regprocedure
))) = 0 as safe_to_remove_links;
```

```sql
begin;
drop table if exists public.discord_sent_messages;
drop table if exists public.share_links;
commit;
```

전송 기록과 예전 공유 토큰이 사라진다. 의존성 오류가 나면 CASCADE를 붙이지 말고 중단한다. 이 두 테이블을 보존해도 자동 업데이트는 동작한다.

## 5. 캐릭터 자동 업데이트 적용

수동 갱신은 브라우저 키, 예약 갱신은 서버 키를 사용한다. 예약은 브라우저·PC가 꺼져 있어도 실행하며 브라우저 테스트 시간에 영향받지 않는다.

1. 캐릭 업데이트 창에서 필요한 제외 대상을 선택해 **제외 설정 저장**을 누른다. 숨김 여부는 관계없다. 제외 목록이 없으면 모든 캐릭터를 조회한다.
2. **Vault**의 `project_url`은 프로젝트 주소(예: `https://wmritejklhggnzcwoxse.supabase.co`)다. 경로나 마지막 슬래시는 필요 없다. 아래 SQL은 없는 값만 만든다. 다른 프로젝트에서 실행할 경우 URL을 교체한다.

```sql
select vault.create_secret('https://wmritejklhggnzcwoxse.supabase.co','project_url')
where not exists (select 1 from vault.secrets where name='project_url');

select vault.create_secret(gen_random_uuid()::text || gen_random_uuid()::text,'character_sync_secret')
where not exists (select 1 from vault.secrets where name='character_sync_secret');
```

3. Vault에서 `character_sync_secret`의 **실제 값**을 확인한다. UUID 형태의 행 ID가 아니다. Edge Functions → Secrets에 다음 두 값을 설정한다. 키·토큰·SQL 조회 결과는 Git이나 채팅에 올리지 않는다.

| Edge Function Secret | 값 |
| --- | --- |
| CHARACTER_SYNC_SECRET | Vault의 character_sync_secret과 동일한 값 |
| LOSTARK_API_KEY | 로스트아크 Open API 토큰 |

4. Edge Functions에 `auto-update-characters`를 만들고 [index.ts](index.ts)로 배포한다. **이 함수만** Verify JWT with legacy secret을 OFF로 설정한다. 함수가 직접 전용 헤더를 확인하며 anon 키로는 호출할 수 없다. CLI를 쓴다면 `supabase functions deploy auto-update-characters --no-verify-jwt`. 기본 제공 SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY가 필요하다.
5. [cron.sql](cron.sql) 전체를 SQL Editor에서 실행한다. 동일한 작업명으로 재실행 가능하며 등록 자체로는 갱신하지 않는다. KST 00/03/06/09/12/15/18/21시 정각에 실행된다.

## 6. 즉시 확인

아래 호출은 **실제 DB를 갱신**한다. 브라우저 테스트 모드와 무관하다. SQL Editor에서 실행 후 반환된 번호를 확인한다.

```sql
select private.request_character_sync() as request_id;
```

다음 쿼리는 **별도로** 실행한다. 123을 위 결과로 바꾼다. 아직 응답 행이 없으면 잠시 후 재조회한다.

```sql
select id,status_code,headers->>'sb-error-code' as gateway_code,
       headers->>'x-deno-execution-id' as execution_id,content,error_msg,timed_out
from net._http_response where id=123;
select started_at,finished_at,running,report from public.character_sync_status;
select jobname,schedule,active from cron.job where jobname='auto-update-characters-3h';
```

- 401 진단은 반드시 방금 받은 request_id로 한다. 구버전은 빈 401만 반환하므로 최신 index.ts로 재배포하고 위 cron.sql을 다시 실행한다. 이때 Verify JWT는 계속 OFF로 둔다.
- 401 + SYNC_HEADER_MISSING: 요청에 전용 헤더가 없다. cron.sql의 private.request_character_sync()를 통해 실행했는지 확인한다.
- 401 + SYNC_SECRET_MISMATCH: 헤더가 도착했지만 값이 다르다. 같은 프로젝트의 Vault character_sync_secret 값과 Edge Secret CHARACTER_SYNC_SECRET을 확인한다. 값은 공유하지 않는다.
- 500 + SYNC_SECRET_NOT_CONFIGURED: 함수 환경에 CHARACTER_SYNC_SECRET이 없거나 공백이다.
- 401 + UNAUTHORIZED_* 또는 Missing authorization header: [게이트웨이 JWT 검사](https://supabase.com/kb/troubleshooting/edge-function-401-error-response)를 확인한다. 빈 401이 계속되면 Vault project_url, 배포한 함수와 요청 번호를 대조한다.
- 200: ok는 변경 없는 성공 포함, changed는 실제 갱신 수, failures는 실패 목록. 요청이 성공해도 개별 API 실패가 있을 수 있다. already-running은 중복 실행 방지다.
- 500: 함수 응답과 Logs에서 테이블, Secrets 및 배포 상태 확인. running이 5분 넘게 남은 경우 다음 호출이 다시 잡을 수 있다.
- API 제한 또는 실행 시간 초과로 미처리된 경우 다음 예약 때 남은 캐릭터부터 조회한다. 캐릭터 수가 매우 많으면 여러 주기에 걸칠 수 있다.
- 자동 실행 중단: `select cron.unschedule('auto-update-characters-3h');`. 수동 버튼에는 영향이 없다.

참고: [Supabase 예약 실행](https://supabase.com/docs/guides/functions/schedule-functions), [Secrets](https://supabase.com/docs/guides/functions/secrets), [로스트아크 API](https://developer-lostark.game.onstove.com/usage-guide).
