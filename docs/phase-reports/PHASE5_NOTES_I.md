# Phase 5 메모 — P5-I 단계 3 원형 재실행 · 4월드 시험 (작업자 메모, 정본 아님)

> 지시: Queen → P5-I(2026-12-12). 읽은 것: `PHASE5_STEP3_BRIEF.md` 1·2·4절 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `PHASE5_PLAN.md`(작업 분해 3단계 · 부록 B·C) ·
> `PHASE5_SURVEY_TESTS.md` C절 · `PHASE5_SURVEY_STRUCTURE.md`(단계 3 행 · B.16) · `PHASE5_NOTES_T.md` · `PHASE5_NOTES_I0.md` · BRIEF D-095~D-100 ·
> 콘텐츠 메모 `PHASE5_NOTES_{C2,C3,C4,CQ}.md` · 월드 짝 문서 3 · TEST_PLAN 3.14·3.15·5.7절 · MODULE_SYSTEM 8.3·12.3절 · WF-03.
> 기준 = main `ec71a0c` → Queen "CI 끝" 뒤 `ac17ae7` 병합(`b209c16`). 소유 = `tests/**`(견본 `tests/fixtures/modules/**`는 정리 제안만) · TEST_PLAN 해당 행 · 이 메모.
> **Core 파일·`modules/**`·`tools/development/**`는 고치지 않았다**(변이 시험의 `modules/` 임시 변경은 되돌림 — 커밋 없음). 임시 파일 = `build/scratch/I/`(git 무시).
> Godot은 Queen "CI 끝"(4월드 리허설 run `20261211T203746Z-ec71a0c-v1d0`) 뒤에만 돌렸다.

## 1. 진행 표

| # | 브리프 2절 · Queen 지시 | 상태 |
|---|---|---|
| 1 | `content_rules.json` W2~W4 행 · `release_worlds` 4 · CT 단언 수 | 끝 — 3절 |
| 2 | 부록 B 원형 재실행 + 숨은 P5 몫 | 끝 — 2절(UX-A08만 실패 — Core 결함 CD-I-1, 11절 · 나머지 실행·통과) |
| 3 | 독립성 4구성(MT-006·MT-007) | 끝 — 2절 |
| 4 | W2~W4 처음부터 끝까지 = **SCN-07**(Queen Q-I-1) | 끝 — 4절 |
| 5 | 견본 정리(Queen Q-I-2 = 지금은 남김) | 남은 사용처 표 — 5절 |
| 6 | 새 계획 ID SCN-07 → TEST_PLAN v0.7.20 · 657 → **658** · `--phase 5` 필수 653 → **654** | 끝 — 6절 |
| PR1 | 리허설 다섯째 카드(쪽 넘김) — IT-MR-01 | 고침 — 2절 · 7절 |
| 검증 | 고친 시험 · 변이 · `run_ci.sh --phase 5 --rehearsal` · R1·R2 | 7·8절 |

## 2. 원형 표 — "변형 → 원형"(보고서 "변형 실행" 표의 원형 칸 원본)

`바꿈` = 같은 함수 본문을 원형 입력으로(머리 주석 `P4 변형` 삭제 — VR-4) · `더함` = 원형을 더하고 변형도 남김. 결과 = 이 worktree 부분 실행(7절) — 게이트 run은 8절.

