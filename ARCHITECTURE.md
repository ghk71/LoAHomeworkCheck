# Architecture

## 전체 구조

이 프로젝트는 별도 서버 없이 GitHub Pages에서 정적 HTML로 실행되며, 데이터 저장과 조회는 Supabase JS SDK를 통해 처리한다.

```txt
Browser
  ├─ index.html
  ├─ raid.html
  ├─ overview.html
  └─ party_generation.html
        │
        ▼
Supabase
  ├─ accounts
  ├─ characters
  ├─ tasks
  ├─ expedition_tasks
  ├─ raid_tasks
  ├─ currencies
  ├─ character_cores
  ├─ raid_presets
  ├─ raid_parties
  ├─ raid_party_members
  ├─ raid_schedules
  ├─ raid_schedule_overrides
  ├─ raid_notices / raid_notice_comments
  ├─ one_time_tasks
  ├─ party_generation_drafts
  └─ share_links
```

## 페이지별 역할

### `index.html`

- 계정 관리
- 부계정 그룹 표시
- 캐릭터 관리
- 원정대 숙제 관리
- 캐릭터별 숙제 관리
- 레이드 숙제 관리
- 유통/귀속/더보기 골드 표시 및 수령 토글
- 캐릭터별 가디언 프론티어 주차·최고·최초 보상 기록 (기존 currencies 테이블 보존)
- 파티연동 팝업

### `raid.html`

- 레이드 프리셋 관리
- 난이도 관리
- 파티 구성
- 파티 멤버 배치
- 주간 일정 관리
- 임시 파티 추가/삭제
- 일정 완료/해제
- 주차별 공지
- 공유 링크 뷰어 모드

### `overview.html`

- 캐릭터별 레이드 완료 현황 표시
- 부계정 그룹화
- 파티연동 팝업

### `party_generation.html`

- 레이드/난이도별 파티 작업안 생성
- 캐릭터 후보 및 파티 배치 편집
- 검증 후 현재 파티와 캐릭터별 레이드 숙제에 적용

## 핵심 Supabase 관계

2026-10-01 사용자 요청으로 코어 현황 및 파티 현황 페이지를 삭제했습니다. `character_cores` 등 기존 DB 데이터와 레이드 파티 테이블은 유지합니다. 상단 메뉴는 숙제 → 레이드 → 레이드 현황 → 파티 생성 → DB 순서입니다. 정보는 숙제의 하위 탭입니다.

```txt
accounts.id
  └─ characters.account_id

characters.id
  ├─ tasks.character_id
  ├─ raid_tasks.character_id
  ├─ currencies.character_id
  ├─ character_cores.character_id
  └─ raid_party_members.character_id

raid_presets.id
  ├─ raid_tasks.preset_id
  └─ raid_parties.preset_id

raid_parties.id
  ├─ raid_party_members.party_id
  └─ raid_schedules.party_id

raid_schedules.id
  └─ raid_schedule_overrides.schedule_id
```

`one_time_tasks.owner_id`는 계정/캐릭터를 함께 가리키는 polymorphic 키라 FK 대신 계정/캐릭터 삭제 트리거로 정리한다.

## 중요한 데이터 설계

### 계정/부계정

`accounts.parent_account_id`로 부계정을 표현한다.

- 본계정: `parent_account_id IS NULL`
- 부계정: `parent_account_id = 본계정 id`

UI에서는 본계정 아래에 부계정을 하위 탭으로 묶어야 한다.

### 레이드 숙제와 파티 연동

`raid_tasks.preset_id`가 `raid_presets.id`와 연결된다.

- 연결되어 있으면 `index.html`에서 파티연동 배지가 표시된다.
- 파티연동 팝업은 전체 파티가 아니라 해당 캐릭터가 속한 파티만 보여줘야 한다.
- 파티 이동 버튼은 `raid.html`의 해당 파티로 이동해야 한다.

### 레이드 골드

`raid_tasks`는 세 종류의 골드를 가진다.

- `clear_gold`: 유통골드
- `bound_gold`: 귀속골드
- `bonus_gold`: 더보기 골드

각각 수령 여부를 별도로 가진다.

- `receive_gold`
- `receive_bound`
- `receive_bonus`

### 임시 파티

`raid_schedule_overrides.temp_changes`에 임시 추가/삭제 정보를 저장한다.

권장 JSON 형식:

```json
{
  "added": {
    "characterId": {
      "wasNew": true,
      "taskId": "uuid"
    }
  },
  "removed": {
    "characterId": {
      "taskId": "uuid",
      "hadPreset": true
    }
  }
}
```

