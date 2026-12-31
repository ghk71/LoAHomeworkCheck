# Codex Session Log

> 아래 내용은 과거 작업 이력입니다. 현재 서버 설정은 [Supabase 정리 및 캐릭터 자동 업데이트](supabase/functions/auto-update-characters/README.md)을 따릅니다.

Codex와 나눈 중요한 작업 내용을 기록한다.

이 파일은 다른 컴퓨터에서 작업할 때 이전 맥락을 빠르게 복원하기 위한 용도다.

## 작성 규칙

각 세션 종료 시 아래 형식으로 추가한다.

```md
## YYYY-MM-DD HH:mm - 세션 제목

### 요청
- Codex에게 요청한 내용

### 수정 파일
- index.html
- core.html

### 변경 내용
- 무엇을 바꿨는지

### 검증
- node tools/check-project.js 결과
- 브라우저 테스트 결과

### 남은 문제
- 다음에 이어서 볼 것
```

---

## 2026-04-30 00:00 - 추가기능 및 버그 수정 문서 잔여 항목 반영

### 요청

- `추가기능 및 버그 수정.docx`에 남아 있던 공유링크/overview/임시파티/날짜 테스트/파티구성 동작 수정사항 전체 반영.

### 수정 파일

- `index.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용

- 공유링크 `레이드` 탭 주간일정 카드에서 파티 이동 버튼을 숨기고, 선택 계정 변경 버튼을 레이드 탭에도 추가.
- 공유링크 `레이드 현황` 상단 버튼을 `캐릭터 추가`로 변경하고, 각 캐릭터 카드 하단에 `레이드 추가` 버튼 배치.
- 공유링크에서 캐릭터 추가 모달을 제공하고, 선택 계정 범위에 캐릭터를 추가할 수 있게 함.
- 공유링크 슬롯 강조 필터가 선택 계정 및 부계정 캐릭터만 표시/유지하도록 보정.
- `overview.html` 레이드 행의 유통/귀속/더보기 표시는 금액이 아니라 `받음/안받음`, `함/안함` 여부만 표시하도록 변경.
- 임시파티 해제된 W 캐릭터가 `parties.html`에서 `파티 없음` 카드와 중복 표시되지 않도록 `removed.taskId` 기준으로 제외.
- 임시파티 해제된 W 캐릭터의 `overview.html` 레이드 아이콘/팝업이 사라지지 않도록 override schedule 기준 preset 정보를 복원해 표시.
- `index.html` 설정 모달에 테스트 기준 날짜 입력을 추가하고, index/raid/overview/parties의 주요 주차/초기화 계산이 `la_test_now`를 공유하도록 변경.
- `raid.html` 파티구성에서 레이드 그룹을 닫으면 하위 난이도 열림 상태도 함께 닫히도록 변경.
- 주간일정에서 파티구성으로 이동할 때 기존에 열려 있던 그룹/난이도를 모두 닫고 해당 파티의 그룹/난이도만 열리도록 변경.
- `parties.html` 파티 카드의 직업/전투력 표시가 긴 텍스트에서 카드 레이아웃을 밀지 않도록 grid/ellipsis 처리.

### 검증

- 권한 상승 실행 `node tools/check-project.js` 통과.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- `git diff --check` 통과. 단, Git LF->CRLF 경고만 출력.

## 2026-04-30 00:00 - 레이드 연동 파생 버그 보정

### 요청

- `추가기능 및 버그 수정.docx` 반영 이후 발생 가능한 파생 버그 수정.

### 수정 파일

- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용

- 파티 배치/임시 파티/주간 일정 완료 처리에서 레이드 숙제를 찾을 때 `name.ilike` 또는 레이드명 포함 검색을 사용하지 않도록 수정.
- `preset_id`가 이미 일치하는 숙제를 최우선으로 사용하고, 기존 수동 숙제 마이그레이션은 레이드명/난이도가 정확히 맞는 경우에만 `preset_id`를 연결하도록 변경.
- 주간 일정 완료 처리 시 일부 캐릭터만 `preset_id`로 연결되어 있으면 일부만 완료 처리되던 문제를 보정. 각 유효 슬롯 캐릭터별로 정확한 레이드 숙제를 보장한 뒤 완료 상태를 반영한다.
- 공유 링크 뷰어의 주간 일정 강조 필터가 선택 계정 및 부계정 범위를 벗어난 캐릭터를 표시/유지하지 않도록 수정.
- `raid.html`에 중복 정의되어 있던 `openAddPreset()`를 정리.

### 검증

- 권한 상승 실행 `node tools/check-project.js` 통과.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- `git diff --check` 통과. 단, Git의 LF->CRLF 경고만 출력.

## 2026-04-28 00:00 - 초기 인수인계 문서 생성

### 요청

Claude/ChatGPT/Codex 간 프로젝트 인수인계를 위해 문서 세트를 생성.

### 수정 파일

- README.md
- AGENTS.md
- CODEX_INSTRUCTIONS.md
- PROJECT_CONTEXT.md
- ARCHITECTURE.md
- FEATURE_SPEC.md
- BUG_HISTORY.md
- TEST_SCENARIO.md
- DB_MIGRATION_LOG.md
- CODEX_FIRST_PROMPT.md
- WORKFLOW_TWO_COMPUTERS.md
- CODEX_SESSION_LOG.md

### 변경 내용

- 프로젝트 맥락 문서화
- Codex 작업 규칙 문서화
- 두 컴퓨터 작업 루틴 문서화
- 테스트 시나리오 문서화

### 검증

- Markdown 파일 생성 완료

### 남은 문제

- Claude에서 받은 원본 인수인계 문서를 `docs/claude_original_notes.md`로 추가해야 함.

---

## 2026-04-28 11:05 - 문서 지적 버그 및 스키마 정합성 수정

### 요청

- `schema.sql` 이름 변경 후 전체 버그 수정
- 사용자가 제공한 `3.docx`의 버그 목록 반영
- 변경 내역을 `CODEX_SESSION_LOG.md`에 기록

### 수정 파일

- schema.sql
- index.html
- core.html
- raid.html
- parties.html
- CODEX_SESSION_LOG.md

### 변경 내용

- `schema.sql`에 현재 HTML 코드가 사용하는 부계정, 아이콘 URL, 레이드 골드 수령 여부, 색상, 임시 파티 변경 추적, 인덱스 컬럼/DDL을 추가했다.
- `raid.html`에서 누락되어 `init is not defined`를 일으키던 스크립트 본문을 이전 정상 함수 블록으로 복구하고, 레이드 숙제 자동 생성 시 `receive_bound`/`bonus_gold`도 함께 저장되도록 보정했다.
- `index.html` 상단 캐릭터 탭 아이콘 위치/크기를 조정하고, 좁은 해상도에서 레이아웃이 세로로 대응되도록 보강했다.
- 일반/원정대 숙제 복제 시 `icon_url`과 활성화 요일이 함께 복제되도록 수정했다.
- 레이드 숙제 난이도 색상을 레이드명 색상과 맞추고, 유통/귀속/더보기 골드를 각각 별도 색상 박스로 표시했다.
- 레이드 골드 수령 토글 저장에 `await`와 오류 처리를 추가했다.
- `core.html` 잠금 상태에서 코어 등급/우선순위/조합 편집이 동작하지 않도록 막고, 질서 해/달/별 접기 헤더 색상을 구분했다.
- `parties.html`에서 파티에는 없지만 레이드 숙제가 있는 캐릭터를 필터/목록에 포함하고 `파티 없음` 카드로 표시하도록 했다.

### 검증

- `node tools/check-project.js` 통과
- 5개 HTML 모두 JavaScript syntax OK
- `</html>` 뒤 코드 없음

### 남은 문제

- 실제 Supabase DB에 최신 `schema.sql` 적용 필요
- 브라우저에서 `3.docx` 시나리오 기준 수동 확인 필요
- 시스템 Git 설정 `C:/Program Files/Git/etc/gitconfig`의 `core.longpaths=true~` 값 때문에 일반 `git status`가 실패하며, 이번 작업에서는 `GIT_CONFIG_NOSYSTEM=true`로 우회했다.
## 2026-04-28 12:05 - 현재버그목록.docx 기반 추가 조치

### 요청
- `현재버그목록.docx`의 형광 표시/버그 항목을 기준으로 실제 조치.
- 정적 HTML 구조 유지, 기존 기능 삭제 금지, 변경 내역 기록.

### 수정 파일
- `index.html`
- `core.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 좁은 해상도에서 계정명/캐릭터 수와 수정/숨김/삭제 버튼이 겹치지 않도록 계정 행을 반응형 2줄 구조로 보강.
  - 원정대 숙제 완료 숨김과 캐릭터 숙제 완료 숨김을 별도 상태로 분리.
  - 캐릭터 숙제 체크/카운트 변경 시 탭/본문 프로그레스가 즉시 갱신되도록 렌더 트리거 추가.
  - 재화 추가/수정 팝업에 이미지 아이콘 선택 및 수정 기능 추가.
- `core.html`
  - 잠금 상태에서 코어 셀/조합 카드 hover, 포인터, 입력 커서가 편집 가능처럼 보이지 않도록 잠금 CSS 보강.
  - 사용자 설정 조합의 등급 배지 cursor를 클릭형으로 명시.
- `raid.html`
  - 주간 일정 임시 파티 캐릭터 선택 시 해당 레이드 입장 레벨 이상만 표시.
  - 임시 변경 멤버를 `임시파티연동` 배지로 표시.
  - 임시 추가/제거 직후 슬롯 강조 필터와 일정 카드가 즉시 갱신되도록 보강.
  - 공유 뷰어의 레이드 현황 탭에 전체/미완료/완료 필터 추가.
  - `parties.html`에서 일정 버튼으로 이동할 때 주간 일정 탭을 열도록 연동.
- `overview.html`
  - 전체/계정별 레이드 현황에 유통 골드, 귀속 골드, 더보기 골드를 각각 완료/총량 및 프로그레스 바로 표시.
- `parties.html`
  - 난이도 텍스트 크기를 레이드명과 맞춤.
  - 일정 요일/일정 버튼 클릭 시 `raid.html` 주간 일정 탭으로 이동.
  - 현재 주 임시 파티 연동 정보를 읽어 임시 파티 카드/배지로 표시.
  - 캐릭터별 파티 카드 정렬 토글 추가: `파티 없음 뒤` / `레이드 순서`.

### 검증
- `node tools/check-project.js` 통과.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 후행 코드 없음 확인.

### 남은 확인
- 실제 Supabase 데이터가 있는 브라우저 화면에서 임시 파티 override, 공유 링크 필터, 골드 집계가 의도대로 보이는지 수동 확인 필요.

## 2026-04-28 13:10 - 현재버그목록2.docx 기반 추가 조치

### 요청
- `현재버그목록2.docx`에 적힌 잔여 UI/동기화 버그 조치.
- 정적 HTML 구조 유지, 기존 기능 삭제 금지, 변경 내역 기록.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 계정 목록이 좁은 폭에서 계정명/캐릭터 수와 수정/숨김/삭제 버튼을 분리해 배치하도록 반응형 CSS 보강.
  - 원정대 숙제와 캐릭터 숙제에 각각 `활성화 보이기/숨기기` 토글 추가.
  - 하위 숙제 완료로 상위 숙제 상태가 바뀌는 경우 즉시 전체 목록/상단 캐릭터 탭을 다시 렌더링하도록 보강.
  - 숙제/레이드 체크 저장을 `await` 기반으로 바꿔 페이지 이동/새로고침 뒤 완료 상태가 되돌아갈 가능성을 낮춤.
  - 레이드 골드 요약을 유통/귀속/더보기 3개 뱃지로 분리하고 각 색상 스타일 적용.
  - 현재 주차 `raid_schedule_overrides.temp_changes.added`를 읽어 임시 파티 연동 레이드 숙제를 `임시파티연동`으로 표시하고 팝업에도 임시 배지를 표시.
- `raid.html`
  - 공유 링크 박스에 `overflow-wrap:anywhere`, `word-break:break-all`을 적용해 긴 공유 URL이 모달 밖으로 넘치지 않게 수정.
  - 뷰어 모드 레이드현황의 전체/미완료/완료 필터를 주간 일정 쪽과 같은 캐릭터 기반 필터 UI로 교체.
- `overview.html`
  - 골드 진행바 UI를 카드형 그리드로 정리하고 계정 헤더가 줄바꿈되어도 덜 깨지도록 조정.
  - 계정별 진행 표시 옆에 `레이드 완료` 라벨 추가.
  - 레이드 완료 토글 후 상단 요약뿐 아니라 계정별 골드/진행바도 즉시 갱신되도록 전체 렌더 호출로 변경.
  - 임시 파티 연동 레이드 숙제를 `임시파티연동`으로 표시하고 파티 팝업에도 임시 배지를 표시.
- `parties.html`
  - 요일/일정 링크에 hover 효과 추가.
  - 해상도 변화 시 탈퇴 버튼이 찌그러지지 않도록 footer wrap, min-width, 모바일 flex 규칙 보강.

### 검증
- `node tools/check-project.js` 통과.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.

### 남은 수동 확인
- 실제 Supabase 데이터가 있는 브라우저에서 완료 저장 후 새로고침, 활성화 보이기 토글, 임시 파티 연동 표시, 공유 뷰어 필터를 한 번씩 확인 필요.

## 2026-04-28 13:45 - 현재버그목록3.docx 반영

### 요청
- `현재버그목록3.docx`의 추가 버그 및 UI 요구사항 반영.
- 정적 HTML 구조 유지, 기존 기능 삭제 금지, 변경 내역 기록.

### 수정 파일
- `index.html`
- `core.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 마지막으로 선택한 캐릭터를 `localStorage.la_index_last_char`에 저장하고, 새로고침/페이지 이동 후에도 해당 캐릭터로 복귀하도록 계정 선택 흐름을 수정.
  - 계정 선택 직후 해당 계정의 캐릭터 숙제 요약을 먼저 로드해 상단 캐릭터 탭의 완료 상태가 빈 상태로 보이지 않도록 수정.
  - 원정대/캐릭터 숙제 완료 토글과 카운트 변경을 DB 저장 성공 후 상태 반영 및 재렌더하도록 정리해 `완료 숨기기`가 즉시 적용되도록 수정.
  - 하위 숙제 순서 변경 시 화면상 인덱스 대신 task id 기준으로 이동하도록 수정해 완료 숨김/필터 상태에서 순서가 꼬일 가능성을 줄임.
  - 레이드 숙제의 난이도 텍스트 크기를 레이드명과 맞추고, 난이도별 CSS 색상이 유지되도록 인라인 색상 덮어쓰기를 제거.
  - 완료 캐릭터와 선택+완료 캐릭터가 시각적으로 구분되도록 상단 캐릭터 탭 스타일 보강.
  - 1600x900 전후의 좁은 데스크톱에서도 사이드바/계정 액션/헤더가 덜 깨지도록 반응형 CSS 보강.
- `core.html`
  - 혼돈 해/달/별 셀에서는 `core-name-input`을 렌더하지 않도록 수정하고, 질서 코어명 입력은 유지.
  - 사용자 조합의 질서 해/달/별 라벨이 코어명이 있으면 코어명, 없으면 기본 `질서해6` 형식으로 표시되도록 수정.
  - 질서 코어명이 변경되면 사용자 조합 라벨도 즉시 갱신되도록 수정.
- `raid.html`
  - 주간 일정 드래그 중 여러 날짜가 동시에 강조되지 않도록 드래그 오버 강조 클래스를 매번 정리.
  - 공유 링크 레이드 현황 필터를 계정/부계정 그룹형 캐릭터 필터로 조정하고, 기본 접힘 상태로 표시.
- `overview.html`, `parties.html`
  - 캐릭터 필터를 기본 접힘 상태로 변경.

### 검증
- `node tools/check-project.js` 통과.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.

### 남은 수동 확인
- 실제 Supabase 데이터가 있는 브라우저에서 완료 처리 후 새로고침 유지, 상단 캐릭터 완료 표시, 하위 숙제 드래그 정렬, 공유 뷰어 필터 접힘/토글 동작을 확인 필요.

## 2026-04-29 00:25 - 현재 버그 및 추가 기능.docx 반영

### 요청
- `현재 버그 및 추가 기능.docx`에 적힌 공유 뷰어 필터, 일정 추가 UI, 숙제 분리, 재화 조작 개선 반영.
- 정적 HTML 구조 유지, 기존 기능 삭제 금지, 변경 내역 기록.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 공유 링크 뷰어의 레이드 현황 캐릭터 필터에서 본계정 행에는 본계정 캐릭터만 표시하고, 부계정 캐릭터는 `본계정명-부계정` 행으로 묶어 표시하도록 수정했다.
  - 일정 추가/수정 모달의 파티 선택을 native select 대신 카드형 목록으로 보이게 하고, 카드 hover 시 해당 파티 구성원을 바로 확인할 수 있게 했다.
  - 일정 추가/수정 후 주간 일정 상단 슬롯 강조 캐릭터 목록이 즉시 갱신되도록 `renderSchFilter()`를 호출했다.
- `index.html`
  - 캐릭터 숙제 영역을 일일 숙제/주간 숙제 좌우 2열로 분리했다.
  - 숙제 추가 기본값을 일일 숙제로 바꾸고, 모달 라벨을 `일일/주간 선택`으로 명확히 했다.
  - 상단 캐릭터 탭 완료 상태와 숙제 영역 진행률은 일일 숙제만 기준으로 계산하도록 수정했다.
  - 재화 칩을 `- / 재화명 수량 / +` 형태로 바꾸고, 수량 클릭 시 직접 설정, `...` 클릭 시 기존 상세 수정 팝업을 열도록 보강했다.

### 검증
- `node tools/check-project.js` 실행 시 이 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 후행 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `index.html`, `raid.html` LF→CRLF 변환 경고를 출력함.

### 남은 수동 확인
- 실제 브라우저/Supabase 데이터에서 공유 뷰어 필터 그룹, 일정 추가 모달 파티 hover 구성원 표시, 일정 추가 직후 슬롯 강조 목록 갱신, 일일/주간 숙제 분리, 재화 빠른 증감/직접 입력 저장을 확인 필요.

## 2026-04-29 01:10 - 수정 기능 피드백 및 파생 버그 반영

### 요청
- `현재 버그 및 추가 기능.docx`의 수정 기능 피드백/파생 버그를 추가 반영.
- 기존 정적 HTML 구조와 Supabase 스키마를 유지하고 작은 범위로 수정.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 공유 링크 뷰어의 레이드 현황 본문도 `overview.html`처럼 본계정 캐릭터와 `본계정 - 부계정` 캐릭터 묶음을 분리해서 표시하도록 수정.
  - 일정 추가/수정 모달을 넓은 레이아웃으로 바꾸고, 파티 목록 우측에 파티 구성원 미리보기 패널을 추가.
  - 파티 카드 hover/선택 시 우측 패널에 4인/8인 구성원이 세로 목록으로 즉시 표시되도록 수정.
- `index.html`
  - 숙제 추가/수정 모달에 별도의 `그룹 선택` 버튼 UI를 추가하고 일일/주간 숙제 영역 선택이 더 명확하게 보이도록 수정.
  - 재화 현황을 카드형 그리드로 재설계.
  - 재화 수량은 alert/prompt 대신 카드 안 숫자 입력칸에서 직접 수정하도록 변경.
  - 재화 섹션 우측 상단에 `추가`, `수정`, `삭제` 버튼을 배치.
  - 일반 모드에서는 `- / 수량 입력 / +`, 수정 모드에서는 각 카드 우측 수정 아이콘, 삭제 모드에서는 삭제 아이콘만 표시되도록 변경.
  - 수정 아이콘 클릭 시 기존 재화 추가 모달을 수정 모드로 재사용하여 이름/수량/아이콘을 저장하도록 변경.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `index.html`, `raid.html` LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- 실제 브라우저/Supabase 데이터에서 공유 뷰어 본문/필터 부계정 묶음, 일정 모달 우측 파티 미리보기, 숙제 그룹 선택 저장, 재화 일반/수정/삭제 모드와 수량 입력 저장을 확인 필요.

## 2026-04-29 01:35 - 파티 미리보기 및 재화 현황 디자인 피드백 반영

### 요청
- `raid.html` 일정 추가/수정 모달 우측 파티 정보가 잘 보이도록 두 번째 참고 이미지 형태의 카드 디자인으로 개선.
- `index.html` 재화 현황 뱃지와 +/- 버튼이 따로 노는 디자인을 재구성하고, 텍스트 잘림과 숫자 입력 화살표 표시를 수정.
- 재화 수정/삭제 모드에서 다른 화면 영역을 클릭하면 토글이 꺼지도록 수정.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 일정 모달 우측 파티 미리보기 폭을 넓히고 헤더/멤버 리스트가 분리된 카드형 디자인으로 수정.
  - 멤버 행을 슬롯 번호, 캐릭터명, 클래스가 명확히 보이는 리스트로 변경.
  - 요청에서 제외한 파티 이동/일정/탈퇴 버튼과 캐릭터 강조 슬롯 기능은 구현하지 않음.
- `index.html`
  - 재화 현황을 +/- 버튼과 중앙 카드가 하나의 컨트롤처럼 보이도록 캡슐형 디자인으로 재구성.
  - 재화명 텍스트가 말줄임으로 잘리지 않도록 카드 폭과 텍스트 줄바꿈 규칙을 조정.
  - 재화 수량 숫자 입력칸의 브라우저 기본 상하 화살표를 숨김.
  - 수정/삭제 모드에서 재화 섹션 바깥을 클릭하면 일반 모드로 돌아가도록 전역 클릭 처리 추가.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `index.html`, `raid.html` LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- 실제 브라우저에서 일정 모달 파티 미리보기 가독성, 재화 현황 카드 폭/줄바꿈, 숫자 입력 화살표 숨김, 수정/삭제 토글 외부 클릭 해제를 확인 필요.

## 2026-04-29 01:55 - 전체 기능 테스트 시뮬레이션 문서 작성

### 요청
- 이전부터 요청했던 모든 기능과 파생 기능을 시나리오 형태로 테스트할 수 있는 MD 파일 작성.

### 수정 파일
- `FULL_TEST_SIMULATION.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `FULL_TEST_SIMULATION.md` 신규 작성.
- 공통 정적 구조 검사, index/core/raid/overview/parties 전체 기능, 페이지 간 연동, 새로고침 유지, 반응형 회귀, 공유 링크 뷰어, 임시 파티, 재화 수정/삭제 모드 등 과거 요청과 파생 기능을 시나리오로 정리.
- 테스트 기록 템플릿과 최종 합격 체크리스트 추가.

### 검증
- 문서 추가 작업이므로 HTML 후행 코드/CSS 변수 보조 검사는 기존 5개 HTML 대상으로 확인 예정.
- `node tools/check-project.js`는 현재 컴퓨터의 `node.exe` 권한 문제로 실패 가능성이 있음.

## 2026-04-29 02:10 - 재화 현황 색감/폭 및 일정 모달 정렬 피드백 반영

### 요청
- `index.html` 재화 현황 색감과 카드/입력칸 overflow 문제 수정.
- `raid.html` 일정 추가 모달의 레이드/파티 선택 순서를 파티 구성 탭의 레이드 목록, 난이도, 파티 순서와 일치.
- 일정 추가 모달의 레이드 그룹 라벨을 더 크게 표시하고 지정 색상 적용.
- 우측 파티 정보창의 레이드명/난이도명도 지정 색상 적용.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 재화 카드 최소 폭을 넓히고 중앙 영역을 grid로 재구성해 수량 입력칸이 컨트롤 밖으로 빠져나가지 않도록 수정.
  - 재화 현황 색감을 기존 페이지 톤과 맞게 어두운 표면색과 골드 포인트 위주로 조정.
  - 재화명은 줄바꿈 가능하게 유지하고 입력칸은 고정 폭 안에 들어가도록 조정.
- `raid.html`
  - 일정 추가/수정 모달의 파티 선택 목록을 `getAllGroupNames()` 기반 레이드 그룹 순서, 난이도 `sort_order`, 파티 `sort_order` 순으로 렌더링하도록 수정.
  - 레이드 그룹 라벨을 키우고 `getGroupColor()`/`getGroupIcon()`을 적용.
  - 우측 파티 미리보기 헤더에서 레이드명은 그룹 지정 색상, 난이도명은 `diffClass()` 색상을 사용하도록 수정.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `CODEX_SESSION_LOG.md`, `index.html`, `raid.html` LF→CRLF 변환 경고를 출력.

## 2026-04-29 02:50 - raid 뷰어 레이드 현황 진행률/정렬 재수정

### 요청
- `raid.html` 뷰어 레이드 현황에서 레이드 정렬이 파티 구성의 레이드명/난이도 순서를 따르도록 수정.
- 계정별 레이드 완료를 progress bar로 표시.
- 일정 표시는 `4/23` 같은 날짜가 아니라 요일로 표시.
- 레이드명과 난이도명 텍스트 크기를 맞춤.
- 캐릭터 카드 우상단의 `0/5` 숫자 표시를 progress bar로 대체.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 뷰어 레이드 현황 정렬 키를 `getAllGroupNames()` 레이드 그룹 순서, 프리셋 `sort_order`, 숙제 `sort_order` 순서로 변경.
- 계정/부계정 헤더에 레이드 완료 progress bar와 overview 스타일의 유통/귀속/더보기 골드 `획득 / 전체` progress bar를 추가.
- 주간 일정 연동 표시는 날짜 대신 `목요일` 같은 요일 라벨로 변경.
- 레이드명/난이도명 텍스트 크기를 동일하게 맞추는 `.vo-diff` 스타일 추가.
- 캐릭터 카드 헤더의 완료 수 텍스트를 제거하고 진행률 바만 표시하도록 변경.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `CODEX_SESSION_LOG.md`, `raid.html` LF→CRLF 변환 경고를 출력.

## 2026-04-29 03:00 - raid 뷰어 progress bar 렌더링 버그 수정

### 요청
- `raid.html` 뷰어 레이드 현황의 progress bar가 채워지지 않는 문제 수정.
- 캐릭터 카드 우상단 progress bar 오른쪽에 `0/5` 형식의 완료 수를 함께 표시.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `.vo-progress-fill`, `.vo-card-progress-fill`에 `display:block`을 추가해 inline 요소 때문에 width/height가 막대로 렌더링되지 않던 문제를 수정.
- 캐릭터 카드 헤더를 `캐릭터명 / progress bar / 완료수` 3열로 변경.
- `.vo-card-count` 스타일을 추가해 progress bar 우측에 `done/total` 수치를 표시.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `CODEX_SESSION_LOG.md`, `raid.html` LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- 실제 브라우저에서 재화 카드 폭/색감, 긴 재화명 줄바꿈, 일정 모달 목록 순서, 레이드 그룹/난이도 색상 표시를 확인 필요.

## 2026-04-29 02:35 - 재화 액션 모드 및 raid 뷰어/오늘 표시 피드백 반영

### 요청
- `index.html` 재화 현황에서 수정/삭제 모드로 전환하면 카드 내부 액션 아이콘 배치가 깨지는 문제 수정.
- `raid.html` 주간 일정의 "오늘" 표시를 자정 기준이 아니라 오전 6시 초기화 기준으로 변경.
- `raid.html` 뷰어 모드 주간 일정에서 완료 버튼 제거.
- `raid.html` 뷰어 모드 레이드 현황을 파티 구성의 레이드/난이도 순서에 맞게 정렬하고, 계정별 완료/유통골드/귀속골드/더보기골드 요약 및 일정 날짜 표시를 추가.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 재화 수정/삭제 모드에서 액션 아이콘이 별도 줄처럼 떨어지지 않도록 액션 모드 전용 그리드 폭과 카드 테두리 규칙을 추가.
- `raid.html`
  - `getGameNowKST()`를 추가해 오전 6시 전에는 전날을 게임 기준 날짜로 계산하도록 변경.
  - 주간 일정의 오늘 강조와 일정 추가 기본 요일을 게임 기준 날짜로 통일.
  - 뷰어 모드 일정 카드에서 완료 버튼을 렌더링하지 않도록 변경.
  - 뷰어 레이드 현황 데이터 로딩에 레이드 프리셋/파티/파티원/일정 정보를 포함.
  - 뷰어 레이드 현황 카드를 캐릭터별 카드형 UI로 개선하고, 레이드 정렬을 프리셋 `sort_order` 기준으로 맞춤.
  - 계정/부계정 묶음별 완료 수, 남은 유통골드, 귀속골드, 더보기골드를 표시.
  - 파티에 연동된 레이드가 이번 주 일정에 있으면 해당 카드 우측에 날짜를 표시.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 실행 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검사로 5개 HTML 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검사로 5개 HTML 모두 사용 CSS 변수 정의 확인.
- `git diff --check` 통과. 단, Git이 `CODEX_SESSION_LOG.md`, `index.html`, `raid.html` LF→CRLF 변환 경고를 출력.
## 2026-04-29 03:15 - HANDOFF 인수인계 문서 추가

### 요청
- 연구실/집 컴퓨터 사이에서 매번 긴 시작 프롬프트를 새로 요청하지 않도록 고정 인수인계 문서를 추가.
- 오늘 작업 종료 시점 기준으로 다음 작업자가 바로 이어받을 수 있게 `HANDOFF.md`를 갱신.

### 수정 파일
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `HANDOFF.md` 신규 작성.
- 다음 작업자가 사용할 시작 문장, 필수로 읽을 문서, 프로젝트 규칙, 최근 구현 내용, 다음 수동 확인 항목, 현재 PC의 검증 이슈, 작업 종료 루틴을 정리.
- 최근 `index.html` 재화현황 수정, `raid.html` 일정/뷰어/레이드 현황 수정, `FULL_TEST_SIMULATION.md` 작성 흐름을 인수인계 내용에 반영.

### 검증
- `node tools/check-project.js` 실행 시 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- `git diff --check` 통과. 단, Git이 `CODEX_SESSION_LOG.md`의 LF→CRLF 변환 경고를 출력.
- 문서 추가 작업이므로 HTML 구조 변경은 없음.

## 2026-04-29 10:52 - 일일숙제 선택 확장 및 파티구성 긴 레이드명 보정