| ID | 파일 | P4 변형 입력 | 원형 입력(P5-I) | 바꿈/더함 | 실행에서 본 값 |
|---|---|---|---|---|---|
| MT-002 | `tests/module/test_module_loading.gd` | W1 + `valid` + `p3_engine`, F1 끔 | 실제 `res://modules` 4 + `rehearsal/`(리허설이면 그 루트 뺌 — E-3) · **CLI `--all --profile full` 조립**(GodotModuleProbe F1·F2 · 해답 검사 F3 · set_mode · FileAssetStats F4 · 디버그 B*) | 바꿈 | modules 5 · loaded 5 · 스테이지 46 · solved 46 · 경고 1(W4 s01 `max_functions` — 콘텐츠 의도) |
| MT-006 | `tests/integration/module/test_module_discovery.gd` | 메모리 견본 4 | 실제 4 — 기록 출처 `RecordingResModuleSource`(제품 ResModuleSource 읽기 그대로 + 경로 호출 기록) · `module_filter` 모듈마다 | 바꿈(변형을 남길 이유 없음) | 4구성 모두 등록 1 · 다른 폴더 경로 호출 0 · 자기 폴더 read_text 14~16 · 오류 0(경고 = 앞 월드 해금 대상 없음) |
| MT-007 | `test_module_loading.gd` | 메모리 견본 4, 엄격 같음 | 실제 4에서 하나씩 뺀 4구성(같은 기록 출처에서 그 폴더만 감춤) · 허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고(reason not_loaded)뿐 | **더함** — 변형 = ID 없는 `test_removing_one_fixture_module_leaves_the_others_identical`(허용 차이 없는 엄격 판정 — 서로 가리키지 않는 모듈) | 허용 경고 3(W1 뺌 → W2 · W2 → W3 · W3 → W4 — 데이터 사슬 그대로) · 그 밖 문자 그대로 같음 · 뺀 폴더 호출 0 |
| MT-150 | `tests/integration/module/test_module_registry_flow.gd` | W1 + valid 둘 + 깨진 견본 | 실제 4 + 깨진 견본 하나(썸네일 없음 — MT-040 꼴) | 바꿈 | loaded = 출시 4 · `sky_garden_min` quarantined |
| RW-T16 | `tests/unit/progression/test_reward_calculator.gd` | W1 + 견본 W2 | 실제 W2 world.json + **실제 사슬 전부**(문지기 성공 = 그 월드 하나만 · 바로 앞 스테이지 = 아무것도) | 바꿈 | W2 ← W1 s10 · W3 ← W2 s09 · W4 ← W3 s09 |
| IT-SM-08 | `tests/integration/stage/test_stage_mission_flow.gd` | 견본 W2 | 실제 W2(기대 조건 = 그 world.json) + 사슬 다음 칸(W3·W4 locked · 미충족 = 각 world.json) | 바꿈 | 다음 칸 2 locked |
| IT-MR-01 | `test_module_registry_flow.gd` | (숨은 몫) W1 하나 | 실제 4: 등록 = 열거 ⊇ 출시 · 차례 = 데이터(map.order → id) · **그린 이름표를 쪽마다**(「▶」 실제 단추) | 바꿈 | 등록 = 그림 = W1 · W2 · W3 · W4 |
| IT-MR-02 | 〃 | 실제 W1 ↔ 견본 W2 | 실제 W1 ↔ 실제 W2: 허브 = W2 manifest `entry_scene`(파일) · W2 NPC 앵커 마커 4 | 바꿈 | `res://modules/robo_factory/scenes/hub.tscn` · NpcOtto·NpcDo·NpcRe·NpcMi |
| IT-MR-03 | 〃 | 견본 W2와 10회 | 실제 W2와 10회(8 MiB 한도 그대로) | 바꿈 | node 531 × 10 · 고아 0 · static_mem 증가 약 0.45 MiB |
| LK-T04 | `tests/integration/scene/test_scene_transition_leaks.gd` | 실제 W1 ↔ 견본 W2 | 실제 W1 ↔ 실제 W2 · B 루트 = `res://modules/robo_factory/` | 바꿈 | A 경로 1 → 캐시 놓음 · B 경로 1 |
| SCN-04◐ | `tests/scenario/test_w1_playthrough.gd`(+ 창 짝 루트만) | "W2 열림" = 견본 카드 | 실제 W2 카드 열림 + 그린 이름표 · 사슬 다음 칸 끝에도 locked | 바꿈 | 12 스테이지 · 118 s · W3·W4 locked |
| CT-T07 | `tests/module/test_content_rules.gd` | 견본 대체 루트 | 실제 W1~W4 world.json — 다음 월드는 `res://modules`에서만 · 표 행끼리 사슬 일치 | 바꿈 | 3절 |
| CT-T08 | 〃 + `content_rules.json` | `release_worlds` = W1 | 출시 4 | 바꿈 | 3절 |
| UX-A10 | `tests/integration/ui/test_puzzle_board_fit.gd` | (숨은 몫) W1 12 | 등록된 모든 월드 44 × 해상도 17(판정 그대로 — ≤ 8×8 칸 크기 · 모든 보드 꼭짓점 · 한 변 8 초과 = 보고 줄) | 바꿈 | 측정 748 · 판정 544(데이터로 따로 센 기대와 같음) · 8 초과 10판(9×3·10×3·12×3·7×9·9×7) = 보고 줄 · 실패 0 |
| UX-A08 | `tests/integration/ui/test_puzzle_layout.gd` | (숨은 몫) W1 12 | 등록된 모든 월드 44(W4 함수 영역·변수 띠 첫 실제 퍼즐) | 바꿈 | 방문 44,352 · 미션 다시 보기 528 · **실패 68줄 = Core 결함 CD-I-1**(11절 — xx·큰 글자·Compact 미션 패널 보상 줄) |
| SCN-05 | `tests/scenario/test_learning_objectives.gd` | (숨은 몫) W1 주제 5 | **원문 주제 19**(W1 5 · W2 4 · W3 5 · W4 5 — PRD REQ-WORLD-005·008·011·014 → 월드 파일 2.1절 "원문 주제" 열) + 월드 차례로 44 스테이지를 공개 흐름(편집 연산 — 함수·변수 포함)으로 끝내며 달성 계산 | 바꿈 | 월드 4 · 주제 19 · 44 = 44 |