기존 데이터 호환을 위해 `was_new`, `task_id`, `had_preset`도 읽을 수 있어야 한다.

임시 상태 복원과 일정 삭제는 여러 REST 요청으로 나누지 않는다.

- `restore_raid_schedule_override_atomic`
- `delete_raid_schedule_atomic`

두 RPC가 `raid_tasks` 복원과 override/일정 변경을 같은 DB 트랜잭션에서 처리한다.

주차별 임시 상태는 다음 원칙을 따른다.

- 현재 주차와 이전 두 주의 override/임시 파티 기록은 조회용으로 보존한다.
- 주차가 바뀌면 과거 JSON 기록은 유지한 채 전역 `raid_tasks.preset_id` 연결만 즉시 원복한다.
- JSON의 `_restored` 표시는 이미 원복된 과거 기록을 다시 적용하지 않게 한다.
- `raid_task_temp_reference_count`는 아직 활성인 주차 참조만 계산해 다른 주의 임시 작업을 삭제하거나 덮어쓰지 않게 한다.
- `temp_week_start_date`가 있는 주차 전용 숙제는 선택 주차에서만 로드하며 보존 기간 뒤 정리한다.

여러 행이 함께 바뀌는 작업은 브라우저 REST 요청 묶음이 아니라 아래 RPC 한 번으로 처리한다.

- `apply_task_pause_atomic`: 일시중지, 완료, 휴식 게이지, 상위/하위 완료 동기화
- `clone_task_tree_atomic`: 루트와 모든 자손 숙제 복제
- `create_task_bundle_atomic`: 미저장 숙제 구성과 중첩 하위를 선택 소유자에 한 번에 생성. `task_batch_requests` 요청 ID로 재시도 중복 방지
- `clone_task_tree_atomic`은 하위 숙제도 시작점으로 받을 수 있으며, 각 노드의 `clone_group_id`로 대상 부모/자식을 찾아 연결하고 누락된 조상을 생성
- `delete_task_selection_atomic`: 같은 그룹에서 선택한 숙제와 전체 자손 삭제 및 부모 완료 재계산
- `save_task_settings_atomic`, `update_task_group_settings_atomic`: 단일/선택 대상 설정 저장. 공통 설정과 소유자별 진행 상태를 분리
- `repair_task_parent_links_atomic`: 정상 하위와 동일 그룹 ID가 있는 독립 숙제만 미리보기 후 선택 복구
- `apply_raid_override_changes_atomic`: override와 레이드 숙제 임시 변경
- `apply_party_generation_atomic`: 파티 생성기 적용과 레이드 숙제 동기화
- `set_raid_party_member_atomic`, `create_raid_temp_party_atomic`: 멤버/임시 파티와 숙제 변경
- `cleanup_raid_week_rollover_atomic`: 06:00 KST 주차 롤오버 복원 및 보존 기간 정리

### 공유 링크

`share_links`는 실제 Supabase URL/key payload와 함께 `expires_at`, `revoked_at`을 저장한다.

- `create-share-link`: 1~365일 범위의 만료 링크 생성 및 토큰 철회
- `resolve-share`: 철회 또는 만료 링크를 HTTP 410으로 거절
- UI에서 제공하는 만료 선택지는 7/30/90일
- 기존 `?viewer=` 긴 링크는 과거 링크 호환용으로만 읽고 새로 생성하지 않는다.

## 공유 설정과 DB 점검

- 네 관리 화면은 로컬 정적 스크립트 `shared-settings.js`의 prefs.load 이후 설정을 읽는다. 허용 목록의 UI 설정, 메모, 숨김, 시기 등을 프로젝트 단위로 공유한다. 변경 중인 키별로 쓰기를 직렬화한다. 공유 뷰어는 요일 그룹만 조회한다.
- DB 접속 정보, API 토큰, 테스트 시각, 뷰어 개인 선택과 작성자, 공유 토큰, 세션 캐시는 공용 테이블로 보내지 않는다. 파티 생성 작업안은 party_generation_drafts, 레이드 그룹 속성은 raid_group_settings를 계속 사용한다.
- `DB.html`은 관리 화면 초기화나 주차 정리를 실행하지 않는다. 별도 SELECT로 실제 저장된 데이터를 조회한다. 여러 페이지가 하나의 트랜잭션은 아니므로 동시 편집 중에는 새로 조회한다.