### 요청
- `index.html` 일일숙제 복제 모달에 전체 선택과 계정별 선택 추가.
- `index.html` 숙제 삭제 일괄 선택에서 현재 계정 캐릭터만 보이던 범위를 전체 계정/전체 캐릭터로 확장하고 전체/계정별 선택 제공.
- `raid.html` 파티구성 탭에서 긴 레이드명이 이미지 옆에서 줄바꿈되어 레이아웃이 깨지는 문제 수정.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 일일숙제 복제 캐릭터 목록에 전체 선택 체크박스와 계정별 선택 체크박스를 추가.
  - 복제 실행 시 계정 체크박스가 대상 캐릭터로 처리되지 않도록 캐릭터 체크박스만 수집하도록 변경.
  - 캐릭터 숙제 삭제 시 같은 이름 숙제를 현재 계정이 아니라 모든 계정의 모든 캐릭터에서 찾도록 변경.
  - 일괄 삭제 모달에서 캐릭터 선택 변경 시 계정별 체크박스와 전체 선택 상태가 함께 갱신되도록 보정.
- `raid.html`
  - 파티구성 레이드 그룹명과 파티명 영역에 `min-width:0`, `overflow:hidden`, `text-overflow:ellipsis`, `white-space:nowrap`를 적용.
  - 레이드명 텍스트를 별도 span으로 감싸 아이콘 옆 텍스트가 두 줄로 밀리지 않고 말줄임 처리되도록 수정.

### 검증
- `node tools/check-project.js`는 일반 권한에서 현재 PC의 `node.exe` EPERM 문제로 실패했으나, 권한 우회 실행으로 통과.
- 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 JavaScript syntax OK.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git이 `index.html`, `raid.html`의 LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- 브라우저에서 일일숙제 복제 모달의 전체 선택/계정별 선택/개별 선택 조합 확인.
- 숙제 삭제 모달에서 다른 계정 캐릭터의 같은 이름 숙제가 표시되고 선택 삭제되는지 확인.
- `raid.html` 파티구성 탭에서 긴 레이드명이 아이콘 옆 한 줄 말줄임으로 보이는지 확인.

## 2026-04-29 11:03 - 숙제 일괄 삭제 기준을 복제 그룹 ID로 변경

### 요청
- 숙제 삭제 버튼 클릭 시 같은 이름 기준으로 전체 계정/캐릭터를 찾으면서 관련 없는 숙제가 삭제 후보로 표시되는 문제 수정.
- 복제본끼리만 안정적으로 묶일 수 있도록 이름이 아닌 ID 기반 방식 검토 및 적용.

### 수정 파일
- `index.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `schema.sql`
  - `tasks.clone_group_id`, `expedition_tasks.clone_group_id` 컬럼 추가.
  - 두 컬럼에 대한 조회 인덱스 추가.
- `index.html`
  - 신규 상위 숙제 생성 시 생성된 자기 `id`를 `clone_group_id`로 저장하도록 보정.
  - 일일/주간 숙제 복제 시 원본과 복제본이 같은 `clone_group_id`를 공유하도록 변경.
  - 원정대 숙제 복제도 같은 방식으로 `clone_group_id`를 공유하도록 변경.
  - 삭제 모달 후보 조회를 숙제명 비교에서 `clone_group_id` 비교로 변경해 이름만 같은 다른 숙제가 섞이지 않도록 수정.
  - 삭제 모달 안내 문구를 "같은 이름"이 아니라 "복제본" 기준으로 변경.
- `DB_MIGRATION_LOG.md`
  - Supabase SQL Editor에서 적용할 clone group 컬럼/인덱스 마이그레이션 기록 추가.

### 검증
- `node tools/check-project.js`는 일반 권한에서 현재 PC의 `node.exe` EPERM 문제로 실패했으나, 권한 우회 실행으로 통과.
- 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 JavaScript syntax OK.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git이 `DB_MIGRATION_LOG.md`, `index.html`, `schema.sql`의 LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- Supabase SQL Editor에 최신 `schema.sql` 또는 clone group ALTER/INDEX SQL 적용 필요.
- 새로 복제한 숙제 삭제 시 복제본만 후보로 뜨고, 이름만 같은 별도 숙제는 뜨지 않는지 확인.
- 기존에 이미 복제되어 있던 과거 숙제는 `clone_group_id`가 없을 수 있으므로, 이후 새 복제본부터 정확히 묶이는지 확인.

## 2026-04-29 11:29 - 숙제 월간 초기화 주기 추가

### 요청
- 현재 일일숙제/원정대 숙제의 초기화 주기가 매일/매주만 있으므로 `매달 1일` 초기화 옵션 추가.

### 수정 파일
- `index.html`
- `FEATURE_SPEC.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 숙제 추가/수정 모달의 그룹 선택에 `월간 숙제` 버튼 추가.
  - 초기화 주기 select에 `매월 1일 (06:00 KST)` 옵션 추가.
  - `reset_type='monthly'`를 지원하도록 초기화 기준 계산 추가.
  - 월간 초기화 기준은 KST 매월 1일 06:00으로 계산.
  - 캐릭터 숙제 영역에 `월간 숙제` 컬럼을 추가하고 월간 배지 색상 추가.
  - 월간 숙제는 활성화 요일 설정 없이 항상 표시 대상으로 처리.
- `FEATURE_SPEC.md`
  - 숙제 초기화 스펙을 일일/주간/월간으로 갱신.

### 검증
- `node tools/check-project.js`는 일반 권한에서 현재 PC의 `node.exe` EPERM 문제로 실패했으나, 권한 우회 실행으로 통과.
- 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 JavaScript syntax OK.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git이 `index.html`의 LF→CRLF 변환 경고를 출력.

### 남은 수동 확인
- 브라우저에서 숙제 추가/수정 모달의 월간 선택 UI 확인.
- 월간 숙제가 월간 컬럼에 표시되고 `매월 1일` 배지가 보이는지 확인.
- 매월 1일 06:00 KST 기준 전후 완료 상태 초기화가 기대대로 계산되는지 확인.

## 2026-04-29 12:20 - 휴식 게이지 및 레이드 연동 표시 보정

### 요청
- 일반/원정대 숙제에 휴식 게이지 설정과 현재 게이지 입력, 강조 포인트 기반 활성화 표시를 추가.
- 월간 숙제는 별도 칸이 아니라 주간 숙제 칸에 같이 표시.
- `raid.html` 파티 슬롯 제거 시 `index.html` 레이드 숙제가 삭제되는 문제 수정.
- 공유 링크 레이드 현황에 골드 정보와 레이드순/요일순 정렬 토글 추가.
- 파티 배치가 없는 레이드 숙제에 파티연동 배지가 표시되는 문제를 `index.html`, `overview.html`, `raid.html` 공유 링크에서 수정.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `schema.sql`
- `FEATURE_SPEC.md`
- `BUG_HISTORY.md`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `tasks`, `expedition_tasks`에 휴식 게이지 컬럼을 추가하고 `schema.sql` 및 마이그레이션 로그에 반영.
- 숙제 추가/수정 모달에 휴식 게이지 사용 체크, 최대/현재/충전/소모/강조 포인트/일일 최대 클리어 횟수 입력 UI 추가.
- 휴식 게이지 사용 숙제는 현재 게이지가 강조 포인트 미만이면 기본 숨김 처리하고, 활성화 보이기 상태에서는 표시되도록 기존 활성화 필터와 결합.
- 리셋 처리 시 미완료 숙제는 충전, 완료 숙제는 현재 게이지가 1회 소모량 이상인 경우에만 소모하도록 처리.
- 월간 숙제 별도 칸을 제거하고 주간/월간 칸에 함께 렌더링.
- 일반 파티 슬롯 제거는 `raid_party_members`만 제거하도록 변경해 레이드 숙제가 삭제되지 않게 수정.
- 같은 레이드 프리셋 내에서 동일 캐릭터를 다시 배치하면 기존 중복 슬롯을 먼저 제거.
- 파티연동 배지는 실제 파티 멤버 배치 또는 임시 파티 추가가 있을 때만 표시하도록 `index.html`, `overview.html`, 공유 링크 현황 로직 보정.
- 공유 링크 레이드 현황 캐릭터 카드에 유통/귀속/더보기 골드 칩을 표시하고, 레이드 목록 순서/요일 순서 토글을 추가.

### 검증
- `node tools/check-project.js`는 일반 샌드박스에서 Windows 사용자 경로 EPERM으로 실패 후, 권한 상승 실행으로 통과.
- 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 경고 출력.

### 남은 수동 확인
- Supabase SQL Editor에 최신 `schema.sql` 또는 휴식 게이지 ALTER SQL 수동 적용 필요.
- 브라우저에서 휴식 게이지 미완료/완료 후 다음 초기화 시 충전/소모 동작 확인.
- 공유 링크 뷰어에서 레이드순/요일순 토글, 골드 칩, 파티연동 배지 표시 조건 확인.

## 2026-04-29 12:28 - 공유 링크 레이드 현황 기본 정렬 변경

### 요청
- `raid.html` 공유 링크 레이드 현황의 기본 탭을 요일순으로 변경.
- 요일순 정렬은 수요일이 가장 먼저, 화요일이 가장 마지막이 되도록 변경.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 공유 링크 레이드 현황 정렬 기본값을 `요일 순`으로 변경.
- 요일 정렬 우선순위를 수 → 목 → 금 → 토 → 일 → 월 → 화로 변경.
- 요일 정보가 없는 레이드는 기존처럼 맨 뒤에서 레이드 목록 순서로 정렬.

## 2026-04-29 16:37 - 작업 종료용 HANDOFF 갱신

### 요청
- `HANDOFF.md`를 만들어달라는 요청과 함께 오늘 작업 종료용 인수인계 내용을 최신화.

### 수정 파일
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 기존 `HANDOFF.md`를 오늘 최종 작업 상태 기준으로 갱신.
- 다음 컴퓨터에서 사용할 시작 문장과 분석 전용 시작 문장을 정리.
- 최근 반영된 일일숙제 복제/삭제 선택 확장, `clone_group_id` 삭제 기준, 월간 초기화, 휴식 게이지, 파티연동 배지 보정, 공유 링크 레이드 현황 요일순 기본값을 인수인계에 반영.
- 실제 Supabase SQL Editor에 적용해야 하는 `clone_group_id` 및 휴식 게이지 컬럼 목록을 별도 알림으로 정리.
- 다음 수동 확인 항목과 현재 PC의 검증 이슈를 최신화.

### 검증
- 문서 갱신 작업이라 HTML 코드는 수정하지 않음.
- `node tools/check-project.js`는 일반 권한에서 Windows 사용자 경로 EPERM으로 실패 후, 권한 상승 실행으로 통과.

### 남은 문제
- 다음 작업 시작 전 Supabase SQL Editor에 최신 `schema.sql` 또는 `DB_MIGRATION_LOG.md`의 ALTER SQL 적용 여부 확인 필요.
## 2026-04-29 17:05 - raid 공지 댓글 기능 추가

### 요청
- `raid.html` 공지 아래 댓글 기능 추가.
- 댓글은 공유 링크 뷰어에서도 작성 가능해야 함.
- 댓글은 주마다 달라져야 하며, 미래 주차에도 미리 작성 가능해야 함.

### 수정 파일
- `raid.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `FEATURE_SPEC.md`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 주간 공지 아래 댓글 영역을 추가.
  - 댓글은 `week_start_date` 기준으로 현재 선택된 주차에만 표시되도록 구현.
  - 닉네임과 댓글 내용을 입력해 등록할 수 있도록 구현.
  - 공유 링크 뷰어 모드에서도 댓글 입력/등록 가능.
  - 편집 모드에서는 댓글 삭제 버튼을 제공하고, 뷰어 모드에서는 삭제 버튼을 숨김.
  - `raid_notice_comments` 테이블이 아직 Supabase에 없을 경우 페이지 전체 로딩은 유지하고 댓글 영역에 테이블 미적용 안내를 표시.
- `schema.sql`
  - `raid_notice_comments` 테이블 추가.
  - `raid_notice_comments` RLS 비활성화 및 주차/작성일 인덱스 추가.
- `DB_MIGRATION_LOG.md`
  - Supabase SQL Editor에서 적용할 `raid_notice_comments` 생성 SQL 기록.
- `FEATURE_SPEC.md`
  - 주차별 공지 댓글과 공유 링크 댓글 작성 요구사항 추가.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- 앱 내 Node REPL 기반 JavaScript parse 검사도 같은 OS 권한 문제로 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.
## 2026-04-29 17:18 - raid 공지 댓글 접기 기능 추가

### 요청
- 공지 아래 댓글 영역에 접기 기능 추가.

### 수정 파일
- `raid.html`
- `FEATURE_SPEC.md`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 공지 댓글 헤더에 접기/펼치기 버튼 추가.
  - 댓글 목록과 입력폼을 `notice-comment-body`로 감싸 접힘 상태에서 숨기도록 변경.
  - 접힘 상태를 `localStorage.la_notice_comments_collapsed`에 저장해 새로고침 후에도 유지.
  - 접힌 상태에서도 댓글 개수는 헤더에 표시되도록 조정.
- `FEATURE_SPEC.md`, `HANDOFF.md`
  - 공지 댓글 접기/펼치기 요구사항과 수동 확인 항목 추가.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.
## 2026-04-29 17:35 - raid 파티 구성 목록 다중 펼침 상태 추가

### 요청
- `raid.html` 레이드 그룹 앞 아이콘이 PC마다 다르게 보이는 이유 확인.
- 파티 구성 왼쪽 목록에서 한 레이드/난이도를 열어둔 상태로 다른 레이드/난이도를 눌러도 기존 항목이 닫히지 않게 수정.

### 수정 파일
- `raid.html`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 레이드 그룹 아이콘은 현재 `localStorage`의 `la_gicon_레이드명` 기반이라 PC별로 다를 수 있음을 확인.
  - 파티 구성 왼쪽 목록의 펼침 상태를 기존 단일 선택 상태(`selGroupName`, `selPresetId`)와 분리.
  - 열린 레이드 그룹은 `openRaidGroups`, 열린 난이도는 `openRaidPresets` Set으로 관리.
  - 펼침 상태를 `localStorage.la_raid_open_groups`, `localStorage.la_raid_open_presets`에 저장.
  - 그룹/난이도/파티 선택 시 기존에 열려 있던 다른 항목을 닫지 않도록 변경.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.
## 2026-04-29 17:50 - 캐릭터별 섹션 표시 설정 추가

### 요청
- 캐릭터마다 레이드 숙제 / 재화 현황 / 커스텀 노트를 비활성화할 수 있게 수정.
- 비활성화하면 화면에서 안 보이고, 나중에 다시 볼 수 있어야 함.

### 수정 파일
- `index.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `FEATURE_SPEC.md`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`
  - 캐릭터 수정 모달에 `레이드 숙제`, `재화 현황`, `커스텀 노트` 표시 체크박스 추가.
  - 체크 해제된 섹션은 `renderTaskArea()`에서 렌더링하지 않도록 변경.
  - 데이터는 삭제하지 않고 숨김 처리만 하므로, 다시 체크하면 기존 내용이 그대로 표시됨.
  - 설정값은 `characters.show_raid_tasks`, `characters.show_currencies`, `characters.show_custom_notes`에 저장.
- `schema.sql`
  - `characters` 테이블 생성 정의와 기존 설치 업데이트용 ALTER에 표시 설정 컬럼 3개 추가.
- `DB_MIGRATION_LOG.md`, `FEATURE_SPEC.md`, `HANDOFF.md`
  - 신규 컬럼과 수동 확인 항목 기록.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.
## 2026-04-29 18:05 - raid 그룹 아이콘 DB 저장 전환

### 요청
- `raid.html` 파티 구성의 레이드명 앞 아이콘이 localStorage에 저장되는 문제 수정.
- 모든 아이콘은 localStorage가 아니라 DB에 저장되어야 한다는 기존 규칙 반영.

### 수정 파일
- `raid.html`
- `index.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `FEATURE_SPEC.md`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 레이드 그룹 아이콘/색상 저장소를 `localStorage(la_gicon_*, la_gc_*)`에서 `raid_group_settings` DB 테이블로 전환.
  - `getGroupIcon()`, `getGroupColor()`가 DB 로드 결과를 기준으로 동작하도록 변경.
  - 기존 localStorage의 `la_gicon_*`, `la_gc_*`, `la_raid_groups` 값은 `raid_group_settings`에 upsert 후 제거하는 마이그레이션 로직 추가.
  - 새 레이드 그룹 추가/수정/삭제 시 `raid_group_settings`를 함께 upsert/delete.
  - `raid_group_settings` 테이블이 없으면 페이지 전체는 유지하되, 레이드 그룹 저장 시 테이블 적용 안내를 표시.
- `schema.sql`, `index.html` 내 초기 SQL
  - `raid_group_settings` 테이블 생성 및 RLS 비활성화 SQL 추가.
- `DB_MIGRATION_LOG.md`, `FEATURE_SPEC.md`, `HANDOFF.md`
  - 신규 테이블과 localStorage 아이콘 저장 제거 흐름 기록.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-04-29 18:20 - 작업 종료용 HANDOFF 갱신

### 요청
- 오늘 대화를 종료하고 다른 컴퓨터로 넘어가기 위한 인수인계 작업 수행.
- 다른 컴퓨터에서 실행할 시작 프롬프트 제공.

### 수정 파일
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `HANDOFF.md`의 현재 작업 상태와 Supabase Migration Reminder를 최신 상태로 보정.
- `raid_group_settings`, 캐릭터 섹션 표시 설정 컬럼, `raid_notice_comments` 적용 필요성을 명시.
- 현재 PC의 `node.exe Access is denied` 검증 실패 상태를 실제 결과에 맞게 수정.
- 현재 작업 트리에 untracked `images/*.png` 파일들이 있음을 다음 작업자가 확인하도록 기록.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe` 권한 문제로 `Access is denied` 실패.
- PowerShell 보조 검증으로 5개 주요 HTML(`index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`) 모두 `</html>` 뒤 코드 없음 확인.
- PowerShell 보조 검증으로 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-04-30 00:00 - 전체 점검 후 고위험 버그 및 성능 보정

### 요청
- 이전 분석에서 나온 위험 지점을 전부 수정하고, 렉을 유발할 수 있는 코드를 최적화.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html` 초기 SQL에 누락되어 있던 `raid_notice_comments` 테이블/RLS 비활성화/인덱스 SQL을 추가.
- `index.html`, `overview.html`, `parties.html`에서 레이드 그룹 아이콘/색상을 `raid_group_settings` DB 기준으로 로드하도록 변경.
- `raid_group_settings` 테이블이 없을 때만 기존 localStorage 아이콘/색상을 fallback으로 사용하도록 보정.
- `overview.html`, `parties.html`에 `raid_group_settings` 로딩 실패 시 페이지 전체가 깨지지 않는 방어 로직 추가.
- `parties.html` 캐릭터 필터 계정 버튼 템플릿에 남아 있던 불필요한 `}` 출력 가능성을 제거.
- `index.html`, `raid.html` 드래그 정렬 저장에서 `Promise.all`을 `await`하고 저장 실패를 사용자에게 알리도록 변경.
- `raid.html` 공지 댓글 로드를 전체 댓글 조회에서 현재 선택 주차 조회로 변경해 댓글 데이터가 많아질 때 초기 로딩 부담을 줄임.

### 검증
- 일반 권한 `node tools/check-project.js`는 Windows 사용자 경로 `EPERM`으로 실패.
- 권한 상승 실행 `node tools/check-project.js` 통과.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

### 남은 문제
- 실제 Supabase SQL Editor에 최신 `schema.sql` 또는 `index.html` 초기 SQL의 `raid_notice_comments`, `raid_group_settings` 적용 여부 확인 필요.
- 브라우저에서 다른 컴퓨터 기준 레이드 그룹 아이콘/색상, 공지 댓글 주차 이동, 드래그 정렬 저장을 수동 확인 필요.

## 2026-04-30 00:00 - 공유 뷰어 탭/overview 골드바/파티 목록 접힘 보정

### 요청
- 공유 링크 뷰어는 상단에 레이드 / 레이드 현황 두 탭만 보이도록 정리.
- `overview.html` 레이드 완료 progress bar는 정상이나 유통/귀속/더보기 골드 progress bar가 보기 좋지 않은 문제 수정.
- `raid.html` 파티 구성 목록에서 선택된 파티가 없어도 레이드/난이도가 접히지 않는 문제 수정.

### 수정 파일
- `raid.html`
- `overview.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 뷰어 상단 탭의 `주간 일정` 문구를 `레이드`로 변경.
  - 공유 링크 뷰어에서는 내부 `파티 구성 / 주간 일정` 탭 바를 숨기고, 뷰어 전용 `레이드 / 레이드 현황` 탭만 보이도록 변경.
  - 파티 구성 목록의 펼침 판정을 `openRaidGroups`, `openRaidPresets` 기준으로만 하도록 변경.
  - 그룹/난이도 토글 시 선택 상태(`selGroupName`, `selPresetId`)를 강제로 갱신하지 않게 해 사용자가 닫은 항목이 다시 열리지 않도록 보정.
- `overview.html`
  - 골드 progress chip의 최소 너비와 grid column을 조정해 숫자가 progress bar를 밀어내거나 줄바꿈으로 깨지지 않게 수정.
  - 유통/귀속/더보기 골드 progress bar가 충분한 폭을 확보하도록 보정.

### 검증
- 일반 권한 `node tools/check-project.js`는 Windows 사용자 경로 `EPERM`으로 실패.
- 권한 상승 실행 `node tools/check-project.js` 통과.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-04-30 00:00 - 추가기능 및 버그 수정 문서 전체 반영

### 요청
- `추가기능 및 버그 수정.docx`의 기능/버그 수정 항목을 빠짐없이 구현.
- 공유링크, overview 골드 표시, core 사용자 조합 순서, 임시파티 표시/중복, 전투력, 파티 목록 접힘, 주간일정 파티 이동을 포함.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `core.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `schema.sql`, `index.html` 초기 SQL
  - `characters.combat_power numeric default 0` 컬럼 추가.
- `index.html`
  - 캐릭터 추가/수정 모달에 전투력 입력 추가.
  - 캐릭터 탭/복제 삭제 후보/레이드 숙제 아이콘 fallback 표시 보정.
  - 임시파티해제 상태를 `임시파티해제` 배지로 표시.
- `raid.html`
  - 공유 링크 최초 진입 시 본계정 선택 화면 표시.
  - 선택한 본계정과 부계정 캐릭터 범위를 localStorage에 저장하고, 공유 링크의 슬롯 강조/레이드 현황 필터 기본값으로 사용.
  - 공유 링크 상단 탭을 `레이드 / 레이드 현황` 두 개만 쓰도록 정리.
  - 공유 링크 레이드 현황에서 선택 계정 범위에 한해 레이드 완료 처리 가능.
  - 공유 링크 레이드 현황에 레이드 추가 모달 추가. 추가된 레이드 숙제는 DB 기준으로 index/overview/parties에 반영.
  - 댓글과 슬롯 강조 필터 기본 상태를 접힘으로 변경.
  - 파티 구성 목록 열림 판정을 선택 상태와 분리해 사용자가 닫은 그룹/난이도가 다시 강제 열리지 않게 수정.
  - 주간 일정 카드에서 파티 버튼으로 파티 구성의 해당 파티로 이동 가능.
  - 임시파티 교체 시 기존 멤버는 `removed`로 기록해 `임시파티해제`, 신규 멤버는 `added`로 기록해 `임시파티연동`으로 표시.
  - 전투력을 파티 슬롯/캐릭터 선택/임시파티 UI에 표시.
- `overview.html`
  - 개별 레이드 행에 유통/귀속/더보기 골드 수령 여부 칩 표시.
  - 골드 progress bar 레이아웃 보정.
  - 임시파티해제 배지 표시.
  - 전투력 표시 보강.
- `parties.html`
  - 임시 제거된 기존 멤버는 `임시파티해제`로 표시.
  - 임시 추가/임시 해제/파티 없는 레이드가 중복으로 보이지 않도록 정리.
  - 파티 탈퇴 시 레이드 숙제는 삭제하지 않고 파티 슬롯만 제거하도록 변경.
  - 전투력 표시 보강.
- `core.html`
  - 사용자 조합 카드에 위/아래 이동 버튼 추가.
  - 조합 순서 변경 시 `character_cores.cores.__combos` 배열 순서를 저장.
  - 전투력 표시 보강.

### 검증
- 일반 권한 `node tools/check-project.js`는 Windows 사용자 경로 `EPERM`으로 실패.
- 권한 상승 실행 `node tools/check-project.js` 통과.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

### 수동 확인 필요
- Supabase SQL Editor에 `characters.combat_power` 컬럼 적용 필요.
- 공유링크 최초 진입 계정 선택, 계정 변경, 선택 계정 레이드 완료 처리, 레이드 추가를 브라우저에서 확인 필요.
- 임시파티에서 기존 W 제거 + 신규 Y 추가 시 index/overview/parties 표시와 다음 주 복구 확인 필요.

## 2026-04-30 00:00 - 추가기능 및 버그 수정2 문서 반영

### 요청
- `추가기능 및 버그 수정2.docx`의 공유링크, overview 표기, 임시파티해제 아이콘, 테스트 날짜, 전투력 CSS 관련 잔여 항목 반영.

### 수정 파일
- `index.html`
- `raid.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`
  - 공유링크에서 계정 선택 또는 계정 변경 후 레이드 탭으로 이동할 때 기존 내부 파티 구성 탭이 같이 보이지 않도록 `view-party`를 명시적으로 숨김.
  - 공유링크 레이드 탭의 주간일정 영역에서도 기존 계정 변경 버튼 흐름을 유지.
  - 공유링크 레이드현황의 개별 레이드 골드 여부 칩을 금액 표기에서 `유통 O/X`, `귀속 O/X`, `더보기 O/X`로 변경.
- `overview.html`
  - 이전 작업에서 이미 개별 레이드 골드 여부 칩을 `유통 O/X`, `귀속 O/X`, `더보기 O/X`로 반영한 상태 확인.
- `index.html`
  - 임시파티해제된 레이드 숙제가 `preset_id`를 잃은 경우에도 해당 주차 일정의 파티/프리셋을 역추적해 레이드명, 난이도, 아이콘, 색상, 파티 팝업 기준 프리셋을 복구.
  - 이로써 W 캐릭터가 임시파티에서 제거된 뒤 index 레이드 숙제에 아이콘이 빠지는 문제를 보정.
- `parties.html`
  - 전투력 표시 추가 과정에서 바뀐 파티 슬롯 CSS를 원래 flex 기반 레이아웃에 가깝게 되돌림.

### 검증
- 일반 권한 `node tools/check-project.js`는 Windows 사용자 경로 `EPERM`으로 실패.
- 권한 상승 실행은 현재 Codex 사용량 제한으로 승인되지 않아 수행하지 못함.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

### 수동 확인 필요
- 공유링크에서 계정 선택 후 파티구성 화면이 아니라 레이드 주간일정 화면만 보이는지 확인 필요.
- 공유링크 레이드현황과 `overview.html`의 개별 레이드 칩이 `유통 O/X`, `귀속 O/X`, `더보기 O/X`로 보이는지 확인 필요.
- 임시파티에서 W 제거 + Y 추가 후 W의 `index.html` 레이드 숙제 아이콘과 파티 팝업이 정상인지 확인 필요.

## 2026-04-30 00:15 - 공유링크 계정 변경 버튼 상단 고정

### 요청
- 공유링크의 두 탭 모두에서 계정 변경 버튼에 접근할 수 있도록 보정.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 공유 모드 상단 배너의 레이드/레이드 현황 탭 버튼 옆에 `계정 변경` 버튼을 추가.
- 기존 주간일정 topbar 및 레이드 현황 topbar의 계정 변경 버튼은 유지하고, 탭 전환 상태와 관계없이 상단에서 항상 접근 가능하도록 함.

### 검증 필요
- 공유링크에서 레이드 탭과 레이드 현황 탭을 각각 열었을 때 상단 배너의 `계정 변경` 버튼이 보이고 계정 선택 화면으로 이동하는지 브라우저에서 확인 필요.

## 2026-04-30 00:35 - 골드체크 통합 및 공유 레이드현황 편집 기능

### 요청
- `overview.html`과 공유링크 레이드현황에서 유통/귀속 골드 수령 여부를 각각 표시하지 않고 `골드체크 O/X`로 통합.
- `index.html` 레이드 숙제에서도 유통/귀속 체크를 하나의 `골드체크`로 통합.
- 공유링크 레이드현황 탭에서 레이드 추가뿐 아니라 수정/삭제도 가능하게 보정.
- 공유링크에서 캐릭터 추가 후 레이드가 없어 현황에 보이지 않는 문제 해결.

