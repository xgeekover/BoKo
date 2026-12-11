# Phase 5 메모 — P5-I 단계 3 원형 재실행 · 4월드 시험 (작업자 메모, 정본 아님)

> 지시: Queen → P5-I(2026-12-12). 읽은 것: `PHASE5_STEP3_BRIEF.md` 1·2·4절 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `PHASE5_PLAN.md`(작업 분해 3단계 · 부록 B·C) ·
> `PHASE5_SURVEY_TESTS.md` C절 · `PHASE5_SURVEY_STRUCTURE.md`(단계 3 행 · B.16) · `PHASE5_NOTES_T.md` · `PHASE5_NOTES_I0.md` · BRIEF D-095~D-099 ·
> 콘텐츠 메모 `PHASE5_NOTES_{C2,C3,C4,CQ}.md`·월드 짝 문서 3(가지 `p5-content-docs` — `git show`로 읽음) · TEST_PLAN 3.15·5.7절 · MODULE_SYSTEM 8.3·12.3절.
> 기준 = main `ec71a0c`(Core 0.2.0 동결 + 4월드 데이터). 소유 = `tests/**`(견본 `tests/fixtures/modules/**`는 정리 제안만) · TEST_PLAN 해당 행 · 이 메모.
> **Core 파일·`modules/**`·`tools/development/**`는 고치지 않았다.** 임시 파일 = `build/scratch/I/`(git 무시). Godot은 Queen "CI 끝" 뒤에만 돌렸다.

## 1. 진행 표

| # | 브리프 2절 | 상태 | 커밋 |
|---|---|---|---|
| 1 | `content_rules.json` W2~W4 행 · `release_worlds` 4 · CT 단언 수 | 코드 끝 · 실행 대기 | `e5821dd` |
| 2 | 부록 B 원형 재실행 + 숨은 P5 몫 | 코드 끝 · 실행 대기 | `e5821dd` |
| 3 | 독립성 4구성(MT-006·MT-007) | 코드 끝 · 실행 대기 | `e5821dd` |
| 4 | W2~W4 처음부터 끝까지(headless) | 코드 끝 · 실행 대기 | `e5821dd` |
| 5 | 견본 정리 | 목록 · 바꿀 수 있는 것 바꿈 · 삭제 = Queen 결정 요청 | `e5821dd` |
| 6 | 새 시험 ID | 만들지 않음(계획 ID 657 불변 — 5절) | — |
| 검증 | `run_ci.sh --phase 5` · `--rehearsal` · R1·R2 | 대기("CI 끝") | — |

## 2. 원형 표 — "변형 → 원형"(보고서 "변형 실행" 표의 원형 칸 원본)

`바꿈` = 같은 함수 본문을 원형 입력으로(머리 주석 `P4 변형` 삭제 — VR-4) · `더함` = 원형을 더하고 변형도 남김(남긴 이유 열) · 결과 = 실행 대기.

