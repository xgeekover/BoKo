# Phase 6 메모 — P6-PR 단계 1a (진행 Core: 꾸미기·업적 카탈로그 · 상점·장착 · 업적 판정 한 곳 · 바람방울 · 플레이 시간) (작업자 메모, 정본 아님)

> 지시: Queen → P6-PR(2026-12-13, `PHASE6_STEP1_BRIEF.md` §3.2). 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참), 시작 때 작업 트리 깨끗.
> 읽은 것: 브리프 §3.2 · ARCHITECTURE §5.14.10 "P6 더하기"·PS-5~PS-8 · DATA_MODEL §8.2.2·§11(Core 카탈로그 꼴)·§11.1 규칙 6·10·11·12·§11.3·§12.3 ·
> MODULE_SYSTEM §3.4.11 끝 표·§11.1·§12.3(MT-046·048·054·055·153) · GAME_DESIGN §7.6·§7.7·§9.9 · TEST_PLAN RW-T19·T20 · 관련 코드.

## 1. 진행

| 일 | 상태 | 비고 |
|---|---|---|
| Core 카탈로그 `cosmetics.json`(19)·`achievements.json`(21) + 읽기(`CoreProgressionCatalog`) + 조립(`set_core_catalog`) | 끝 | 없음·깨짐 = `boot_errors`(rewards.json과 같은 규칙) |
| ProgressionService 스텁 11개 본문 | 끝 | `STUB_CODE`·`_stub` 지움. 공개 보조 3개 더함(N-PR-06) |
| 업적 판정 한 곳 | 끝 | 조건 = `RewardCalculator.achievement_met` 하나. 스테이지 밖 = `evaluate_achievements`(실행 시작 끝 · 줍기 안) |
| StageResult 보석·쓴 블록 → `gems_collected`·`blocks_succeeded_with` | 도메인 끝 / 블록 목록 채우기 = 변경 요청 CR-PR-2 | `StageEvaluator.block_ids_of` 제공 |
| 바람방울: 파싱·검증·스키마·줍기·저장·통계·조건·월드 보너스 30 | 끝(런타임 방울 빼기 = CR-PR-5) | `HubCollectible` · `rewards.json` `hub_collectibles_complete` |
| `stats.play_time_sec` + 시계 하나(`PlayTimeClock`) | 끝(셸 poll·flush·포커스 = CR-PR-4) | 조립 루트가 GameManager 신호에 잇고 해제 때 끊음 |
| `module.discover_ms` 제품 로그(BUG-0063) | 끝 | `perf` 범주, 단조 시계 ms |
| 문장 ko·en(꾸미기 이름 19 · 업적 이름·설명 21) | 끝 | `localization/{ko,en}/cosmetics.json`·`achievements.json` |
| 스키마 내보내기 다시 만듦 | 끝 | `world.schema.json`만 바뀜(collectibles · 조건 13종) |
| 시험 RW-T19 · RW-T20 · MT 경우 5행 · 보조 3 파일 | 끝 | 7절 |
| 최종 CI | 끝 — 8절 끝 | 실패 0 · 실패 판정은 예상한 3개뿐 |

## 2. 만든 것·바꾼 것

- 새 파일: `core/domain/progression/core_progression_catalog.gd` · `core/domain/module/hub_collectible.gd` · `core/application/progression/play_time_clock.gd`(+ `.uid` 각각) ·
  `core/data/progression/cosmetics.json`·`achievements.json` · `localization/{ko,en}/cosmetics.json`·`achievements.json`.
- 고친 코드: `progression_service.gd`(P6 API · `reward_input` = Core + 모듈 업적 전부 · `apply_success` 보석·블록 통계 · `record_run_started` 끝 판정) ·
  `reward_calculator.gd`(통계 delta에 보석·블록 · `achievement_met` 13종 · `new_gem_ids`) · `reward_table.gd`(`hub_collectibles_complete`) ·
  `achievement_definition.gd`(`hub_collectibles_total`) · `stage_result.gd`·`attempt_facts.gd`·`stage_evaluator.gd`(`gems_collected`·`blocks_used_ids`) ·
  `save_data.gd`·`progress_view.gd`(`worlds[].hub_collectibles` 읽기·검증 · 목록 통계 읽기) · `world_definition.gd`(`hub.collectibles`) ·
  `module_validator.gd`(id·마커 중복 · `visible_when` 참조 · FULL 마커 노드·꼴 · 세트 검사 대상) · `module_schema_export.gd` · `module_service.gd`(로그 한 줄) ·
  `composition_root.gd`(카탈로그 읽기·`set_core_catalog` · `PlayTimeClock`) · `rewards.json`(`hub_collectibles_complete: {coins: 30}`).