### 수정 파일
- `index.html`
- `overview.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 기존 DB 컬럼 `receive_gold`, `receive_bound`는 유지하되 UI와 집계에서는 두 값이 모두 켜진 경우만 `골드체크 O`로 판단하도록 변경.
- `index.html` 레이드 숙제 아이템의 유통/귀속 개별 토글을 `골드체크 O/X` 단일 토글로 교체하고, 클릭 시 두 컬럼을 함께 업데이트.
- `overview.html` 및 공유링크 레이드현황의 개별 레이드 칩을 `골드체크 O/X`, `더보기 O/X` 형태로 정리.
- 공유링크 레이드현황의 캐릭터 카드는 레이드 숙제가 없어도 표시되도록 변경.
- 공유링크에서 캐릭터 추가 완료 후 해당 캐릭터의 레이드 추가 모달을 자동으로 열어 첫 레이드 등록을 이어서 진행하도록 변경.
- 공유링크 레이드현황의 각 레이드 행에 `수정`, `삭제` 버튼을 추가하고, 선택 계정 범위 내 레이드만 수정/삭제되도록 제한.

### 검증 필요
- `index.html`에서 `골드체크` 클릭 시 유통/귀속 합산과 남은 골드 표시가 함께 바뀌는지 확인 필요.
- 공유링크 레이드현황에서 레이드 수정/삭제 후 카드와 집계가 즉시 갱신되는지 확인 필요.
- 공유링크에서 캐릭터 추가 후 빈 캐릭터 카드가 보이고, 이어서 열린 레이드 추가 모달로 첫 레이드를 추가할 수 있는지 확인 필요.

## 2026-04-30 00:45 - 공유 레이드현황 빈 캐릭터 표시 범위 축소

### 요청
- 공유링크 레이드현황에서 새 캐릭터 추가 문제를 해결하면서 기존 레이드 없는 캐릭터까지 표시되는 부작용 보정.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 공유링크 레이드현황의 기본 표시 기준을 다시 `레이드 숙제가 있는 캐릭터`로 제한.
- 공유링크에서 방금 추가한 캐릭터만 메모리 상태 `viewerPendingCharId`로 임시 표시하도록 변경.
- 새 캐릭터에 첫 레이드 추가가 성공하면 임시 표시 상태를 해제.
- 계정 선택/계정 변경 시 임시 표시 상태를 초기화.
- 임시 상태는 localStorage에 저장하지 않아 새로고침 시 자동으로 사라지도록 처리.

### 검증 필요
- 기존 레이드 없는 캐릭터는 공유 레이드현황에 보이지 않는지 확인 필요.
- 공유링크에서 새 캐릭터 추가 직후 해당 캐릭터만 빈 카드로 보이고 레이드 추가 모달이 이어서 열리는지 확인 필요.
- 첫 레이드 추가 후 새 캐릭터가 정상 레이드 카드로 유지되는지 확인 필요.

## 2026-05-02 - overview 레이드 상태 배지 정리

### 요청
- `overview.html`의 레이드 행에서 `골드체크 O/X`, `더보기 O/X`, `파티연동` 텍스트 칩이 난잡해 보이는 문제를 개선.
- `index.html`은 수정하지 않고 `overview.html`만 변경.

### 수정 파일
- `overview.html`

### 변경 내용
- 개별 레이드 행의 상태 표시를 `O/X` 텍스트 대신 짧은 아이콘 배지로 변경.
- 골드체크는 `🪙 수령/제외`, 더보기는 `🎁 적용/제외`, 파티는 `🔗 연동/없음`, 임시파티는 `✨ 임시연동`, `↩ 임시해제`로 표시.
- 파티연동 없음도 회색 배지로 표시해 각 레이드의 상태를 같은 위치에서 확인할 수 있게 정리.
- 기존 파티연동/임시파티 클릭 동작은 유지.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-04 - raid 미배치 파티 클릭 선택 및 상단 정보창 개선

### 요청
- `raid.html` 주간 일정 우측 미배치 파티 패널에서 마우스를 올리는 것만으로 정보창이 바뀌지 않게 하고, 파티를 클릭했을 때 해당 파티 정보가 보이도록 수정.
- 미배치 파티 패널 최상단의 선택 파티 정보창이 더 명확하게 보이도록 개선.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 미배치 파티 카드의 `mouseenter`/`focus` 기반 정보 표시를 제거하고, 클릭 및 키보드 Enter/Space 선택으로만 상단 정보창을 갱신하도록 변경.
- 선택된 미배치 파티 카드에 `selected` 상태와 `aria-selected`를 부여해 현재 보고 있는 파티를 목록에서도 구분 가능하게 함.
- 상단 `unplaced-preview`에 `선택 파티 정보` 라벨, 강조 상단 라인, 파티/인원/입장 레벨 칩 스타일을 추가해 정보창의 시각적 우선순위를 강화.
- 미선택 상태 안내 문구를 클릭 방식에 맞게 수정.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `core.html`, `index.html`, `overview.html`, `parties.html`, `raid.html` LF→CRLF 경고 출력.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index.html` LF→CRLF 경고 출력.

## 2026-05-04 - core/raid/overview/parties 저위험 최적화 및 저장소 파싱 보강

### 요청
- `core.html`, `raid.html`, `overview.html`, `parties.html`도 코드 최적화 및 리팩토링.

### 수정 파일
- `core.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 네 페이지에 `safeJson()` 보조 함수를 추가해 `localStorage`에 저장된 JSON 설정이 깨져 있어도 페이지 초기화가 중단되지 않도록 보강.
- `core.html`의 접힘/숨김/캐릭터 필터 복원 로직을 `safeJson()`과 캐릭터 id Set 기반 검증으로 정리.
- `overview.html`의 접힌 계정/캐릭터 필터 복원 로직을 안전화하고, 레이드 보유 캐릭터 계산을 `charsWithRaidTasks()`로 모아 반복 `some()` 탐색을 줄임.
- `overview.html`에서 레이드 그룹 설정 조회와 임시 파티 변경 조회를 병렬 처리.
- `parties.html`의 캐릭터 필터 복원과 레이드 그룹 정렬 설정 파싱을 안전화하고, 파티/레이드 숙제 관련 캐릭터 계산을 `charsInPartyScope()`로 통합.
- `parties.html`에서 레이드 그룹 설정 조회와 주간 일정 오버라이드 조회를 병렬 처리.
- `raid.html`의 레이드 그룹 접힘/정렬/legacy 그룹, 공유 링크 레이드 현황 필터, 주간 일정 캐릭터 필터/강조, 요일 묶음 설정 파싱을 `safeJson()` 기반으로 변경.
- `raid.html` 주간 일정 필터 초기화에서 전체 캐릭터 id Set을 재사용해 반복 `allChars.some()` 탐색을 줄임.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index.html`, `raid.html` LF→CRLF 경고 출력.

## 2026-05-04 - index 저위험 내부 최적화 및 렌더 보조 로직 정리

### 요청
- 코드 최적화 및 리팩토링.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `localStorage` JSON 파싱을 `safeJson()`으로 통합해 저장된 설정값이 깨져 있어도 페이지 초기화 전체가 중단되지 않도록 보강.
- `init()` 재호출 시 KST 시계 `setInterval`이 중복 생성되지 않도록 `ensureClock()`으로 기존 interval을 정리한 뒤 새 interval을 등록.
- `loadRaidMetaForCurrent()`에서 현재 캐릭터 목록과 캐릭터 id 목록을 한 번만 계산해 재사용하도록 정리.
- 레이드 그룹 설정 조회와 임시 파티 변경 조회를 병렬로 시작해 계정 데이터 로딩 대기 시간을 줄임.
- 숙제 완료/활성화 판정에서 반복 호출되는 `getLastResetUTC()` 결과를 분 단위 캐시로 보관해 카드 렌더링 중 날짜 계산 중복을 줄임.
- 휴식 게이지 미리보기 input listener 5개를 하나의 위임 listener로 통합.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `raid.html` LF→CRLF 경고 출력.

## 2026-05-04 - index 공식 API 기반 캐릭터 레벨/전투력 업데이트

### 요청
- 첨부된 `curl.docx`의 Lost Ark 공식 API 사용 방식에 맞춰 캐릭터 정보를 업데이트하는 기능 추가.
- 일일숙제 우상단 버튼 영역에 `캐릭 업데이트` 버튼을 추가.
- 버튼 실행 시 모든 캐릭터를 대상으로 하되, 업데이트 제외 캐릭터를 선택할 수 있게 함.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html` 캐릭터 숙제 탭 상단 도구 영역에 `캐릭 업데이트` 버튼을 추가하고, 일일 숙제 탭에서만 보이도록 처리.
- `캐릭터 공식 API 업데이트` 모달을 추가해 API 토큰 입력, 브라우저 저장 선택, 계정별 업데이트 제외 캐릭터 선택, 진행률/결과 로그를 제공.
- 공식 API `GET https://developer-lostark.game.onstove.com/armories/characters/{캐릭터명}?filters=profiles` 호출을 추가.
- API 응답의 `ArmoryProfile.CharacterName` 기준 캐릭터를 찾고, `ItemAvgLevel`, `CombatPower`를 숫자로 변환해 `characters.item_level`, `characters.combat_power`에 저장.
- API 토큰은 코드에 하드코딩하지 않고, 저장 선택 시 현재 브라우저 localStorage에만 저장되도록 처리.
- 제외 캐릭터 목록은 반복 실행 편의를 위해 localStorage에 저장하되, 실제 캐릭터 데이터는 기존 Supabase `characters` 테이블만 갱신.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- 공식 API 문서 워드 파일은 읽기 공유 모드로 텍스트 추출해 요청 URL/헤더/응답 필드를 확인.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index.html`, `raid.html` LF→CRLF 경고 출력.
- 첨부 문서의 Bearer 토큰 문자열이 코드/로그에 하드코딩되지 않았는지 검색 확인.

## 2026-05-04 - 미배치 파티 프리뷰 높이 보정 및 index 상단 탭 정렬

### 요청
- `raid.html` 미배치 파티 패널 최상단의 `선택 파티 정보` 영역이 잘 보이지 않는 문제 수정.
- `index.html` 상단 탭을 다른 페이지 상단 탭처럼 아이콘이 있는 공통 네비게이션 형태로 수정.

### 수정 파일
- `raid.html`
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html` 미배치 파티 목록 영역에 `flex:1`/`min-height:0`을 부여하고, 상단 `unplaced-preview`는 `flex:0 0 auto`와 최소 높이를 갖게 해 목록에 눌려 안내/선택 정보가 잘리지 않도록 수정.
- 미배치 프리뷰의 빈 상태 안내 문구에 최소 높이와 제목 강조 스타일을 추가.
- `index.html` 상단 네비게이션에서 `기존 숙제`, `새 숙제 UI 테스트` 이중 탭을 제거하고, 다른 페이지와 같은 `숙제`, `코어현황`, `레이드`, `레이드 현황`, `파티 현황` 탭 구성으로 변경.
- `index.html` 네비게이션 높이, 패딩, 글자 크기, 활성 탭 색상을 다른 페이지 톤에 가깝게 조정.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-03 - index_redesign 현대화 및 누락 기능 보강

### 요청
- `index_redesign.html` 테스트 화면의 디자인을 더 현대적이고 깔끔한 톤으로 전면 개선.
- 기존 `index.html` 기능 중 새 테스트 화면에서 빠진 핵심 기능을 확인하고 보강.
- 사용자가 확인한 누락/파생 이슈인 숙제 삭제, 완료/활성화 필터, 숨긴 계정 처리, 체크 버튼 디자인, 휴식 게이지 표시, 레이드 아이콘, 이미지 피커, 단계 체크 해제, 빠른 중복 클릭 문제를 수정.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- Pretendard 기반 폰트와 청록/보라/골드 포인트를 사용하는 어두운 현대식 카드 디자인으로 변경.
- 상단 전역 `숙제 생성` 버튼을 제거하고 카드별 `+` 추가 흐름만 유지.
- 상단 캐릭터명 필터 행을 숨겨 한 계정의 캐릭터 숙제를 한 화면에서 보는 구조로 정리.
- `완료 숨기기/보이기`, `활성화 보이기/숨기기`, `숨긴 계정 보기/접기` 토글 추가.
- 기존 `la_hidden_accs` localStorage와 연동해 계정 선택 칩과 계정 숙제 탭에서 숨김 계정을 제외하고, 필요 시 다시 볼 수 있게 처리.
- 일반/원정대 숙제 행에 수정/삭제 버튼을 추가하고, 삭제 시 하위 숙제도 로컬 목록에서 함께 제거.
- 레이드 숙제 행에 삭제 버튼을 추가하고, 체크 버튼을 우측 pill 형태로 정리.
- 숙제 체크/단계 체크/레이드 체크/휴식 게이지/재화 저장에 중복 클릭 방지용 busy guard 추가.
- 단계별 체크박스는 같은 단계를 다시 누르면 한 단계 내려가도록 변경해 체크 상태를 해제할 수 있게 수정.
- 휴식 게이지는 `1회 소모 / 1회 충전` 묶음 단위가 하나의 칸처럼 보이도록 렌더링하고, 내부 클릭 영역만 충전 단위로 유지.
- 레이드 현황은 `raid_presets`, `raid_group_settings`를 추가 조회해 DB에 저장된 레이드 아이콘을 표시.
- 숙제 생성/수정 모달에서 URL 직접 입력 대신 기존 이미지 피커 방식으로 아이콘 선택/제거 가능하게 변경.
- 휴식 게이지/체크박스/단계별 체크박스 생성 설정 영역의 세로 공간을 줄이고, 단계별 체크 UI를 원형 단계 버튼으로 정리.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index_redesign.html` LF→CRLF 변환 경고 출력.

## 2026-05-03 - index 새 숙제 UI 테스트 페이지 추가

### 요청
- 기존 `index.html`을 바로 덮어쓰지 않고, RLoA 스타일을 참고한 새 숙제 체크/생성 UI를 별도 테스트 페이지로 먼저 구성.
- 최상단을 `일일숙제 / 주간,월간숙제 / 계정숙제` 흐름으로 나누고, 일일/주간 화면은 계정 선택 후 해당 계정 캐릭터들을 한 화면에 표시.
- 숙제 생성은 `휴식 게이지 / 체크박스 / 단계별 체크박스` 타입을 선택하고, 공통 기본 정보와 타입별 설정을 입력하는 형태로 실험.

### 수정 파일
- `index.html`
- `index-redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index-redesign.html` 신규 추가.
- 기존 Supabase `la_url`, `la_key` localStorage 연결 정보를 그대로 사용해 `accounts`, `characters`, `tasks`, `expedition_tasks`, `raid_tasks`, `currencies`, `custom_popups`를 읽는 테스트 화면 구현.
- `캐릭터 숙제` 탭에는 선택 계정의 캐릭터별 일일 숙제와 재화 현황을 카드형으로 표시.
- `주간/월간 숙제` 탭에는 캐릭터별 주간/월간 일반 숙제, 레이드 현황, 커스텀 노트를 표시.
- `계정 숙제` 탭에는 원정대 숙제를 계정별 카드로 표시.
- 새 숙제 생성 모달은 현재 스키마를 유지하며 `휴식 게이지=rest_enabled`, `체크박스=기본 완료`, `단계별 체크박스=count_max/count_current`로 매핑.
- 기존 `index.html` 상단 내비게이션에 `새 숙제 UI` 테스트 페이지 이동 링크만 추가하고 기존 기능 코드는 변경하지 않음.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index-redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, `index.html` LF→CRLF 변환 경고 출력.

## 2026-05-03 - 숙제 복제 시 휴식 게이지 0값 보존

### 요청
- 휴식 게이지 강조 포인트를 0으로 설정해도 일일 숙제/원정대 숙제 복제 시 기본값 40으로 바뀌는 문제 수정.
- 복제 기능은 기본값이 아니라 사용자가 설정한 값을 그대로 복제해야 함.

### 수정 파일
- `index.html`

### 변경 내용
- 일일 숙제와 원정대 숙제 복제 insert에서 `|| 기본값`으로 휴식 게이지 값이 덮이는 문제를 공통 `taskCopyFields()`로 정리.
- `rest_threshold: 0`, `rest_current: 0`, `rest_charge: 0`, `rest_consume: 0` 같은 유효한 0 값을 `??` 기준으로 보존.
- 숙제 수정 모달을 열 때도 휴식 게이지 입력값이 0이면 기본값으로 바뀌지 않도록 `??` 기준으로 보정.
- 복제 시 `rest_last_processed_at`도 함께 넘겨 기존 휴식 게이지 처리 기준이 임의로 초기화되지 않도록 유지.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-03 - node 검증 생략 규칙 문서화

### 요청
- `node tools/check-project.js`는 현재 워크플로에서 어차피 실행되지 않으므로 앞으로 실행하지 않도록 문서에 명시.
- 다른 컴퓨터에서도 동일 명령을 반복 시도하지 않게 인수인계 문서에 남김.

### 수정 파일
- `AGENTS.md`
- `CODEX_INSTRUCTIONS.md`
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `AGENTS.md`의 검증 규칙을 `node tools/check-project.js` 필수 실행에서 사용자 재요청 전까지 생략으로 변경.
- `CODEX_INSTRUCTIONS.md`의 절대 규칙/검증/체크리스트에 node 검증 생략과 대체 검증 항목을 반영.
- `HANDOFF.md`에 다른 컴퓨터에서도 node 검증 재시도 대신 보조 검증을 수행하라고 명시.
- 대체 검증 기준은 5개 주요 HTML `</html>` tail 확인, CSS var 정의 확인, `git diff --check`.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- 문서 변경만 수행.

## 2026-05-03 - 숙제 활성화 기능 전 초기화 타입 복구

### 요청
- 이전 대화 흐름을 기준으로 사라진 숙제 활성화 기능이 무엇인지 판별.
- 일일 숙제, 주간 숙제, 월간 숙제 및 원정대 숙제에 활성화 기능을 다시 추가.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 활성화 기능은 `activate_day` 기준으로 특정 요일 06:00 KST 이후부터 숙제를 기본 표시하는 기능으로 판별.
- 기존 구현에서 활성화 UI가 주간 숙제에만 보이던 제한을 제거하고, 루트 숙제 추가/수정 시 일일/주간/월간 및 원정대 숙제 모두에서 설정 가능하게 변경.
- `isTaskActive()`가 일일/월간 숙제를 무조건 활성 처리하던 예외를 제거하고, 각 숙제의 `reset_type` 기준 마지막 초기화 시점과 활성화 요일 시점을 비교하도록 보정.
- 하위 숙제 추가 화면에서는 기존처럼 활성화 설정을 숨김 처리.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-02 - overview progress bar 및 공유링크 상태 배지 보정

### 요청
- `overview.html`의 골드 progress bar가 채워지지 않는 문제 수정.
- 골드/더보기/파티연동 O/X 상태가 한눈에 더 명확히 구분되도록 개선.
- 같은 상태 배지 규칙을 `raid.html` 공유 링크 레이드 현황에도 적용.

### 수정 파일
- `overview.html`
- `raid.html`

### 변경 내용
- `overview.html`의 summary/account/gold progress fill 요소에 `display:block`을 명시해 inline span 폭/높이 문제를 방지.
- `overview.html` 개별 레이드 상태 배지를 `✅ 골드O`, `❌ 골드X`, `✅ 더보기O`, `❌ 더보기X`, `✅ 파티O`, `❌ 파티X`로 변경.
- 상태 O는 초록/청록/보라 계열, X는 빨강 계열로 분리해 시각 구분을 강화.
- `raid.html` 공유 링크 레이드 현황에도 동일한 골드/더보기/파티 O/X 배지 스타일과 렌더링을 적용.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-02 - overview/공유링크 상태 배지 X 중심 정리

### 요청
- 골드/더보기/파티 상태는 정상 O까지 표시하지 말고 `골드X`, `더보기X`, `파티X`만 보이도록 정리.
- 숙제가 모두 완료된 캐릭터 카드를 더 가독성 좋게 완료 처리.
- `overview.html`과 `raid.html` 공유 링크 레이드 현황 모두 반영.

### 수정 파일
- `overview.html`
- `raid.html`

### 변경 내용
- `overview.html` 개별 레이드 행에서 골드체크/더보기/파티연동이 정상인 경우 배지를 숨기고, 제외/미연동 상태만 `골드X`, `더보기X`, `파티X`로 표시.
- `raid.html` 공유 링크 레이드 현황에도 동일한 X 중심 배지 규칙 적용.
- 임시파티연동/임시파티해제는 예외 상태이므로 기존처럼 별도 배지로 유지.
- 전체 레이드가 완료된 캐릭터 카드에 초록 테두리/배경/헤더 강조와 `완료` 배지를 추가해 완료 상태를 더 명확하게 표시.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-03 - raid 주간 일정 미배치 파티 패널 및 2주 보존

### 요청
- `raid.html` 주간 일정에서 전체 파티 중 현재 주간 일정에 배치되지 않은 파티를 별도 우측 패널에 표시.
- 미배치 파티 패널은 접을 수 있고, 공유링크에서는 보이지 않아야 함.
- 미배치 파티 카드를 요일 칸으로 꺼내와 일정에 배치할 수 있어야 함.
- 레이드 일정은 2주 전까지 저장하고, 그보다 오래된 기록은 삭제.

### 수정 파일
- `raid.html`

### 변경 내용
- 주간 일정 화면 우측에 `미배치 파티` 패널을 추가하고 `localStorage.la_unplaced_panel_collapsed`로 접힘 상태를 유지.
- 현재 주차에 표시되는 고정/비고정 일정의 `party_id`를 기준으로 이미 배치된 파티를 제외하고, 남은 파티만 미배치 목록에 표시.
- 미배치 파티 카드를 요일 칸 또는 기존 일정 카드 위치로 드래그하면 해당 주차의 비고정 일정으로 `raid_schedules`에 추가.
- 공유링크 뷰어 모드에서는 미배치 패널이 `edit-only`로 숨겨짐.
- 비고정 레이드 일정 삭제 기준을 기존 “지난 주 즉시 삭제”에서 “현재 주 기준 2주 전까지 보존, 그 이전 삭제”로 변경.
- `raid_schedule_overrides`도 2주 전보다 오래된 주차 기록은 정리하도록 보정.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-03 - index 휴식 게이지 칸형 조정 UI

### 요청
- 기존 단일 progress bar 형태의 휴식 게이지를 `최대 휴식 게이지 / 1회 충전 게이지` 기준의 칸형 UI로 변경.
- `1회 소모 휴식 게이지 / 1회 충전 게이지`만큼을 한 묶음으로 보여 예시처럼 최대 200, 충전 20, 소모 40이면 10칸을 5묶음으로 표현.
- 각 칸에 마우스를 올리고 클릭하면 해당 구간 끝값으로 휴식 게이지가 조정되어야 함.

### 수정 파일
- `index.html`

### 변경 내용
- 휴식 게이지 카드의 단일 fill bar를 충전 단위별 segment UI로 교체.
- 소모량 기준 묶음 단위를 계산해 여러 칸을 시각적으로 그룹화.
- 각 칸 hover 시 해당 칸까지 강조하고, 클릭 시 `tasks` 또는 `expedition_tasks`의 `rest_current`를 즉시 Supabase에 저장.
- 기존 `rest_max`, `rest_current`, `rest_charge`, `rest_consume`, `rest_threshold` 컬럼은 그대로 사용해 DB 구조 변경 없이 UI만 보정.

### 검증
- `node tools/check-project.js`는 일반 권한과 권한 상승 실행 모두 현재 컴퓨터의 `node.exe Access is denied`로 실패.
- 5개 주요 HTML 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS 변수 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-03 - index_redesign 재화 접힘/계정 설정/복제 보강

### 요청
- 캐릭터 카드의 재화 현황을 접었다 펼 수 있게 변경.
- 일일 숙제 행에서 `매일 06시` 배지를 제거하고, 수정/삭제 버튼을 숙제명 옆으로 이동.
- 체크 버튼 위치와 휴식 게이지 폭을 조정.
- 계정 숨김을 계정 칩 옆 버튼이 아니라 설정 모달에서 처리하도록 변경.
- 숙제 복제 기능과 복제본 일괄 삭제 기능 추가.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 캐릭터별 재화 현황 접힘 상태를 `localStorage.la_redesign_collapsed_currency`에 저장하고, 일일 숙제 카드에서 접기/펼치기 버튼을 제공.
- 일일 숙제 행의 초기화 배지를 숨기고, 주간/월간 및 활성화 요일 배지만 필요할 때 표시.
- 숙제명 라인에 `복제`, `수정`, `삭제`, `일괄` 버튼을 배치하고, 휴식 게이지는 행 전체 폭을 사용하도록 조정.
- 상단 계정 선택 칩의 직접 숨김 버튼을 제거하고 `계정 설정` 모달을 추가.
- 계정 설정 모달에서 계정별 표시/숨김 스위치와 숨긴 계정 임시 표시 스위치를 제공.
- 캐릭터 숙제는 다른 캐릭터로, 계정 숙제는 다른 계정으로 복제할 수 있는 모달을 추가.
- 복제 시 `clone_group_id`를 유지하고 `rest_threshold: 0` 같은 0 설정값을 `??` 기준으로 보존.
- 복제 그룹 기준 일괄 삭제 모달을 추가하고, 선택한 복제본과 하위 숙제를 함께 삭제하도록 처리.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `index_redesign.html` LF→CRLF 경고 출력.

## 2026-05-03 - index_redesign 주간 카드 접힘 및 레이드 추가 보강

### 요청
- 주간/월간 숙제 화면에서 레이드 현황과 커스텀 노트를 접었다 펼 수 있게 변경.
- 레이드 현황의 삭제 버튼 위치를 레이드명 옆으로 이동.
- 사라졌던 레이드 추가 버튼을 다시 제공.
- 주간/월간 숙제 행의 수정/삭제 버튼 위치를 정리하고 `매주 수요일`, `활성 일요일` 같은 배지는 표시하지 않도록 변경.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 캐릭터별 레이드 현황/커스텀 노트 접힘 상태를 각각 `localStorage.la_redesign_collapsed_raid`, `localStorage.la_redesign_collapsed_notes`에 저장.
- 주간/월간 카드의 `레이드 현황` 헤더에 추가/접기 버튼을 배치하고, `커스텀 노트`에도 접기 버튼을 배치.
- 레이드 추가 모달을 추가해 `raid_presets`를 선택하면 해당 캐릭터의 `raid_tasks`에 프리셋 기반 레이드 숙제를 추가하도록 구현.
- 레이드 삭제 버튼을 레이드명/난이도 라인 옆 액션으로 이동.
- 일반 숙제 행의 reset/activate 배지를 숨겨 버튼과 숙제명이 더 가까이 보이도록 정리.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index_redesign.html` LF→CRLF 경고 출력.

## 2026-05-03 - index_redesign 관리 모드 및 기존 index 기능 보강

### 요청
- 캐릭터 숙제 행의 `복제/수정/삭제/일괄` 상시 노출을 정리하고 삭제와 일괄 삭제를 통합.
- 복제/일괄 삭제 대상 선택 UI를 계정별 그룹 아래 캐릭터가 가로로 이어지는 형태로 변경하고 전체/계정별 선택을 제공.
- 상단 보기 버튼을 정리하고 `수정`, `복제`, `삭제`, `순서` 관리 모드를 배치.
- 캐릭터 정보, 재화 현황에도 수정/삭제가 가능해야 하며 캐릭터 전투력을 표시.
- 계정 추가, 캐릭터 추가, 일괄 접기, 부계정 표시, 상위/하위 숙제, 순서 변경, 커스텀 노트 보기 기능 보강.
- `index.html` 기능과 `index_redesign.html` 기능을 비교하며 빠진 기능을 새 UI에 반영.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 상단에 `보기 옵션`, `수정`, `복제`, `삭제`, `순서`, `일괄접기`, 계정/캐릭터 추가 버튼을 배치하고, 행별 관리 버튼은 선택한 관리 모드에서만 보이도록 변경.
- `완료 숙제 숨기기`, `비활성 숙제 보이기`는 `보기 옵션` 팝오버 안의 토글로 이동.
- 숙제 삭제 버튼은 단일 삭제와 `clone_group_id` 기반 복제본 일괄 삭제를 자동 분기하도록 통합.
- 복제/일괄 삭제 모달을 계정별 그룹 + 가로 캐릭터/계정 칩 형태로 재구성하고 전체 선택/계정별 선택을 추가.
- 캐릭터 카드 헤더에 전투력 표시, 캐릭터 정보 수정/삭제, 캐릭터 순서 변경 액션을 추가.
- 계정 추가/수정/삭제 및 부계정 지정 UI를 추가하고, 부계정에는 계정 탭/선택 UI에 표시 아이콘을 붙임.
- 재화 추가/수정/삭제 및 재화 순서 변경 액션을 추가.
- 커스텀 노트 보기/추가/수정/삭제, 텍스트/표/구분선 블록 편집 UI를 추가.
- 상위 숙제 아래 하위 숙제가 들여쓰기와 진행 수로 드러나도록 렌더링하고, 하위 숙제 추가/체크/순서 변경을 지원.
- 계정, 캐릭터, 일반 숙제, 원정대 숙제, 레이드 현황, 재화, 커스텀 노트의 `sort_order` 기반 위/아래 순서 변경을 추가.
- 캐릭터별 `show_raid_tasks`, `show_currencies`, `show_custom_notes` 설정을 새 UI 렌더링에 반영.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `index_redesign.html` LF→CRLF 경고 출력.

## 2026-05-03 - index_redesign 캐릭터 숙제 사용성 및 드래그 정렬 보강

### 요청
- 캐릭터 숙제 탭의 상단 버튼을 그룹화하고 보기 옵션 팝오버 위치를 정리.
- 비활성 숙제 표시 시 회색 계열로 구분하고, 휴식 게이지 강조 기준을 반영.
- 캐릭터 카드의 레벨/전투력 표시와 숙제 타입별 체크 UI를 개선.
- 일일 숙제/재화 현황 섹션 제목 크기를 키우고 카드 내부 구분감을 강화.
- 주간/월간 숙제의 레이드 현황에 파티연동/임시파티연동/임시파티체크해제 표시를 추가.
- 순서 버튼을 제거하고 캐릭터/숙제/레이드/재화/노트/계정 순서를 마우스 드래그로 변경.
- 상위 숙제는 직접 체크하지 못하고 하위 숙제 완료 상태로만 완료되게 변경.
- 렌더링 부담을 줄이기 위해 불필요한 설정 모달 렌더를 줄임.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 상단 도구를 `보기 옵션`, `+ 추가`, `관리`, `새로고침`으로 재배치하고, 보기/추가/관리 팝오버를 버튼 기준 위치에 뜨도록 변경.
- `완료 숙제 숨기기`, `비활성 숙제 보이기` 토글은 보기 옵션 안에 유지하되, 비활성 숙제는 회색/저채도 스타일과 `비활성` 배지로 표시.
- 캐릭터 헤더에서 직업, 아이템 레벨, 전투력을 한 줄에 표시하고 레벨/전투력 색상을 분리.
- 휴식 게이지 숙제는 `rest_daily_limit` 기준 1/2/3 형태의 완료 버튼을 사용하고, 체크박스 숙제는 텍스트 없는 사각 체크박스로 표시하며, 단계별 숙제도 번호 버튼 형태로 통일.
- 휴식/단계형 진행도는 `last_completed_at`이 현재 초기화 구간 안에 있을 때만 완료/진행으로 인정해 이전 날짜 진행도가 그대로 남지 않도록 보정.
- 휴식 게이지 `rest_threshold`가 0이면 기존 녹색 계열을 유지하고, 0 초과 상태에서 현재 휴식 게이지가 강조값 이상이면 파란색 계열로 표시.
- 상위 숙제는 `하위 연동` 표시만 보여 직접 체크를 막고, 하위 숙제가 모두 완료될 때 기존 동기화 로직으로 완료 처리.
- 일일/주간 카드 내부를 `card-section`, `currency-block`, `collapse-block` 박스로 구분하고 섹션 제목 크기를 키워 가독성을 개선.
- `raid_parties`, `raid_party_members`, `raid_schedule_overrides.temp_changes`를 읽어 레이드 행에 `파티연동`, `임시파티연동`, `임시파티체크해제` 배지를 표시.
- `순서` 관리 모드 버튼과 위/아래 화살표 UI 노출을 제거하고, HTML5 drag/drop으로 계정, 캐릭터 카드, 숙제, 레이드, 재화, 커스텀 노트 순서를 저장하도록 추가.
- 렌더링 때마다 계정 설정 목록을 다시 그리지 않고, 계정 설정 모달이 열려 있을 때만 갱신하도록 변경.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `index_redesign.html` LF→CRLF 경고 출력.