| ID | 파일 · 함수 | P4 변형 입력 | 원형 입력(P5-I) | 바꿈/더함 | 판정 강화(공허 통과 금지) |
|---|---|---|---|---|---|
| MT-002 | `tests/module/test_module_loading.gd` `test_shipped_and_fixture_modules_all_load_full` | W1 + `valid` + `p3_engine`, F1 끔 | 실제 `res://modules` 4 + `rehearsal/`(리허설 실행이면 그 루트 뺌 — E-3) · **CLI `--all --profile full`과 같은 조립**(GodotModuleProbe F1·F2 · 해답 검사 F3 · set_mode · FileAssetStats F4 · 디버그 B*) | 바꿈 | 열거 = 기대(`ids_of`) · 출시 4 ⊆ loaded · `solved_stages` = `stage_list`(모듈마다) |
| MT-006 | `tests/integration/module/test_module_discovery.gd` | 메모리 견본 4 | 실제 4 — 새 기록 출처 `RecordingResModuleSource`(제품 ResModuleSource 읽기 그대로 + 경로 호출 기록) · `module_filter` 모듈마다 | 바꿈(변형 남길 이유 없음 — 같은 일을 실제 파일로) | 다른 모듈 폴더 아래 **모든 경로 호출**(read_text·존재·나열·씬) 0 · 그 모듈은 read_text > 0 · 오류 0 |
| MT-007 | `test_module_loading.gd` `test_removing_one_module_leaves_the_others_identical` | 메모리 견본 4, 엄격 같음 | 실제 4에서 하나씩 뺀 4구성(같은 기록 출처에서 그 폴더만 감춤) · 허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고(reason not_loaded)뿐 | **더함** — 변형은 ID 없는 `test_removing_one_fixture_module_leaves_the_others_identical`(허용 차이 없는 엄격 판정 — 해금 사슬 없는 모듈) | 허용 경고를 덜어 낸 항목 = 문자 그대로 같음 · 상태 loaded · 뺀 폴더 호출 0 · world.json 해금이 뺀 모듈을 가리키는 월드는 그 경고 ≥ 1(데이터에서 셈) · 허용이 한 번도 안 쓰이면 실패 |
| MT-150 | `tests/integration/module/test_module_registry_flow.gd` | W1 + valid 둘 + 깨진 견본 | 실제 4 + 깨진 견본 하나(썸네일 없음 — MT-040 꼴) | 바꿈 | 출시 4 ⊆ loaded |
| RW-T16 | `tests/unit/progression/test_reward_calculator.gd` | W1 + 견본 W2 | 실제 W2 world.json 해금 + **실제 사슬 전부**(월드마다 문지기 스테이지 성공 = 그 월드 하나만 · 그 앞 스테이지 = 아무것도) | 바꿈 | 사슬 수 ≥ 출시 − 1 |
| IT-SM-08 | `tests/integration/stage/test_stage_mission_flow.gd` | 견본 W2 | 실제 W2(기대 조건 = 그 world.json) + 사슬 다음 칸(W3·W4 locked · 미충족 = 각 world.json) | 바꿈 | 다음 칸 수 ≥ 출시 − 2 |
| IT-MR-01 | `test_module_registry_flow.gd` | (숨은 몫) W1 하나 | 실제 4: 등록 = 열거 ⊇ 출시 · 차례 = 데이터(map.order → id, 시험이 따로 정렬) · **그린 이름표를 쪽마다**(「▶」 실제 단추 — Compact 한 쪽 4개, 리허설 5개면 2쪽) | 바꿈 | 그린 것 = 카드 질의 = 등록 |
| IT-MR-02 | 〃 | 실제 W1 ↔ 견본 W2 | 실제 W1 ↔ 실제 W2: 허브 경로 = W2 manifest `entry_scene`(파일에서) · W2 NPC 앵커 마커 전부 | 바꿈 | — |
| IT-MR-03 | 〃 | 견본 W2와 10회 | 실제 W2와 10회(8 MiB 한도 그대로) | 바꿈 | — |
| LK-T04 | `tests/integration/scene/test_scene_transition_leaks.gd` | 실제 W1 ↔ 견본 W2 | 실제 W1 ↔ 실제 W2 · B 루트 = `res://modules/<W2>/` 단언 | 바꿈 | — |
| SCN-04◐ | `tests/scenario/test_w1_playthrough.gd`(+ 창 짝 `tests/ui/test_w1_playthrough_windowed.gd` 루트만) | "W2 열림" = 견본 카드 | 실제 W2 카드 열림 + 그린 이름표 · 사슬 다음 칸(W3·W4) 끝에도 locked | 바꿈 | — |
| CT-T07 | `tests/module/test_content_rules.gd` | 견본 대체 루트 | 실제 W1~W4 world.json — 다음 월드는 `res://modules`에서만(대체 루트 지움) · 표 행끼리 사슬 일치 | 바꿈 | 다음 월드 대조 ≥ 1 |
| CT-T08 | 〃 + `content_rules.json` | `release_worlds` = W1 | `release_worlds` = 출시 4 | 바꿈 | — |
| UX-A10 | `tests/integration/ui/test_puzzle_board_fit.gd` | (숨은 몫) W1 12 | 등록된 모든 월드 44 × 해상도 17(같은 판정 — ≤ 8×8 칸 크기 · 모든 보드 꼭짓점 · 8 초과 = 보고 줄) | 바꿈 | 기대 판정 수 = 스테이지 데이터 보드 크기로 따로 셈 · 출시 4 모두 |
| UX-A08 | `tests/integration/ui/test_puzzle_layout.gd` | (숨은 몫) W1 12 | 등록된 모든 월드 44(W4 함수 영역·변수 띠 첫 실제 퍼즐) | 바꿈 | 방문 수 = 스테이지 수 × 조합 |
| SCN-05 | `tests/scenario/test_learning_objectives.gd` | (숨은 몫) W1 주제 5 | **원문 주제 19**(W1 5 · W2 4 · W3 5 · W4 5 — PRD REQ-WORLD-005·008·011·014 → 월드 파일 2.1절 "원문 주제" 열) + 월드 차례로 44 스테이지를 공개 흐름(편집 연산 — 함수·변수 포함)으로 끝내며 달성 계산 | 바꿈 | 주제 수 = 19 · 표에 없는 월드 = 경고 · 출시 4 모두 |

