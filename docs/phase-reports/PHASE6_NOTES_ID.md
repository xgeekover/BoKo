# Phase 6 메모 — P6-ID 단계 1.5 (정본 동기화: 받아들인 "다르게 한 곳"을 정본으로) (작업자 메모, 정본 아님)

> 지시: Queen → P6-ID(2026-12-13) — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절. 읽은 것: 그 브리프 · `docs/_shared/BRIEF.md` D-114 · D-115 ·
> `PHASE6_STEP1_BRIEF.md` 5절 · 단계 1 작업자 메모(T · AX · AR · ED · PR · SN · LG · EX · CS · PC, P6-C는 가지 `476be2d`의 메모를 git 객체로 읽기만) ·
> 고친 정본의 해당 절 · 병합된 코드(읽기만 — 정본 문장이 지금 코드와 맞는지 대조).
> 기준 커밋 `a4cd030`(HEAD = a4cd030, 작업 트리 깨끗). 손댄 곳 = 정본 문서와 이 메모만(코드 · 시험 · 로캘 · 스키마 사본 = P6-I0).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `a4cd030`, 기준선 R1 `checks=192 passed=192 findings=0` |
| A. UI_UX_SPEC + 와이어프레임 | 완료 | 커밋 `0553eb9` · 다듬기 `33e3968` |
| B. ARCHITECTURE · CODING_ENGINE | 완료 | 커밋 `e140f7c` |
| C. DATA_MODEL | 완료 | 커밋 `c973678`(ARCHITECTURE 위험 E-7 출처 바로잡음 포함) |
| D. GAME_DESIGN | 완료 | 커밋 `c159ff6` |
| E. MODULE_SYSTEM | 완료 | 커밋 `50f2c57` |
| F. TEST_PLAN | 완료 | 커밋 `c6fc080` |
| G. 검증 · 메모 | 완료 | 6절 — R1 · R2 종료 0, 추출기 `total=664 r4=pass` |

**판 올림(한 문서 한 번)**: UI_UX_SPEC 0.4.17 → **0.4.18** · ARCHITECTURE 0.9.17 → **0.9.18** · CODING_ENGINE 0.4.9 → **0.4.10** · DATA_MODEL 0.7.15 → **0.7.16** ·
GAME_DESIGN 0.4.10 → **0.4.11** · MODULE_SYSTEM 0.7.18 → **0.7.19** · TEST_PLAN 0.7.23 → **0.7.24**. 와이어프레임: 변경 이력이 있는 WF-03 · 04 · 07 · 09 · 10 · 11 · 13은
그 표에 한 행, 변경 이력이 없는 WF-12 · WF-14는 UI_UX_SPEC 0.4.18 행이 적는다. CODING_ENGINE 판 올림은 ARCHITECTURE §5.11에 `replay`를 더하면서 R1 API-SIG(같은 클래스를
두 문서가 선언하면 함수 목록이 같아야 함)를 지키려고 같은 줄을 넣은 것이다.

## 2. 정본 반영표 (출처 ↔ 문서 · 절 · 판)