## 2026-05-03 - index_redesign 관리 모드 종료 및 숙제 항목 구분 강화

### 요청
- 관리 메뉴에서 수정/복제/삭제 모드 선택 후 모드를 명확히 종료할 방법 추가.
- 일일 숙제/재화 현황 섹션은 카드로 분리되지만, 일일 숙제 내부 항목 구분이 약하므로 RLOA처럼 항목 단위가 잘 보이게 개선.

### 수정 파일
- `index_redesign.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 수정/복제/삭제 모드가 켜진 동안 관리 버튼 옆에 `수정 완료`, `복제 완료`, `삭제 완료` 버튼이 나타나도록 추가.
- 화면 바깥 클릭으로 자동 종료하는 방식은 체크/드래그/팝오버 조작 중 오작동 여지가 있어, 명시적인 완료 버튼 방식으로 적용.
- 일일/주간 숙제 섹션 내부의 각 `task-group`을 개별 미니 카드 형태로 표시하고, 테두리/배경/좌측 포인트 라인/hover 상태를 추가해 숙제 간 구분감을 강화.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `index_redesign.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 위 6개 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, `CODEX_SESSION_LOG.md`, `index_redesign.html` LF→CRLF 경고 출력.

## 2026-05-03 - overview/raid/parties/core 새 숙제 UI 톤 정렬 및 미배치 파티 프리뷰

### 요청
- `index_redesign.html`에서 넘어온 새 `index.html` 디자인을 기준으로 `overview.html`, `raid.html`, `parties.html`, `core.html`의 디자인과 색감을 맞춤.
- `index.html`/`index_redesign.html`은 사용자가 직접 파일 교체 작업을 할 예정이므로 수정하지 않음.
- `raid.html` 주간 일정 우측 미배치 파티 패널에서 파티 hover 또는 클릭 시 해당 파티 정보를 보여주도록 개선.

### 수정 파일
- `overview.html`
- `raid.html`
- `parties.html`
- `core.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 네 페이지에 Pretendard 웹폰트 링크와 `index.html` 기반 청록 포인트/어두운 패널 팔레트 CSS 오버라이드를 추가.
- 공통 네비게이션, 헤더, 버튼, 입력창, 카드/패널/필터/모달 배경과 테두리 톤을 새 숙제 UI와 더 가깝게 정렬.
- `raid.html` 미배치 파티 패널에 `unplaced-preview` 영역을 추가하고, 미배치 파티 카드에 hover/focus/click 이벤트를 연결.
- 미배치 파티 프리뷰에서 레이드명/난이도, 파티명, 채워진 인원 수, 입장 레벨, 슬롯별 캐릭터 구성을 표시.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-04 - 테스트 날짜 버튼 분리

### 요청
- 설정 모달의 테스트 기준 날짜 버튼을 `현재 시각으로`와 `테스트 끄기` 두 동작으로 분리.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `현재 시각으로` 버튼은 입력란만 현재 시각으로 채워 테스트 시작점을 잡도록 변경.
- `테스트 끄기` 버튼은 입력란을 비우고 `la_test_now`를 즉시 제거해 실제 현재 시간 모드로 복귀하도록 변경.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-04 - 작업 종료 HANDOFF 갱신

### 요청
- 오늘 작업을 종료하며 다음 컴퓨터로 넘길 종료 루틴 작성.
- Claude가 수정한 내용도 포함해 정리.

### 수정 파일
- `HANDOFF.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 다음 작업 시작 프롬프트에 `CHANGELOG_CLAUDE.md` 필수 참조를 추가.
- Claude 변경 요약을 `HANDOFF.md`에 반영하고, 상세 내용은 `CHANGELOG_CLAUDE.md`를 기준으로 확인하도록 정리.
- 오늘 Codex 변경 사항과 현재 동작 기준, Supabase 적용 필요 컬럼, 다음 수동 확인 우선순위를 종료 상태 기준으로 갱신.
- `node tools/check-project.js` 금지 지시와 대체 검증 기준을 유지.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-04 - index 버그 수정 및 계정 필터 숨김 추가

### 요청
- 캐릭터 수정 모달의 아이콘 선택창이 보이지 않는 문제 수정.
- 휴식 게이지를 클릭해서 0으로도 조정할 수 있게 수정.
- 복제/삭제 대상 모달에서 캐릭터 레벨을 함께 표시하고 숨김 계정은 제외.
- 재화 현황 추가 버튼, 계정 수정/삭제, 계정별 필터 숨김 설정 추가.
- 필터 숨김 계정이 core/overview/raid/parties 및 공유 링크 필터에는 보이지 않되 파티 구성/주간 일정 구성에는 남도록 처리.

### 수정 파일
- `index.html`
- `core.html`
- `overview.html`
- `raid.html`
- `parties.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`

### 변경 내용
- `index.html` 이미지 picker에 `images/index.json` 로드 실패 시 사용하는 정적 fallback index를 추가하고 picker overlay z-index 공백을 정리.
- 휴식 게이지 그룹 클릭 계산을 추가해 첫 게이지 왼쪽 끝 클릭 시 `rest_current=0`으로 저장되도록 수정.
- 복제/일괄 삭제 모달의 대상 칩에 캐릭터명, 아이템 레벨, 직업을 표시하고 `la_hidden_accs` 숨김 계정은 대상 목록에서 제외.
- 재화 현황 `+` 버튼을 관리 모드가 아니어도 보이도록 변경.
- 계정 추가/수정 모달에 삭제 버튼과 `캐릭터 필터에서 이 계정 숨김` 체크박스를 추가.
- `accounts.hide_from_filters` 컬럼을 `schema.sql`에 추가하고, 해당 값이 true인 계정은 core/overview/parties/raid 및 공유 링크의 캐릭터 필터/계정 선택 UI에서 제외.
- raid 파티 구성과 주간 일정 파티 구성용 캐릭터 선택 로직은 기존대로 전체 캐릭터를 유지.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-04 - index 아제나의 축복 캐릭터 표시 추가

### 요청
- 캐릭터 추가/수정 때 아제나의 축복 여부를 체크할 수 있게 하고, `index.html` 캐릭터 카드에서 체크 여부를 아이콘 형태로 표시.

### 수정 파일
- `index.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`

### 변경 내용
- `characters.azena_blessing` boolean 컬럼을 `schema.sql`과 마이그레이션 로그에 추가.
- 캐릭터 추가/수정 모달에 `아제나의 축복 적용` 체크박스를 추가.
- 캐릭터 저장 시 `azena_blessing` 값을 함께 저장하고, 컬럼 미적용 환경에서는 기존 캐릭터 저장만 fallback 처리.
- 캐릭터 카드 헤더에 아제나 체크 캐릭터를 나타내는 `images/goods/azena.png` 원형 아이콘 배지를 표시.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-05 - index 카드 높이 통일 및 색감 경량화

### 요청
- 캐릭터 숙제, 주간/월간 숙제, 계정 숙제 카드의 높이를 동일하게 맞추고 넘치는 내용은 카드 내부에서 휠 스크롤로 탐색.
- 참고 이미지처럼 디자인과 색감을 조금 더 가볍게 조정.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 캐릭터/계정 카드 그리드에 고정 행 높이를 적용하고, 카드 자체는 flex column으로 변경.
- `.card-body`에 내부 스크롤을 적용해 숙제 수가 많아도 카드 높이가 늘어나지 않도록 조정.
- 모바일에서는 카드 행 높이를 별도로 늘려 터치 환경에서 탐색 공간을 확보.
- 배경, 패널, 버튼, 카드, 섹션 박스의 대비와 그림자를 낮춰 전체 톤을 조금 더 가볍게 조정.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-05 - 계정 숙제 카드 CSS 및 레이드 완료 주간 기준 수정

### 요청
- 사용자가 `div.grid`의 `grid-auto-rows`를 600px로 변경한 상태를 유지.
- 계정 숙제 화면에서 숙제 항목 사이가 과도하게 벌어지는 CSS 문제 수정.
- `index.html` 주간/월간 탭의 레이드 완료 체크가 daily reset처럼 풀리지 않고 `raid.html`, `overview.html`과 동일하게 수요일 오전 6시 기준으로 연동되도록 수정.
- 각 주요 HTML의 브라우저 탭 title 수정.

### 수정 파일
- `index.html`
- `core.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `index_old.html`
- `core_old.html`
- `raid_old.html`
- `overview_old.html`
- `parties_old.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `.grid`와 `.account-grid`의 `grid-auto-rows`를 600px로 통일.
- `.card-body`에 `grid-auto-rows:max-content`와 `align-content:start`를 추가해 계정 숙제 카드 내부 항목이 남는 높이에 늘어나지 않도록 수정.
- `index.html`의 `isDone()`에서 `raid_tasks` 레코드는 수요일 오전 6시 기준 주간 reset으로 판정하도록 분기 추가.
- 주요 HTML 및 보관용 old HTML title을 `로스트아크 ...` 형식으로 정리.

### 검증
- 사용자 지시에 따라 `node tools/check-project.js`는 실행하지 않음.
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html` 모두 `</html>` 뒤 코드 없음 확인.
- 5개 주요 HTML 모두 CSS `var(--...)` 정의 누락 없음 확인.
- `git diff --check` 통과. 단, Git LF→CRLF 변환 경고 출력.

## 2026-05-05 - index 초기화 기준 및 렌더링 지연 개선

### 요청
- 캐릭터 숙제 탭의 일일/주간 초기화 기준 확인.
- 일일 숙제는 오전 6시 기준으로 완료 상태 유지 및 휴식 게이지 충전/소모가 이루어져야 함.
- 테스트 모드에서 일부 캐릭터만 휴식 게이지가 처리되는 문제 확인.
- `index.html`의 완료/수정/삭제/복제 작업 중 버벅임 최적화.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `getLastResetUTC()` 기준상 일일은 KST 매일 오전 6시, 주간은 선택 요일 KST 오전 6시로 동작함을 확인.
- 캐릭터별/계정별 숙제 데이터를 owner id 기준 배치 조회로 변경.
- 테스트 모드 및 일반 로드 시 전체 캐릭터/계정 숙제를 로드 후 자동 초기화하도록 변경.
- 휴식 게이지 월간 boundary 역산에서 월말 날짜 overflow가 생기지 않도록 이전 reset boundary 계산 함수를 분리.
- 휴식 게이지 reset boundary 통과 시 `count_current`도 함께 0으로 정리.
- 휴식 게이지/완료 만료 DB 업데이트를 순차 update에서 병렬 update로 변경.
- 완료 체크, 단계형 카운트, 휴식 게이지 카운트, 휴식 게이지 직접 조정, 레이드 완료 체크는 로컬 상태를 먼저 갱신하고 DB 저장 실패 시 되돌리는 optimistic UI로 변경.
- 계정 전환/숨김 전환은 전체 숙제 재조회 대신 현재 계정 레이드 메타만 다시 로드하도록 변경.
- 복제/일괄 삭제 완료 후 불필요한 `loadAccountData()` 재호출을 제거하고 로컬 상태 기반으로 즉시 렌더링하도록 변경.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-10 - 완료 숨김 지연 및 고정 일정 임시고정 이동

### 요청
- `index.html`에서 완료 숨기기 상태로 일일 숙제를 연속 클릭할 때 카드가 즉시 줄어들어 마우스 위치가 튀는 문제 완화.
- `raid.html` 주간 일정의 고정 파티는 원본 날짜/시간을 유지하되, 특정 주에 드래그하면 그 주에만 이동되도록 처리.
- 이동된 고정 일정은 `임시고정`으로 표시.

### 수정 파일
- `index.html`
- `raid.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`에 완료 직후 `900ms` 동안 완료 항목을 숨김 필터에서 예외 처리하는 `delayedDoneIds` 흐름 추가.
- 체크박스/단계형/휴식 게이지 숙제 완료 시 완료 숨김 적용을 짧게 지연하고, 체크 해제 또는 저장 실패 시 즉시 해제하도록 수정.
- `raid_schedule_overrides.schedule_overrides` JSONB 컬럼 추가.
- 고정 일정 드래그 시 `raid_schedules` 원본 요일/시간을 수정하지 않고, 해당 주차의 `schedule_overrides.day_of_week/sort_order`로 저장하도록 수정.
- 주간 일정 렌더링이 고정 일정의 주차별 위치 override를 반영하고 `임시고정` 뱃지를 표시하도록 변경.

### Supabase SQL 필요
```sql
ALTER TABLE raid_schedule_overrides ADD COLUMN IF NOT EXISTS schedule_overrides JSONB DEFAULT '{}';
```

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-10 - overview 개별 레이드 완료 표시 강화

### 요청
- `overview.html`에서 개별 레이드 완료 시 체크칸/레이드명 줄긋기만으로는 잘 보이지 않으므로, 레이드 행 전체가 완료 상태로 보이도록 개선.

### 수정 파일
- `overview.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `.rt-row.done`에 초록 계열 배경, 테두리, 좌측 강조선을 추가해 완료된 레이드 행 전체가 명확히 보이도록 변경.
- 레이드명 줄긋기 대신 완료 행의 텍스트 색/두께와 체크 아이콘 강조로 상태를 표현.
- 클릭 직후 즉시 DOM 업데이트 코드에서 인라인 줄긋기/색상 지정이 CSS 완료 스타일을 덮지 않도록 정리.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-10 - 재화 UI 및 임시 파티 규칙/임시 파티 추가

### 요청
- `index.html` 재화 현황에서 수량 텍스트박스를 제거하고 가운데 정렬 수량 표시로 변경.
- 재화 현황 접기 버튼 옆 총 개수 제거, `+` 버튼은 유지.
- 임시파티 연동/해제 규칙을 확정된 판정 기준에 맞게 반영.
- `임시파티연동` 문구는 `임시`, `임시파티해제` 문구는 `임시해제`로 축약.
- `raid.html` 미배치 파티 패널에서 이번 주 전용 임시 파티를 추가하는 기능 추가.
- 슬롯 강조 토글은 위/아래 화살표, 미배치 파티 접기 토글은 열림=우측/닫힘=좌측 화살표로 변경.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 재화 수량 표시를 `<input>`에서 정적 가운데 정렬 `<span class="curr-amount">`로 변경.
- 재화 현황 헤더의 총 개수 표시 제거.
- `raid_parties.is_temporary`, `raid_parties.temp_week_start_date` 컬럼을 추가해 이번 주 전용 임시 파티를 저장하도록 구성.
- 미배치 파티 패널에 `임시파티 추가` 버튼과 임시 파티 생성 모달 추가.
- 임시 파티의 모든 멤버는 `임시`로 표시되도록 처리.
- 같은 레이드 안에서 원래 파티와 다른 파티로 이동하면 `임시`, 같은 파티로 복귀하면 표시 없음이 되도록 임시 변경 기록에 원본 partyId를 보존.
- `index.html`, `overview.html`, `parties.html`, `raid.html`의 임시 문구를 축약.

### Supabase SQL 필요
```sql
ALTER TABLE raid_parties ADD COLUMN IF NOT EXISTS is_temporary BOOLEAN DEFAULT FALSE;
ALTER TABLE raid_parties ADD COLUMN IF NOT EXISTS temp_week_start_date TEXT;
```

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-07 - index.html 인코딩/태그 깨짐 긴급 복구

### 요청
- GitHub Pages에서 `index.html` 제목과 한글 텍스트가 깨지고 화면이 비어 보이는 문제 긴급 확인.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`이 잘못 저장되며 `<title>` 및 일부 닫는 태그가 깨진 상태였음을 확인.
- Git 히스토리의 정상 UTF-8 blob을 기준으로 `index.html`을 복구.
- 복구 후 휴식 게이지 관련 최근 수정 사항을 `apply_patch`로 다시 적용.

### 검증
- UTF-8 바이트 기준 `<title>로스트아크 숙제 트래커</title>` 정상 확인.
- 대표 한글 UI 텍스트 `캐릭터 숙제` 정상 확인.
- 명백한 누락 닫는 태그 패턴 없음 확인.
- 5개 HTML에서 `</html>` 뒤 코드 없음 확인.
- CSS 변수 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-07 - 휴식 게이지 완료/초기화 로직 수정

### 요청
- 일일 숙제가 오전 6시 이후에도 휴식 게이지가 충전되지 않는 현상 확인.
- 휴식 게이지 숙제 완료 시 즉시 소모, 완료 체크 해제 시 소모분 반납.
- 오전 6시에는 완료되지 않은 일일 숙제를 먼저 확인해 1회 충전 게이지를 채운 뒤 완료 상태를 초기화.
- 대한민국 시간 기준 여부 확인.

### 수정 파일
- `index.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 휴식 게이지 완료 시 `rest_consume`만큼 즉시 차감하고, 현재 게이지가 소모량보다 작으면 차감하지 않도록 수정.
- 완료 체크 해제 시 실제 차감했던 양만 정확히 돌려주도록 `rest_consumed_current_cycle` 컬럼을 추가.
- 오전 6시 정산 시 완료된 사이클은 충전하지 않고, 완료되지 않은 사이클만 `rest_charge`만큼 충전하도록 수정.
- 초기화 경계를 지난 완료 상태 정리 시 `rest_consumed_current_cycle`도 함께 0으로 초기화.
- 기존 시간 기준은 UTC 21:00, 즉 KST 06:00 기준임을 확인.

### Supabase SQL 필요
```sql
ALTER TABLE tasks ADD COLUMN IF NOT EXISTS rest_consumed_current_cycle INT DEFAULT 0;
ALTER TABLE expedition_tasks ADD COLUMN IF NOT EXISTS rest_consumed_current_cycle INT DEFAULT 0;
```

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-07 - index 열린 화면 휴식 게이지 정산 보강

### 요청
- 하루가 지났는데 휴식 게이지가 그대로인 현상 확인.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 기존 휴식 게이지 정산은 페이지 로드/데이터 로드 시점에만 실행되어, 화면을 켜둔 채 오전 6시를 넘기면 즉시 반영되지 않을 수 있었음.
- `ensureClock()`의 30초 타이머에서 오전 6시 초기화 경계 변경을 감지하도록 추가.
- 열린 페이지에서 초기화 경계가 바뀌면 `loadAccountData()`를 다시 실행해 휴식 게이지 충전/소모 및 완료 만료 처리를 반영하도록 수정.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - 상단 내비게이션 고정 및 미배치 파티 패널 스크롤 개선

### 요청
- 최상단 탭(숙제, 코어현황, 레이드, 레이드 현황, 파티 현황)이 스크롤을 내려도 화면 최상단에 유지되도록 수정.
- `raid.html` 우측 미배치 파티 패널을 스크롤 가능하게 하고, 선택 파티 정보가 길 때 하단 파티 목록을 볼 수 없는 문제 수정.

### 수정 파일
- `index.html`
- `core.html`
- `raid.html`
- `overview.html`
- `parties.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 5개 주요 HTML의 `.page-nav`에 `position: sticky; top: 0; z-index: 60`을 적용.
- `index.html`의 내부 상단 도구바는 고정 내비게이션 아래에 붙도록 `top: 42px`로 조정.
- `raid.html` 일정 화면의 `.sch-main`에 viewport 기준 최대 높이를 지정해 우측 패널이 화면 안에 머물도록 조정.
- 미배치 파티 선택 정보 영역(`.unplaced-preview`)에 최대 높이와 내부 스크롤을 적용.
- 미배치 파티 목록(`.unplaced-list`)에 최소 높이를 보장해 선택 정보가 길어도 하단 목록을 스크롤로 볼 수 있도록 개선.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-05 - 테스트 모드 변경사항 DB 비영속화

### 요청
- 테스트 모드에서 휴식 게이지 변화, 완료 체크, 활성화 판정 등이 발생해도 테스트 모드를 끄면 원래 상태로 복구되도록 수정.
- `index.html`, `raid.html`, `overview.html` 등 관련 화면에 반영.

### 수정 파일
- `index.html`
- `raid.html`
- `overview.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html`에 `isTestMode()`를 추가하고 테스트 모드 해제 시 즉시 새로고침하여 DB 원본 상태를 다시 불러오도록 변경.
- `index.html`의 휴식 게이지 자동 충전/소모, 완료 만료, 레이드 완료 만료는 테스트 모드에서 로컬 상태만 변경하고 DB update를 건너뜀.
- `index.html`의 캐릭터/계정 숙제 완료 체크, 단계형 체크, 휴식 게이지 체크/직접 조정, 레이드 완료 체크는 테스트 모드에서 DB 저장 없이 화면 상태만 변경.
- `raid.html`의 공유 레이드 완료 체크와 주간 일정 완료 체크는 테스트 모드에서 DB update/insert 및 raid_tasks 동기화를 건너뛰고 메모리 상태만 변경.
- `overview.html`의 레이드 완료 체크와 자동 주간 완료 초기화는 테스트 모드에서 DB update를 건너뜀.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-05 - index 탭 전환 시 스크롤 위치 보존

### 요청
- 상단 탭에서 주간/월간 숙제와 캐릭터 숙제를 오갈 때 주간/월간 숙제의 스크롤이 초기화되어 체크 실수가 발생하는 문제 방지.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 모드별로 `window.scrollY`와 각 카드 내부 `.card-body` 스크롤 위치를 저장/복원하는 `saveViewScroll`, `restoreViewScroll` 추가.
- 캐릭터 일일/주간 카드와 계정 숙제 카드에 안정적인 `data-scroll-key`를 부여.
- `setMode()`에서 탭 전환 전 현재 모드 스크롤을 저장하도록 변경.
- `render()` 후 현재 모드의 이전 스크롤 위치를 복원하도록 변경해 탭 전환 및 체크 후 재렌더 시 위치 이탈을 줄임.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-05 - 파티 연동 레이드 삭제 시 파티 구성 잔존 수정

### 요청
- `index.html` 주간/월간 숙제에서 파티 연동된 레이드를 삭제해도 `raid.html`의 파티 구성 등에 캐릭터가 남는 문제 수정.

### 수정 파일
- `index.html`
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `index.html` 레이드 숙제 삭제 시 `raid_tasks` 삭제 성공 후 같은 `preset_id`와 `character_id`로 연결된 `raid_party_members`를 함께 삭제하도록 변경.
- 같은 레이드/캐릭터가 주간 일정 임시 배치에 남아 있는 경우 `raid_schedule_overrides.slot_overrides`와 `temp_changes`의 관련 항목도 정리하도록 추가.
- 공유 링크 레이드 현황에서 레이드를 삭제하는 경우에도 같은 파티 연동 정리 로직을 적용.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-05 - index 테스트 모드 배지 및 카드 높이 동작 수정

### 요청
- 테스트 모드가 켜져 있을 때 시간 표시 오른쪽에 별도 표시 추가.
- 계정 숙제도 캐릭터 숙제/주간 월간 숙제처럼 숙제별 카드 처리가 되도록 개선.
- 카드 높이는 고정 600px가 아니라 내용이 적으면 줄어들고, 내용이 많아 600px를 넘을 때만 카드 내부 스크롤이 뜨도록 수정.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 상단 시계 오른쪽에 `TEST MODE` 배지를 추가하고, `la_test_now`가 있을 때만 표시되도록 변경.
- `.grid`, `.account-grid`의 `grid-auto-rows:600px` 고정 행 높이를 제거.
- `.char-card`, `.account-card`에 `max-height:600px`를 적용해 내용이 적을 때는 카드가 줄어들고 600px를 넘으면 내부 스크롤되도록 변경.
- 계정 숙제의 `.task-group`에도 캐릭터 숙제와 동일한 카드형 테두리/배경/hover 스타일을 적용.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - raid 미배치 선택 파티 정보 해제 버튼 추가

### 요청
- `raid.html` 우측 미배치 파티 패널의 선택 파티 정보 카드에서 선택을 해제할 수 있도록 우상단 X 버튼 추가.
- X 버튼 추가 후 선택 파티 정보 카드가 너무 작아져 파티원 목록이 바로 보이지 않는 문제 수정.
- 선택 파티 정보 카드 세로 크기를 더 줄이고, 해당 카드 자체를 드래그해서 요일 칸에 배치할 수 있도록 개선.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 선택 파티 정보 카드 우상단에 원형 X 버튼을 추가.
- X 버튼 클릭 시 `unplacedPreviewPartyId`를 비우고, 미배치 파티 목록의 선택 강조도 즉시 해제하도록 `clearUnplacedPartyInfo()` 추가.
- 선택 파티 정보 카드 전체가 줄어들며 내부 스크롤만 생기지 않도록 카드 높이를 내용 기준으로 유지하고, 파티원 목록이 길 때만 본문 영역에서 스크롤되도록 조정.
- 선택 파티 정보 카드의 패딩/본문 최대 높이/멤버 행 높이를 줄여 우측 패널에서 더 짧게 보이도록 조정.
- 선택 파티가 있을 때 `unplaced-preview`에 `draggable`과 기존 `rdStartUnplacedParty()`를 연결해 선택 정보 카드도 일정 칸으로 직접 드래그 배치할 수 있도록 변경.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - raid 디스코드 레이드 일정 전송 기능 추가

### 요청
- Discord 서버 채널 Webhook으로 레이드 일정을 전송하는 기능 추가.
- 메시지는 주차 범위, 공지사항, 레이드 일정 형식으로 작성.
- 파티명은 제외하고 레이드명 + 난이도만 표시.
- `교환` 항목은 레이드가 아니므로 전송 대상에서 제외.
- `캐릭터 필터에서 이 계정 숨김`이 아닌 최상위 계정 그룹들이 모두 포함된 파티 일정만 전송.

### 수정 파일
- `raid.html`
- `supabase/functions/send-raid-discord/index.ts`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html` 주간 일정 상단에 편집 모드 전용 `디스코드 전송` 버튼 추가.
- 버튼 클릭 시 `send-raid-discord` Supabase Edge Function을 호출하도록 `sendDiscordSchedule()` 추가.
- Edge Function에서 `DISCORD_RAID_WEBHOOK_URL` Secret을 읽고 Discord Webhook으로 메시지를 전송하도록 구현.
- Edge Function에서 `accounts.hide_from_filters !== true`이고 부계정이 아닌 계정을 최상위 대상 그룹으로 계산.
- 각 대상 그룹은 본계정 캐릭터와 해당 부계정 캐릭터를 함께 묶어 판단.
- 일정 파티의 실제/임시 슬롯 멤버가 모든 대상 그룹을 포함하는 경우에만 `요일 시간: 레이드명 난이도` 형식으로 메시지에 포함.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - raid 디스코드 메시지 문구 및 공유 링크 추가

### 요청
- Discord 전송 메시지의 `레이드 일정` 제목을 `4명 모두 포함 레이드 일정`으로 변경.
- 메시지 마지막에 빈 줄 후 `일정 참조: {공유 링크}` 추가.

### 수정 파일
- `raid.html`
- `supabase/functions/send-raid-discord/index.ts`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `raid.html`에서 공유 링크 생성 로직을 `getShareUrl()`로 분리하고, Discord Edge Function 호출 시 `shareUrl`을 전달.
- Edge Function 메시지 본문 제목을 `4명 모두 포함 레이드 일정`으로 변경.
- 공유 링크가 전달되면 메시지 하단에 `일정 참조: {shareUrl}`을 추가.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - raid 짧은 공유 링크 토큰 방식 추가

### 요청
- Discord 메시지에 들어가는 공유 링크가 너무 길어 짧게 압축.

### 수정 파일
- `raid.html`
- `schema.sql`
- `DB_MIGRATION_LOG.md`
- `supabase/functions/create-share-link/index.ts`
- `supabase/functions/resolve-share/index.ts`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `share_links(token, payload, created_at)` 테이블 정의 추가.
- `create-share-link` Edge Function 추가: 기존 Supabase URL/key payload를 DB에 저장하고 짧은 token을 반환.
- `resolve-share` Edge Function 추가: `?s=token&u=SupabaseURL` 링크 접속 시 token으로 payload를 복원.
- `raid.html` 공유 모달과 Discord 전송용 공유 링크가 우선 짧은 링크를 생성하도록 변경.
- 짧은 링크 생성 실패 시 기존 `?viewer=` 긴 링크로 자동 fallback.
- 기존 긴 `?viewer=` 공유 링크도 계속 호환되도록 유지.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-06 - index 카드 간격 조정

### 요청
- `index.html`의 캐릭터 숙제, 주간/월간 숙제, 계정 숙제 카드 사이 간격을 조금 넓혀 전체 화면 스크롤을 편하게 조정.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 캐릭터/주간/월간 숙제 카드 그리드 `.grid`의 `gap`을 `14px`에서 `20px`로 변경.
- 계정 숙제 카드 그리드 `.account-grid`의 `gap`을 `10px`에서 `20px`로 변경.

### 검증
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않음.

## 2026-05-10 - index 완료 숙제 즉시 숨김 및 카드 높이 지연 축소

### 요청
- 완료 숨기기 상태에서 숙제를 체크하면 숙제 행은 즉시 사라지되, 카드 높이는 약 1초 뒤 줄어들도록 변경.
- 같은 마우스 위치에서 다음 숙제를 바로 클릭할 수 있게 기존 행 지연 표시 방식을 제거.