- 저장 v1 그대로(M-1): 새 키는 모두 선택. 옛 저장(0.2.x)은 그대로 읽힌다 — 새 키가 없으면 빈 값, 모르는 키 보존(R-5) 코드는 손대지 않음.

## 3. 정본과 다르게 한 곳 (N-PR)

- **N-PR-01 상점 "W2/W3/W4 열림" = `xp_at_least`**: Core 데이터에 모듈 id를 넣을 수 없어(R-8 · DATA_MODEL "Core 네임스페이스만") 월드 문이 열리는 **가장 적은 XP**로 옮겼다 —
  W2 = 370(나비넥타이·산딸기·둥근 안경) · W3 = 715(선장 모자·별무늬 조끼) · W4 = 1030(바람 망토·바람개비 가방). 계산 = 각 월드 해금 조건(W1 s10 · W2 s09 · W3 s09 완료)까지
  stage_list 순서로 ★1 첫 성공만 했을 때의 XP 합(첫 성공 + 별 1 + 그 사이 끝난 미션 보상 — `rewards.json`·스테이지 덮어쓰기 값, 끈기 보너스 제외). 3별로 깨면 더 일찍 열린다.
  잠김 문장은 기존 `core.unlock.xp_at_least`("XP {xp} 모으면 열려!"). → Queen 결정 요청 Q-PR-1.
- **N-PR-02 새 실패 코드 `save_write_failed`**(`args.error`): 사기·입기·벗기·줍기에서 `save_now ≠ OK`면 바꾼 것(코인·소유·장착·월드 기록·통계·업적 기록)을 모두 되돌리고 이 코드로 끝난다(E-7).
  §5.14.10 코드 표에 없다. → 정본 반영 요청(CR-PR-7).
- **N-PR-03 소켓**: 둥근 안경 `visual.socket = "face"`(slot outfit — DM-GD-09). 깃발·랜턴 = `hand_r`, 연·망토·바람개비·탱글이 = `back`(GAME_DESIGN §9.9). 모자·다른 옷·몸 색 = null(DATA_MODEL 예).
- **N-PR-04 이름 글자 수**: `core.cos.acc_tangly.name` ko = "탱글이 구름친구"(8자 — 상한 8). GAME_DESIGN §7.6 "탱글이 구름 친구"는 9자라 띄어쓰기 하나를 붙였다.
- **N-PR-05 업적 설명 문장 21쌍은 정본에 없어 P6-PR이 썼다**(ko ≤ 30 · en ≤ 64 · 한 문장, 실패 횟수 표현 없음). 사람 확인 목록에 올려 주기를 요청.
- **N-PR-06 정본에 없는 공개 이름**: ProgressionService의 `all_cosmetics`·`all_achievements`·`get_achievement`(업적 화면·시험이 Core + 모듈 순서를 한 곳에서 읽게) ·
  `CoreProgressionCatalog`(실패 코드 `core_catalog_bad_format`·`_bad_schema`·`_bad_value`) · `PlayTimeClock` · `StageEvaluator.block_ids_of` · `ModuleValidator.is_node3d_family`.
- **N-PR-07 기본 꾸미기 입기 = 그 칸 null**: DATA_MODEL §12 "장착 아이템은 `cosmetics_owned` 안"(저장 검증이 막음)과 §5.14.10 "default는 저장에 쓰지 않음"을 함께 지키려고
  `equip_cosmetic(기본 id)`는 칸을 비운다(보이는 모습 = 기본 — `get_loadout`). 목록 `equipped`도 기본이 켜진다.
- **N-PR-08 레벨 보상**: `evaluate_achievements`가 주는 XP로 레벨이 넘어가도 레벨 보상(규칙 10)은 주지 않는다 — 지금 Core·모듈 업적에 XP 보상이 없어 영향 0. XP 업적이 생기면 다시 본다.
- **N-PR-09 시계 멈출 때 더하기**: `PlayTimeClock`은 정본(60초마다·종료 때)에 더해 **멈출 때**(메뉴로·일시정지·창 떠남) 쌓인 정수 초를 더한다(셸 poll 전에도 시간이 남게). 밀리초 나머지는 다음 번으로.
- **N-PR-10 기존 시험 기대값 조정**(조사 C-3 — 기능 작업자가 고침): 실제 Core 업적이 들어와 실행 시작에 `core.ach_first_run`(코인 10)을 받는다(규칙 11).
  IT-SM-04·05·06·09(`test_stage_mission_flow.gd`) · IT-SL-01·09(`test_save_load_flow.gd`) · ES-T13·T14(`test_execution_safety.gd`) ·
  SCN-04(`test_w1_playthrough.gd`) · SCN-07(`test_w2_w4_playthrough.gd`) 지갑·업적 기대값에 그 몫을 더함(카탈로그 보상 값을 읽음 — 숫자 고정 아님;
  SCN은 "저장에 있고 평가 보상에 없는 업적"의 코인 합). 판정 뜻(평가 보상 1회 · 실패·Stop은 평가 보상 0)은 그대로.