| 출처(작업자 메모 · Queen 결정) | 무엇 | 고친 곳(판) |
|---|---|---|
| CR-ED-1 · N-ED-01·02 | 머리줄 접기(변수 띠가 있는 스테이지만 · 실행 중 띠 보임 · 세션만) · ◀ ▶(넘칠 때만 · 절반 ≥ 76 · 끝 흐림) | UI_UX_SPEC 5.6절 "긴 프로그램 넘김" 끝 문장 (0.4.18) |
| CR-ED-1 · N-ED-05 | Tab 사슬 = 기록하기 → ↶ → ↷ → 접기 → 변수 칩 → 「변수 만들기」 → ⋯ → ◀ → ▶ · 변수 칩 Enter = 이름 고르기, 닫으면 그 칩 | UI_UX_SPEC 5.11절 표 두 행 (0.4.18) |
| CR-ED-2 · N-ED-03·04 | 칩 말풍선 = 팔레트와 겹치지 않게 비켜 뜸 · 좁으면 편집기 왼쪽 밖 · 팔레트 위 휠 = 지나감 · 첫 높이 = 다시 연 높이 | UI_UX_SPEC 5.5절 새 글머리 (0.4.18) |
| N-ED-06 | `resource_at_least` 요약에 `{amount}`(모듈 `label_key` 없을 때) | UI_UX_SPEC 4.8절 목표 칩 행 (0.4.18) |
| CR-ED-5 · Q-ED-1(D-114) · Q-CS-2(D-115) · N-ED-09·14 · N-CS-07 | 🎬 다시 보여 주기 차례(먼저 부탁 → 받으면 닫기 + `dismiss_result` / 거절이면 모달 그대로 + 단추 흐림) · `replay` 메서드 · 평가·보상·통계 없음 · 꽃가루 없음 | UI_UX_SPEC 6.12절 · 12.1절 U-UX-16 **해소** · 12.4절 (0.4.18) · WF-09 · ARCHITECTURE §5.11 코드 블록 + 글머리 (0.9.18) · CODING_ENGINE 6.10절 · 6.11절 `started_by` · 11.3절 끝 문단 (0.4.10) · DATA_MODEL §10.8 `started_by` += `replay` · `exploration` (0.7.16) |
| Q-ED-2(D-114) · Q-LG-4(D-115) · N-ED-07·13 · N-LG-07 | 새 블록 반복 그림 한 장(240×160 / 192×120 · 움직임 줄이기 = 멈춘 한 장) · 0.4 s 날아가기 · "NEW" 띠 = 처음 넣을 때까지, 그 세션만(저장 안 함) | UI_UX_SPEC 5.9절 P6 구현 기록 (0.4.18) · WF-13 블록 사전 |
| Q-ED-3(D-115) · Q-AX-1(D-114) · N-ED-11 | 색 무늬 = 문장 블록 머리 + 팔레트 타일(띠 14) · 식 블록 · 목표 칩 무늬 없음 | UI_UX_SPEC 7.2절 새 글머리 · 8절 색각 이상 행 (0.4.18) |
| Q-AX-3 · N-AX-03 | 고대비 포커스 = 바깥 4 px `#000000`만 | UI_UX_SPEC 7.1절 고대비 `focus` 행 (0.4.18) |
| Q-AX-2 · N-AX-04 | 고대비 경고·힌트·배너 패널 채움 + 3 px · 실패 `#FFA24C` 채움 + `#B34700` 4 px | UI_UX_SPEC 7.1절 고대비 표 아래 문단 (0.4.18) |
| Q-AX-4 · N-AX-01 | 읽어 주기 = 그 언어 음성 목록 첫째, 고르기 설정 없음 | UI_UX_SPEC 1.6절 4 · 12.1절 U-UX-14 (0.4.18) |
| Q-AR-2 · Q-AR-3(D-114) | CharacterRig `set_reduce_motion` · `reset_idle_timer`(기본 = 아무것도 안 함) · 두리번 = 쉬는 시간 8초 + 입력 때 다시 셈 | ARCHITECTURE §9.1 코드 블록 + 문단 (0.9.18) |
| CR-PR-7 · Q-PR-2(D-114) · N-PR-02 | `save_write_failed`(사기·입기·벗기·줍기 — 바꾼 것 모두 되돌림) | ARCHITECTURE §5.14.10 P6 블록 실패 코드 네 곳 · PS-7 (0.9.18) · DATA_MODEL §8.2.2 처리 길 (0.7.16) |
| CR-PR-7 · N-PR-06 | 공개 보조 `all_cosmetics` · `all_achievements` · `get_achievement` + `CoreProgressionCatalog` · `PlayTimeClock` · 판정 보조 정적 함수 둘 | ARCHITECTURE §5.14.10 블록 끝 + "P6 구현 기록" 문단 (0.9.18) |
| N-PR-07 | 기본 꾸미기를 입으면 그 칸 null | ARCHITECTURE §5.14.10 입기 주석 (0.9.18) · DATA_MODEL §12 `character.equipped` (0.7.16) |
| N-PR-09 | 플레이 시간 시계가 멈출 때(메뉴 · 일시정지 · 창 떠남)도 정수 초를 더함 | ARCHITECTURE §5.14.10 문단 (0.9.18) · DATA_MODEL §12.3 `stats.play_time_sec` 행 (0.7.16) |
| N-PR-03 | 둥근 안경 = `outfit` + `socket: face` | GAME_DESIGN §7.6 행 (0.4.11) · DATA_MODEL §11.2 `visual` 행 (0.7.16) |
| N-PR-05 | Core 업적 설명 21개는 P6-PR이 새로 씀(말맛 사람 확인 대기) | GAME_DESIGN §7.7 표 아래 (0.4.11) |
| Q-PR-1(D-114) · N-PR-01 | 상점 "W2/W3/W4 열림" = XP 370 · 715 · 1030 + 까닭(Core에 module_id 없음 · 월드가 빠져도 영영 잠기지 않음 · 값 계산법) | GAME_DESIGN §7.6 표 일곱 행 + 표 아래 인용 문단 (0.4.11) |
| Q-AR-1(D-114) · BUG-0064 | 규칙 ② 옆 한 줄 "BUG-0064 — 지킬 수 없음이 확인됨, 다시 씀 예정" | GAME_DESIGN §7.6 표 아래 "규칙:" ② (0.4.11) — 5절 어긋남 ③ |
| CR-CS-7 · N-CS-04·07·09 | UIManager `sfx_requested` · `request_sfx` · `get_screen` · `is_backspace_back` | ARCHITECTURE §5.15 UIManager 블록 (0.9.18) |
| Q-CS-3(D-115) · N-CS-09 | 모달에서 Backspace ≠ 뒤로(Esc는 닫음) · 화면 안 상자도 같은 규칙 | UI_UX_SPEC 2.3절 규칙 3 (0.4.18) · ARCHITECTURE §5.15 주석 (0.9.18) · WF-12 |
| Q-CS-1(D-115) · N-CS-01 · N-CS-03 · CR-CS-7 | 화면 안 구매 확인 상자 · 코드 키 이름 · 자리 표시자 `{coins}` · 이모지 = 아이콘 + 글 | WF-12 꾸미기 행 · 키 줄 · UI_UX_SPEC 2.1절 `character_status` 행 (0.4.18) |
| Q-CS-4(D-115) · N-CS-10 | 월드맵 위 막대가 넘칠 때만 👕 → ⚙ → ← 아이콘만, 그다음 제목 숨김 | WF-03 새 문단 · 변경 이력 |
| CR-PC-5 · N-PC-11 | 보호자 공간 입구 = 2초 꾹 누르기(셈 문제 아님) | UI_UX_SPEC 2.1절 `parent_corner` 행 (0.4.18) · WF-11 §2 |
| N-PC-03(브리프 5절 5 "한 줄 스크롤 배치") | 보호자 공간 = 한 줄 세로 목록, 차례 요약 → 배운 것 → 약속 → 함께 → 설정 → 위험 → 기록과 섬 → 문제 해결 | WF-11 §2 배치 문단 |
| CR-PC-6 · Q-PC-2(D-115) · N-PC-02 | 지우기 차례 = 3초 꾹 → 확인 상자 | WF-14 §3 · WF-11 위험 구역 행 · UI_UX_SPEC 10.2절 (0.4.18) |
| Q-PC-3(D-115) | 메인 메뉴에 있는 동안 간격이 찬 쉬어 가기 = 다시 놀 때 곧바로 | UI_UX_SPEC 2.1절 `break_reminder` 행 · 10.2절 (0.4.18) · WF-14 §5 · GAME_DESIGN §7.10 (0.4.11) |
| Q-PC-4(D-115) · N-PC-15 | 약속 문장 넷(금지 낱말 없이 뜻으로) | WF-11 약속 행 |
| Q-PC-1(D-115) | 지우기 함수 = 셸이 넣음(R-19 그대로) | WF-11 위험 구역 행에 한 마디(ARCHITECTURE R-19 글은 바꿀 것 없음) |
| N-LG-01 | 키 `core.ui.status.guide_unseen` · `guide_story_in_hub` · `guide_story_on_map` · 탭 글 줄임 | WF-13 키 줄 |
| Q-LG-1(D-115) · N-LG-02 | 일시정지 📖 = 화면 표에 있을 때만(등록 전 숨김) | UI_UX_SPEC 2.1절 `learning_guide` 행 (0.4.18) · WF-10 표 · WF-13 |
| Q-LG-2(D-115) · N-LG-04 | 학습 목표 ✔ = 그 목표 스테이지 모두 끝냄(completed ≥ total > 0) | WF-13 배운 것 행 |
| Q-LG-3(D-115) · N-LG-03 | 이야기 다시 보기 켜짐·안내 = GameManager 전이표를 따름 | WF-13 탐험 일지 행 |
| Q-LG-4(D-115) · N-LG-08 | 튜토리얼 다시 보기 = 노트 안 카드(단계 글 이전/다음) · 열림 기준 | WF-13 튜토리얼 행 |
| Q-EX-3(D-115) · N-EX-05 | 클릭 이동 = 곧게 걷기 · 막히면(0.5 s) 멈춤 · 상한 15 s · 내비게이션 메시 = v1.1 | UI_UX_SPEC 8절 마우스만 행 · 12.1절 U-UX-15 **해소** (0.4.18) · WF-04 · GAME_DESIGN §4.1.2 · §4.1.4 · §12 Q-GD-07 (0.4.11) |
| Q-EX-4(D-115) · N-EX-04 | HUD 「방울 {count}」(`core.ui.hub.bells`) · 분모 = 정의된 수 | WF-04 코인·바람방울 행 · GAME_DESIGN §4.1.5 (0.4.11) · DATA_MODEL §8.2.2 (0.7.16) |
| Q-C-2(D-114) | 줍기 = 수평 ≤ 0.8 m · 높이 차 0.3~1.8 m · 마커 1.3 m 그대로 | DATA_MODEL §8.2.2 HubCollectible 글머리 (0.7.16) · GAME_DESIGN §4.1.5 (0.4.11) |
| N-EX-02(브리프 5절 7) | 런타임에도 바람방울 마커 Node3D 아님 = `REF_MARKER_WRONG_TYPE`(그 방울만 빼고 월드 연다) | MODULE_SYSTEM 3.4절 코드 표 행 · "P6 새 선택 필드" 표 `collectibles[].marker` (0.7.19) · DATA_MODEL §8.2.2 (0.7.16) |
| Q-EX-1(D-115) · N-EX-06 | 미션 시작 = 수락 → `intro_cutscene`(처음만) → 스테이지 | MODULE_SYSTEM 6.2절 표 (0.7.19) · WF-07 · WF-04 · GAME_DESIGN §4.1.4 (0.4.11) |
| Q-SN-1(D-114) · N-SN-04 | 스위치로 여는 문(`needs_switch`) = "없음" 소리 | UI_UX_SPEC 6.14절 빈손 상호작용 행 (0.4.18) · GAME_DESIGN §9.9 · §10.2 (0.4.11) |
| Q-SN-2(D-114) · N-SN-12·15 | 끝 화면 = 한 곡(메들리 미룸) · 곡 크기(목표 ≤ 2 MB, 세 곡 2.00~2.22 MB 받아들임, 시험 상한 2.5 MB, 예산 표 = 단계 4 M) | GAME_DESIGN §10.3 (0.4.11) · ARCHITECTURE §5.15 AudioManager ⑥ (0.9.18) |
| N-SN-16(브리프 5절 9) | 출력 없는 오디오 드라이버 = 재생 안 함(상태는 그대로) | ARCHITECTURE §5.15 AudioManager ⑤ (0.9.18) · GAME_DESIGN §10.3 (0.4.11) |
| Q-C-1(D-114) · 브리프 5절 10 | 새 W4 s12(8×6 · 덫 스위치 셋 · 팔레트 23 · `max_blocks` 19 · `block_limits {interact: 1, if: 1}` · par 17/35 · 보석 4) · 논리·함수 = "탐색 범위 안에서 필요"(증명 아님) | GAME_DESIGN §5.1 원칙 4 끝 · §5.3 주석 (0.4.11) — 5절 어긋남 ⑤ |
| Q-T-2(D-114) · N-T-04 | 창 게이트 확인 차례(잠금 3 → 주 모니터 논리 크기 ≥ 2560×1440, 5 → 깨끗한 트리 4) · 배율 2 Retina 막음 · `--preflight` | TEST_PLAN §4.1 끝 글머리 (0.7.24) |