### 수정 파일
- `index.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 완료된 숙제를 1초 동안 필터 예외 처리하던 `delayedDoneIds`/`delayedDoneTimers` 흐름을 제거.
- 완료 처리 직전 카드 높이를 `heldCardHeights`에 저장하고 렌더 후 `min-height`로 유지하도록 변경.
- 완료 행은 `hideCompleted` 필터에 따라 즉시 숨겨지고, 카드 높이만 1초 뒤 해제되어 줄어들도록 변경.
- 일반 체크, 카운트형 숙제, 휴식 게이지형 숙제 완료/해제/저장 실패 흐름에 동일하게 적용.

### 검증
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-10 - raid 임시고정 배지 넘침 수정

### 요청
- 주간 일정 카드에서 `임시고정` 표시가 길어서 카드 밖으로 넘어가는 문제 수정.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 일정 카드 보조 정보 줄에 `.sc-subline` 클래스를 적용해 좁은 카드에서도 자연스럽게 줄바꿈되도록 변경.
- `임시고정` 인라인 배지를 `.sc-temp-fixed-badge` 클래스로 분리하고 `임시/고정` 2줄 고정 폭 배지로 표시.
- 고정 핀/편집 표시도 전용 클래스로 분리해 폭 계산과 줄바꿈이 안정적으로 동작하도록 정리.

### 검증
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-10 - raid 공유링크 완료 표시 및 임시고정 배지 정리

### 요청
- `raid.html` 공유링크 레이드 현황의 완료 표시를 `overview.html`처럼 행 전체가 완료 상태로 보이도록 변경.
- 주간 일정 카드의 `임시고정` 배지가 세로로 크게 보여 레이아웃을 잡아먹는 문제 수정.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 공유링크 레이드 현황의 `.vo-raid-line.done`에 초록 배경, 테두리, 왼쪽 강조선을 적용.
- 완료된 레이드명 줄긋기를 제거하고 행 전체의 완료 상태가 더 잘 보이도록 조정.
- 공유링크 레이드 완료 클릭 시 해당 행과 체크 표시가 즉시 갱신되도록 `vo-rti-*` id와 DOM 선반영을 추가.
- `임시고정` 배지를 `임시` 단일 pill로 축약하고 고정 핀과 함께 의미가 전달되도록 정리.

### 검증
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-11 - raid 공지 댓글 Discord 알림 추가

### 요청
- 레이드 공지사항에 댓글이 달리면 Discord 채널로 알림이 오도록 추가.

### 수정 파일
- `raid.html`
- `supabase/functions/send-notice-comment-discord/index.ts`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- `send-notice-comment-discord` Supabase Edge Function 추가.
- Edge Function은 `DISCORD_NOTICE_WEBHOOK_URL` Secret을 우선 사용하고, 없으면 기존 `DISCORD_RAID_WEBHOOK_URL`을 fallback으로 사용.
- 댓글 작성자, 댓글 내용, 주차 범위, 현재 공지사항, 공유 링크를 Discord Webhook 메시지로 전송.
- Discord `allowed_mentions`를 비워 댓글 내용의 `@everyone` 등 멘션이 실제 호출되지 않도록 처리.
- `raid.html`의 댓글 등록 성공 후 알림 Function을 호출하도록 연결.
- 알림 전송 실패 시에도 댓글 등록은 유지하고, 실패 toast만 표시하도록 처리.

### 배포/설정 필요
- Supabase에 새 Edge Function `send-notice-comment-discord` 배포 필요.
- Discord 알림 전용 Webhook을 쓰려면 `DISCORD_NOTICE_WEBHOOK_URL` Secret 설정 필요.
- 별도 Secret을 설정하지 않으면 기존 `DISCORD_RAID_WEBHOOK_URL` 채널로 전송됨.

### 검증
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-13 - raid 임시파티 캐릭터 선택 모달 레이어 수정

### 요청
- 임시파티 추가 모달에서 슬롯 추가를 누르면 캐릭터 선택 모달이 임시파티 모달 뒤에 떠서 선택할 수 없는 문제 수정.

### 수정 파일
- `raid.html`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- 캐릭터 선택 모달 `#modal-char-pick.open`의 z-index를 상향해 임시파티/일정 편집 등 다른 모달 위에 표시되도록 수정.

### 검증
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-13 - Discord 레이드 일정 전송 임시 변경 규칙 정리

### 요청
- `디스코드 전송` 버튼으로 보내는 레이드 일정이 실제 주간 일정과 다르게 표시되는 문제 수정.
- 임시 해제, 임시 추가, 임시 파티, 고정파티 임시 이동이 겹쳐도 명확한 규칙으로 계산되도록 정리.

### 수정 파일
- `supabase/functions/send-raid-discord/index.ts`
- `CODEX_SESSION_LOG.md`

### 변경 내용
- Discord 전송 Edge Function을 현재 주간 일정 화면과 같은 기준으로 재작성.
- 고정 일정의 이번 주 임시 이동은 `raid_schedule_overrides.schedule_overrides.day_of_week/sort_order/time_str`를 우선 적용.
- 비고정 일정은 기존처럼 해당 주차 생성 일정만 포함.
- 임시 파티는 `raid_parties.is_temporary = true`이고 `temp_week_start_date`가 현재 전송 주차와 일치할 때만 포함.
- 파티 멤버 계산은 `slot_overrides`를 최종 기준으로 삼음.
  - 슬롯 키가 없으면 원본 파티 멤버 사용.
  - 슬롯 키가 있고 값이 캐릭터 id면 임시 추가/교체 멤버로 사용.
  - 슬롯 키가 있고 값이 null이면 임시 해제/빈 슬롯으로 사용.
- `temp_changes`는 레이드 숙제 복구용 메타데이터로만 보고, Discord 일정 포함 여부 계산에는 사용하지 않도록 분리.
- 같은 시간대에 같은 레이드/난이도 파티가 여러 개 있으면 `Set`으로 합치지 않고 파티 수만큼 중복 표시되도록 변경.
- 출력 문구의 깨진 한글을 정상 한글로 정리.

### 검증 필요
- Supabase Edge Function `send-raid-discord` 재배포 필요.
- 실제 데이터 기준으로 디스코드 전송 버튼을 눌러 목요일 20시 중복 종막 및 토요일 8시 임시 이동 일정이 맞는지 확인 필요.
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
## 2026-05-13 - 임시 멤버/임시 파티 규칙 재점검 및 정합성 수정

### 요청
- Discord 전송 외에도 `임시 멤버`, `임시 해제`, `임시 파티`, `고정파티 임시 일정 편집`이 index/overview/parties/raid 전체에서 같은 규칙으로 동작하는지 재점검하고 수정.

### 수정 파일
- `raid.html`
- `index.html`
- `overview.html`
- `parties.html`
- `supabase/functions/send-raid-discord/index.ts`
- `CODEX_SESSION_LOG.md`

### 확정 규칙
- 실제 주간 파티 구성은 항상 `원본 파티 멤버 + 현재 주차 slot_overrides`로 계산한다.
- `slot_overrides[slot] = character_id`는 해당 주차의 임시 추가/교체 멤버다.
- `slot_overrides[slot] = null`은 해당 주차의 명시적 임시 해제/빈 슬롯이다.
- `temp_changes`는 raid_tasks 복구/표시 보조용 메타데이터이며, 실제 멤버 판정의 1차 기준은 아니다.
- 임시 파티는 `is_temporary = true`이고 `temp_week_start_date`가 현재 주차와 일치할 때만 유효하다.
- 원래 파티에서 빠진 캐릭터가 같은 레이드의 다른 파티에 임시로 들어가면, 사용자 화면에서는 `임시해제`가 아니라 `임시` 상태로 본다.
- 같은 레이드/난이도 파티가 여러 개 있으면 중복을 합치지 않고 파티 수만큼 유지한다.

### 변경 내용
- `raid.html` 임시 슬롯 편집에서, 제거된 캐릭터를 다른 파티에 다시 넣는 경우 기존 제거 task를 재사용하고 새 task 중복 생성을 막도록 수정.
- 같은 캐릭터가 `임시해제`와 `임시`로 동시에 보이지 않도록 index/overview/parties의 표시 필터를 정리.
- `index.html`과 `overview.html` 파티 연동 팝업에서 현재 주차의 유효 파티만 표시하고, 임시 해제된 원본 파티는 제외하며, 임시 추가된 파티는 표시하도록 수정.
- `index.html`과 `overview.html`의 파티연동 판정에서 과거/다른 주차 임시 파티가 현재 파티연동으로 잡히지 않도록 현재 주차 임시 파티만 포함.
- `parties.html`에서 과거/다른 주차 임시 파티와 멤버가 필터/카드에 섞이지 않도록 로드 시 현재 주차 임시 파티만 유지.
- `parties.html`에서 같은 레이드에 임시 추가가 있는 캐릭터는 원본 파티 임시해제 카드를 중복 표시하지 않고, 실제 현재 상태인 임시 파티 카드 중심으로 표시.
- `raid.html` 공유링크 레이드 현황도 현재 주차 임시 파티, slot_overrides, schedule_overrides를 기준으로 파티 연동/요일 표시를 계산하도록 수정.
- `send-raid-discord` Edge Function도 같은 규칙으로 일정/멤버를 계산하도록 유지 보강.

### 상황별 기대 동작
- A를 원본 K 파티에서 제거하고 B를 넣으면: A는 임시해제, B는 임시.
- B를 다시 빼고 A를 원래 파티에 되돌리면: A/B 모두 임시 표시 없음.
- A를 제거한 뒤 B를 넣고, B를 빼고 C를 넣으면: A는 임시해제, B는 원상태, C는 임시.
- A를 원본 K 파티에서 제거한 뒤 같은 레이드의 L 파티에 넣으면: A는 임시로만 표시되고 임시해제 중복 표시는 숨김.
- 이번 주 임시 파티에 들어간 캐릭터는 현재 주차에서만 임시 파티연동으로 표시된다.
- 고정파티를 이번 주만 다른 요일로 옮기면: 공유링크 레이드 현황과 Discord 전송 모두 옮긴 요일 기준으로 계산된다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 저장소 지침에 따라 실행하지 않음.
- Supabase Edge Function 변경은 `send-raid-discord` 재배포 후 실제 버튼으로 확인 필요.
## 2026-05-13 - index 캐릭터 카드 완료 표시

### 변경 내용
- `index.html` 캐릭터 숙제 카드 완료 판정을 표시용 목록과 분리했습니다.
- 캐릭터 숙제 탭은 활성화된 일일 루트 숙제가 모두 완료되었거나 활성 숙제가 없으면 카드 헤더에 `완료` 배지와 완료 스타일을 표시합니다.
- 주간/월간 숙제 탭은 활성화된 주간/월간 루트 숙제만 완료 판정에 사용하고, 레이드 현황은 의도적으로 제외했습니다.
- 완료 숨김/활성화 보이기 상태와 무관하게 카드 완료 집계가 흔들리지 않도록 전용 `activeTaskRoots`, `taskProgress` 계산을 추가했습니다.

### 검증
- fallback 검증 예정: 주요 HTML `</html>` 이후 코드 없음, CSS var 정의 누락 없음, `git diff --check`.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-05-13 - index 레이드 현황 체크박스 UI 정리

### 변경 내용
- `index.html` 주간/월간 숙제 카드의 레이드 현황 완료 버튼을 일반 숙제와 같은 사각 체크박스 형태로 변경했습니다.
- 텍스트형 `완료/체크` 버튼을 제거하고 `.check.square` 스타일과 접근성 라벨을 적용했습니다.

### 검증
- fallback 검증 예정: 주요 HTML `</html>` 이후 코드 없음, CSS var 정의 누락 없음, `git diff --check`.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-20 - 레이드 일정 주차 분리 및 index 메모 패널

### 변경 내용
- `raid.html` 일정 정렬/드래그 저장에서 고정 일정의 `sort_order`, `day_of_week`를 원본 `raid_schedules`가 아니라 `raid_schedule_overrides.schedule_overrides`에 주차별로 저장하도록 정리했습니다.
- 고정 일정 수정 모달에서 날짜/시간을 바꾸면 같은 파티의 고정 일정은 현재 선택 주차에만 `time_str`, `day_of_week`, `sort_order` override로 저장되게 했습니다. 파티 변경 또는 고정 해제처럼 원본 자체가 바뀌는 작업은 기존처럼 원본 일정 수정으로 유지했습니다.
- 미배치 파티를 일정에 배치하거나 비고정 일정을 드래그할 때, 같은 요일에 있던 고정 일정의 순서가 전체 주차에 퍼지지 않도록 주차별 override로 저장합니다.
- 지난 주차 정리 로직은 최근 3주 범위의 `slot_overrides`/`schedule_overrides`를 보존하고, 과거 임시 멤버의 DB 부작용만 되돌리도록 조정했습니다.
- `index.html` 상단 도구 영역에 `메모` 버튼과 접이식 메모 패널을 추가했습니다. 메모 내용과 열림 상태는 `localStorage`에 저장됩니다.

### 검증
- fallback 검증 예정: 주요 HTML `</html>` 이후 코드 없음, CSS var 정의 누락 없음, `git diff --check`.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-20 - 렌더링 반복 탐색 최적화

### 변경 내용
- `raid.html` 주간 일정 렌더에서 같은 주차/요일 일정 목록을 슬롯마다 반복 계산하지 않도록 렌더 1회당 요일별 일정 목록을 캐싱해 사용했습니다.
- `raid.html` 주차별 일정/정렬 계산 함수 호출에 명시적인 week key를 넘기도록 정리해, 주차 이동 중에도 현재 주차 기준 계산이 섞이지 않게 했습니다.
- `index.html` 전역 메모 저장을 입력마다 즉시 `localStorage`에 쓰지 않고 250ms debounce 후 저장하도록 최적화했습니다. 페이지 종료 시에는 즉시 저장합니다.
- `overview.html` 레이드 현황 렌더에서 캐릭터별 레이드 숙제를 `Map`으로 인덱싱해 반복 `filter`를 줄였습니다.
- `parties.html` 파티 현황 렌더에서 파티/레이드/멤버/레이드 숙제 조회용 `Map` 인덱스를 추가해 반복 `find`/`filter`를 줄였습니다.

### 검증
- fallback 검증 예정: 주요 HTML `</html>` 이후 코드 없음, CSS var 정의 누락 없음, `git diff --check`.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-24 - index 숙제 추가 후 숨김 방지

### 변경 내용
- `index.html` 숙제 추가 모달의 기본 타입을 `휴식 게이지`에서 `체크박스`로 변경했습니다.
- 새 숙제 생성 모달을 열 때 이전 편집/생성에서 남아 있던 휴식 게이지 입력값이 재사용되지 않도록 단계/휴식 게이지/활성화 요일 값을 매번 초기화했습니다.
- 휴식 게이지 숙제를 직접 추가했는데 현재 게이지가 강조 포인트 미만이라 화면 필터에서 숨겨지는 경우, 저장 직후 숨김 사유를 토스트로 안내하도록 했습니다.

### 원인 메모
- 기존에는 새 숙제 추가 시 모달 입력값이 완전히 초기화되지 않았고, 기본 타입이 휴식 게이지라서 이전에 남아 있던 강조 포인트/현재 게이지 값에 따라 새 숙제가 저장 직후 비활성 처리될 수 있었습니다.
- 이 경우 DB에는 저장됐더라도 `활성화 보이기`가 꺼져 있으면 새로고침 후 사용자가 “숙제가 사라짐/추가가 안 됨”으로 인식할 수 있었습니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-24 - index 숙제 생성/삭제 추적 및 복제 삭제 안전화

### 변경 내용
- `index.html`에 숙제 생성/삭제/복제 생성/일괄 삭제 이벤트를 `localStorage`와 콘솔 `[task-audit]`에 남기는 추적 로그를 추가했습니다.
- 새로고침 또는 데이터 재로드 시 최근 3일 안에 `create-success`로 기록된 숙제 ID가 Supabase 조회 결과에 없으면 토스트와 콘솔 경고를 띄우도록 했습니다.
- 복제 그룹 일괄 삭제 모달에서 기존 기본 전체 선택을 해제하고, 현재 누른 항목만 기본 체크되도록 변경했습니다.
- 생성 실패/삭제 실패도 에러 메시지와 함께 audit 로그에 남기도록 했습니다.

### 원인 메모
- 사용자가 `완료숙제 숨기기` 해제 및 `비활성 숙제 보이기` 상태에서도 추가 숙제가 보이지 않았다고 보고해, 단순 UI 필터 문제가 아니라 실제 insert 실패/삭제/다른 owner 저장 여부를 추적할 필요가 생겼습니다.
- `insert().select().single()` 성공 후 화면에 보인 숙제가 새로고침 후 DB 조회에서 빠진다면, 이제 최근 생성 ID 기준으로 누락 여부를 감지할 수 있습니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-24 - index 생성 후 누락 원인 분기 진단 보강

### 변경 내용
- `index.html`의 최근 생성 숙제 누락 감지를 보강해, 목록 조회에서 빠진 숙제를 ID로 직접 재조회하도록 했습니다.
- 직접 재조회에서도 없으면 `missing-after-create`로 기록해 실제 DB row 삭제/소실 가능성을 표시합니다.
- 직접 재조회에는 있는데 일반 목록에 없으면 `present-but-not-loaded-after-create`로 기록해 owner/캐릭터/계정 로드 기준 문제를 표시합니다.
- 계정 삭제/캐릭터 삭제 시 cascade로 함께 삭제될 수 있는 숙제 ID도 `account-delete-success`, `character-delete-success` audit 로그에 남기도록 했습니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-24 - index 마지막 선택 계정 복구

### 변경 내용
- `index.html`에서 마지막 선택 계정을 `localStorage`의 `la_redesign_selected_account`에 저장하고 새로고침 후 복구하도록 했습니다.
- 계정 탭 클릭, 숨김 계정 보기 토글, 계정 숨김 토글로 선택 계정이 바뀌는 경우에도 저장값을 갱신합니다.

### 원인 메모
- 사용자가 제공한 Supabase 조회 결과상 `쿠르잔 전선` 숙제는 DB에 정상 존재했고, `rest_threshold=0`이라 비활성 숨김 문제도 아니었습니다.
- 기존 코드는 새로고침 시 마지막 선택 계정을 복구하지 않고 첫 번째 표시 계정으로 돌아갈 수 있어, 다른 계정 캐릭터에 추가한 숙제가 사라진 것처럼 보일 수 있었습니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-24 - Supabase 목록 조회 페이지네이션 적용

### 변경 내용
- `index.html`의 공통 데이터 로더 `fetchRowsByOwner`를 단일 조회에서 1000개 단위 페이지 조회로 변경했습니다.
- `tasks`, `raid_tasks`, `currencies`, `custom_popups`, `expedition_tasks`가 Supabase 기본 반환 제한에 걸려 일부 row만 로드되는 문제를 방지했습니다.

### 원인 메모
- audit 로그에서 `present-but-not-loaded-after-create`가 발생했고, 직접 ID 조회로는 `tasks` row가 존재했으며 `ownerLoaded=true`였습니다.
- 이는 DB 삭제/숨김/계정 선택 문제가 아니라, `.in(ownerField, ownerIds)` 목록 조회가 반환 제한에 걸려 일부 row를 빠뜨리는 상황과 일치합니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-26 - 미완료 숙제 Discord 전송 및 전체 계정 완료 표시

### 변경 내용
- `index.html`에 `디스코드 전송` 버튼을 추가하고 `send-homework-discord` Edge Function을 호출하도록 구현했습니다.
- `supabase/functions/send-homework-discord/index.ts`를 추가했습니다.
  - Discord 메시지 형식:
    - `[계정명]`
    - `- 캐릭터명: 미완료 일일 숙제 / 미완료 주간·월간 숙제`
    - `- 완료하지 않은 계정 숙제: ...`
  - 오전 6시 기준 일일/주간/월간 완료 판정과 휴식 게이지 활성 판정을 서버에서 계산합니다.
  - 메시지가 길어질 경우 Discord 제한을 피하기 위해 계정 블록 단위로 나누어 전송합니다.
- `supabase/functions/send-homework-discord/cron.sql`을 추가했습니다.
  - 매주 화요일 20:00 KST 실행용 Supabase Cron SQL입니다.
- `DB_MIGRATION_LOG.md`에 Cron 등록 SQL과 필요한 Secret/Vault 설정을 기록했습니다.
- `index.html` 계정 탭 마지막에 `전체` 탭을 추가했습니다.
- `전체` 탭에서만 `완료 캐릭 숨김` 토글을 표시하고, 활성 숙제가 모두 완료된 캐릭터를 숨길 수 있게 했습니다.
- 캐릭터 숙제 / 주간·월간 숙제 모드의 계정 탭에서 해당 계정 캐릭터들의 활성 숙제가 모두 완료되면 완료 색상과 체크 표시를 적용했습니다.
- `전체` 탭에서는 캐릭터 카드 드래그 정렬을 비활성화해 여러 계정이 섞인 상태에서 정렬이 꼬이지 않게 했습니다.

### 운영 메모
- 버튼 전송과 Cron 자동 전송을 쓰려면 `send-homework-discord` Edge Function 재배포가 필요합니다.
- Discord Webhook Secret은 `DISCORD_HOMEWORK_WEBHOOK_URL`을 우선 사용하고, 없으면 기존 `DISCORD_RAID_WEBHOOK_URL`을 사용합니다.
- Cron 자동 전송은 Edge Function 배포 후 `supabase/functions/send-homework-discord/cron.sql` 또는 `DB_MIGRATION_LOG.md`의 SQL을 Supabase SQL Editor에서 실행해야 활성화됩니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `deno`가 설치되어 있지 않아 Edge Function 타입 체크는 실행하지 못했습니다.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-05-27 - 디스코드 전송 줄임말을 난이도/캐릭터 기준으로 변경

### 변경 내용
- `raid.html` 레이드 그룹 모달에 있던 디스코드 줄임말 입력을 제거했습니다.
- `raid.html` 난이도 추가/수정 모달에 디스코드 전송 줄임말 입력칸을 추가했습니다.
  - 저장 위치: `raid_presets.short_name`
  - 줄임말이 없으면 `레이드명 + 난이도`로 전송합니다.
- `index.html` 캐릭터 추가/수정 모달에 디스코드 전송 줄임말 입력칸을 추가했습니다.
  - 저장 위치: `characters.short_name`
  - 줄임말이 없으면 캐릭터명을 그대로 전송합니다.
- `send-raid-discord` Edge Function이 난이도 줄임말과 캐릭터 줄임말을 우선 사용하도록 변경했습니다.
- `schema.sql`, `DB_MIGRATION_LOG.md`에 `raid_presets.short_name`, `characters.short_name` 컬럼을 추가했습니다.

### 운영 메모
- Supabase SQL Editor에서 아래 SQL 적용이 필요합니다.
  - `alter table raid_presets add column if not exists short_name text;`
  - `alter table characters add column if not exists short_name text;`
- SQL 적용 전에도 저장 시도는 fallback 처리되지만, 줄임말 값은 DB에 남지 않습니다.

## 2026-05-27 - 레이드 디스코드 전송 완료 버튼 상태

### 변경 내용
- `raid.html` 주간 일정의 `디스코드 전송` 버튼이 현재 주차의 `discord_sent_messages.kind='raid'` 기록을 확인하도록 변경했습니다.
- 이미 전송 기록이 있으면 버튼 문구를 `완료`로 바꾸고 비활성화합니다.
- 주차 이동 시 해당 주차 기준으로 버튼 상태를 다시 확인합니다.
- 전송 버튼을 누를 때도 다시 한 번 전송 기록을 확인해 중복 클릭/중복 전송을 막습니다.

### 운영 메모
- `auto-send-raid-discord`의 already-sent 판정과 동일하게, 해당 주차에 `discord_sent_messages` 행이 있으면 전송 완료로 봅니다.
- 자동 전송 테스트를 다시 하려면 해당 주차의 `kind='raid'` 행을 삭제해야 합니다.

## 2026-05-27 - auto-send 내부 send-raid 호출 401 수정

### 변경 내용
- `auto-send-raid-discord`가 내부에서 `send-raid-discord`를 호출할 때 Authorization 헤더에 `SUPABASE_SERVICE_ROLE_KEY` 대신 `SUPABASE_ANON_KEY`를 우선 사용하도록 변경했습니다.
- DB 조회는 기존처럼 service role key로 유지합니다.
- Supabase Edge Function의 `Verify JWT with legacy secret`가 켜진 함수 호출에는 JWT 형식 키가 필요하므로, legacy anon key를 우선 사용하는 방식입니다.

### 원인
- `auto-send-raid-discord` 자체 호출은 성공했지만, 내부 `send-raid-discord` 호출이 Edge Gateway에서 `401 Invalid JWT`로 차단되었습니다.
- 로그의 `{"error":"send-raid-discord 호출 실패: 401"}`가 이 케이스입니다.

### 운영 메모
- 수정된 `auto-send-raid-discord` Edge Function 재배포가 필요합니다.

## 2026-05-27 - 레이드 디스코드 대상 계정명 수정

### 변경 내용
- `send-raid-discord`의 대상 계정 조합을 실제 계정명 기준으로 수정했습니다.
  - 4계정 조합: `겊삶`, `슈빙츄`, `블노마`, `무새`
  - 3계정 조합: `겊삶`, `슈빙츄`, `블노마`
- 계정 숨김(`hide_from_filters`)은 레이드 디스코드 조합 판정에서 제외 조건으로 사용하지 않습니다.

### 원인
- 이전 함수에는 과거 계정명인 `해용이`, `무려억`이 들어 있어 현재 계정 조합이 매칭되지 않았습니다.
- 그래서 메시지는 전송되지만 `조건에 맞는 레이드 일정이 없습니다.`로 표시되었습니다.

## 2026-05-27 - 숙제 디스코드 메시지 2000자 제한 대응

### 변경 내용
- `send-homework-discord`의 메시지 chunk 분할 로직을 보강했습니다.
- 기존에는 계정 단위 block 하나가 1800자를 넘으면 그대로 Discord에 보내져 `Must be 2000 or fewer in length` 오류가 날 수 있었습니다.
- 이제 긴 계정 block도 줄 단위로 나누고, 한 줄 자체가 긴 경우에도 안전하게 잘라 각 Discord 메시지가 제한을 넘지 않도록 했습니다.

### 운영 메모
- 수정된 `send-homework-discord` Edge Function 재배포가 필요합니다.

## 2026-05-27 - index 재화 현황 위치 이동

### 변경 내용
- `index.html`의 재화 현황 섹션을 캐릭터 숙제(일일) 카드에서 제거했습니다.
- 재화 현황을 주간/월간 숙제 카드의 레이드 현황 바로 위로 이동했습니다.
- 캐릭터별 `재화 현황 표시` 비활성화 설정, 접기/펼치기 상태, 재화 추가/수정/삭제 동작은 그대로 유지했습니다.
- 상단 도움말 문구도 변경된 배치에 맞게 수정했습니다.
## 2026-05-26 - Discord Webhook 메시지 예약 삭제

### 변경 내용
- `schema.sql`에 `discord_sent_messages` 테이블과 due index를 추가했습니다.
- `send-raid-discord`가 Discord Webhook 전송 시 `wait=true`로 message id를 받아 저장하도록 변경했습니다.
  - `kind='raid'`
  - 삭제 예정 시각: 다음 화요일 22:00 KST
- `send-homework-discord`도 각 메시지 chunk의 Discord message id를 저장하도록 변경했습니다.
  - `kind='homework'`
  - 삭제 예정 시각: 다음 수요일 06:00 KST
- `supabase/functions/delete-discord-messages/index.ts`를 추가했습니다.
  - `discord_sent_messages`에서 `delete_after <= now()`이고 아직 삭제되지 않은 메시지를 조회합니다.
  - 저장된 `webhook_env` 기준으로 Webhook Secret을 읽고 Discord Webhook Message DELETE API를 호출합니다.
  - 삭제 성공 또는 Discord 404는 `deleted_at` 처리하고, 실패는 `delete_attempts`/`last_error`에 기록합니다.
- `supabase/functions/delete-discord-messages/cron.sql`을 추가했습니다.
  - 레이드 메시지 삭제: 화요일 22:00 KST (`0 13 * * 2` UTC)
  - 숙제 메시지 삭제: 수요일 06:00 KST (`0 21 * * 2` UTC)
- `DB_MIGRATION_LOG.md`에 테이블 SQL, Cron SQL, 필요한 배포/Secret 정보를 기록했습니다.

### 운영 메모
- 새 `delete-discord-messages` Edge Function 배포가 필요합니다.
- 수정된 `send-raid-discord`, `send-homework-discord`도 재배포해야 새 메시지 id 저장이 동작합니다.
- Supabase SQL Editor에서 `discord_sent_messages` 테이블 SQL과 Cron SQL을 실행해야 자동 삭제가 활성화됩니다.
- Discord 문서 기준 Webhook execute는 `wait=true`일 때 생성된 message body를 반환하고, Webhook message delete endpoint로 해당 Webhook이 보낸 메시지를 삭제할 수 있습니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- 변경/추가 파일 BOM 없음 확인.
- `deno`가 설치되어 있지 않아 Edge Function 타입 체크는 실행하지 못했습니다.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-05-26 - 레이드 디스코드 전송 조합 규칙/주차별 임시 상태 수정

### 변경 내용
- `send-raid-discord` 메시지 생성 규칙을 변경했습니다.
  - 고정 공유 링크를 사용하도록 변경했습니다.
  - 메시지에서 시간 표시는 제거하고, `월/일 (요일)` 아래에 레이드별 줄을 출력합니다.
  - 레이드 조건은 상위 계정 기준으로 `[겊삶, 슈빙츄, 해용이, 무려억]` 4계정 조합을 우선 판정하고, 없으면 `[겊삶, 슈빙츄, 해용이]` 3계정 조합을 판정합니다.
  - 각 대상 계정은 한 파티 안에 정확히 1캐릭터만 있어야 조합으로 인정합니다.
  - 카제로스 익스트림 교환처럼 이름에 `교환`이 포함된 항목은 전송 대상에서 제외합니다.
- `raid_group_settings.short_name` 컬럼을 추가하고, `raid.html` 레이드 그룹 추가/수정 모달에 디스코드 전송용 줄임말 입력칸을 추가했습니다.
- `overview.html`에서 다음주/이전주 이동 시 임시 파티/임시 해제 상태를 현재 화면 주차 기준으로 다시 로드하도록 변경했습니다.
  - `index.html`, `parties.html`은 기존처럼 현재 주차 기준 임시 상태만 반영합니다.
- Edge Function 테스트용으로 `testNow` body 값을 일부 함수에 반영했습니다.
  - `send-raid-discord`, `auto-send-raid-discord`, `send-homework-discord`, `delete-discord-messages`
  - 브라우저 테스트 모드에서 수동 버튼 전송 시 `testNow`를 함께 보냅니다.

### 운영 메모
- Supabase SQL Editor에서 아래 SQL을 적용해야 레이드 줄임말이 DB에 저장됩니다.
  - `alter table raid_group_settings add column if not exists short_name text;`
- 오늘 확인된 Cron 실패는 `project_url`, `publishable_key` Vault Secret이 `null`이라 생긴 문제입니다.
  - JWT 체크 해제만으로는 `url := null` 문제를 해결할 수 없습니다.
  - `project_url` Vault Secret은 반드시 먼저 채워야 합니다.
