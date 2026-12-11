# Phase 5 메모 — P5-E1 단계 1a (월드 완료 흐름 · 끝 화면 `ending` · 허브 `hidden_when` · `RewardGrant.world_completed`) (작업자 메모, 정본 아님)

> 지시: Queen → P5-E1(2026-12-11). 기준 커밋 `beddddf`(`git merge-base --is-ancestor beddddf HEAD` 참 — 시작 HEAD = `beddddf`, 작업 트리 깨끗).
> 읽은 것: `PHASE5_STEP1_BRIEF.md` 1·2.4절 · `PHASE4_STEP2_BRIEF.md` 2·3절 · BRIEF D-093·D-094·D-096 · `PHASE5_NOTES_S.md` 4절 · ARCHITECTURE 5.14.2
> (T6c · GM-8 · T8·T10·T11)·7.2 P5 블록 · UI_UX_SPEC 2.1(#20·#21)·2.2·2.4(오프닝 규칙 · "월드 완료 흐름 · 엔딩")·6.12 · DATA_MODEL 8.2 `completion.*` ·
> 8.2.2 StateProp `hidden_when` · 11.1 RewardGrant · `PHASE4_NOTES_{H,G,R,U,A}.md`(고친 코드의 앞 메모). 계획 ID 없음 — **흐름 시험(ID 없음)**. 임시 파일 = `build/scratch/p5e1/`.

## 1. 진행

| 단계 | 상태 | 커밋 |
|---|---|---|
| 0. 시작 확인 | 끝 | — |
| A. 코드(GameManager GM-8·T6c · 규칙 5 · 허브 흐름·hidden_when · 끝 화면 · 보상 한 줄 · 월드맵 🎬 고르기 칸 · 문장) | 끝 | `6e6d9f1` |
| B. 흐름 시험 4파일(단위 2 · 허브 1 · 셸 1) + 견본 도우미 | 끝 | `030fa5b` |
| C. 끝 화면 화면 시험 + 변이 19(살아남음 0) | 끝 | `b243700` |
| D. CI `--phase 4` — 첫 실행에서 내 셸 시험 하나가 타이밍으로 깨짐(아래 6절) → 고침 → 다시 | 끝 | `902824d` |

## 2. 만든 것 · 바꾼 것 (소유 안)

| 파일 | 무엇 |
|---|---|
| `core/domain/progression/reward_calculator.gd` | 규칙 5 월드 칸: completion을 처음 충족하면 `world_completed` = 그 world_id(world_complete 보상과 같은 자리 · 보상이 0이어도 — Q-S2) |
| `core/application/game/game_manager.gd` | GM-8 대기 값: 정함 T8(`world_completed` ∧ 그 월드가 `completion.cutscene`·`finale` 중 하나 선언) · 유지 T9·T14·T15 · 씀 T10·T11(HUB·WORLD_MAP — 다음 스테이지를 열지 않고 그 월드 허브, 전환 tile_flip, args `world_complete {script_id, then}`, T10은 미션이 끝났으면 `outro_mission` + 그 NPC 마커) · 버림 T7·T11(MAIN_MENU)·T12·T16·T18(DEBUG 한 줄). `replay_world_complete`(T6c — 코드 T6 값 · `no_complete_cutscene` · `not_completed`, args `{play_cutscene, cutscene_trigger: world_complete}`) · `get_pending_world_complete` 본문. 전이 문지기 표에 `replay_world_complete`(WORLD_MAP) |
| `presentation/explore/world_hub_controller.gd` | args `world_complete` 진입 흐름: ① 미션 대사(`outro_mission`) → ② 완료 컷신(trigger world_complete — 건너뛰기·대체 카드·60 s = HookHost 그대로) → 신호 `world_complete_finished(world_id, then)` → UI 호스트(탐험 HUD)가 있으면 then = ending이면 끝 화면 모달(HUD의 open_overlay)을 띄우고 그것이 닫히면, then = world_map이면 바로 `GameManager.open_world_map()`(T5). HUD 없음 = 머묾. args `cutscene_trigger`(다시 보기 trigger). 허브 변화 보임 = (visible_when 없음 ∨ 충족) ∧ (hidden_when 없음 ∨ 미충족) |
| `presentation/menus/ending/ending_screen.{gd,tscn}`(새) | 끝 화면 `ending`(#21) — 제목 · 한 줄 · 모은 별 · 끝낸 섬 n / 등록 m · 「월드맵」(주 행동 280×88). 0.5 s 지킴이 뒤 Enter·Space·클릭·Esc = 닫고 신호 `closed`. 움직임 줄이기 = 멈춘 그림 |
| `presentation/ui/ui_manager.gd` | 모달 표에 `ending` |
| `presentation/menus/reward/reward_screen.gd` | 대기 값이 있으면 한 줄 `WorldStory`(이야기 아이콘 + `core.ui.banner.reward_world_story`) — 단추 수·주 행동 그대로 |
| `presentation/menus/world_map/world_map_{model,screen}.gd` | Entry `has_complete_story`·`world_completed`·`story_options()` · 🎬 = 볼 이야기가 둘이면 🎬 바로 위 작은 고르기 칸(처음 이야기 · 끝 이야기 — ↑↓·Tab은 칸 안에서 돎, Enter, Esc·칸 밖 누름 = 닫기, 닫으면 초점 🎬로), 하나면 바로 |
| `localization/{ko,en}/ending.json`(새) · `reward.json` | 새 키 8: `core.ui.ending.title` · `core.ui.banner.ending_line` · `core.ui.banner.ending_stars` · `core.ui.banner.ending_worlds` · `core.ui.ending.to_map` · `core.ui.map.story_intro` · `core.ui.map.story_complete` · `core.ui.banner.reward_world_story` — 모두 `text_limits.json` 기존 범주 안(ko·en 글자 수 확인) |
| 시험 | `tests/unit/application/game/test_world_complete_flow.gd`(10) · `tests/unit/progression/test_reward_world_completed.gd`(3) · `tests/integration/explore/test_world_complete_hub.gd`(6) · `tests/integration/ui/test_world_complete_flow.gd`(7) · `tests/integration/ui/test_ending_screen.gd`(2) + 견본 도우미 `world_complete_support.gd` · `test_game_manager.gd` 표 시험에 `replay_world_complete` 칸 |

손대지 않음(소유 안이지만 필요 없음): `presentation/hook_host/**`(대체 카드·건너뛰기·60 s 강제 종료가 이미 있음) · `presentation/app/{scene_manager.gd,composition/**}`(HUB Route args가 그대로 허브 setup으로 간다) · `localization/*/explore.json`(건너뛴 뒤 토스트 키 그대로).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-E1)

- **N-E1-01** (끝 화면·월드맵 요청을 누가) GM-8 문구는 "탐험 HUD가 끝 화면을 띄우고 … open_world_map"이다. 탐험 HUD 파일(`presentation/hud/explore_hud.gd`)이 내 소유 밖이라 **허브가 신호를 낸 뒤 자기 UI 호스트(= 탐험 HUD)의 open_overlay로 끝 화면 모달을 열고**, 그 `closed`·then = world_map에서 `GameManager.open_world_map()`을 부른다(게이트 정거장과 같은 길 — R-19 허용). "HUD가 없으면 허브에 머문다"는 그대로(UI 호스트가 없으면 신호만). 신호 `world_complete_finished`는 정본 이름 그대로 낸다 — 정본 동기화 때 GM-8 한 줄을 "허브가 탐험 HUD를 거쳐"로(CR-E1-1).
- **N-E1-02** (T10 미션 대사) 대기 값이 있을 때 `outro_mission`은 **그 스테이지가 미션의 마지막일 때만**(보통 T10이 허브로 가는 조건과 같음). 미션 중간에 월드가 완료되면(`stages_count` 등) 미션 대사 없이 완료 컷신.
- **N-E1-03** (T8 덮어쓰기) 대기 값은 빈 `world_completed`로 지우지 않는다 — 다시 하기(T9) 뒤 같은 스테이지를 또 깨면(이미 완료 — 빈 값) 흐름이 그대로 남는다("미룸"). 대기 값은 쓰거나(T10·T11) 버릴 때(④)만 빈다.
- **N-E1-04** (버림 T7·T18) 대기 값은 PUZZLE·RESULT에만 있을 수 있어(쓰는 길이 퍼즐을 떠나는 길) T7(WORLD_MAP·HUB 출발)·T18(흐름 허브 전환 실패 — 이미 비움) 버림은 방어 줄이다. T18은 시험이 "대체 월드맵 Route에 흐름 args 없음"으로 본다.
- **N-E1-05** (흐름으로 처음 온 섬) 그 섬 허브에 처음 오는 길이 월드 완료 흐름이면(월드맵 → 스테이지 목록으로만 깬 경우) **첫 진입 기록만 남기고 오프닝은 틀지 않는다**(완료 컷신 → 끝 화면·월드맵이 바로 이어져 오프닝을 끼우면 아이가 섬을 보기도 전에 떠난다 — 오프닝은 월드맵 🎬 「처음 이야기」로).
- **N-E1-06** (쓸 때 그 월드에 못 들어감) 이번 실행 진입 실패 등으로 그 월드에 들어갈 수 없으면 월드맵으로 가고 흐름은 버린다(DEBUG 한 줄 — 다시 보기로 볼 수 있다).
- **N-E1-07** (끝 화면 입력·값) 0.5 s 지킴이는 **단추 누름에도** 건다(누르던 손 — RB-10과 같은 뜻). 지킴이 안의 Esc는 삼킨다(아무것도 안 함). 바탕 어디를 눌러도(지킴이 뒤) 월드맵. 별 = 진행 보기 전체 별 합(`total_stars` — 쉬는 중 섬 별 포함, "진행 보기 전체"), 끝낸 섬 = **등록 월드 중** 완료 수 / 등록 월드 수. 그림 = 별 셋(움직임 줄이기 = 처음부터 끝 모양).
- **N-E1-08** (문장) 「마지막 이야기」는 7자 — 버튼 범주 ko 상한 6(UX-A07)을 넘어 ko 문장을 **「끝 이야기」**로 했다(키 이름 `core.ui.map.story_complete`는 제안 그대로, en "Last story"). 정본 UI_UX_SPEC 2.4절 다시 보기 행의 글을 맞출지 — Q-E1-1. 🎬 이모지는 글꼴에 없어 이야기 아이콘 + 글(N-H15와 같음).
- **N-E1-09** (고르기 칸) UIManager 모달이 아니라 **월드맵 화면 안의 작은 칸**(🎬 단추 바로 위, 화면 밖으로 나가면 안으로) — 모달로 올리면 월드맵이 맨 위가 아니게 되어 3D·이름표가 멈춘다. 열린 동안 칸 밖 누름은 칸을 닫기만 한다(아래 단추를 누르지 않음). 섬을 바꾸면(카드 다시 그림) 닫힌다.
- **N-E1-10** (보상 한 줄의 근거) 보상 화면은 다시 계산하지 않고 `GameManager.get_pending_world_complete()`를 읽는다 — 정본은 이 조회를 "시험·진단용"이라 적었다(CR-E1-2: "보상 화면 한 줄·시험·진단").
- **N-E1-11** (hidden_when 평가) visible_when이 **없으면 충족으로** 본다(옛 코드는 빈 사전을 평가해 숨김이었다 — 단계 0 파서가 hidden_when만 있는 소품을 허용하므로). 둘 다 없는 소품은 부팅 검증이 막는다(그래도 오면 보임).
- **N-E1-12** (견본 월드) 실제 W1은 `completion`에 `cutscene`·`finale`이 없다 → 정본대로 **흐름 없음(지금 흐름 그대로)**이고 대체 카드는 나오지 않는다(지시문 "W1 = 대체 카드"를 "선언은 있는데 훅이 없는 월드 = 대체 카드"로 읽었다). 그래서 시험 견본 = 실제 W1을 메모리 출처(뿌리 `res://modules` — 허브 씬·자산·오프닝 훅은 디스크 그대로)로 읽어 **world.json `completion`만** `{type: stages_count, count: 1, cutscene?, finale?}`로 바꾼 것 + 대체 카드용 훅 선언 `ending_card`(manifest 선언·메모리 원문만 — 디스크에 없어 로드 실패 → 대체 카드, 로캘 카드 키 2). 선언 없는 꼴(실제 W1과 같은 데이터)은 셸 시험 ⑤가 본다.
- **N-E1-13** (더한 공개 보조 — 정본에 없는 이름) 허브: 흐름 단계 조회 · 컷신 오버레이 조회 · 끝 화면 조회 · 허브 변화 한 칸 보임 계산(정적) / 끝 화면: 보인 값 · 지도 단추 · 연출 중 · 열린 시간 · 입력 받음 · 그림 멈춤 · 연출 끝내기 · 숫자 계산(정적) / 월드맵: 이야기 갈래 · 고르기 칸 열기·닫기·조회 / 보상 화면: 이야기 대기 조회. ARCHITECTURE 7.2절 P5 블록의 끝 화면 시그니처(`closed()` · `setup(services, args)` · 화면 ID `ending`)는 그대로.

## 4. C4(별항구) 엔딩 컷신 훅 계약 — 이 구현이 기대하는 것

- world.json: `completion.finale: true` · `completion.cutscene: "<script_id>"` · manifest `scripts[]`에 그 `script_id`(hook = cutscene). 선언이 없으면 끝 화면만(컷신 없이).
- 훅은 `CutsceneContext.trigger`가 world_complete일 때 엔딩을 튼다(처음 흐름과 월드맵 「끝 이야기」 다시 보기 둘 다 같은 trigger). 같은 스크립트를 오프닝에도 쓰면 trigger로 가른다.
- 끝나면 반드시 `finish()`(안 부르면 60 s 뒤 Core가 강제 종료하고 끝 화면으로 — 대체 카드는 다시 틀지 않음). 건너뛰기 = Core가 `on_skipped` 뒤 바로 끝 화면.
- 훅을 쓸 수 없을 때만 대체 카드 = 로캘 키 `space_adventure.cutscene.<script_id>.1`부터 빈 번호 전까지(모듈 말풍선 범주 40/90 · 문장 규칙) — 있으면 좋다(없으면 카드 없이 바로 끝 화면).
- 순서 = 마지막 미션 NPC 완료 대사(`outro_keys` — s12가 미션 마지막이면) → 엔딩 컷신 → Core 끝 화면 → 월드맵. 끝 화면·월드맵 이동은 Core 몫(훅이 흐름을 부르지 않는다). 컷신 뒤 보코는 생성 지점.

## 5. 변이(시험 판별력) — `build/scratch/p5e1/mutate.py`(커밋 안 함): 한 번에 하나 고치고 관련 시험만 돌린 뒤 되돌림

뜻을 바꾼 제품 줄 하나 → 그 갈래를 보는 시험(셸 시험은 그 갈래 시험만 남기고 나머지는 `--ignore`)이 **모두 잡았다**(살아남은 변이 0/19). M10·M17은 바꾼 꼴이 안 쓰는 변수 경고(오류)로 스크립트가 깨져 판별이 아니므로 컴파일되는 꼴 M10b·M17b로 다시 돌렸다.

| 변이 | 파일 | 실패한 시험(이름) |
|---|---|---|
| M01 규칙 5가 `world_completed`를 채우지 않음 | 보상 계산기 | 보상 단위 2 · 셸 4(흐름이 아예 안 생김) |
| M02 T8이 선언(cutscene·finale)을 보지 않음 | GameManager | t8 표 시험 · 셸 ⑤ 선언 없는 월드 |
| M03 T10이 대기 값을 무시(다음 스테이지 열기) | GameManager | t10 둘 · t18 · 셸 ① |
| M04 T9 다시 하기가 대기 값을 지움 | GameManager | t9 · 셸 ③ |
| M05 T11 메인 메뉴가 버리지 않음 | GameManager | t11 메인 메뉴 |
| M06 빈 `world_completed`가 대기 값을 덮어씀 | GameManager | t9(다시 성공 뒤) |
| M07 흐름 끝에 월드맵을 요청하지 않음 | 허브 | 셸 ①(⏭ 뒤 월드맵) |
| M08 완료 컷신 trigger = world_intro | 허브 | 허브 셋 · 셸 ① |
| M09 미션 대사를 건너뜀 | 허브 | 허브 순서 시험 |
| M10b hidden_when 무시 | 허브 | 허브 hidden_when(그려진 visible·충돌) |
| M11 끝 화면 0.5 s 지킴이 없음 | 끝 화면 | 셸 ②(이른 Enter) |
| M12 끝 화면 별 = 0 | 끝 화면 | 셸 ②(그려진 "모은 별 3개") |
| M13 고르기 칸 ↓ 초점 고리 없음 | 월드맵 | 셸 ④(키보드 길) |
| M14 보상 화면 이야기 한 줄 없음 | 보상 화면 | 셸 ①(그려진 한 줄) |
| M15 월드맵에 마지막 이야기 갈래 없음 | 월드맵 모델 | 셸 ④ |
| M16 T6c args에 trigger 없음 | GameManager | t6c · 셸 ④ |
| M17b 허브가 다시 보기 trigger 인수를 무시 | 허브 | 허브 다시 보기 |
| M18 끝 화면이 움직임 줄이기를 무시 | 끝 화면 | 끝 화면 움직임 줄이기 |
| M19 끝 화면 단추가 closed를 내지 않음 | 끝 화면 | 끝 화면 단추 |

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor beddddf HEAD` | 종료 0 |
| `BOKO_GODOT_HOME=build/scratch/p5e1/home tools/ci/g --headless --path . --import` → `--script res://tools/ci/check_scripts.gd` | 종료 0 · `CHECK files=592 errors=0` |
| `tools/ci/run_tests.sh --add` 단위 2 + `test_game_manager.gd` | `33 test cases | 0 errors | 0 failures` |
| `run_tests.sh --add tests/integration/explore/test_world_complete_hub.gd` | 처음 2 실패(대체 카드 없음 — 시험 서비스 언어가 OS 언어 en_KR이라 카드 키가 없었다 · int에 assert_object) → 시험에서 ko로 고정·단언 고침 → `6 test cases | 0 errors | 0 failures` |
| `run_tests.sh --add tests/integration/ui/test_world_complete_flow.gd` | `7 test cases | 0 errors | 0 failures`(19.3 s) |
| `run_tests.sh --add tests/integration/ui/test_ending_screen.gd` | `2 test cases | 0 errors | 0 failures` |
| `python3 build/scratch/p5e1/mutate.py …`(5절) | 변이 19 모두 잡힘(각 변이 뒤 파일 되돌림 — 작업 트리 깨끗 확인) |
| `tools/ci/run_ci.sh --phase 4`(커밋 `b243700`, 깨끗한 트리) | run `20261211T145332Z-b243700-7lr5` — `CI_VERDICT RESULT: FAIL failed_checks=4` = V2·V5·V7(내 시험 하나 — 하나뿐인 이야기 시험이 클릭 뒤 3틀을 기다리는 사이 전환이 월드맵 화면을 지워 지워진 객체를 불렀다: 시험 타이밍, 제품 결함 아님) · R3(창 모드 9 — 예상). 그 밖 전부 PASS(V6 `xml=1495`·L1·T1·M1~M7·S1·R1 `required=645 missing=0`·R4 657·G1) |
| 고침(`902824d`) 뒤 흐름 셋 2회 | `15 test cases | 0 errors | 0 failures` × 2 |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `902824d`, 깨끗한 트리)** | run **`20261211T151739Z-902824d-lq2k`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드, 예상). C6 `1495 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(1244.7 s — 기준선 1467 + 새 28) · V1~V12 PASS · PI · L1 `violations=0 files=683` · T1(brand·i18n·scene_perf·asset) · M1~M7·S1 PASS(`checks=157 stages_solved=12`) · **R1 `required=645 missing=0`** · R2 · R4 `planned_total=657` · R5 · G1 `dirty=False` |
| R1 · R2 · 계획 ID 추출 | R1 종료 0(`R1 ALL PASS` checks=192) · R2 종료 0 · `PLANNED_TESTS RESULT: PASS total=657 r4=pass` |

## 7. 변경 요청 · Queen 결정 요청

- **CR-E1-1**(정본 동기화 — ARCHITECTURE GM-8 한 줄) "HUD가 끝 화면을 띄우고 … open_world_map" → "허브가 신호를 내고 탐험 HUD(UI 호스트)를 거쳐 끝 화면을 띄우고 …"(N-E1-01). 탐험 HUD 쪽으로 옮기길 원하면 HUD 소유자에게 같은 동작(신호 구독 → 끝 화면 → T5)을 넘기면 된다 — 허브 쪽 몇 줄만 빼면 됨.
- **CR-E1-2**(정본 동기화 — ARCHITECTURE 5.14.2 코드 블록 주석) `get_pending_world_complete` = "보상 화면 한 줄 · 시험 · 진단"(N-E1-10) · 7.2절 P5 블록에 N-E1-13 보조 이름 기록 여부.
- **Q-E1-1**(N-E1-08) 고르기 칸 ko 「끝 이야기」(버튼 6자 상한) 승인 — 아니면 정본 2.4절 글 「마지막 이야기」에 맞춰 버튼 범주 예외(text_limits)를 Queen이.
- **Q-E1-2**(N-E1-05) 흐름으로 처음 온 섬에서 오프닝을 틀지 않는 것 승인.