**쪽 넘김(IT-MR-01 — Queen PR1 지적)**: 정본 = WF-03 "◀ ▶ — 섬이 한 화면(최대 6개)보다 많을 때만" + D-090(P4-FH — Compact 한 쪽 4개, `world_map_screen.gd` `PAGE_SIZE_COMPACT` = 4 · Regular `WorldMapModel.PAGE_SIZE` = 6). headless 창은 1280×720 = Compact → 출시 4개는 한 쪽, 리허설 5개는 2쪽. 제품이 맞다(다섯째 섬은 둘째 쪽) — 시험이 첫 쪽만 보던 것을 고쳤다(쪽마다 「▶」 실제 단추 → 그린 것 = 카드 질의, 다 모은 것 = 등록, 끝나면 「◀」로 첫 쪽).

## 3. CT — 행과 실제로 본 것

- 행 값 = 콘텐츠 메모 제안 그대로: W2 = C2 8절 5번 · W4 = C4 CR-C4-6(`two_new_blocks_reason` s05·s06·s08·s09·s11 — 짝 문서 4절 사유 문장) · W3 = C3 메모에 제안 행이 없어 **월드 파일 4절 표**에서(일반 s01~s09 = 도입·연습 · s01·s02 새 블록 2개 사유 = 4.1·4.2절 문장). 공통: `board_min [3,3]`·`board_max [12,12]`(CT-T01 "짧은 변 ≥ 3" — Q-P5-10) · `height_max 4` · `goals_met_stages []` · 해금 = GAME_DESIGN 7.1절.
- CT-T05 셈 = 숫자 칩(`value_number`, `counts_as_block = false`) 제외(D-099) — `two_new_blocks_reason`도 그 셈으로(W4 s05 = `value_variable`·`variable_change` 2개).
- 시험마다 본 수를 로그 한 줄로 찍는다(공허 통과가 아님). 실행 = 파이썬 예측(같은 판정을 옮긴 scratch 스크립트)과 같다:

| ID | 본 것 |
|---|---|
| CT-T01 | 월드 4 · 스테이지 44 · 위반 0 |
| CT-T02 | 칸 1,397 · 위반 0 |
| CT-T03 | 표 44 = stage_list 44 |
| CT-T04 | 도입·연습 40(11 + 9 + 9 + 11) · 모두 `max_blocks` = par + 2 |
| CT-T05 | 새로 나온 블록 29 · 2개짜리 8(W1 s02 · W3 s01·s02 · W4 s05·s06·s08·s09·s11) · 칩 = `value_number` · 위반 0 |
| CT-T06 | 본 스테이지 2(W1 s01·s02 — 다른 월드는 빈 목록) |
| CT-T07 | 해금 대조 7(자기 4 + 다음 3) · 다음 월드 3 · 스테이지 가리킴 6 · 도전 참조 0 |
| CT-T08 | 행 4 · 출시 4 · 모듈 4 · 표 밖 모듈 0 |