- 자동 Cron은 서버에서 실행되므로 브라우저 localStorage 테스트 모드를 직접 읽을 수 없습니다. 테스트가 필요하면 Cron SQL body 또는 수동 invoke body에 `testNow`를 넣어야 합니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `deno`가 설치되어 있지 않아 Edge Function 타입 체크는 실행하지 못했습니다.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-05-26 - 레이드 일정 자동 전송 체크

### 변경 내용
- `supabase/functions/auto-send-raid-discord/index.ts`를 추가했습니다.
  - 이번 주 `raid` 메시지가 이미 전송되었는지 `discord_sent_messages.kind='raid'` + `week_start_date`로 확인합니다.
  - 아직 전송 기록이 없으면 `raid.html` 우측 `미배치 파티`와 같은 기준으로 이번 주 미배치 파티 수를 계산합니다.
  - 미배치 파티가 1개라도 있으면 전송하지 않고 `reason='unplaced-parties'`로 반환합니다.
  - 미배치 파티가 0개면 `send-raid-discord` Edge Function을 호출해 메시지를 전송합니다.
- `supabase/functions/auto-send-raid-discord/cron.sql`을 추가했습니다.
  - 수요일 10:00 KST 체크: `0 1 * * 3` UTC
  - 수요일 18:00 KST 체크: `0 9 * * 3` UTC
- `discord_sent_messages.week_start_date` 컬럼과 `idx_discord_sent_messages_week` 인덱스를 `schema.sql`에 추가했습니다.
- `send-raid-discord`가 전송 기록 저장 시 현재 레이드 주차 `week_start_date`를 함께 저장하도록 변경했습니다.
- `send-homework-discord`도 추적 기록에 현재 주차 `week_start_date`를 저장하도록 정리했습니다.
- `DB_MIGRATION_LOG.md`에 자동 전송 체크 Cron SQL과 판정 기준을 기록했습니다.

### 판정 기준
- `raid.html`의 `unplacedPartiesForWeek()`와 동일하게, 이번 주 유효한 `raid_parties` 중 `raid_schedules`에 배치되지 않은 파티가 하나라도 있으면 전송하지 않습니다.
- 임시 파티는 `temp_week_start_date`가 이번 주인 경우만 이번 주 파티로 봅니다.
- 고정 일정은 배치 완료로 보고, 비고정 일정은 이번 주 생성된 일정만 배치 완료로 봅니다.

### 운영 메모
- 새 `auto-send-raid-discord` Edge Function 배포가 필요합니다.
- 수정된 `send-raid-discord`, `send-homework-discord`도 재배포해야 `week_start_date` 저장이 동작합니다.
- Supabase SQL Editor에서 `discord_sent_messages.week_start_date` 컬럼/인덱스 SQL과 `auto-send-raid-discord/cron.sql`을 적용해야 자동 체크가 활성화됩니다.

### 검증
- 5개 주요 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 5개 주요 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- 변경/추가 파일 BOM 없음 확인.
- `deno`가 설치되어 있지 않아 Edge Function 타입 체크는 실행하지 못했습니다.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-23 - 파티 생성 화면 추가

### 변경 내용
- `party_generation.html`을 추가했습니다.
  - 현재 `raid.html` 파티 구성을 초기값으로 불러와 좌측 계정/캐릭터 후보와 우측 레이드/난이도/파티 작업 영역으로 표시합니다.
  - 좌측 후보는 배치 후에도 목록에서 빠지지 않고 완료 CSS로 표시됩니다.
  - 캐릭터 후보 수정 모달에서 레이드별 포함/제외와 난이도를 바꿀 수 있으며, 제외한 레이드만 좌측 후보에서 사라집니다.
  - 기본 후보는 `index.html` 레이드 숙제의 `preset_id`를 우선 사용하고, 없으면 레이드 설정 순서 기준 기본 난이도를 체크 상태로 만듭니다.
  - 같은 파티 안에 같은 상위 계정 캐릭터가 2명 이상 들어가는 경우를 차단합니다.
  - 같은 캐릭터를 같은 레이드 그룹의 다른 파티에 배치하면 기존 배치를 해제하고 새 위치로 옮깁니다.
  - 빈 파티는 적용 시 DB에 반영하지 않고, 기존 파티가 빈 상태 또는 삭제 상태가 되면 적용 시 제거됩니다.
  - 적용 시 체크된 후보/배치된 멤버의 `raid_tasks`가 없으면 비파괴적으로 보강합니다.
- `party_generation_drafts` 테이블을 `schema.sql`에 추가했습니다.
  - 작업안 JSON 저장/불러오기 용도입니다.
- 상단 탭에 `파티 생성` 링크를 추가했습니다.
  - `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`

### 운영 메모
- Supabase SQL Editor에서 `party_generation_drafts` 테이블 SQL을 적용해야 작업안 업로드/불러오기가 동작합니다.
- `적용` 버튼은 `raid_parties`, `raid_party_members`, 필요한 경우 `raid_tasks`를 수정합니다.
- 레이드 preset 자체는 삭제하지 않습니다.

### 검증
- `index.html`, `core.html`, `raid.html`, `overview.html`, `parties.html`, `party_generation.html`의 `</html>` 뒤 잔여 코드 없음 확인.
- 위 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-23 - 파티 생성 화면 UI/후보 정렬 수정

### 변경 내용
- `party_generation.html`의 레이드 그룹 순서를 `raid.html`과 같은 기준으로 변경했습니다.
  - `la_raid_group_order`가 있으면 그 순서를 우선 사용합니다.
  - 저장된 그룹 순서가 없으면 DB에서 불러온 그룹 순서를 사용합니다.
  - 난이도 순서는 각 레이드 그룹 안에서 `raid_presets.sort_order` 기준을 유지합니다.
- 상단 필터를 `raid.html`/`overview.html` 스타일의 계정/캐릭터 필터로 바꿨습니다.
  - 계정 버튼과 캐릭터 버튼을 함께 표시합니다.
  - 전체/해제, 접기/펼치기, 숨김 계정 보기 토글을 지원합니다.
  - 선택한 캐릭터만 좌측 후보와 우측 미배치 후보 풀에 표시됩니다.
- 우측 패널을 레이드별 탭 구조로 변경했습니다.
  - 한 번에 한 레이드 그룹의 난이도/파티만 보여줍니다.
- 우측 난이도 아래 후보 영역을 “이미 배치된 캐릭터”가 아니라 “아직 해당 난이도에 배치되지 않은 후보 캐릭터”로 변경했습니다.
  - 후보는 계정별로 크게 표시되며 여기서 바로 드래그 배치할 수 있습니다.
- 파티 카드를 더 컴팩트하게 조정했습니다.
  - 파티 카드가 자동 grid로 여러 열 배치됩니다.
  - 슬롯/헤더/입력 폭을 줄여 한 화면에 더 많이 보이도록 했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-23 - 파티 생성 검증/초기화/API 업데이트 추가

### 변경 내용
- `party_generation.html` 상단 도구를 확장했습니다.
  - `검증`, `초기화`, `원래대로`, `캐릭 업데이트` 버튼을 추가했습니다.
  - `초기화`는 모든 파티 배치를 비우고 후보만 남깁니다.
  - `원래대로`는 현재 DB의 `raid.html` 파티 구성을 다시 불러옵니다.
- 좌/우 패널을 화면 내부 스크롤 구조로 변경했습니다.
  - 페이지 전체가 내려가지 않고 좌측 후보 패널과 우측 파티 패널이 각각 스크롤됩니다.
- 좌측 패널에도 계정 탭을 추가했습니다.
  - 상단 캐릭터 필터는 표시 캐릭터 범위를 정하고, 좌측 계정 탭은 좌측 패널의 보기 계정만 바꿉니다.
- 후보 기본 선택 규칙을 변경했습니다.
  - 기본 상태에서는 해당 레이드 그룹의 최저 노말 난이도 또는 최저 입장 난이도에 못 미치는 캐릭터는 체크 해제됩니다.
  - 기본 후보 화면에는 `레벨부족`이 뜨지 않습니다.
  - 캐릭터 후보 수정 모달에서 `레벨 부족 허용`을 켠 경우에만 레벨 부족 후보가 우측 미배치 후보에 표시됩니다.
- 검증 모달을 추가했습니다.
  - 같은 파티 내 같은 상위 계정 중복, 필터에서 숨긴 캐릭터가 이미 배치된 경우, 레벨 부족 허용 누락 등을 확인합니다.
  - 파티에 넣지 못한 후보는 `따로 가는 캐릭터`로 레이드별/계정별 모아서 표시합니다.
- `index.html`의 캐릭터 공식 API 업데이트 기능을 `party_generation.html`에 이식했습니다.
  - API 업데이트 후 파티 배치는 유지하고, 레벨/전투력과 기본 후보만 다시 계산합니다.
- 적용 시 `raid_tasks` 동기화를 강화했습니다.
  - 체크된 후보와 배치된 멤버의 레이드 숙제를 보강합니다.
  - 기존 `raid_tasks`의 레이드명/난이도/입장레벨/골드/정렬값을 `raid.html`의 레이드/난이도 순서 기준으로 갱신합니다.
  - 이 정렬값을 통해 `index.html`, `overview.html`의 레이드 숙제 표시 순서도 raid.html 순서를 따르도록 맞췄습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 경고만 있음.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-06-23 - party_generation 좌측 패널 스크롤 잘림 수정

### 변경 내용
- `party_generation.html`의 좌측 후보 패널이 내부 스크롤 상태에서 아래쪽 콘텐츠를 잘라 보이는 문제를 수정했습니다.
- 전체 작업 레이아웃과 좌/우 패널에 명시적인 높이 제약을 주고, 패널 본문을 flex 스크롤 영역으로 정리했습니다.
- 좌측 계정 탭과 후보 목록 사이 간격을 고정해 탭 전환 후에도 목록이 패널 안에서 자연스럽게 스크롤되도록 조정했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `party_generation.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-23 - party_generation 부계정 표시/캐릭터 아이콘 보강

### 변경 내용
- `party_generation.html`에서 계정 표시 순서를 상위계정 → 부계정 → 고아 부계정 순서로 공통화했습니다.
- 우측 미배치 후보 풀의 계정/캐릭터 순서가 좌측 패널의 계정/캐릭터 순서를 그대로 따르도록 수정했습니다.
- 부계정은 상단 필터, 좌측 계정 탭, 좌측 계정 헤더, 우측 후보 풀 계정명에서 다른 색상으로 표시되도록 했습니다.
- 우측 후보 캐릭터 박스와 파티 배치 슬롯에 `characters.icon_url` 기반 캐릭터 아이콘을 표시하도록 추가했습니다.
- 파티 슬롯의 계정 표시는 상위계정명이 아니라 실제 캐릭터 소속 계정명으로 표시되도록 바꿨습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 화면 전체 스크롤 복구

### 변경 내용
- `party_generation.html`에서 화면 전체 스크롤이 막히던 `html/body`, `.app`, `.main-layout`의 overflow/height 제약을 완화했습니다.
- 좌/우 패널 내부 스크롤은 유지하되, 화면 자체도 필요한 경우 세로 스크롤될 수 있도록 조정했습니다.
- 패널 높이는 `clamp()`로 제한해 너무 작거나 과하게 길어지지 않도록 정리했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `party_generation.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 패널 탭 sticky 고정

### 변경 내용
- `party_generation.html` 좌측 패널의 계정 탭과 우측 패널의 레이드 탭을 각 패널 내부 스크롤 상단에 sticky로 고정했습니다.
- 패널 내용을 스크롤해도 현재 계정/레이드 전환 버튼이 계속 보이도록 배경, 하단 경계선, 그림자를 추가했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `party_generation.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 숨김 난이도 숙제 보강 분리

### 변경 내용
- `party_generation.html`에서 우측 난이도 `숨김`이 좌측 후보 목록까지 숨기지 않도록 수정했습니다.
- 숨김 난이도 후보는 좌측 패널에 `파티숨김`으로 표시하고, 우측 파티 배치 대상에서는 제외되도록 분리했습니다.
- 적용 시 숨김 난이도의 기존/신규 파티는 DB에 반영하지 않아 파티연동이 남지 않도록 했습니다.
- 숨김 난이도라도 체크된 후보는 `raid_tasks` 보강 대상에 포함해 `index.html` 주간/월간 숙제와 `overview.html`에서 파티연동 없는 레이드 숙제로 남도록 했습니다.
- 검증/상단 상태 카운트도 숨김 난이도 파티를 제외한 실제 적용 대상 기준으로 계산하도록 조정했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `party_generation.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 적용 진행 표시 및 후보 숨김 유지

### 변경 내용
- `party_generation.html` 적용 버튼에 진행 상태를 추가했습니다.
  - 적용 중에는 버튼이 `적용 중...`으로 바뀌고 중복 클릭을 막습니다.
  - 상단 상태줄에 `기존 파티 정리 중`, `파티 저장 중`, `레이드 숙제 동기화 중`, `적용 결과 확인 중` 단계가 표시됩니다.
  - 완료 후 반영 파티 수와 소요 시간을 toast로 길게 표시합니다.
- 후보 수정 모달의 체크 해제/레벨 부족 허용 상태와 우측 난이도 숨김 상태를 `localStorage`에 자동 저장하도록 추가했습니다.
- 페이지를 다시 열거나 다른 창을 갔다 와도 후보 숨김/난이도 숨김 상태가 유지되도록 로드 시 복원합니다.
- `원래대로`는 로컬 작업 상태까지 지워 DB 기준 파티 구성으로 초기화되도록 했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `party_generation.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - index 파티 미연동 레이드 강조

### 변경 내용
- `index.html` 주간/월간 숙제의 레이드 숙제 중 파티에 배치되지 않은 항목을 강하게 표시하도록 수정했습니다.
- 파티연동이 없는 레이드 행에 붉은 강조선, 경고 배경, `⚠ 파티연동 없음` 배지를 추가했습니다.
- 임시/임시해제/파티연동 상태는 기존 표시를 유지하고, 순수 미연동 레이드에만 새 강조 스타일을 적용했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. `index.html` CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - index 일회용 숙제 체크리스트

### 변경 내용
- `index.html`의 캐릭터 숙제, 주간/월간 숙제, 계정 숙제 카드 우측에 `일회용 숙제` 패널을 추가했습니다.
- 캐릭터 카드의 일회용 항목은 일일/주간 화면에서 같은 캐릭터 기준으로 공유되고, 계정 숙제는 계정 기준으로 따로 저장됩니다.
- 항목 추가, 완료 체크 후 즉시 숨김, 수동 삭제 기능을 구현했습니다.
- 완료된 일회용 항목은 대한민국 기준 오전 6시 일일 초기화 경계가 지난 뒤 로드 시 `one_time_tasks`에서 삭제되도록 했습니다.
- `one_time_tasks` 테이블이 아직 Supabase에 없을 때는 기존 화면이 깨지지 않고 SQL 적용 안내만 표시되도록 처리했습니다.
- `schema.sql`과 `DB_MIGRATION_LOG.md`에 `one_time_tasks` 테이블, RLS 비활성화, owner/completed 인덱스를 반영했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 작업안 DB 자동 저장 및 패널 개선

### 변경 내용
- `party_generation.html`의 좌측 캐릭터별 레이드 후보 체크 상태와 우측 난이도 숨김 상태를 `party_generation_drafts` DB 작업안에 자동 저장하도록 변경했습니다.
- 기존 localStorage 작업안이 있고 DB 작업안이 없으면 한 번 로드한 뒤 DB 작업안으로 승격하도록 했습니다.
- 좌측 패널 상단에 `배치 완료 숙제 숨기기` 토글을 추가하고, 이 상태도 DB 작업안에 저장하도록 했습니다.
- 우측 패널에 난이도 접기/펼치기와 파티 접기/펼치기를 추가하고, 접힘 상태도 DB 작업안에 저장하도록 했습니다.
- 좌측 캐릭터 카드에 캐릭터 아이콘을 표시하고, 레이드 후보 카드에 `raid_group_settings.icon_url` 기반 레이드 아이콘을 표시하도록 했습니다.
- 좌측 레이드 후보 chip을 더 큰 카드형 UI로 바꿔 남은 레이드/난이도/완료/숨김/레벨부족 상태가 더 잘 보이게 했습니다.
- 파티 배치, 슬롯 해제, 파티명/인원 변경, 파티 추가/삭제도 DB 작업안에 debounce 자동 저장되도록 했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-24 - party_generation 적용 숙제 동기화 및 레이드 목록 숨김

### 변경 내용
- `party_generation.html` 적용 시 현재 DB의 `raid_tasks`를 다시 조회해 파티 배치/후보 레이드 숙제를 확실히 보강하도록 수정했습니다.
- 기존에 이름/난이도만 같고 `preset_id`가 비어 있던 레이드 숙제는 새로 중복 생성하지 않고 해당 `raid_presets.id`에 연결되도록 했습니다.
- 레이드 숙제 보강 실패를 `console.warn`으로 삼키지 않고 적용 실패로 표시해 누락 원인을 즉시 확인할 수 있게 했습니다.
- `raid.html` 파티 구성의 레이드 목록에 레이드 그룹/난이도 숨김 버튼과 `숨김 보기` 토글을 추가했습니다.
- 숨김 상태 저장용 `raid_presets.hidden`, `raid_group_settings.hidden` 컬럼을 `schema.sql`과 `DB_MIGRATION_LOG.md`에 추가했습니다.
- `index.html`, `raid.html`, `overview.html`, `parties.html`, `party_generation.html`, `core.html` 상단 네비게이션 순서를 `숙제 → 레이드 → 레이드 현황 → 파티 현황 → 파티 생성 → 코어 현황`으로 통일했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-25 - 일회용 숙제 상단 탭 이동 및 파티 생성 버튼 위치 조정

### 변경 내용
- `index.html`의 최상단 모드 탭에 `일회용 숙제` 탭을 추가했습니다.
- 기존 캐릭터 숙제, 주간/월간 숙제, 계정 숙제 카드 우측에 붙어 있던 일회용 숙제 패널을 제거했습니다.
- `일회용 숙제` 탭에서는 선택 계정 기준으로 캐릭터별 일회용 숙제와 계정별 일회용 숙제를 한 화면에서 추가/완료/삭제할 수 있게 했습니다.
- `party_generation.html`의 `배치 완료 숙제 숨기기` 버튼을 좌측 후보 탭 줄에서 제거하고, `계정 / 캐릭터 후보` 패널 헤더 우측으로 이동했습니다.
- 배치 완료 숨김 상태에 따라 버튼 문구를 `배치 완료 숙제 숨기기` / `배치 완료 숙제 표시`로 바꾸도록 했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-25 - 전체 기능 보강 아이디어 반영

### 변경 내용
- `index.html` 숙제 탭에 오늘/이번주 요약바와 휴게 게이지 예측 요약을 추가했습니다.
- `index.html` 상단 도구 영역에 `무결성 검사` 버튼을 추가하고, 고아 숙제/계정/캐릭터/파티연동 누락 등 주요 데이터 연결 문제를 모달에서 점검하도록 했습니다.
- `core.html`에 캐릭터별 코어 메모 영역을 추가하고 `character_cores.cores.__memo`에 저장하도록 했습니다.
- `raid.html`의 `디스코드 전송` 버튼을 즉시 발송이 아니라 Edge Function 기반 미리보기 후 전송 흐름으로 변경했습니다.
- `supabase/functions/send-raid-discord`에 `previewOnly` 옵션을 추가해 실제 발송과 같은 파싱 로직으로 미리보기 내용을 반환하도록 했습니다.
- `overview.html`에 `미완료 중심` 보기와 임시상태 필터를 추가하고, 완료 레이드 행의 하이라이트를 강화했습니다.
- `parties.html`에 캐릭터 검색, 임시상태 필터, 파티 매트릭스 토글 뷰를 추가했습니다.
- `index.html`, `raid.html`, `overview.html`, `party_generation.html`, `parties.html`, `core.html` 상단 네비게이션 순서를 `숙제 → 레이드 → 레이드 현황 → 파티 생성 → 파티 현황 → 코어 현황`으로 통일했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-25 - party_generation 적용 시 raid_tasks short_name 오류 수정

### 변경 내용
- `party_generation.html`에서 적용 시 `raid_tasks`에 존재하지 않을 수 있는 `short_name` 컬럼을 PATCH payload에 포함하지 않도록 수정했습니다.
- 난이도 줄임말은 기존처럼 `raid_presets.short_name` 기준으로만 관리하고, 캐릭터별 레이드 숙제 동기화는 `name`, `difficulty`, 골드, 입장 레벨, 정렬, `preset_id`만 사용하도록 정리했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-26 - index 커스텀 노트 표시 위치 변경

### 변경 내용
- `index.html`에서 캐릭터 정보의 `커스텀 노트 표시`가 켜진 경우 노트 블록이 `주간/월간 숙제` 탭이 아니라 `캐릭터 숙제` 탭의 일일 숙제 아래에 표시되도록 변경했습니다.
- 주간/월간 숙제 탭에서는 커스텀 노트 블록을 제거하고, 도움말 문구도 현재 표시 항목에 맞게 수정했습니다.
- 커스텀 노트 접기/펼치기, 추가/보기/수정/삭제, 드래그 정렬 로직은 기존 `custom_popups` 흐름을 그대로 유지했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-26 - index 커스텀 노트 링크 새 탭 열기

### 변경 내용
- `index.html` 커스텀 노트 본문 렌더링에서 `http://`, `https://`, `www.` 형태의 URL을 자동 링크로 변환하도록 추가했습니다.
- 링크 클릭 시 `target="_blank"`로 새 탭에서 열리고, `rel="noopener noreferrer"`를 붙여 외부 페이지 접근을 안전하게 처리했습니다.
- 텍스트 블록뿐 아니라 표 헤더/셀 안의 URL도 같은 방식으로 링크 처리되도록 했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-28 - index 주간 누적 / 일일 제한 숙제 타입 추가

### 변경 내용
- `index.html` 숙제 생성/수정 모달에 `주간 누적 / 일일 제한` 타입을 추가했습니다.
- 새 타입은 `count_current/count_max`를 주간 총 누적으로 사용하고, `count_daily_current/count_daily_limit/count_daily_last_reset_at`으로 하루 제한을 따로 관리합니다.
- 카드에는 `총 n/N`, `오늘 d/D`가 표시되며 `+`는 하루 제한과 주간 목표를 넘지 못하도록 막고, `-`는 주간 누적을 되돌릴 수 있게 했습니다.
- 해당 타입 선택 중에는 초기화 주기를 주간으로 고정해 UI와 저장값이 엇갈리지 않도록 했습니다.
- 매일 오전 6시 기준으로 오늘 카운트가 초기화되고, 주간 초기화 기준을 넘은 완료 상태는 기존 흐름처럼 정리됩니다.
- 복제 시 새 타입의 주간/일일 진행도는 0으로 시작하도록 반영했습니다.
- `schema.sql`과 `DB_MIGRATION_LOG.md`에 `tasks`, `expedition_tasks`의 일일 제한 카운트 컬럼을 추가했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `index.html` 내부 `<script>` 추출 후 `node --check` 문법 검사 통과.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-07-10 - party_generation 레이드 숙제 동기화 정리 및 골드X 배지 제거

### 변경 내용
- `party_generation.html` 적용 시 캐릭터별 최종 레이드 목록을 `좌측 체크 후보 + 우측 파티 배치` 기준으로 다시 계산하도록 수정했습니다.
- 같은 레이드 그룹에서 난이도만 바뀐 경우 기존 `raid_tasks` 행을 새 preset/difficulty로 업데이트하고, 남은 이전 난이도 행은 삭제하도록 했습니다.
- 최종 목록에 없는 기존 관리 대상 레이드 숙제는 삭제해 `index.html`, `overview.html`에 W/X/Y/Z가 누적 표시되는 문제를 막았습니다.
- 현재 캐릭터 필터에서 표시 중인 캐릭터와 실제 파티 슬롯에 들어간 캐릭터만 동기화 대상으로 삼아, 숨겨 둔 캐릭터의 레이드 목록을 불필요하게 건드리지 않도록 했습니다.
- `overview.html`과 `raid.html` 공유 레이드 현황에서 골드를 받지 않는 레이드에 표시되던 `골드X` 배지를 제거했습니다. `더보기X`, `파티X`, 임시 상태 배지는 유지했습니다.

### 검증
- `party_generation.html`, `overview.html`, `raid.html` 내부 `<script>` 추출 후 `node --check` 문법 검사 통과.
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `골드X`, `골드체크 제외` 문자열이 남아있지 않음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.

## 2026-06-28 - index 주간 누적 숙제 UI 및 진행도 수정 보강

### 변경 내용
- `index.html`의 `주간 누적 / 일일 제한` 숙제 카드 표시를 단순 숫자 배지에서 `이번 주`, `오늘` 진행바 형태로 변경해 현재 상태를 더 직관적으로 보이게 했습니다.
- 중복으로 보이던 `주간 n/N`, `오늘 d/D` 메타는 줄이고, 카드 하단 메타에는 초기화 주기와 하루 최대 횟수만 남겼습니다.
- 숙제 수정 모달에 `현재 주간 완료 횟수`, `오늘 완료 횟수` 입력칸을 추가했습니다.
- 수정 저장 시 기존처럼 진행도가 0으로 초기화되지 않고, 입력한 주간/오늘 진행도가 `count_current`, `count_daily_current`에 저장되도록 수정했습니다.
- 주간 목표/일일 제한/현재 진행도 입력값이 서로 모순되지 않도록 모달 입력 중 자동 보정하는 로직을 추가했습니다.

### 검증
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음 확인.
- 6개 HTML의 CSS var 정의 누락 없음 확인.
- `index.html` 내부 `<script>` 추출 후 `node --check` 문법 검사 통과.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- `node tools/check-project.js`는 AGENTS.md 지침대로 실행하지 않았습니다.
## 2026-08-05 - 파티 생성/레이드 8인 4+4 배치 및 필터·캐릭터 편집 개선

### 변경 내용
- `party_generation.html`의 8인 파티 슬롯을 1~4번 왼쪽, 5~8번 오른쪽의 4+4 배치로 변경하고 8인 파티 카드가 충분한 가로 폭을 사용하도록 조정했습니다.
- 상단 계정/캐릭터 필터와 우측 미배치 후보 계정 목록에 내부 세로 스크롤을 추가했습니다.
- `숨김 계정 보기`와 선택한 캐릭터 이름표 상태를 `party_generation_drafts.data`에 저장하고 페이지 재진입 시 DB에서 복원하도록 변경했습니다. 이 설정은 파티 생성 페이지에만 적용되며 별도 스키마 변경은 없습니다.
- 좌측 캐릭터 카드에 레이드 후보 수정과 별개의 `정보 수정` 버튼을 추가했습니다. 이름, 줄임말, 직업, 아이템 레벨, 전투력, 아이콘, 아제나 축복 및 섹션 표시 설정을 `characters` 테이블에 저장합니다.
- `raid.html`의 파티 구성 슬롯, 주간 일정 카드, 일정 선택 미리보기, 미배치 선택 파티 정보에서 8인 멤버를 동일한 4+4 순서로 표시하도록 변경했습니다.

### 검증
- `party_generation.html`, `raid.html` 내부 스크립트 문법 검사 통과.
- 6개 HTML의 `</html>` 뒤 코드 없음 확인.
- 6개 HTML의 CSS 변수 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.

## 2026-08-05 - 월간 숙제 초기화 기준 변경

### 변경 내용
- `index.html`의 월간 숙제 초기화 기준을 매월 1일 06:00 KST에서 매월 첫째 주 수요일 06:00 KST로 변경했습니다.
- 해당 월 1일의 요일을 기준으로 첫 수요일을 계산하는 헬퍼를 추가하고, 현재 경계와 이전 월 경계 계산에 모두 적용했습니다.
- 완료 상태, 카운트, 휴식 게이지 누적 및 화면 초기화 주기 문구가 새 기준을 사용하도록 맞췄습니다.
- `send-homework-discord` Edge Function의 월간 완료/활성화 판정도 같은 기준으로 변경했습니다.
- `FEATURE_SPEC.md`와 `TEST_SCENARIO.md`의 월간 기준을 갱신했습니다.

### 검증
- 첫 수요일이 1일, 5일, 7일인 달과 연말 월 넘김 경계 계산 테스트 통과.
- 첫째 주 수요일 05:59:59/06:00:00 KST 전후 경계 테스트 통과.
- `index.html` 내부 스크립트 문법 검사 통과.
- 6개 HTML의 `</html>` 뒤 코드 없음 및 CSS 변수 정의 누락 없음 확인.
- `git diff --check` 통과. CRLF 변환 경고만 확인.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.
## 2026-08-12 - 레이드 난이도 골드 동기화 및 overview 완료 체크 수정

### 변경 내용
- `raid.html`에서 난이도의 클리어 골드, 귀속 골드, 더보기 골드, 입장 레벨, 난이도를 수정하면 동일 `preset_id`의 `raid_tasks`에도 함께 반영되도록 동기화했습니다.
- 이번 주 임시해제로 `preset_id`가 잠시 비어 있는 숙제도 override의 `taskId/task_id`, `partyId/party_id` 기록을 따라 메타데이터를 갱신합니다.
- `index.html` 레이드 카드는 연결된 `raid_presets`의 최신 난이도, 입장 레벨, 골드 값을 우선 표시하도록 변경해 기존 스냅샷이 오래된 경우도 바로 보정합니다.
- `overview.html`도 프리셋 전체 메타데이터를 로드해 레이드 숙제의 최신 골드 값을 사용하도록 변경했습니다.
- `overview.html` 완료 판정에서 화면 표시용 KST 주차 날짜를 실제 UTC 시각처럼 비교하던 문제를 수정했습니다. 완료/초기화 경계는 수요일 06:00 KST에 해당하는 UTC 시각을 별도로 사용합니다.
- 완료 토글은 중복 클릭을 막고, DB 갱신 행이 없거나 저장이 실패하면 메모리 상태와 화면을 이전 값으로 되돌리도록 보강했습니다.
- 후속 점검에서 완료 토글의 `UPDATE ... SELECT` 응답이 비어 있으면 성공한 변경도 실패로 오인해 즉시 롤백될 수 있던 경로를 제거했습니다. 레이드 행 클릭은 브라우저 전역 `event`에 의존하지 않고, `raid_tasks` UPDATE 자체의 오류만 저장 실패로 처리합니다.

### 검증
- `index.html`, `raid.html`, `overview.html` 내부 스크립트 문법 검사 통과.
- 수요일 05:59:59/06:00:00 KST 및 당일 오후 경계 계산 테스트 통과.
- 6개 HTML의 `</html>` 뒤 코드 없음 및 CSS 변수 정의 누락 없음 확인.
- `git diff --check` 통과 여부 확인.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.