## 3. 옮기지 않은 것 — Queen 확인 요청

브리프 5절 "받아들이지 않았거나 Queen 결정이 없는 N-…은 옮기지 않는다"에 따라 아래는 정본에 넣지 않았다(작업자 메모에만 있음).

| 출처 | 무엇 | 왜 남김 · 물을 것 |
|---|---|---|
| N-PR-04 | `core.cos.acc_tangly.name` ko "탱글이 구름친구"(8자) — 정본 GAME_DESIGN §7.6 · §2.3 "탱글이 구름 친구"(9자) | 결정 없음. 정본을 띄어쓰기 없이 고칠지, 이름 상한을 9로 올릴지(5절 ①) |
| N-PR-08 | 업적 XP로 레벨이 넘어가도 레벨 보상 없음 | 결정 없음(지금 영향 0) |
| N-LG-05 | "만나 본 생각" 기준(본 블록 개념 ∪ 끝낸 스테이지가 있는 학습 목표 범주) | Q-LG-2에 함께 물었으나 D-115 글은 ✔ 기준만 적음 — 받아들였는지 확인 요청 |
| N-LG-06 · 09~12 | 예시 프로그램을 데이터로 만들기 · 글 쪽 넘김 · 높이 맞춤 · 진입 탭 고정 · 간격 12 | 결정 없음(배치 세부) |
| N-CS-02 | 기본 꾸미기가 있는 칸에는 "벗기" 타일 없음(기본 타일이 곧 벗기) | 결정 없음 — WF-12 "칸마다 벗기 타일"은 그대로 둠 |
| N-CS-05 · 11(CR-CS-4·5) | 보코 상태 화면이 레벨 표 · 업적 날짜를 Core 데이터 · 저장에서 직접 읽음 | 결정 없음(공개 질의를 만들지) |
| N-CS-08 | 업적 알림 대기열(UIManager 토스트 큐 · 보상 모달 동안 기다림) — 코드에 UIManager의 업적 토스트 메서드가 있으나 정본 API 아님 | CR-CS-7이 요청한 넷에 없어 ARCHITECTURE §5.15에 넣지 않음 |
| N-CS-12~16 | 3D 미리보기 세부 · 보상 전용 안내 글 · 모음 탭 · 넘김 아래 끝 지킴 | 결정 없음 |
| N-PC-04 | 보호자 설정 상자 = 쉬어 가기만(시점 돌려 보기 숨김) | 결정 없음 — WF-11 설정 행 그대로 |
| N-PC-05 | 저장 위치 = 사용자 이름 없이 줄인 글 · 복사 단추 없음 | 결정 없음 — WF-11 "복사 버튼 가능" 그대로 |
| N-PC-06 | 지우기는 메인 메뉴에서 연 때 · 쓸 수 있는 저장일 때만 | 결정 없음 |
| N-PC-07 · 08 · 12 · 13 | 쉬어 가기 미룸 세부(전환 중 · 결과 흐름) · 간격 바꾸면 0부터 · 꾹 단추 키보드 Space·Enter · 움직임 줄이기에서도 진행 원 | Q-PC-3(메뉴 → 다시 놀 때)만 받아들임 — 나머지는 넣지 않음 |
| N-EX-01 | 줍기는 플레이어 입력이 켜진 동안만 · 거절된 줍기는 벗어났다 들어올 때까지 다시 안 물음 | 결정 없음 |
| N-EX-08 | 미션 끝 차례 = 완료 대사 → 끝 컷신 → (월드 완료면) 완료 컷신 · 끝 컷신 뒤 보코 = 컷신 전 자리 | 결정 없음 — MODULE_SYSTEM 6.2절 "미션 완료 직후" 그대로 |
| N-EX-09 · 11 | 조작 안내 카드에 클릭 걷기 · NPC 리그에도 움직임 줄이기 | 결정 없음 |
| N-AX-02 · 05 · 07 · 09 | 🔊 단추 글 그대로 · 고대비 슬라이더 테두리 · 고대비는 배치를 바꾸지 않음 · 읽어 주기 설정 줄 숨김 | 결정 없음 |
| N-SN-02 · 06 · 07 · 11 · 13 | 보드 사건 소리 시각 · 곡 고르기 세부 · 소리 결 값 · 창 떠나면 끄기 길 · 업적 소리 출처 | 결정 없음(정본 계약 범위 안 구현 세부) |
| Q-EX-2(D-115 — 고르는 쪽 = I0) | 👕 단추 글 키 하나 — 정본 UI_UX_SPEC 9절 표 `core.ui.character` / 월드맵 코드 `core.ui.character.title` / HUD 코드 `core.ui.hub.boko_name` | I0가 고른 키를 다음 정본 동기화 때 9절 표 · WF-04 · WF-12에 옮김(5절 ④) |
| N-AX-03 둘째 문장 | 보통 모드 포커스 링도 안쪽 흰 링 없음(코드 = 바깥 3 px만) — 정본 7.1절 보통 `focus` 행 = 안쪽 3 px 흰 + 바깥 3 px | Q-AX-3은 고대비만 결정 — 보통 모드 행을 코드에 맞출지(5절 ②) |
| Q-T-1(D-114) | 견본 모듈 최소 Core 0.2.0 그대로 | 정본 변경 필요 없음(시험 입력, `modules/` 밖) — 기록만 |