## 4. SCN-07 — W2~W4 처음부터 끝까지 (`tests/scenario/test_w2_w4_playthrough.gd` `test_w2_w4_full_autoplay`, headless)

- 꼴 = SCN-04 그대로(ScenarioDriver — 화면 단추 `pressed` · 입력 의도 · 편집 연산). 월드마다 셸을 새로 띄우고, 한 월드가 막혀도 다음 월드를 돈다. 더한 도우미: `ProgramFill`(기준 해답 **전체** — main·함수·변수를 편집 연산으로: 잠긴 시작 함수·미리 만든 변수는 그대로 — SCN-04·SCN-05도 이것으로, main만인 W1은 같은 결과) · ScenarioDriver `main_menu_to_world_map` · `world_map_drawn` · `reward_drawn` · `world_complete_flow`.
- 시작 저장 = `p4_w1_through_s10.json` + 그 섬 해금 사슬의 앞 스테이지 기록(데이터에서 셈 — W3 = W2 s01~s09 · W4 = + W3 s01~s09). W1 → W2 해금 길은 SCN-04가, W2 → W3 · W3 → W4는 여기서 실제로 연다.

| 월드 | 걸린 시간 | 본 것 |
|---|---|---|
| W2 | 184 s | 미션 5 · 10 스테이지 ★3 · s09 「새 섬으로」 → W3 카드 open·새 섬 · s10 = 이야기 한 줄 → 「섬으로」 → 완료 대사 1 → 완료 컷신 `factory_complete`(훅 — 대체 카드 아님, 22.7 s 끝까지) → 월드맵 · 다시 허브(마지막 소품 GearSpin) · 그린 값 이름표 30/30 · ✓ · 🎬 보임 · 코인 300 → 849 |
| W3 | 141 s | 미션 4 · 10 ★3 · s09 → W4 open·새 섬 · s10 = 이야기 없음 → 「섬으로」 → 허브 완료 대사(지금 흐름 그대로) · 🎬 안 보임 |
| W4 | 232 s | 미션 4 · 12 ★3(함수·변수 해답 편집 연산) · s12 → 완료 대사 → 컷신 `ending`(33.7 s 끝까지) → **끝 화면** 그린 값 "모험을 끝냈어!" · "모은 별 120개"(= 저장 기록 40 × ★3) · "끝낸 섬 1 / 4" → 「월드맵」 → 36/36 · ✓ · 🎬 |

- 허브 변화: 미션마다 `hub.state_props`(visible_when · hidden_when)를 시험이 따로 평가한 기대값 = 허브가 켠 소품(W2 15 · W3 11 · W4 8 노드). 막힘 0 · BokoLog ERROR 0(세 월드 모두).
- 창 모드 짝: 없음(창 GUI 대본 = 자동 대리 점검 P5-D) — TEST_PLAN 창 판정 행 없음.

## 5. 견본 정리 (`tests/fixtures/modules/p4_w2/sample_w2` — Queen Q-I-2 = 지금은 남김)

`git grep -n p4_w2 -- tests tools`(견본 폴더 자체 제외 · main `8b4ef46` 병합 뒤)에 남는 것 — **`tools/` 0줄**(P5-D가 대본에서 견본 루트를 뺐다) · **견본을 실제로 싣거나 읽는 시험은 하나뿐**(아래 첫 줄), 나머지는 규칙 코드·상수·주석:

| 곳 | 종류 | 삭제 때 |
|---|---|---|
| `tests/integration/ui/test_puzzle_translation_keys.gd` `test_sample_w2_module_texts_within_limits`(ID 없음) · `SAMPLE_W2_ROOT` | **견본 폴더를 직접 읽는 시험**(견본 자기 문장 점검) | 견본과 함께 지움(실제 W2 문장은 UX-A07이 본다) |
| `tests/support/test_module_roots.gd` `SAMPLE_W2_ROOT`·`SAMPLE_W2`·`STAND_INS`·`w2_id()`·`w2_root()` 대체 갈래 | 규칙 ②(실제 W2가 있으면 견본을 뺀다 — 지금은 늘 뺌) | 갈래만 지움 — 규칙 ①(리허설 중복)은 G-3에 필요 |
| `tests/support/p4_shell.gd` `W2_ROOT` · `tests/integration/ui/screen_tour.gd` `W2_ROOT` · `test_menu_p4.gd` `W2_ROOT` · `tests/support/p4_world_fixture.gd` `SAMPLE_W2_ROOT` | 쓰지 않는 상수(루트 목록에서는 뺐다) | 상수 지움 |
| 머리 주석: `screen_tour.gd`·`test_fh_menus.gd`·`test_menu_p4.gd`·`test_screen_hit_areas.gd`·`tests/ui/test_shell_windowed.gd`·`test_content_rules.gd`(지운 사실)·`p4_world_fixture.gd` | 문구 | "실제 W2~W4"로 |

- 견본이 **꼭 필요한** 시험(실제 모듈로 재현 못 하는 꼴): **없음** → **삭제 제안**(단계 6 Queen 결정 — 위 표를 한 커밋에). 메모리 견본 `sample_w2`(`P4WorldFixture.W2` · `test_fh_menus` `MEM_W2`)와 `p4_exec/exec_world`(R3-E1 씬 사본)는 폴더 견본이 아니라 그대로.

## 6. 계획 ID 변화 (Queen Q-I-1)

- TEST_PLAN v0.7.20 §3.14 새 행 **SCN-07** `test_w2_w4_full_autoplay` (P5) · headless · REQ-PROC-151, REQ-PROG-002·003 → §3.0 SCN 6 → 7 · 이 문서 241 → **242** · 계획 ID 전체 657 → **658** · `--phase 5` 필수 653 → **654**(P5 8 → 9). 창 판정 행 없음.
- `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/I/planned.json` → `PLANNED_TESTS RESULT: PASS total=658 r4=pass`(SCN-07 = phase 5 · headless · 이름 `test_w2_w4_full_autoplay`).

## 7. 돌린 명령과 결과 (이 worktree — 격리 HOME `build/scratch/I/home`)

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import` | 종료 0 · 새 `.uid` 3 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=635 errors=0` |
| `run_tests.sh --add` CT · 모듈 로딩 · 발견 | 19 testcase · 실패 0(2·3절 값) |
| `run_tests.sh --add` 등록 흐름 · 누수 · 스테이지 미션 · 보상 | 46 testcase · 실패 0 |
| `run_tests.sh --add res://tests/scenario` | 5 testcase · 실패 0(SCN-04 118 s · SCN-05 0.8 s · W2~W4 557 s) |
| `run_tests.sh --add` 보드 맞춤 · 퍼즐 배치 · SCN-07 | UX-A10 통과 4 s · SCN-07 통과 557 s · **UX-A08 첫 실행 = GdUnit 기본 시간 한도 300 s 초과**(44 스테이지 — W1만일 때는 한도 안) → `timeout` 인수 1,500,000 ms(N-I05) |
| 같은 UX-A08 다시(`BOKO_UI_DEBUG=1` — 문제 줄 전부) | 336 s · 방문 44,352 · 미션 다시 보기 528 · **실패 — 68줄, 모두 1280×720 · xx · 큰 글자 · 미션 패널 다시 보기**: 보상 줄(RewardBox)이 카드 아래로 밀림(7 스테이지 — W2 s06 · W3 s03·s05·s07·s09·s10 · W4 s11, s07·s09는 화면 밖까지) → **Core 결함 CD-I-1**(11절). ko·en·Regular·보통 글자는 0 |
| 리허설 흉내(이 worktree `modules/`에 예제 sky_garden 사본 → `--import` → 민감한 suite 8 → 지움 → `--import`) | 61 testcase · 실패 0 — IT-MR-01 그린 이름표 5개(2쪽) = 등록 · MT-002 5 · MT-007 4구성 허용 경고 4(sky_garden ← W1 포함) · SCN-05 표 밖 월드 경고 1 · UX-A10 46 스테이지. `git status` 깨끗(지운 뒤) |
| `check_scripts.gd`(마지막 수정 뒤) | `CHECK files=635 errors=0` |