## 2026-08-13 - 숙제 일시중지 및 주요 화면 사용성 개선

### 변경 내용
- `index.html`의 캐릭터/계정 숙제에 `일시중지 모드`와 `일시중지 관리`를 추가했습니다. 중지한 숙제와 그 하위 숙제는 화면, 완료 집계, 초기화, 휴식 게이지 처리에서 제외되며 별도 관리 창에서 다시 활성화할 수 있습니다.
- 다시 활성화할 때 중지 기간의 초기화와 휴식 게이지를 소급 적용하지 않도록 완료·휴식 처리 시각을 현재 주기로 정규화했습니다.
- 캐릭터 업데이트 버튼을 캐릭터, 주간/월간, 계정, 일회용 탭에서 항상 표시하고 상단 요약 바를 제거했습니다.
- 캐릭터명/직업명이 긴 카드 헤더의 말줄임 처리를 보강하고 재화 최종 수정 날짜와 하위 숙제 합계 문구를 제거했습니다.
- 임시해제 레이드를 파티연동 없음과 같은 강한 경고 스타일로 표시했습니다.
- 일회용 숙제를 독립 카드 UI로 정리하고 캐릭터별 숨김/다시 보기 기능을 추가했습니다.
- `raid.html` 일정 카드에 즉시 삭제 버튼을 추가하고, 멤버 슬롯의 `×`/빈 슬롯의 `+`로 임시 멤버 제거·추가 창을 바로 열 수 있게 했습니다.
- `raid.html`의 파티 구성과 주간 일정에서 8인 멤버를 1파티 4명 + 2파티 4명으로 표시했습니다.
- `overview.html`의 캐릭터 필터를 진입 시 기본 접힘으로 고정하고 파티X/임시해제 레이드 행 전체를 경고색으로 강조했습니다.
- `party_generation.html`의 캐릭터 필터를 진입 시 기본 접힘으로 고정하고, 모든 난이도가 숨겨진 레이드 탭도 유지하면서 즉시 복원할 수 있게 했습니다. 상단 작업 버튼도 캐릭터 업데이트부터 적용까지 작업 흐름 순서로 재배치했습니다.
- `schema.sql`, `DB_MIGRATION_LOG.md`, `FEATURE_SPEC.md`, `TEST_SCENARIO.md`와 `send-homework-discord`의 일시중지 제외 로직을 함께 갱신했습니다.

### DB/배포 확인
- 라이브 Supabase REST에서 `tasks.is_paused`, `expedition_tasks.is_paused`를 조회했을 때 두 컬럼 모두 존재하지 않는다는 400 응답을 확인했습니다.
- 따라서 Supabase SQL Editor에서 `DB_MIGRATION_LOG.md`의 2026-08-13 SQL을 적용해야 일시중지 저장이 동작합니다.
- `send-homework-discord` Edge Function도 최신 소스로 재배포해야 중지 숙제가 Discord 미완료 목록에서 제외됩니다.

### 검증
- 로컬 서버와 라이브 Supabase 데이터로 6개 화면을 브라우저 확인했습니다. 요청 UI, 8인 4+4 배치, 직접 일정/멤버 제어, 기본 필터 접힘 및 경고 강조를 확인했고 콘솔 오류는 없었습니다.
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음과 CSS 변수 정의 누락 없음을 확인했습니다.
- `git diff --check`를 통과했습니다. 줄바꿈 변환 경고만 확인했습니다.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.

### 후속 코드 검토
- 구현 완료 후 전체 저장소를 읽기 전용으로 검토했습니다. RLS 비활성화, 공유 뷰어의 자동 DB 쓰기, 주간 임시 상태 복구 시점, 다단계 DB 작업의 원자성, `parties.html` 일정 요일 계산, Edge Function 호출 인증, 일회용 숙제 orphan, 검사 스크립트 범위와 백업 파일 관리 문제를 발견했으며 코드는 추가 수정하지 않았습니다.

## 2026-08-13 - 데이터 무결성, 공유 링크 수명 및 문서 정리

### 변경 내용
- `raid.html` 공유 뷰어에서는 `autoResetNonFixed()`를 호출하지 않도록 가드해, 링크 진입만으로 지난 주 임시 상태 복원이나 오래된 일정 삭제가 실행되지 않게 했습니다.
- `parties.html`은 현재 주차의 `raid_schedule_overrides.schedule_overrides.day_of_week`을 우선 적용하고 같은 요일을 `Set`으로 중복 제거합니다. 지난 주 비고정 일정도 현재 파티 요일에서 제외합니다.
- 숙제 일시중지/재활성화와 상위·하위 완료 갱신을 `apply_task_pause_atomic` RPC 한 요청으로 저장하도록 변경했습니다. RPC 미적용 시 기존 순차 저장으로 fallback하지 않고 로컬 상태를 되돌립니다.
- 레이드 override 원본 복원 및 일정 삭제를 `restore_raid_schedule_override_atomic`, `delete_raid_schedule_atomic` RPC로 옮겨 `raid_tasks` 복원과 override/일정 변경이 같은 DB 트랜잭션에서 처리되도록 했습니다.
- `one_time_tasks.owner_id`의 polymorphic 관계는 계정/캐릭터 삭제 트리거로 정리하고, 마이그레이션 적용 시 기존 orphan 행도 삭제하도록 했습니다.
- 공유 링크에 `expires_at`, `revoked_at`을 추가했습니다. UI에서 7/30/90일을 선택할 수 있고 현재 링크를 즉시 철회할 수 있으며, 마지막 생성 링크는 새로고침 뒤에도 철회할 수 있도록 localStorage에 토큰/만료 메타만 보관합니다.
- 새 공유 링크는 수명 관리 SQL과 최신 `create-share-link` 응답이 확인될 때만 생성합니다. 만료 없는 긴 링크 fallback은 제거하고, `resolve-share`는 만료/철회 링크를 HTTP 410으로 거절합니다.
- 실행형 SQL `supabase/migrations/20260813_integrity_and_share_links.sql`을 추가하고 최신 `schema.sql`과 같은 정의를 유지했습니다.
- `tools/check-project.js` 검사 대상에 `party_generation.html`을 추가하고 `</html>` 자체가 없는 파일도 실패 처리하도록 수정했습니다.
- 배포 루트의 `index_old.html`, `core_old.html`, `raid_old.html`, `overview_old.html`, `parties_old.html`을 제거했습니다.
- README, ARCHITECTURE, 작업 지침, HANDOFF, 기능/테스트/DB 문서를 현재 6개 화면과 최신 검증 기준으로 정리했습니다.

### Supabase 적용 필요
1. SQL Editor에서 `supabase/migrations/20260813_integrity_and_share_links.sql` 전체 실행.
2. Edge Function `create-share-link`, `resolve-share` 재배포.
3. 이전 일시중지 작업이 미배포 상태라면 `send-homework-discord`도 재배포.

### 검증
- 라이브 데이터를 사용하는 로컬 정적 서버에서 6개 HTML의 제목과 본문 렌더링을 확인했습니다.
- `parties.html` 최신 코드에서 한 파티의 같은 요일 중복이 제거되고 현재 주차 override 요일이 표시되는 것을 확인했습니다.
- 공유 뷰어 진입이 정상이며 편집자 전용 자동 정리 호출은 소스 가드로 차단됨을 확인했습니다.
- 라이브 DB에 새 공유 링크 컬럼이 아직 없을 때 생성 버튼이 링크를 만들지 않고 SQL 적용 안내를 표시하는 것을 확인했습니다.
- 검증 중 구버전 Edge Function으로 생성된 테스트 공유 링크 1건은 REST DELETE 204로 즉시 정리했습니다.
- 6개 HTML의 `</html>` 뒤 잔여 코드 없음과 CSS 변수 정의 누락 없음을 확인했습니다.
- `git diff --check` 통과. CRLF 변환 경고만 확인했습니다.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.

## 2026-08-13 - 비권한 전체 무결성 후속 수정

### 변경 내용
- 숙제 복제 전체를 `clone_task_tree_atomic`으로 옮겼습니다. 임의 깊이 하위 숙제의 부모 관계를 보존하고, 이미 같은 복제 그룹이 있는 대상은 중복 생성하지 않습니다.
- 하위 숙제 완료/카운트/휴식 게이지 변경과 상위 숙제 자동 완료를 `apply_task_pause_atomic` 한 트랜잭션으로 저장합니다.
- 레이드 그룹/난이도/파티/일정/멤버/정렬/파티 생성 적용의 다단계 저장을 원자적 RPC로 통합하고, 실패 시 부분 저장 경로를 제거했습니다.
- 임시 멤버 및 임시 파티가 참조하는 `raid_tasks`를 주차별 활성 참조 수로 보호합니다. 지난 주 기록은 3주 유지하지만 전역 프리셋 연결은 새 주에 즉시 복원합니다.
- 임시해제 캐릭터를 다른 파티에 임시 추가했다가 제거하거나 임시 파티에서 정규 파티로 이동할 때 원래 숙제 연결이 손상되던 전이 경로를 보정했습니다.
- index/overview/parties/party_generation이 편집자로 열릴 때 공통 롤오버 RPC를 호출하며, 공유 뷰어는 어떤 자동 정리/DB 마이그레이션도 실행하지 않습니다.
- 여섯 화면의 대량 조회를 페이지네이션하고 `id` 보조 정렬을 추가했습니다. 일정 팝업도 현재 주차 override 요일과 중복 제거 규칙을 사용합니다.
- 완료 판정의 06:00 KST 경계를 `[시작, 다음 시작)`으로 통일하고 Discord 숙제 집계에도 같은 판정을 적용했습니다.
- 실행 순서가 명확한 후속 SQL `supabase/migrations/20260813_raid_integrity_followup.sql`을 추가하고 스키마/기능/테스트/인수인계 문서를 갱신했습니다.

### 검증
- 6개 HTML의 모든 인라인 JavaScript를 별도 파서로 검사해 문법 오류가 없음을 확인했습니다.
- 후속 마이그레이션의 24개 함수가 `schema.sql`의 같은 함수 정의와 일치함을 확인했습니다.
- 사용자 지침에 따라 `node tools/check-project.js`는 실행하지 않았습니다.
- 실제 Supabase에는 두 마이그레이션 적용 후 트랜잭션/주차 롤오버를 수동 확인해야 합니다.

## 2026-08-13 - 비권한 전체 무결성 수정 최종 검증

### 검증 결과
- 번들 Node 실행 파일로 6개 HTML의 모든 인라인 JavaScript를 각각 파싱했고 문법 오류가 없음을 확인했습니다. 금지된 `node tools/check-project.js`는 실행하지 않았습니다.
- 6개 HTML 모두 `</html>` 뒤 코드가 없고, 사용한 CSS 변수의 정의 누락과 정적 ID 중복이 없음을 확인했습니다.
- 후속 마이그레이션의 24개 함수가 `schema.sql`의 동명 함수와 모두 일치함을 확인했습니다.
- `git diff --check`가 저장소의 CRLF 줄바꿈을 허용한 검사 설정에서 통과했습니다.
- 로컬 서버에서 `index.html`, `raid.html`, `overview.html`, `party_generation.html`, `parties.html`, `core.html`을 라이브 Supabase 데이터로 열어 정상 렌더링과 데스크톱 가로 넘침 부재를 확인했습니다.
- `raid.html`의 8인 파티 4+4 배치와 즉시 일정/멤버 제어, `party_generation.html`의 좌우 독립 스크롤과 8인 파티 4+4 배치를 화면에서 확인했습니다.
- 브라우저 콘솔에 JavaScript 오류는 없었습니다. 라이브 DB에는 최신 마이그레이션이 아직 없어 `[raid-rollover]`와 `raid_group_settings.sort_order does not exist` 경고가 남았으며, 두 SQL 적용 뒤 RPC 실동작 재검증이 필요합니다.

## 2026-08-13 - 하위 숙제 진행도 및 레이드 편의 기능 보정

### 변경 내용
- `index.html` 부모 숙제 행 우측에 `하위 숙제 2/6` 형식의 진행도를 한 번만 복원했습니다. 하위 목록 아래쪽의 중복 진행도는 만들지 않았습니다.
- `raid.html` 일정 삭제에서 확인창을 제거했습니다. 연속 클릭에 따른 중복 RPC만 `scheduleDeleteBusy`로 차단하고 바로 삭제합니다.
- `party_generation.html` 선택 레이드에 숨긴 난이도가 하나라도 있으면 `숨김 난이도` 복구 줄을 표시합니다. 일부만 숨긴 경우에도 난이도별 복구와 전체 복구가 가능합니다.
- 파티 생성 우상단 버튼을 불러오기/복원/초기화, 저장/검증/적용 흐름이 이어지도록 재배열했습니다.
- 캐릭터 딜러/서포터 역할 기능은 요청대로 코드에 반영하지 않고 별도 UI 시안만 제작했습니다.

### 검증
- `index.html`, `raid.html`, `party_generation.html` 인라인 JavaScript 문법 검사를 통과했습니다.
- 실제 파티 생성 데이터에서 지평의 성당 `1단계`, 세르카 `노말`, 종막 `노말`처럼 일부만 숨긴 난이도의 개별 복구 버튼이 노출되는 것을 확인했습니다.
- `git diff --check`를 통과했습니다.

## 2026-08-18 - 하위 숙제 상위 완료 경쟁 상태 수정

### 변경 내용
- 하위 숙제를 빠르게 연속 완료할 때 각 요청이 보유한 오래된 상위 완료값이 역순으로 저장될 수 있던 원인을 확인했습니다.
- `index.html`에서 하위 상태 변경 직후와 RPC 성공/실패 후 현재 메모리 상태를 기준으로 조상 완료 상태를 재계산합니다. 중첩 하위 숙제도 루트까지 전파됩니다.
- `apply_task_pause_atomic`이 입력 변경을 적용한 후 관련 부모 행을 UUID 순서로 잠그고, 활성 하위 행의 실제 DB 완료 상태를 기준으로 조상을 아래에서 위로 다시 계산하도록 `schema.sql`을 갱신했습니다.
- 실행형 마이그레이션 `supabase/migrations/20260818_parent_task_completion_consistency.sql`을 추가했습니다.

### 검증
- `schema.sql`과 새 마이그레이션의 `apply_task_pause_atomic` 정의가 동일함을 확인했습니다.
- 6개 HTML 인라인 JavaScript, CSS 변수, `</html>` 후행 코드 및 `git diff --check`를 별도 검사합니다.

## 2026-10-01 - 일시중지 관리 개선 및 같은 숙제 함께 수정

### 변경 내용
- 일시중지 관리에 숙제/캐릭터/계정 검색, 계정·주기·대상 필터, 계정/캐릭터별 그룹을 추가했습니다. 헤더와 필터는 고정하고 목록만 스크롤합니다.
- 직접 중지한 항목과 상위 때문에 중지된 하위를 구분하며, `상위 보기`로 해당 상위를 찾고 `재개`할 수 있습니다. 목록에서 수정 창도 바로 열립니다.
- 숙제 수정 창에 `같은 숙제 함께 수정`을 추가했습니다. 동일 테이블의 같은 `clone_group_id`만 조회하고 숨김 계정 포함 전체/계정/개별 대상을 선택합니다. 현재 숙제는 선택을 유지합니다.
- 공통 설정만 일괄 변경하고 현재 횟수/휴식/완료/중지 상태와 하위 설정은 유지합니다. 그룹 없는 항목 및 이름만 같은 항목을 자동으로 연결하지 않습니다.
- 전용 원자적 RPC와 `20261001_task_group_settings.sql`을 추가했습니다. 테스트 모드에서는 RPC를 호출하지 않습니다.
- 중첩 모달의 표시 순서와 Enter 저장 대상을 최상단 모달 기준으로 보정했습니다. 일요일 초기화 표시가 수요일로 표시되는 `0` 기본값 처리도 수정했습니다.

### 검증
- 6개 HTML 인라인 JavaScript 파싱, CSS 변수 정의, `</html>` 이후 잔여 코드 검사를 통과했습니다. 금지된 `node tools/check-project.js`는 실행하지 않았습니다.
- 격리된 Playwright 테스트에서 검색/주기/계정 필터, 상위 재개, 직접 중지 유지, 수정 모달 겹침, 그룹/선택 대상 제한, 숨김 계정, 테스트 모드, 실패 후 재시도, 응답 도중 변경된 진행도 보존을 확인했습니다.
- 데스크톱 1280px 및 모바일 390px 스크린샷으로 두 관리 창의 표시와 모달 가로 넘침 부재를 확인했습니다.
- 로컬 PostgreSQL(PGlite)에서 두 숙제 테이블의 실제 SQL 실행, 진행도 보존, 잘못된 그룹/삭제 대상/허용되지 않은 컬럼 거부, 강제 트리거 오류 시 전체 롤백을 확인했습니다.
- `schema.sql`과 신규 마이그레이션 함수가 동일합니다. 실제 Supabase SQL 적용은 별도로 필요합니다.

## 2026-10-01 - 같은 숙제 모아보기 및 코어/파티 현황 페이지 삭제

### 변경 내용
- `index.html` 관리 메뉴에 `같은 숙제 모아보기`를 추가했습니다. 같은 테이블의 동일 `clone_group_id`만 묶고, 숨김 계정을 포함한 계정/캐릭터별 소유 목록과 중지 상태를 표시합니다.
- 검색, 캐릭터/계정 필터, 복제 그룹/개별 숙제 포함/개별 숙제만 선택, 모두 펼치기/접기를 지원합니다. 검색은 해당 그룹의 전체 구성원을 유지하며, 개별 수정 후 목록과 펼침 상태가 갱신됩니다.
- 공통 설정이 서로 다르면 `설정 다름`으로 표시합니다. 완료 기록, 현재 횟수, 휴식 게이지와 일시중지는 설정 차이에서 제외합니다.
- 사용자 요청으로 `core.html`과 `parties.html`을 삭제하고 남은 4개 HTML의 모든 상단 링크를 제거했습니다. 파티 딥링크와 레이드의 파티 구성/주간 일정 기능은 유지합니다.
- 현재 페이지 목록/검증 대상/문서/검증 도구를 4개 HTML 기준으로 갱신하고 과거 시나리오는 종료된 기록임을 표시했습니다. 기존 DB 테이블과 데이터는 삭제하지 않았습니다.

### 검증
- 격리된 Playwright에서 같은 이름의 다른 그룹 분리, 서로 다른 테이블의 같은 그룹 ID 분리, 숨김 계정, 검색/필터/개별 숙제, 설정 차이, 펼침 상태, 목록에서 함께 수정 후 갱신을 확인했습니다.
- 1280px 데스크톱 및 390px 모바일 스크린샷에서 목록과 고정 필터/하단 버튼, 모달 가로 넘침 부재를 확인했습니다.
- 이전 일시중지 관리와 그룹 저장의 실패/재시도/진행도 보존 회귀 테스트도 통과했습니다.
- 4개 HTML의 인라인 JavaScript 문법, CSS 변수, `</html>` 이후 코드, 동일 메뉴 순서와 삭제 페이지 참조 부재, `git diff --check`를 확인했습니다. 금지된 `node tools/check-project.js`는 실행하지 않았습니다.
- 이번 조회 화면과 페이지 삭제에는 추가 SQL이나 Edge Function 배포가 필요하지 않습니다. 앞선 그룹 저장 기능의 SQL 적용 요구는 그대로입니다.

## 2026-10-01 - 같은 숙제 모아보기 묶음 전체 수정

### 변경 내용
- 복제 그룹 헤더에 `전체 수정`을 추가했습니다. 버튼 클릭은 묶음 펼침 상태에 영향을 주지 않고, 개별 수정 버튼도 유지합니다.
- 첫 항목을 기준으로 편집 창을 열고 기준 계정/캐릭터 및 대상 수를 표시합니다. `전체 N개 저장`은 별도 대상 선택 없이 저장 직전 DB에서 조회한 같은 테이블·복제 그룹 전체에 적용합니다.
- 기존 원자적 그룹 저장 RPC를 재사용하며, 숨김 계정도 포함합니다. 현재 횟수/휴식 입력 및 개별 진행 미리보기는 전체 편집에서 숨기고 완료/진행/중지/하위 설정은 그대로 유지합니다.
- 저장 중 버튼 비활성화와 중복 요청 차단, 실패 후 입력 유지 및 재시도를 지원합니다. 저장 응답이 뒤늦게 와도 새로 열린 편집 창을 닫지 않도록 편집 컨텍스트를 비교합니다.
- 숙제 편집 창의 모바일 입력칸 최소 너비와 긴 미리보기 문구로 발생하던 가로 넘침을 보정했습니다.

### 검증
- 격리된 Playwright에서 캐릭터/계정 전체 수정, 숨김 계정 포함, 테이블/그룹 경계, 개별 진행 보존, Enter 저장, 개별/신규 창 전환과 목록 갱신을 확인했습니다.
- 모의 DB로 최신 복제본 포함 재조회, 조회 실패/저장 실패/재시도, 중복 저장 차단, 응답 중 진행 변경 보존, 소스 삭제/그룹 변경 차단을 확인했습니다.
- 기존 일시중지 및 선택 대상 그룹 수정 회귀 테스트, 1280px/390px 화면 확인을 통과했습니다.
- 4개 HTML 인라인 JavaScript 문법, CSS 변수, `</html>` 이후 잔여 코드, 내비게이션 검사와 `git diff --check`를 통과했습니다. `node tools/check-project.js`는 실행하지 않았습니다.
- 운영 DB는 수정하지 않았습니다. 추가 SQL/Edge Function 배포는 없으며 기존 그룹 저장 SQL 적용 요구는 유지됩니다.

## 2026-10-08 - 숙제 추가/수정/삭제와 부모 인식 복제 개편

### 구현
- 숙제 설정 후 미저장 하위 트리를 구성하고, 캐릭터/계정 검색 및 체크로 대상만 선택해 추가합니다. 숨김 계정도 포함하며 검색 중 선택은 유지됩니다.
- 복제·삭제에 같은 검색/계정 선택 UI를 적용했습니다. 그룹 수정에서 원본 강제 선택을 없애고 검색과 선택 해제를 지원합니다.
- 모든 단계의 그룹 ID를 유지하는 부모 인식 복제로 전환했습니다. 부모가 없으면 조상부터 생성하고, 기존 루트가 있더라도 누락된 자손을 추가합니다. 같은 항목 재복제는 중복을 만들지 않습니다.
- 개별 수정은 설정과 명시적 진행 조정을 구분해 기존 휴식 처리/소모와 횟수를 보존합니다. 선택 삭제는 전체 자손과 부모 완료 재계산을 한 트랜잭션으로 수행합니다.
- 중첩 하위와 서로 다른 초기화 주기의 하위도 부모 아래에 표시합니다. 새 생성/복제 행의 소유자 버킷을 확실히 상태에 등록합니다.
- 원본 백업/하위 그룹 보정과 새 RPC를 포함한 마이그레이션 및 운영 안내를 추가했습니다. 부모가 확정되는 기존 독립 숙제는 구조 점검 창에서 선택 복구할 수 있습니다.

### 검증 및 적용 상태
- PGlite에서 캐릭터/계정 양쪽의 중첩 생성, 동일 요청 재시도, 구성 ID 중복 방지, 하위 단독/누락 부모 복제, 레거시 연결 복구, 진행 보존, 선택 수정/삭제, 마지막 자식 삭제, 다단계 완료, 실패 롤백, 마이그레이션 재실행을 검증했습니다.
- 격리 Playwright에서 구성 편집/검색/숨김 계정/선택 유지, 하위 렌더링, 반복 복제, 원본 제외 수정/삭제, 기존 부모 아래 추가, 실패 재시도와 1280/390px 화면을 검증했습니다.
- 기존 일시중지 및 그룹 전체 수정 회귀 테스트도 통과했습니다. 인라인 JS 파싱/CSS 변수/HTML 후행 코드 및 `git diff --check`를 확인했습니다.
- `node tools/check-project.js`는 실행하지 않았고, 운영 DB에 접속해 마이그레이션하거나 데이터를 변경하지 않았습니다. 새 SQL 적용 후 HTML을 배포해야 합니다.
- 원본 연결 흔적이 없거나 부모/그룹이 중복되는 과거 항목은 자동 추정하지 않습니다. 실제 데이터 확인에 따른 별도 선택 보정이 필요할 수 있습니다.

## 2026-10-21 - 상단 숙제 관리 정리 및 파티 생성의 기존 숙제 보존

### 변경
- 보기 옵션의 스위치를 모두 보이기 기준으로 통일하고 기존 localStorage 값은 변환 없이 해석을 반전하여 표시 상태를 보존했습니다.
- 작업 모드를 독립 라디오로 배치했습니다. 디스코드 전송/무결성 검사/새로고침 버튼은 요청대로 제거했습니다. 카드 접기는 보기 옵션으로 이동하고 구조 복구는 고급 관리에 유지했습니다.
- 상단 추가에 현재 탭 숙제 추가를 넣었습니다. 대상 검색·선택부터 시작해 기존 구성 편집기로 이어지며, 카드의 + 기본 대상과 일괄 추가 기능을 유지합니다. 일회용은 계정/캐릭터 선택 후 단일 배치 요청으로 저장하며 실패 재시도 시 같은 UUID를 재사용합니다.
- 휴식 바의 충전/항상 활성/예측 보조 문구를 제거하고 현재/최대 게이지는 유지했습니다. 모바일 내비게이션 가로 스크롤 및 메뉴 팝업 넘침을 보정했습니다.
- 파티 생성에서 전체 후보 목록을 권위 있는 삭제 목록으로 사용하던 경로를 제거했습니다. 명시적 후보 변경 그룹에 한해서만 제외/난이도 교체를 반영하고, 수정하지 않은 레이드의 진행·수령 상태를 보존합니다.
- 명시적 파티 삭제/초기화/난이도 숨김은 파티 구성만 제거합니다. 변경 없는 파티는 저장 RPC에서 제외해 임시 override 초기화를 방지합니다.
- 작업안의 변경 의도를 DB JSON에 저장하고 적용 후 새 DB ID 기준으로 저장안을 갱신합니다. 구 작업안에 없다는 이유만으로 새로 생성된 기존 파티를 삭제하지 않습니다.

### 검증
- 기존 tools/test-task-batch-ui.js 회귀 통과. 새 tools/test-toolbar-and-party-sync.js에서 네 유형의 상단 추가, 숨김 계정 선택, 카드 기본 대상, 스위치 방향, 모바일/데스크톱 표시와 파티 적용 시나리오 검증.
- 네 HTML 인라인 JS/CSS 변수/HTML 후행 코드와 git diff --check로 대체 검증. 금지된 check-project.js는 실행하지 않았습니다.
- 최초 샌드박스 Edge 실행은 종료되어, 승인된 격리 브라우저 실행으로 검증했습니다. 모든 외부 요청은 모킹했으며 실제 운영 DB는 변경하지 않았습니다.
- 추가 SQL은 없습니다. 기존 숙제 일괄 관리 RPC를 사용하므로 앞선 2026-10-08 SQL은 여전히 필요합니다.

## 2026-10-21 - 숨김 계정 작업 대상 제외 및 작업 모드 디자인

- 사용자 후속 요청에 따라 기존 숨김 계정 포함 정책을 변경했습니다. 로컬 숨김 계정과 DB hide_from_filters 계정 모두 숙제 추가/복제/삭제/구조 복구 선택에서 제외합니다. 같은 숙제 모아보기와 선택/전체 수정도 동일하며, 저장 직전에 대상 가시성을 재확인합니다. 숨김 계정 보기 옵션과 독립적입니다.
- 라디오 선택을 강조 배경/테두리/하단선과 넓은 클릭 영역으로 변경했습니다. 모바일은 작업 모드 5개를 한 줄에 배치하며 네이티브 라디오의 키보드 선택과 초점 표시를 유지합니다.
- 모킹 브라우저에서 네 가지 숙제 추가, 숨김 계정 선택 불가, 수정/복제/삭제 대상 제외, 전체 수정에서 숨김 데이터 보존 및 데스크톱/모바일 표시를 검증했습니다. 기존 숙제 관리 회귀와 4개 HTML 정적 검사도 통과했습니다.
- 추가 SQL 없음. 운영 DB 변경 및 금지된 check-project.js 실행 없음.

## 2026-10-21 - 생성 흐름 단축 및 적용 대상 선택 개선

- 사용자가 20261008 SQL을 실행하지 않았다고 확인했습니다. 필요한 기존 마이그레이션 5개 파일의 순서와 선행 적용/백업/실패 시 중단 기준을 안내하고 docs/task_batch_migration.md에 기록했습니다. SQL 오류를 우회하는 비원자적 저장은 추가하지 않았고 운영 DB도 변경하지 않았습니다.
- 상단 숙제 추가는 바로 설정 창으로 이동합니다. 계정/캐릭터 선택은 마지막 구성 창에만 남기고 기본값은 미선택입니다. 카드의 + 기본 대상 및 일회용의 단일 입력/대상 창은 유지합니다.
- 계정별 전체 선택/선택 개수와 반응형 캐릭터 선택 배열, 선택 배경 강조를 추가했습니다. 검색 영역과 명령을 분리하고 숨김 계정 제외·검색 중 선택 유지를 보존합니다.
- 수정과 하위 추가를 별도 작업 모드로 분리했습니다. 모바일은 6개 모드를 3열 2행으로 표시합니다.
- 격리 브라우저에서 새 생성 흐름, 미선택 저장 방지, 카드 기본값, 하위 추가 분리, 숨김 계정 제외 및 기존 일괄 관리 회귀를 검증했습니다. 로컬 PGlite에서 캐릭터/계정 SQL의 생성·복제·선택 수정/삭제·실패 롤백을 재검증했습니다.
- 네 HTML 인라인 JS/CSS 변수/후행 코드와 git diff --check 대체 검증 수행. check-project.js는 실행하지 않았습니다.

## 2026-10-21 - SQL 적용 후 숙제 생성 404 / UUID 함수 오류