## 3. CT — 행과 실제로 본 것

- 행 값 = 콘텐츠 메모 제안 그대로: W2 = C2 8절 5번 · W4 = C4 CR-C4-6(`two_new_blocks_reason` s05·s06·s08·s09·s11 — 짝 문서 4절 사유 문장) · W3 = C3 메모에 제안 행이 없어 **월드 파일 4절 표**에서(일반 s01~s09 = 도입·연습 · s01·s02 새 블록 2개 사유 = 4.1·4.2절 문장). 공통: `board_min [3,3]`·`board_max [12,12]`(CT-T01 "짧은 변 ≥ 3" — Q-P5-10) · `height_max 4` · `goals_met_stages []` · 해금 = GAME_DESIGN 7.1절.
- CT-T05 셈 = 숫자 칩(`value_number`, `counts_as_block = false`) 제외(D-099) — `two_new_blocks_reason`도 그 셈으로 적었다(W4 s05 = `value_variable`·`variable_change` 2개).
- 시험마다 본 수를 로그 한 줄로 찍게 했다(공허 통과가 아님을 보이려고). 파이썬 대조(같은 판정을 옮긴 scratch 스크립트 — 예측)와 실행 값:

| ID | 본 것(파이썬 예측) | 실행 |
|---|---|---|
| CT-T01 | 월드 4 · 스테이지 44 · 위반 0 | 대기 |
| CT-T02 | 칸 1,397 · 위반 0 | 대기 |
| CT-T03 | 표 44 = stage_list 44 | 대기 |
| CT-T04 | 도입·연습 40(11 + 9 + 9 + 11) · 모두 `max_blocks` = par + 2 | 대기 |
| CT-T05 | 새로 나온 블록 29 · 2개짜리 8(W1 s02 · W3 s01·s02 · W4 s05·s06·s08·s09·s11) · 위반 0 | 대기 |
| CT-T06 | 본 스테이지 2(W1 s01·s02 — 다른 월드는 빈 목록) | 대기 |
| CT-T07 | 해금 대조 7(자기 4 + 다음 3) · 다음 월드 3 · 스테이지 가리킴 6 · 도전 참조 0 | 대기 |
| CT-T08 | 행 4 · 출시 4 · 모듈 4 · 표 밖 모듈 0 | 대기 |

## 4. W2~W4 처음부터 끝까지 (headless — `tests/scenario/test_w2_w4_playthrough.gd`, 계획 ID 없음)

- 꼴 = SCN-04 그대로(ScenarioDriver — 화면 단추 `pressed` · 입력 의도 · 편집 연산). 더한 도우미: `ProgramFill`(기준 해답 **전체** — main·함수·변수를 편집 연산으로: 잠긴 시작 함수·미리 만든 변수는 그대로 — SCN-04도 이것으로 바뀜, main만인 W1은 같은 결과) · ScenarioDriver `main_menu_to_world_map` · `world_map_drawn` · `reward_drawn` · `world_complete_flow`.
- 시작 저장 = `p4_w1_through_s10.json` + 그 섬 해금 사슬의 앞 스테이지 기록(데이터에서 셈 — W3 = W2 s01~s09, W4 = W2 s01~s09 + W3 s01~s09). W1 → W2 해금 길은 SCN-04가, 여기는 W2 → W3 · W3 → W4를 실제로 연다.
- 그린 값: 월드맵 이름표 별 글(0/3n → 3n/3n) · ✓ 표시 · 위 띠 별·코인 · 카드 별 · 🎬 다시 보기(다시 볼 이야기가 있는 섬만) · 보상 그린 별 3개 · 코인 글 · "섬에 이야기가 기다려!" 한 줄(이야기 있는 섬의 마지막 스테이지만) · 끝 화면 제목·별·섬 수. 실제 목적지: 「새 섬으로」 → 월드맵 · 연 섬 카드 open·새 섬 · 월드 완료 흐름 → (W2) 완료 컷신 끝까지(훅 실행 — 대체 카드 아님) → 월드맵 · (W4) 컷신 → 끝 화면 → 「월드맵」 · (W3) 「섬으로」 → 허브 완료 대사.
- 허브 변화: 미션마다 `hub.state_props`(visible_when · hidden_when)를 시험이 따로 평가한 기대값과 그 허브가 켠 소품이 같은지.
- 창 모드 짝: 만들지 않았다 — 창 GUI 대본은 자동 대리 점검(P5-D `auto_playcheck`)이 맡는다. 실행 = 대기.

## 5. 견본 정리 (`tests/fixtures/modules/p4_w2/sample_w2`)