## 8. 게이트 판정 run

| run | 커밋 | 무엇 | 결과 |
|---|---|---|---|
| `20261211T220942Z-ab99c1e-d9oh` | `ab99c1e`(깨끗한 트리) | `run_ci.sh --phase 5 --rehearsal`(headless) | `CI_VERDICT RESULT: FAIL failed_checks=3` = V2·V5(C6 시험 실패 2) · R3(창 9 not_executed + failed UX-A08). **PR1 PASS** `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0`(쪽 넘김 고침 — Queen 지적 diffs=1 해소) · **CU1 PASS** merges=3 · M3·M6 `modules=4 loaded=4 errors=0 warnings=1 stages_solved=44` · S1 44 · R1 `required=654 missing=0` · R4 658 · L1 · T1 · PI · G1 PASS · testcase 1,600 · C6 1,904 s · PR 1,927 s. 시험 실패 2 = ① `test_ci_selftest.gd` `test_planned_test_names_are_the_first_backtick_pair`(계획 합계 657을 박아 둔 자기 시험 — SCN-07로 658, **시험 준비 쪽 고침** `38ac6d3`) ② UX-A08 = CD-I-1(제품 — 11절) |
| `20261211T231512Z-ef05e2d-fetm` | `ef05e2d`(main `8b4ef46` 병합 뒤 · 깨끗한 트리) | `run_ci.sh --phase 5`(headless) | `CI_VERDICT RESULT: FAIL failed_checks=4` = V2·V5(C6 **시험 실패 1 = UX-A08 — CD-I-1**) · R3(창 9 not_executed + failed UX-A08) · PR1 `not_run`(`--rehearsal` 안 줌 — 브리프 4절 그대로). 그 밖 전부 PASS — CU1 merges=3 · M3·M6 `modules=4 loaded=4 errors=0 warnings=1 stages_solved=44` · S1 44 · R1 `required=654 missing=0` · R4 658 · L1(files=725) · T1 · PI · G1 · testcase 1,600 · C6 1,882 s. 자기 시험 합계(658) 통과 |

- 창 모드: 이 단계에서 **창 실행을 하지 않았다**(창 짝 시험 없음 — SCN-07은 headless만, 창 짝 시험 `test_w1_playthrough_windowed.gd`은 루트 목록만 바꿈 = 같은 입력). Queen "창 끝" 뒤에도 창을 쓰지 않음.

## 9. 변이 — 판별력 (되돌림 · 커밋 없음)

| # | 일부러 넣은 고장(되돌림 — `git checkout`, 커밋 없음) | 기대 | 결과 |
|---|---|---|---|
| V1 | `content_rules.json` W3 `board_max` → [9,9] | CT-T01만 | CT-T01 FAIL(위반 2 — W3 s01·s03 10×3) · 나머지 CT 통과 |
| V2 | W4 `two_new_blocks_reason`에서 s08 지움 | CT-T05만 | CT-T05 FAIL(위반 1) |
| V3 | W2 `next_world.unlock_rule` → `robo_factory.s08` | CT-T07만 | CT-T07 FAIL(위반 2 — world.json ≠ 표 · 표 사슬 어긋남) |
| V4 | `release_worlds`에 `sky_garden` 더함 | CT-T08만 | CT-T08 FAIL(위반 2 — 표에 없음 · 모듈 없음) |
| V5 | `modules/mystery_forest/manifest.json` `dependencies` = robo_factory | MT-006 · MT-007 | 둘 다 FAIL(W3 필터가 W2를 읽음 · W2를 빼면 W3 상태가 바뀜) · MT-002(다 있음)·엄격 보조(견본) 통과 |
| V6 | (Core 표현 — 임시) `world_hub_controller.gd` 월드 완료 흐름이 끝 화면을 열지 않음 | SCN-07 W4 몫 | SCN-07 FAIL "finale world but no ending screen"(W2·W3 몫은 통과) — 이 실행에서 실패 뒤 빈 사전 읽기 런타임 오류가 하나 더 나와 시험에 그 자리 멈춤을 더했다 |
| V7 | (모듈 데이터 — 임시) W2 s03·s05 `learning.objectives`에서 `obj_count` 뺌 | SCN-05 | SCN-05 FAIL "topic W2 (b) repeat count has no stage" · "objective … has no stage" |