- 사용자가 SQL 적용 후에도 실패한 요청의 내부 오류 `42883 / function uuid_generate_v4() does not exist`를 제공했습니다. RPC 인자/누락 문제가 아니라 고정 search_path에서 UUID 확장 함수를 찾지 못하는 경로입니다.
- 20261008 일괄 숙제 함수와 백필의 UUID 생성을 pg_catalog.gen_random_uuid()로 변경하고 schema.sql에 동기화했습니다. 기존 DB에는 두 헬퍼만 교체하는 20261021_task_uuid_search_path.sql을 추가했습니다. 사용자 운영 DB는 변경하지 않았습니다.
- index 오류 안내는 PGRST202(RPC 미발견), 42883(UUID 내부 함수), 기타 오류를 구분합니다. 로그는 code/message/details/hint를 문자열로 출력하고 안내 시간을 늘렸습니다. 기존 입력 및 재시도 요청 ID는 유지합니다. favicon은 기존 cube4.png를 지정했습니다.
- 이전 SQL 테스트의 public UUID 스텁이 오류를 가리던 문제를 수정했습니다. 확장 스키마에만 스텁을 둔 상태로 기존 헬퍼의 생성/복제 실패를 재현하고, 복구 SQL의 반복 적용과 기존 진행 보존 및 전체 일괄 작업을 검증했습니다.
- 격리 Edge 브라우저 테스트에서 오류별 안내, 실패 시 입력/요청 ID 보존, 기존 생성/복제/선택 수정/삭제, 390/1280px 및 네 HTML 정적 검사를 통과했습니다. 샌드박스 브라우저 실행 실패 후 승인된 격리 실행으로 검증했고 운영 네트워크 요청은 모두 모킹했습니다.
- check-project.js는 실행하지 않았습니다. 운영 반영은 복구 SQL 실행과 index.html 배포가 남아 있습니다.

## 2026-11-02 - 파티 생성 후보/멤버 전투력 및 파티 평균

- party_generation.html 우측 미배치 후보와 배치 슬롯에 characters.combat_power를 표시했습니다. 천 단위 구분 및 소수점 최대 두 자리 형식을 통일하고 기존 캐릭터 아이콘/드래그 배치 동작을 유지했습니다.
- 파티 제목 아래에 평균 투력을 표시하며 접은 상태에서도 확인할 수 있습니다. 빈 슬롯은 제외하고 서포터를 포함한 등록 전투력의 평균을 계산합니다. null/빈 값/0/음수/비정상 값은 미등록으로 표시하고 평균에서 제외하며, 미등록 배치 인원을 따로 표시합니다.
- 기존 render 경로에서 계산하므로 드래그 배치/해제/다른 파티로 이동/캐릭터 정보 수정 후 즉시 갱신됩니다. 신규 DB 컬럼/SQL/추가 조회는 없습니다.
- tools/test-party-combat-power.js에서 실제 드래그 이벤트, 배치 해제, 모킹 DB 캐릭터 수정, 4인/8인 평균, 미등록 값, 접힘, 1440/1024/390px 화면을 검증했습니다. 데스크톱/모바일 스크린샷을 확인했습니다.
- 네 HTML 인라인 JS 문법/CSS 변수/HTML 후행 코드 및 git diff --check 대체 검증 통과. check-project.js는 실행하지 않았고 운영 DB 쓰기/배포는 하지 않았습니다.

### 후속: 캐릭터별 전투력 간소화

- 우측 후보/배치 멤버의 전투력은 숫자만 표시하고 글자 크기와 굵기를 줄였습니다. 미등록은 `-`, 마우스 툴팁은 전투력/미등록 안내를 유지합니다. 파티 평균 표시와 계산은 변경하지 않았습니다.
- 전투력 회귀 테스트 및 네 HTML 정적 대체 검사, git diff --check 통과. 추가 SQL 없음.

## 2026-11-03 - 캐릭터 심볼에서 스킬 세팅 관리

- index.html 일일/주간·월간 캐릭터 카드의 avatar를 접근 가능한 버튼으로 변경했습니다. 캐릭터별 스킬 세팅 모달에서 선택 체크박스, 세팅명, 스킬코드, 복사 버튼을 표시합니다.
- 추가/선택 삭제/수정 ON-OFF 및 저장/취소를 지원합니다. 수정 OFF는 일괄 저장이며, 닫기/배경 클릭/Escape 시 미저장 변경을 확인합니다. 저장 중에는 중복 변경 및 닫기를 차단합니다.
- characters.skill_settings JSONB 컬럼에만 단일 조건부 UPDATE를 수행합니다. 다른 창의 최신 변경을 덮어쓰지 않고, 저장 실패 시 입력과 선택을 보존합니다. 열기 요청의 오래된 응답을 무시하며 조회 실패를 빈 목록으로 간주하지 않습니다.
- 테스트 모드에서는 캐릭터 메모리 상태만 변경하고 운영 DB에는 쓰지 않습니다. 스킬코드는 HTML 이스케이프하여 표시하고 복사 시 원문을 유지하며 Clipboard API 실패 시 선택 복사로 대체합니다.
- 운영 반영 전 supabase/migrations/20261103_character_skill_settings.sql 전체 실행 필요. 운영 DB 수정/배포는 하지 않았습니다.
- tools/test-character-skill-settings.js에서 SQL 반복 적용/CAS, 두 탭 진입, 생성/수정/선택 삭제/복사, 캐릭터 분리, 저장 실패/재시도, 동시 편집 충돌, 닫기 취소, SQL 미적용, 테스트 모드, 긴 코드 및 1280/390px 내부 스크롤을 검증했습니다. 스크린샷 확인 및 기존 tools/test-task-batch-ui.js 회귀 통과.
- 네 HTML 문법/CSS 변수/후행 코드와 git diff --check 대체 검증 통과. check-project.js는 실행하지 않았습니다.

## 2026-11-03 - 일시중지 영구 삭제 및 대상 순서 통일

- 일시중지 관리 행에 영구 삭제 버튼을 추가했습니다. 기존 delete_task_selection_atomic RPC로 같은 복제 그룹의 중지 항목을 선택해 모든 자손과 함께 영구 삭제합니다. 직접 중지와 상위에 따른 중지를 모두 지원하며 활성 복제본/동명 다른 그룹은 제외합니다.
- 삭제 범위와 복구 불가를 확인창에 명시했습니다. 테스트 모드는 메모리에서만 삭제하며 확인/완료 문구도 구분합니다. 실패 시 목록을 유지하고 성공 시 숙제/일시중지/열린 같은 숙제 목록을 갱신합니다.
- 공유 대상 선택기에 state.accounts/state.chars의 현재 화면 순서를 적용했습니다. DB의 숙제 UUID 순서나 최초 등장 계정에 의존하지 않습니다. 복제/삭제/추가/구조 복구 및 그룹 수정/같은 숙제 모아보기의 구성원 순서를 맞췄습니다.
- 기존 숨김 계정 제외 정책 유지. 일시중지 관리에서 숨김 원본을 직접 클릭한 경우에만 그 소유자를 삭제창에 허용하며 다른 숨김 계정은 노출하지 않고 다음 일반 삭제창으로 예외가 이어지지 않습니다.
- tools/test-paused-delete-and-target-order.js에서 순서 변경 반영, 선택/취소/실패 재시도, 하위 포함 삭제, 계정/상위 중지 항목/숨김 원본/테스트 모드 및 1280/390px 화면을 검증했습니다. 기존 task-batch-ui, toolbar-and-party-sync, PGlite task-batch 회귀도 통과했습니다.
- 네 HTML 문법/CSS 변수/후행 코드와 git diff --check 대체 검증 통과. check-project.js 실행 및 운영 DB 변경 없음. 추가 SQL 없음(기존 20261008 숙제 일괄 관리 RPC 재사용).

## 2026-11-04 - 카오스게이트 / 필드보스 다중 개최 요일

- 일일 숙제 추가/수정에 개최 요일 체크박스와 카오스게이트(목/토/일/월), 필드보스(금/일/화) 프리셋을 추가했습니다. 하나의 숙제로 여러 개최 요일과 매일 06:00 KST 완료 초기화를 관리합니다. 단일 activate_day 기존 동작은 유지합니다.
- tasks/expedition_tasks의 nullable active_days int[]를 공통 설정에 포함해 생성/개별·그룹 수정/하위 구성/복제에 보존합니다. 비활성 보기/계정 완료 집계는 기존 isActive 경로를 사용합니다. 휴식형과 함께 쓸 경우 개최한 게임 일자에 대해서만 누락 충전을 계산합니다.
- send-homework-discord도 같은 요일 판정을 사용합니다. 재배포 필요.
- 필수 SQL: supabase/migrations/20261104_task_active_days.sql. schema.sql 끝에 동일 정의를 반영했습니다. 운영 DB에 적용하지 않았습니다.
- 선택 SQL: supabase/migrations/20261104_merge_account_event_tasks_optional.sql. 요일 접미사가 있는 단순 계정 숙제만 원본 백업 후 대표 항목으로 통합하고 나머지는 일시중지합니다. 오늘 완료는 보존하며 영구 삭제하지 않습니다. 하위/휴식/횟수/이미 중지한 항목은 자동 통합하지 않습니다.
- tools/test-task-active-days.js: PGlite에서 반복 SQL 적용, 양쪽 테이블의 생성/수정/복제/진행 보존과 잘못된 요일 거부, 선택 통합의 백업/반복 실행을 검증했습니다. 격리 Playwright에서 두 요일 프리셋 전체 주간, KST06 경계, 완료 초기화, 비활성 보기, 수정 복원, 빈 요일 검증, Discord 판정 일치, 1280/390px 표시를 확인했습니다.
- 기존 tools/test-task-batch-ui.js 회귀 통과. 네 HTML 인라인 JS/CSS 변수/후행 코드 및 git diff --check 대체 검증. 금지된 check-project.js는 실행하지 않았고 운영 데이터 변경/배포는 하지 않았습니다.

## 2026-12-23 - 계정 숙제 통합과 단계 기록

- 일일/주간·월간 캐릭터 카드 위에 계정별 전폭 숙제 구역을 추가하고 계정 숙제 탭을 기록으로 변경했다. 기존 계정 데이터, 하위 트리, 개별/일괄 추가, 구조 점검 경로를 유지한다.
- 일일과 일회용 캐릭터 숨김은 localStorage에 각각 저장한다. 숨긴 캐릭터를 다시 표시할 수 있고 레이드 메타 조회에는 카드 필터를 적용하지 않는다.
- 기록 탭에서 계정별 파견/가디언 프론티어/기타의 단계와 목표를 관리한다. 수동 시즌 변경과 이전 시즌 보관을 단일 행 갱신으로 처리하고 revision 충돌 시 최신 내용을 다시 조회한다. 테스트 모드는 메모리에서만 변경한다.
- 신규 SQL: supabase/migrations/20261223_account_progress_records.sql. 리포지토리에만 반영했으며 운영 DB 변경 및 배포는 하지 않았다.
- 검증: tools/test-account-panels-and-records.js (PGlite, 격리 Edge), 기존 다중 개최 요일 및 툴바 회귀 테스트, 4개 HTML 보조 검사. check-project.js는 생략했다.

### 기존 DB용 SQL 통합

- `supabase/20261223_homework_update.sql`에 20261104 다중 개최 요일과 20261223 계정 단계 기록을 묶었다. 기존 이벤트 백업 및 통합은 명시적으로 on으로 설정할 때만 실행한다.
- PGlite에서 선행 RPC 누락 시 중단, 부분 적용 환경, 기본/선택 반복 실행, 원본 백업 및 완료·진행 보존 확인. 네 HTML 대체 검사 통과. 운영 DB에는 실행하지 않았다.

### 캐릭터 숨김 버튼 구분

- 일일 숙제 섹션 옆의 숨기기 버튼을 캐릭터 헤더의 + 아래로 이동했다. 일일 및 일회용 카드에서 캐릭터 숨기기 / 캐릭터 표시로 표기한다. 기존 탭별 저장 키와 복구 경로를 유지한다.
- tools/test-account-panels-and-records.js에서 카드 전체 숨김, 계정 및 주간 카드 유지, 복구 후 숙제 보존과 새로고침 후 독립 저장을 확인했다. DB 변경 없음.

### 계정 숙제 카드 높이 및 정렬

- 일일·주간/월간 계정 숙제 카드를 상단 정렬하고, 하위 숙제는 진행률 버튼으로 펼치거나 접도록 했다. 펼친 목록은 브라우저에 저장한다.
- 계정은 헤더에서, 숙제는 카드에서 끌도록 분리했다. 여러 열에서는 좌우, 한 열 및 하위 목록에서는 상하 삽입선을 표시한다. 기존 정렬 RPC에 같은 계정·부모의 전체 순서를 전달하되 다른 주기와 숨긴 항목의 위치를 보존한다.
- tools/test-account-panels-and-records.js 격리 Edge에서 1440/800/390px 배치, 하위 항목 이동, 저장 실패, 테스트 모드 및 주간·월간 정렬 검증 통과. 운영 DB 변경 없음.

## 2026-12-24 - 가디언 프론티어, 날짜 지정 및 원정대 분리

- 캐릭터 주간 재화 UI 및 조회를 가디언 3개와 메인 선택으로 교체했다. 수요일 KST 06시 주차 키로 주간 단계만 초기화하고 최고와 최초 보상 단계를 보존한다. 기존 currencies 데이터와 계정별 시즌 기록은 건드리지 않았다.
- 일일 날짜 지정 및 관리 필터, 복제·그룹 설정과 미개최일 제외를 추가했다. 계정 숙제는 일반/하위 포함으로 나누고 정렬 대상을 구역별로 한정했다.
- tools/test-account-panels-and-records.js 및 tools/test-task-active-days.js 격리 Edge/PGlite 통과. 운영 반영 시 20261224_guardian_frontier_dates.sql 실행 및 send-homework-discord 재배포가 필요하다. 운영 데이터 수정 및 배포는 하지 않았다.

## 2026-12-25 - 공통 가디언 설정

- 전체 계정에 공통인 슬롯별 이름·아이콘과 개인별 메인·주간·최고·최초 보상 단계를 분리했다. 기존 이미지 선택기를 연결하고 메인 단계 버튼을 데스크톱 21px, 모바일 24px로 조정했다.
- tools/test-account-panels-and-records.js에서 기존 이름 이관, 반복 적용, 충돌 롤백, 아이콘 선택 및 표시, 캐릭터 간 독립성, 주간 초기화를 검증했다. 운영 DB에는 20261225_guardian_catalog.sql을 별도로 적용해야 한다.

### 마감 점검 및 지정일 비활성 표시

- 주간/월간 탭에서 기존 activate_day가 있는 주간·월간 숙제를 마감 점검 표로 분리했다. 선택 계정/전체, 미리보기, 행 일괄 완료와 개별 해제, 세부 진행 및 완료 시 접기를 지원한다. 기존 apply_task_pause_atomic을 재사용하고 테스트 모드에서는 저장하지 않는다.
- 날짜 지정 항목을 비활성 보기에서 확인할 수 있도록 표시와 활성 판정을 분리했다. 일요일 초기화 값 0을 유지한다.
- tools/test-closing-review.js, tools/test-account-panels-and-records.js, tools/test-task-active-days.js를 격리 Edge 및 로컬 PGlite에서 실행했다. 체크 요청은 모의 RPC로 검증했다. 추가 SQL과 운영 DB 변경은 없다.

### 마감 점검 가로 카드와 하위 체크

- 마감 점검 계정 숙제는 가로 카드로 배치하고 실제 하위 항목을 카드에 표시한다. 모바일에서는 카드 구역만 좌우 스크롤하며 체크 후 위치를 유지한다.
- 캐릭터 표의 숙제명으로 하위 행을 펼쳐 개별·일괄 완료할 수 있다. 미등록 칸, 중지, 지정일 외 항목을 제외하고 상위 진행률에 중복 합산하지 않는다.
- tools/test-closing-review.js 격리 Edge에서 동일 이름의 별도 숙제, 하위 유무 혼합, 기존 순서, 전체 계정, 완료/해제와 모바일 스크롤을 검증했다. DB 변경 없음.

### 기록 탭 제거

- index.html에서 계정별 기록 탭과 전용 편집 창, 조회 및 저장 로직을 제거했다. 일일, 주간/월간, 일회용 숙제 탭만 표시한다.
- 기존 account_progress_records 데이터와 캐릭터별 가디언 프론티어는 유지했다. 세 탭 기준으로 화면 테스트를 갱신했다.

### 전체 계정 탭 제거 및 마감 점검 기본 펼침

- 숙제 화면에서 전체 계정 탭과 전용 스위치를 제거했다. 이전 전체 선택은 첫 표시 계정으로 대체하며 관리 창의 전체 선택은 유지한다.
- 마감 점검 하위 행은 기본으로 열고 직접 접은 행만 접힌 상태를 유지한다. 계정 카드는 선택 계정만 표시한다.
- 격리 Edge에서 test-closing-review.js 및 test-account-panels-and-records.js 통과. DB 변경 없음.

### 레이드 2부 입장 조건

- raid.html의 난이도 설정, 고정·임시 배치와 공유 레이드 추가, index.html의 숙제 추가, overview.html의 상태 표시, party_generation.html의 후보·드롭·검증에 전투력을 적용했다. 파티 생성 탭의 파티 후보는 컷과 같은 전투력도 제외한다.
- 20261226_raid_entry_requirements.sql에 공식 17종과 기존 연결 유지 로직을 포함했다. 운영 DB에서는 기존 레이드 구성과 연결 개수만 읽었으며 쓰기는 하지 않았다.
- tools/test-raid-entry.js 및 tools/test-party-combat-power.js를 로컬 PGlite와 격리 Edge에서 확인했다.

### 가디언 프론티어 최고 단계 통합

- 카드와 설정의 최초 보상 항목을 최고 단계로 통합했다. 기존 reward는 읽을 때 best와 비교하며 진행 저장 시 stage와 best만 기록한다. 각 가디언의 최고 단계 옆에 증감 버튼을 제공한다.
- test-account-panels-and-records.js로 주간 초기화, 개별 증감, 이번 주 단계 하한과 기존 데이터 호환을 확인했다. SQL 변경 없음.

### 주간 개최 요일 지정

- 캐릭터/계정 주간 숙제의 개최 요일 선택과 표기를 활성화하고 DB 제약을 확장했다. 미개최일에는 비활성 보기에서도 체크를 막는다. 주간 휴식 충전은 초기화 전날의 개최 여부와 무관하게 주간 단위로 처리한다.
- tools/test-task-active-days.js에서 목·토 개최, 수요일 06시 KST 초기화, 주중 완료 유지, SQL 반복 실행, Discord 활성 판정 일치를 확인했다. 운영 DB에는 적용하지 않았다.

### 레이드 전투력 단일 기준과 숙제 수정

- 네 화면의 레이드 입장 조건에서 아이템 레벨을 제외했다. 파티 생성에서 동료 전용 난이도를 파티 숨김으로 오인하지 않도록 구분했다.
- 주간/월간 수정 모드에서 레이드 변경 시 완료·수령 상태를 보존하고 기존 슬롯 및 생성 후보를 원자적으로 갱신한다. 같은 브라우저의 파티 생성 탭에도 변경을 전달한다.
- 로컬 PGlite/Edge에서 test-raid-entry, test-party-combat-power, test-toolbar-and-party-sync 통과. 운영 DB에는 20261228_edit_character_raid.sql 적용 필요.

### 계정별 개인 레이드

- raid.html 주간 일정 옆에 이번 주 개인 레이드 탭을 추가했다. 계정·부계정별 진행률, 캐릭터별 체크, 미연동·동료 필터와 미완료 보기를 지원한다. 숨김 계정 및 공유 뷰어는 제외한다.
- 일정의 임시 교체와 미배치 파티 소속을 반영한다. 완료·취소는 기존 raid_tasks에 저장하며 테스트 모드에서는 메모리에서만 동작한다. SQL 변경 없음.
- tools/test-personal-raids.js로 격리 Edge에서 계정 분리, 주간 경계, 배치, 완료·취소·저장 실패, 모바일 카드 겹침과 공유 모드를 검증한다.

### 스펙업 · 스킬 탭

- 일회용 숙제를 유지하고 바로 왼쪽에 계정 공용·캐릭터별 스펙업 체크와 스킬 노트를 추가했다. 캐릭터 심볼의 기존 세팅과 연동하고 테스트 모드의 새 탭 변경은 별도 메모리에 보관한다.
- 로컬 PGlite 및 Edge에서 test-growth-notes, test-character-skill-settings, test-account-panels-and-records, test-toolbar-and-party-sync 검증. 운영 DB에는 20261229_growth_notes.sql을 직접 실행해야 한다.

### 일회용 통합, 공용 설정 및 DB 조회

- index.html에서 스펙업 · 스킬 하단에 캐릭터·계정 일회용을 통합했다. 자동 삭제 제거, 완료 취소, 양방향 이동, 시기 목록 편집을 지원한다. 계정 공용 영역만 제거하고 데이터는 유지했다.
- 4개 화면의 숨김·보기·필터·메모 등을 shared-settings.js와 tracker_preferences로 이관했다. 파티 작업안 저장 경로와 반복 조회를 정리했다. 관리 메뉴에 DB.html 읽기 전용 전체 조회를 추가했다.
- tools/test-shared-settings.js: 격리된 PGlite/Edge에서 마이그레이션 재실행, 2개 클라이언트, 충돌, 뷰어/테스트 모드, 일회용 2주 경과, 1,005건 조회와 이상 상태를 검증했다. 운영 DB에 20261230_tracker_preferences.sql 직접 적용 필요.

### DB 탭과 숙제 카드

- 다섯 관리 화면의 최상단에 DB 탭을 추가했다. 공유 뷰어에서는 기존과 같이 관리 내비게이션을 숨긴다.
- DB.html은 계정별 숙제와 캐릭터별 저장 항목을 카드로 모두 표시한다. 필터에서 부모가 누락되거나 연결이 잘못된 항목도 남긴다. 표 보기와 원본 조회를 유지했다. 추가 SQL 없음.

### 정보 노트

- 정보 탭과 info_notes SQL 추가. 프로젝트 공용 글의 분류, 검색, 이미지 붙여넣기와 파일 삽입, 링크, 확대, 수정과 삭제를 지원한다.
- tools/test-info.js로 격리 PGlite와 Edge에서 SQL 재실행, 본문·이미지 저장/조회, 충돌 처리, 테스트 모드와 모바일 화면을 확인한다. 운영 DB에는 20261231_info_notes.sql 적용 필요.

### 콘텐츠별 시기와 정보 탭 이동

- 공용 설정의 la_growth_content_phases에 콘텐츠별 목록을 저장한다. 기존 la_growth_phases는 미설정 콘텐츠의 기본값으로 유지한다. 기존 노트 행은 변경하지 않는다.
- 최상단 정보 링크를 숙제의 스펙업 · 스킬 오른쪽으로 이동했다. info.html에서 index.html로 복귀할 때 mode 쿼리로 주간·월간 또는 스펙업 탭을 선택한다. 추가 SQL 없음.

### 캐릭터 카드의 스펙업 이동 버튼

- 일일 및 주간/월간 카드의 작은 화살표를 캐릭터 정보 아래의 스펙업 · 스킬 버튼으로 교체했다. 일일 숨김 및 심볼의 스킬 세팅 동작은 유지한다. DB 변경 없음.

### 가디언 목표와 전투력 보상표

- 기존 guardian_frontier JSON에 캐릭터별 target을 추가했다. 설정 저장 및 주간 초기화 시 유지하며 추가 SQL은 없다.
- 제공된 표에서 아이콘 11개를 추출해 images/homework에 저장했다. 목표 보상과 전체 15단계 비교는 같은 데이터를 사용한다. 전투력 옆에서 9개 구간과 현재·다음 단계를 확인할 수 있다.
- tools/test-account-panels-and-records.js에 보상 화면, 전투력 경계, 아이콘 로딩 및 목표 유지 검사를 추가했다.

### 3시간 주기 캐릭터 자동 갱신

- auto-update-characters, Cron SQL, character_sync_status 마이그레이션과 운영 설정 가이드 추가. 전체 캐릭터 중 저장된 제외 대상을 빼고 아이템 레벨과 전투력 변경분만 갱신한다.
- 숙제·파티 생성의 캐릭 업데이트 창에 공용 제외 설정 저장, 최근 자동 실행 결과와 실패 사유를 추가했다. 편집 중 화면 갱신은 보류한다.
- 로컬 PGlite, 모의 API, Edge에서 test-character-sync, test-shared-settings, test-party-combat-power, test-account-panels-and-records 통과. 원격 DB와 운영 함수에는 적용하지 않았다.

### 전투력별 보상 상세 및 전체 비교

- 전투력 도움말에 첨부 표의 9개 단계별 13종 보상과 귀속 표시를 추가했다. 가디언 아이콘 8개를 재사용하고 나머지 5개는 images/homework/power-*.png로 분리했다. DB 변경 없음.
- PC 단계 선택, 모바일 선택 메뉴, 전체 표의 현재 단계 강조와 미리보기 복귀를 tools/test-account-panels-and-records.js에서 확인한다.

### 디스코드와 링크 공유 종료

- 기존 함수 7개와 예약 SQL, 관련 화면·뷰어 및 호출 코드를 제거했다. 공지·댓글, 개인 레이드와 DB 공용 설정은 유지한다. 기존 링크는 DB에 연결하지 않는다.
- 기존 DB의 주차 정리 함수 교체용 SQL 및 자동 업데이트 적용 문서를 준비했다. 운영 서버 정리·배포는 사용자가 진행한다.

### 가디언 프론티어 주간 목표

- 이번 주 메인 단계를 크게 표시하고 접어도 목표 진행률과 미진행·남은 단계·달성 상태를 유지한다. 최고 단계는 0과 목표 이하를 구분한다.
- 표시 중이고 목표가 설정된 프론티어만 주간 캐릭터 및 계정 완료 판정에 한 건으로 반영한다. 수요일 06시(KST)에 주간 단계만 초기화하며 목표와 최고 기록은 보존한다. 추가 SQL 없음.
- tools/test-account-panels-and-records.js에 메인 교체, 접기, 목표 경계, 주차 변경 및 완료 판정 검사를 추가했다.

### 마감 점검 가독성과 목표 단계 조절

- 마감 표를 인원에 맞춰 좁히고 상위 숙제 단위로 테두리를 구분했다. 등록된 마감 숙제를 끝낸 캐릭터의 이름을 강조한다.
- 가디언 목표에 단계 조절 버튼을 추가했다. 이번 주 메인 단계를 올리거나 메인을 바꾸면 설정된 목표도 최대 15단계까지 따라간다. 수동으로 낮춘 목표는 기존 JSON의 manualTarget으로 구분한다. 추가 SQL 없음.

### 캐릭터 자동 갱신 인증 진단

- 서버 설정 누락, 헤더 누락, 불일치를 비밀값 없이 구분한다. Cron과 함수에서 앞뒤 공백을 제거하며 인증 실패 시 DB 접근 전에 중단한다. 적용하려면 auto-update-characters와 cron.sql을 다시 배포한다.

### 두 계정 숙제 보기

- 일일 및 주간/월간 숙제에 두 계정 보기와 패널별 계정 선택을 추가했다. 기존 tracker_preferences의 la_homework_pair에 조합과 표시 여부를 저장한다. 추가 SQL 없음.
- 두 계정의 레이드 연동을 함께 조회하고 마감 점검, 스크롤, 캐릭터 정렬을 계정별로 분리했다. 좁은 화면에서는 계정명으로 이동한다.
- tools/test-paired-homework.js에서 테스트용 데이터로 양쪽 체크, 마감 일괄 완료, 레이드, 스펙업 이동, 계정 변경 및 숨김을 확인한다.

### 숙제 카드 스크롤 전달

- 카드 내부 스크롤 제한을 가로축에만 적용했다. 위아래 끝에서는 계정 패널을 거쳐 페이지로 스크롤이 이어진다. 관리 모달의 스크롤 제한은 유지한다.
- 한 번의 세로 휠 이동량 중 남은 거리를 같은 이벤트에서 카드 또는 마감 표, 계정 패널, 페이지 순서로 전달한다. 양방향 100px 입력을 5/15/80px로 나누는 회귀 테스트를 추가했다.
- 후속 조정: 큰 휠 입력을 줄이고 프레임에 나누어 전달한다. 방향이나 패널이 바뀌면 남은 이동을 취소한다. 100px 입력은 총 60px로 조정해 양방향 5/15/40px 전달을 검증한다.

### 숙제 스크롤 설정

- 설정에 속도(0.25~2배), 부드러움(0~100%), 미리보기와 기본값 복원을 추가했다. 기본값은 기존 1배·50%이며 스크롤 변경만 저장하면 다시 로드하지 않는다.
- 기존 tracker_preferences의 la_homework_wheel에 저장하며 테스트 모드에서는 서버에 쓰지 않는다. 추가 SQL 없음.
- 구버전 공유 설정 스크립트가 캐시되어 새 키가 거부되는 경우를 막기 위해 index.html의 스크립트 URL에 버전을 추가했다. 저장 예외 시 잠금을 해제하고 재시도를 허용한다. 구버전 캐시 모의, 재시도와 두 번째 클라이언트 조회를 검증한다.
- 아래 방향은 카드 체류 시간(기본 300ms, 0~1000ms)을 확인하고 같은 패널에서 240ms 이내로 이어지는 휠 입력은 중간에 다른 카드로 전환하지 않는다. 위 방향은 기존 동작을 유지한다. 기존 la_homework_wheel 값에 dwell을 추가하며 미설정 시 기존 속도와 부드러움을 유지한다. 두 계정과 공유 설정 테스트 통과.

## 스킬 노트 시기 비교와 가디언 목표 도달

- 스킬 노트는 콘텐츠별로 묶어 설정된 시기 순으로 가로 배치한다. 같은 시기의 세팅은 한 열에 모으고, 목록에서 빠진 기존 시기도 유지한다. 복사·편집은 원래 세팅 인덱스를 사용한다.
- 가디언 프론티어의 목표 미달 시에만 목표 도달 버튼을 표시한다. 이번 주 메인의 단계만 목표까지 올리고 최고 기록과 완료 판정은 기존 저장 경로를 따른다. 추가 SQL 없음.
- 격리된 DB와 브라우저에서 스킬 노트 배치·필터·수정, 주간 초기화 후 목표 도달 및 최고 단계·완료 반영을 검증했다.

## 가디언 최고 단계 감소

- 카드에서 최고 단계와 이번 주 단계가 같아도 최고 단계를 내릴 수 있도록 수정했다. 0단계에서만 감소를 막고, 이번 주 기록이 수정한 최고 단계를 넘어설 때만 같은 가디언의 이번 주 기록도 낮춘다. 목표 및 메인 전환 규칙은 유지한다.