실제 W2가 병합돼 `TestModuleRoots` 규칙 ②로 이미 **어느 시험도 견본을 싣지 않는다**(실제 W2가 있으면 견본 루트를 뺀다). 원형 시험은 견본 루트를 넘기지 않게 바꿨다. 남은 곳:

| 곳 | 지금 | 제안(견본을 지우면) |
|---|---|---|
| `tests/support/test_module_roots.gd` | 규칙 ① 리허설 중복 · ② 견본 W2(`SAMPLE_W2_ROOT`·`STAND_INS`·`w2_id`·`w2_root`·`w2_is_sample`) | ②만 지움 — `w2_id()` = `robo_factory`(또는 호출처를 `release_worlds`로) · ①은 G-3에 필요 — 남김 |
| `tests/support/p4_shell.gd` `W2_ROOT` · `tests/integration/ui/{screen_tour,test_menu_p4}.gd` `W2_ROOT` · `tests/support/p4_world_fixture.gd` `SAMPLE_W2_ROOT` | 상수만 남음(루트 목록에서는 뺐다 — 이번 커밋) | 상수 지움 |
| `tests/integration/ui/test_puzzle_translation_keys.gd` `test_sample_w2_module_texts_within_limits`(ID 없음) | 견본 문장만 따로 본다 — 견본 자체의 시험 | 견본과 함께 지움(실제 W2 문장은 UX-A07이 본다) |
| 머리 주석: `test_shell_windowed.gd`·`test_screen_hit_areas.gd`·`test_uxh_check.gd`(일부)·`test_menu_p4.gd` | "견본 W2 = 잠김 카드" 문구 | 문구만 "실제 W2~W4 잠김 카드"로 |
| `tools/development/auto_playcheck/p4_plans.gd` · `run_p4_flow.sh`(P5-D 소유) | `--module-root=…/p4_w2` | P5-D에게(이미 브리프 3절 1) |
| 메모리 견본 `sample_w2`(`P4WorldFixture.W2` · `test_fh_menus` `MEM_W2`) | 폴더 견본이 아님(메모리 — 스테이지 한 장 단위 시험) | 그대로 |
| `tests/fixtures/modules/p4_exec/exec_world` | 견본 W2를 이름만 바꾼 사본(R3-E1 씬 — IT-MR-05) | 그대로(독립 사본) |

- 견본이 **꼭 필요한** 시험(실제 모듈로 재현 못 하는 꼴): 없음(위 문장 보조 시험은 견본 자체를 보는 것뿐).

## 6. 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/I/planned.json` | `PLANNED_TESTS RESULT: PASS total=657 r4=pass` |
| CT 파이썬 대조(scratch — Godot 없이 시험 판정을 옮긴 예측) | 3절 표 |
| (Godot — "CI 끝" 뒤) | 대기 |

## 7. 정본과 다르게 한 곳 · 내가 정한 것 (N-I)

| # | 무엇 | 왜 |
|---|---|---|
| N-I01 | W2~W4 대본에 계획 ID를 만들지 않음(SCN-04 같은 ID 없이 — 계획 ID 657 불변) | 브리프 2-6 "필요하면" — 판정이 SCN-04 꼴 + 그린 값으로 충분하고, 게이트 필수 집합을 바꾸는 것은 Queen 몫(Q-I-1) |
| N-I02 | MT-002를 CLI FULL 조립(GodotModuleProbe 포함)으로 | 정본 12.3절 "`--all --profile full`" — P4 변형은 F1을 껐다(프로브가 없었음). 같은 판정이 시험 프로세스 안에서 |
| N-I03 | MT-006 판정 = 다른 모듈 폴더 아래 **모든 경로 호출** 0(read_text만이 아니라) | 정본 "read_text 호출 0"보다 넓게(약하게 하지 않음) |
| N-I04 | 시작 저장(W3·W4)을 시험이 데이터에서 만든다(견본 파일을 셋 더 두지 않음) | 해금 사슬이 바뀌어도 시험이 따라감 — "이미 있던 저장 파일" 입력(P4Shell save_text)과 같은 자리 |

## 8. Core 결함 · 콘텐츠 결함

- (실행 대기)

## 9. Queen 결정 요청

- **Q-I-1**: W2~W4 처음부터 끝까지(headless)에 계획 ID를 줄지(예: SCN 군 새 ID — 그러면 `--phase 5` 필수 집합 +n, TEST_PLAN 3.14절·합계).
- **Q-I-2**: 견본 `p4_w2/sample_w2` 삭제(5절 표 — 지우면 같은 커밋에 규칙 ② · 상수 · 견본 문장 보조 시험).