## 4. 하지 않은 것(지시대로)

- BUG-0064: 규칙 ② 옆 한 줄만. 몸 색 · 규칙 글 그대로(단계 3 측정 → 단계 6).
- 계획 ID 수: 표 행 · 시험 ID를 더하지 않음 — 추출기 664 그대로.
- 월드 짝 문서(`docs/game-design/worlds/**`) · PERFORMANCE_PLAN(소리 예산 표 = 단계 4 M) · 스키마 사본 · 코드 · 시험 · 로캘: 손대지 않음.

## 5. 어긋남

1. **탱글이 꾸미기 이름**: GAME_DESIGN §7.6 "탱글이 구름 친구"(9자) ≠ 로캘 "탱글이 구름친구"(8자 — 상한 8, N-PR-04). 정본 그대로 둠 → 3절.
2. **보통 모드 포커스 링**: UI_UX_SPEC 7.1절 보통 `focus` = 안쪽 흰 3 px + 바깥 3 px ≠ 코드(테마 포커스 상자 = 테두리 하나, 바깥만). 고대비 행만 Q-AX-3으로 맞춤 → 3절.
3. **BUG-0064 절 번호**: D-114 · 브리프 · `docs/quality/defects/BUG-0064.md`는 "GAME_DESIGN §7.5 규칙 ②"라 쓰지만 §7.5는 "코인 자동 수집"이고 꾸미기 규칙 ②는 **§7.6** 표 아래 "규칙:" 문단에 있다. 한 줄은 실제 규칙 ② 옆(§7.6)에 넣었다. BUG-0064 기록부 글(§7.5)은 내 소유가 아니라 그대로 — 고칠지 Queen 확인.
4. **👕 키 셋**: 정본 `core.ui.character` · 월드맵 `core.ui.character.title` · HUD `core.ui.hub.boko_name`(Q-EX-2 — I0가 하나로). 정본은 이번에 바꾸지 않음.
5. **새 W4 s12 값의 출처가 아직 main에 없음**: P6-C 가지 `476be2d`(메모 PHASE6_NOTES_C · `modules/space_adventure/stages/s12.json`)는 단계 2 병합. GAME_DESIGN §5.1 · §5.3은 브리프 5절 10 값으로 미리 적고 "정본 값 = 모듈 데이터 · 단계 2 병합"을 붙였다. 병합 때 값이 바뀌면 다시 맞춰야 한다. 메모 경로는 아직 없는 파일이라 R1 경로 검사 때문에 따옴표 없이 적음.
6. **CharacterRig 계약이 코드보다 먼저**: ARCHITECTURE §9.1에 두 메서드를 넣었지만 `presentation/characters/character_rig.gd`(계약 파일)에는 아직 없다(절차 리그에만 있음) — 계약 파일 반영 = P6-I0(Q-AR-3 "I0"). 같은 단계라 정본이 잠깐 앞선다.
7. **미션 시작 컷신 연결**: 정본(MODULE_SYSTEM 6.2절 · WF-07)은 수락 → 컷신 → 스테이지로 적었지만 main의 미션 패널은 아직 수락 + 입장을 바로 한다(허브 쪽 길은 있음 — 연결 CR-EX-1 = P6-I0).
8. **UI_UX_SPEC 4.3절 퍼즐 위 막대 📜 · 📖 "비활성"**: Q-LG-1(일시정지 📖 = 숨김)과 다른 규칙이지만 퍼즐 위 막대는 코드도 비활성(`set_targets_available`)이라 그대로 둠 — 어긋남 아님, 기록만.
9. **정본을 이번에 맞춘 어긋남(고침)**: U-UX-16 `RunOptions.replay` → `replay` 메서드 · UI_UX_SPEC 2.1절 "보호자 확인 문제" → 2초 꾹 · WF-14 §3 차례 · WF-12 키 이름 · WF-13 키 이름 · ARCHITECTURE에 처음 적은 "DATA_MODEL E-7"(그런 규칙 없음) → `PHASE6_PLAN.md` 위험 E-7로 바로잡음(`c973678`).

## 6. 실행한 명령 · 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor a4cd030 HEAD` · `git status` (시작) | 참 · 깨끗 |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/ID/r1_base.log` (시작) | `checks=192 passed=192 findings=0` · `R1 ALL PASS` |
| R1 (UI_UX_SPEC 뒤 첫 판) | 종료 1 — REF-PATH MINOR 1: 이 메모 파일이 아직 없음 → 메모 뼈대를 같은 커밋에 넣어 해소 |
| R1 (GAME_DESIGN 뒤 첫 판) | 종료 1 — REF-PATH MINOR 1: 따옴표 친 P6-C 메모 경로가 main에 없음 → 경로 따옴표를 빼서 해소(5절 ⑤) |
| R1 (각 문서 커밋 전 · 마지막) | 종료 0 · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0)` · `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/ID/r2.log` (마지막) | 종료 0 · 글 길이 검사 58개 위반 0 · `req_coverage.json`을 다시 써서(14줄 더함) `git checkout`으로 되돌림 |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/ID/planned.json` (마지막) | `R4 ALL declared=664 extracted=664 ok` · `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| 커밋마다 더한 줄 검사(로컬 절대 경로 · 기계 이름) | 0건 |