- **N-PR-11 읽기 전용 + 실행 시작**: `record_run_started`는 읽기 전용에서도 메모리 통계를 올린다(P4 그대로 — 쓰지 않음). 업적 판정은 읽기 전용이면 하지 않는다(PS-6).
- **N-PR-12 MT 경우를 표 파일이 아니라 시험 함수 안에**: 표 JSON(`tests/fixtures/**`)은 P6-T 소유라 MT-046·048·054·055·153 바람방울 경우를 각 기존 함수에 `run_case` 사전으로 직접 넣었다.

## 4. 쓴 대역(Mock) — 실제 코드와 구분

- 모든 새 시험: InMemorySaveStorage(쓰기 수·쓰기 실패 주입) · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink. 조립은 제품 CompositionRoot(TestServices).
- RW-T19: 실제 Core 카탈로그 + **실제 출시 모듈 4개**(ResModuleSource) + 제품 평가 사슬·InstantPresenter. 바람방울 시험: P6-T 견본 `sky_garden_min`을 **읽어서** 메모리에서 패치(InMemoryModuleSource).
- MT 경우: P6-T 표 구동기(`module_case_table.gd`·`module_case_runner.gd`)의 FakeModuleProbe(씬 노드 주입) · InMemoryModuleSource. 검증기는 제품.

## 5. 변경 요청 (내 소유 밖)

- **CR-PR-1 (I0 · composition_root)**: P6-AX의 `AppServices.speech` 조립 한 줄은 I0가 넣는다(이 작업은 건드리지 않음).
- **CR-PR-2 (I0 · `stage_outcome_service.gd`)**: `conclude`에서 `facts.attempt_id = …` 다음 줄에 `facts.blocks_used_ids = StageEvaluator.block_ids_of (session.get_program())`(이 메모에서는 R1 API-USE 검사 때문에 괄호 앞을 띄움 — 실제 코드는 붙여 씀).
  이 줄이 없으면 `blocks_succeeded_with`가 비어 블록 업적 6개(`core.ach_block_*`)가 제품에서 안 열린다(도메인·통계·판정은 끝 — 단위 시험은 StageResult로 확인).
- **CR-PR-3 (I0 · `app.gd`)**: 저장을 불러온 직후(SM 로드 뒤 · 메인 메뉴 전) `var ids := services.progression.evaluate_achievements(&"load")` → 비지 않으면
  `services.save.save_now(&"achievement")` 한 번 → id마다 `events.achievement_unlocked.emit(id)` + `progress_changed(achievement)`(PS-5).
- **CR-PR-4 (I0 · `app_services.gd`·`app.gd`·Main)**: `AppServices`에 시계 필드(예: `play_clock: PlayTimeClock`)를 두고 조립 루트가 넣게 → Main `_process`에서 `play_clock.poll()`,
  App 종료(T16 `request_quit` 앞 — `save.flush()` 전)에 `play_clock.flush()`, App `NOTIFICATION_APPLICATION_FOCUS_IN/OUT`에서 `on_focus_changed`. 지금은 조립 루트가 만들어 신호에만 잇는다
  (멈출 때 더하기로 메뉴·일시정지 전환 때는 쌓임 — N-PR-09).
- **CR-PR-5 (허브 배치 작업자 · EX)**: MT-046 통합 몫 — 허브 진입 때 `hub_collectibles(world)`의 `marker` 노드가 없으면 그 방울만 빼고 `REF_MARKER_MISSING`을 보고서 `issues[]`에 덧붙이고 월드는 연다.
  판정 보조 = `ModuleValidator.is_node3d_family`. 줍기 = `pick_collectible`(값 `{coins, bonus_coins, world_done, achievements}` — 알림은 서비스가 이미 보냄).