## 10. 정본과 다르게 한 곳 · 내가 정한 것 (N-I)

| # | 무엇 | 왜 |
|---|---|---|
| N-I01 | SCN-07 하나가 세 월드를 차례로(월드마다 셸 새로 — 한 월드가 막혀도 다음 월드) | 계획 ID 하나 = 함수 하나(이름 = 계획 표). 월드별 ID 셋보다 필수 집합 증가 1 |
| N-I02 | MT-002를 CLI FULL 조립(GodotModuleProbe 포함)으로 | 정본 12.3절 "`--all --profile full`" — P4 변형은 F1을 껐다 |
| N-I03 | MT-006 판정 = 다른 모듈 폴더 아래 **모든 경로 호출** 0(read_text만이 아니라) | 정본보다 넓게(약하게 하지 않음) |
| N-I04 | SCN-07 시작 저장(W3·W4)을 시험이 데이터에서 만든다(견본 파일을 더 두지 않음) | 해금 사슬이 바뀌어도 시험이 따라감 — P4Shell save_text "이미 있던 저장 파일" 자리 |
| N-I05 | UX-A08에 시간 한도 인수(1,500,000 ms — SCN-04·창 짝과 같은 방식) | 44 스테이지 × 1,008 방문이 GdUnit 기본 300 s를 넘음 — 판정은 그대로 |

## 11. Core 결함 · 콘텐츠 결함

- **CD-I-1(Core 결함 — 표현, 미션 패널)**: UX-A08 4월드에서 퍼즐 📜 → 미션 패널 다시 보기의 **보상 줄이 보이지 않는다**(카드 아래로 밀림 — 몸통 ScrollContainer 안 셋째 칸이라 아래로 넘겨야 보임).
  - 재현: `BOKO_UI_DEBUG=1 tools/ci/run_tests.sh --report-dir res://build/<…> --add res://tests/integration/ui/test_puzzle_layout.gd` → `test_puzzle_board_not_covered` 68줄. 조건 = Compact 1280×720 · 의사 로캘 xx · 큰 글자 · 목표가 여럿이거나 목표 칩 글이 긴 스테이지(W3 덫 칩 "Reach the flag without pressing the switch" · W4 s11 칩 셋 · W2 s06). 보기: W3 s07 RewardBox y = 695(카드 끝 696 · 화면 720 밖).
  - 원인: `presentation/hud/mission_panel.gd` — 몸통 = [머리 · 할 일(목표 칩) · 보상 · 배울 것]을 한 ScrollContainer에, 높이 = 화면에 맞춰 자름(`_clamp_body`). 할 일 칸이 길어지면 보상 칸이 보이는 자리 밖. W1(목표 1~2 · 짧은 칩)은 같은 조건에서 들어갔다.
  - 판정은 UX-A08 정의 그대로(보상 줄이 카드·화면 안 — `mission_panel_problems` 머리 주석) — 약하게 하지 않았다. ko·en·Regular·보통 글자 = 0줄.
  - 제안(단계 6 Core PATCH — Queen): 보상 칸을 할 일 칸 앞으로 · 또는 보상 칸을 몸통 밖(단추 줄 위)에 고정 · 또는 Compact에서 칩 글 한 줄 줄임. 콘텐츠 쪽(칩 문구 줄이기)은 en 64자 상한 안이라 결함이 아니다.
- 콘텐츠 결함: **없음**(SCN-07 · SCN-05 · CT · UX-A10 모두 데이터 그대로 통과).

## 12. Queen 결정 요청

- (받음) Q-I-1 = SCN-07 줌 · Q-I-2 = 견본 지금은 남김(5절 = 삭제 제안).
- **Q-I-3**: CD-I-1 처리 — 단계 6 Core PATCH(제안 셋 중) 또는 다른 판정(예: D-059처럼 xx·큰 글자 갈래를 보고 줄로)인지. 그때까지 UX-A08은 C6에서 **실패 1**로 남는다(판정 그대로).