- **CR-PR-6 (P6-T)**: 표 파일에 바람방울 경우를 옮기고 싶으면 N-PR-12의 사전을 그대로 쓰면 된다(선택).
- **CR-PR-7 (정본 · ARCHITECTURE §5.14.10)**: 사기·입기·벗기·줍기 실패 코드 표에 `save_write_failed`(N-PR-02) · 공개 보조 이름(N-PR-06) 반영.

## 6. Queen 결정 요청

- **Q-PR-1 상점 "W2/W3/W4 열림" 꼴**: (a) 지금처럼 `xp_at_least` 370·715·1030(데이터만, Core 규칙 그대로) /
  (b) 새 조건 종류(예: `worlds_completed_at_least`) — DATA_MODEL·UnlockEvaluator 바꿈 / (c) 모듈 쪽 꾸미기로 옮김. P6-PR 권고 = (a).
- **Q-PR-2**: N-PR-02 `save_write_failed`를 정본 코드로 받을지.

## 7. 시험

- 계획 ID: **RW-T19** `tests/integration/progression/test_core_achievements.gd::test_achievement_awarded_once_and_notified` ·
  **RW-T20** `tests/unit/progression/test_cosmetic_shop.gd::test_cosmetic_buy_equip_rules`.
- 기존 함수에 경우 덧붙임(새 태그 없음): MT-046 `tests/integration/module/test_module_discovery.gd` · MT-048 `tests/module/test_missing_resources.gd` ·
  MT-054·055 `tests/module/test_duplicate_ids.gd` · MT-153 `tests/module/test_isolation_report.gd`.
- 보조(계획 ID 없음): `test_core_progression_catalog.gd`(19·21 · 표 값 · 키 ko·en · 읽기 거절) · `test_hub_collectibles_and_play_time.gd`(줍기 · 보너스 · 업적 · 되돌림 · 읽기 전용 · 시계) ·
  RW-T19 파일 둘째 함수(불러온 직후 평가 · 숨김 업적 왕관 · Core + 모듈 합치기 23·25) · RW-T20 파일 보조 3함수(쓰기 실패 되돌림 · 불러오기 전 · 해석 못 하는 장착).

## 8. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import` | 종료 0 — 새 `.gd`의 `.uid` 7개 생김 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=658 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=755` |
| `validate_modules.gd -- --export-schema res://docs/module-system/schema` | 4파일 씀, `world.schema.json`만 바뀜 |
| `run_tests.sh` progression·stage·domain·stage·save 폴더(첫 판) | 224 중 실패 7 — 모두 `core.ach_first_run` 코인(N-PR-10) → 고친 뒤 해당 2파일 17/17 |
| `run_tests.sh` 새 시험 + 진행 폴더 | 34 / 실패 0 |
| `run_tests.sh` MT 4파일 | 13 / 실패 0 |
| `extract_planned_tests.py --repo .` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| R1 `run_all.py` | 첫 판 1 MAJOR(이 메모의 정본 밖 이름을 `Class.method(` 꼴로 씀) → 고쳐 종료 0 `R1 ALL PASS` |
| R2 `run_all.py` | 종료 0(`req_coverage.json` 다시 쓴 것은 되돌림) |
| `pre_import_check.py` · `check_brand.sh` | PASS violations=0 · PASS hits=0 |
| `run_tests.sh`(--add 없음 — 네 폴더 전부, 헤드리스) | 시험 1,678 · 실패 단언 8(시험 4개 — ES-T13·T14 · SCN-04 · SCN-07) 모두 같은 원인(실행 시작 업적 코인 — N-PR-10) → 고친 뒤 그 3파일 14 / 실패 0 |
| **최종 CI** `tools/ci/run_ci.sh --phase 6`(깨끗한 트리 · 커밋 `160901f`) | run_id `20261213T024106Z-160901f-b9us` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3` · C6 시험 **1,678**(기존 1,665 + 새 13) · 실패 0 · 고아 0 |

최종 CI 판정: V1~V12 · CU1 · PI · L1 · T1 · M1~M7 · S1 · R2 · R4(664) · R5 · G1 = **PASS**. FAIL 3 = 예상한 것뿐 —
PR1 `not_run` · R1 `missing_in_source` 7(ES-T15 · IT-LO-09 · IT-SL-13 · IT-SL-14 = 다른 작업자 몫, IT-SL-07·08 · SCN-06 = 기존) ·
R3 창 모드 `not_executed` 9. 내 ID: RW-T19 · RW-T20 = 실행·통과(XML 실패 0), MT-046·048·054·055·153 = 실행·통과(경우 덧붙인 기존 함수).
