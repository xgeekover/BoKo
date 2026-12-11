# P5-PA 조사 — Phase 5 게이트·시험·CI (2026-12-11, 읽기 전용 조사)

> **Phase 5 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 게이트·시험·CI, 2026-12-11). Queen이 대조해 `PHASE5_PLAN.md`를 썼다. **결정은 `PHASE5_PLAN.md`와 BRIEF D-094·D-095가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점 기준.

- 범위: 시험·게이트·CI 관점만(구조 설계·콘텐츠·작업 분해는 P5-PB 몫). 저장소는 읽기만 했다(Godot 미실행 · git 쓰기 0 · `build/`는 읽기만).
- 기계 근거
  - `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json` → `PLANNED_TESTS RESULT: PASS total=656 r4=pass`(CE 241 · MS 163 · UX 11 · TP 241). Phase별: P1 118(창 3) · P2 9(창 2) · P3 301(창 4) · P4 217 · **P5 7**(MT-160~164 · MT-170 · MT-171, 모두 headless) · P6 3 · P8 1.
  - `check_required_tests.py <scratch>/run_p5 --phase 5 --repo .`(스크래치 실행 폴더에 `planned_tests.json`만 넣음 — XML 없음이라 R3는 의미 없음) → `required=652 missing=4` · `missing_in_source: MT-163, MT-164, MT-170, MT-171` · `removed_since_last_gate: []`(비교 = `evidence/P4/20261211T094528Z-6de6498-cm6w/planned_tests.json`). 같은 방법으로 `--phase 4` = required 645 · missing 0(P4 보고와 같음).
  - P4 게이트 실행 폴더 `build/ci/20261211T094528Z-6de6498-cm6w/`의 `run.json`·`results.xml`(읽기만)로 단계·suite 시간을 셈.
- 표기: **(추정)** = 코드·문서로 확인하지 않은 판단. 줄 번호는 2026-12-11 파일 기준.

---

## A. 게이트 판정표 — 기준 단위(G-RULE-7)

정본: 원문 §13 Phase 5(ORIGINAL_SPEC L838~853 — 게이트 4줄) → TEST_PLAN §6.2 P5 행 L927~931(REQ-PROC-151~154, 방법 모두 "자동", 실기기 ✘) · PRD L1036~1039 수용 기준 · MODULE_SYSTEM §8.3(L1355~)·§9.5(L1431~1452)·§10.2~10.3(L1475~1513)·§12.3 MT 표 · ARCHITECTURE §13 P5 행(L3249).
전제(G-RULE-2, TEST_PLAN L878): 커밋된 깨끗한 트리에서 `run_ci.sh --phase 5 --windowed` → `CI_VERDICT RESULT: PASS`(G1 포함). **지금 `tools/development/run_windowed_gate.sh` L29는 `--phase 4`로 박혀 있다**(P5용으로 바꿔야 함).

### A-1. 기준별 요구 · 지금 있는가(코드 확인)

| 게이트 · 기준 | 요구 ID · 도구 · 문서 | 지금 상태(코드) | 사람 몫 |
|---|---|---|---|
| **151 4개 월드 정상 등록** ① `check_modules.sh --all` PASS | C5 `tools/ci/check_modules.sh --all --profile full`(ci_pipeline.py L138~140) → judge_ci.py `check_m`(L417~453) M1~M7 | **있음**. P4 게이트 C5 = 2.2 s(모듈 1). 세트 모드 `validate_set`(core/application/module/module_validator.gd L106~127)은 `REF_UNLOCK_TARGET_MISSING`만 본다 — `set_mode`·builtin이면 **오류로 격상**(L115). `ID_DUPLICATE_MODULE`은 ModuleService L225~255 | 없음 |
| 151 ② loaded 4 | MODULE_SYSTEM §9.5 L1448 "`--all` PASS + loaded 4" | **판정기가 "4"를 보지 않는다**: M5(judge_ci L444) = 보고서 `modules` 수 = `modules/` 폴더 수 ∧ 표식 `errors=0`. 오류 0이면 quarantined·disabled_dependency가 생길 수 없어(둘 다 오류 동반 — MODULE_SYSTEM L106) loaded = 폴더 수는 성립하지만, **폴더가 3개여도 PASS**. 이름·개수 고정 확인은 CT-T08(출시 4개 월드가 `res://modules`에 있는지 — test_content_rules.gd L198~221)뿐인데 지금 표 `release_worlds` = W1 하나(content_rules.json L5) | 없음 |
| 151 ③ MT-002 | MS §12.3 L1644: 실제 `res://modules`(4) + `rehearsal/` → FULL → 4(+1) loaded·기준 해답 전부 통과 | **P4 변형**(tests/module/test_module_loading.gd L47~48: W1 + `valid/` + `p3_engine`). `tests/fixtures/modules/rehearsal/` **없음** | 없음 |
| 151 ④ IT-MR-01 | TEST_PLAN §3.6 L383 "Phase 5부터 4개, 리허설 루트면 +1" · PRD L1036 "월드 선택에 표시" | 카드 수 = 등록 수 판정은 있음. 그러나 **L245 `assert_array(registered).is_equal(["adventure_island"])` — W1 하나로 고정**(W2 모듈이 들어오는 순간 실패). 보조 순서 시험 L255~258도 견본 W2 이름을 고정 | 없음 |
| 151 ⑤ CT-T01~T08 4개 월드 전부 | TEST_PLAN §3.15 L596~609 · `tests/module/content_rules.json` | 시험 8개 있음(모듈 열거 + 표 구동). **표 = W1 행만**(`worlds.adventure_island`), CT-T07은 견본 루트 대체(L9~11 `P4_VARIANT_ROOTS`), CT-T08은 `release_worlds` 1개 — W2~W4 행·`release_worlds` 4 필요 | 없음 |
| **152 모듈 검증 기능 정상** ① MT 163 전부 통과(R 게이트) | `--phase 5`에서 MT 163이 모두 필수(P1 1 + P4 155 + P5 7) | 태그 159 — **MT-163·164·170·171 소스 없음**. MT-160~162는 P4가 앞당김(tests/unit/tools/test_module_cli.gd L49·78·97) | 없음 |
| 152 ② G′ MT-180~195(재현 포함) | MS §12.3 G′ | P4 필수로 이미 통과(P4 게이트) | 없음 |
| 152 ③ 검증 7항목마다 오류 견본 존재 | PRD L1037 · MS §3.3 표(L254~) 7행(Manifest·필수 리소스·씬 참조·Stage ID 중복·의존성·Core 버전·데이터 구조) | **판정 도구 없음**(grep "7항목" — 해당 시험 0). 견본 폴더는 있음: `manifest_cases` · `resources_missing` · `scenes_bad` · `dup_module` · `deps` · `version_cases` · `structure_cases` → 대응표만 있으면 판정 가능(E-14) | 없음(대응표 확인은 Queen) |
| **153 모듈 간 독립성** ① MT-006 | MS L1648: 실제 4개, `module_filter=[x]` 4번, 다른 디렉터리 `read_text` 0 | **P4 변형**(test_module_discovery.gd L56~57 — InMemory 견본 4개) | 없음 |
| 153 ② MT-007 | MS L1649: 하나씩 뺀 4구성 → 남은 모듈 보고 항목이 전체와 동일(`load_order` 제외) | **P4 변형**(test_module_loading.gd L137~138). **원형은 정본 그대로면 실패한다**(E-1 — 잠금 해제 사슬 경고) | 없음 |
| **154 콘텐츠 추가 시 기존 월드 영향 없음** ① G-1 `CORE_UNTOUCHED RESULT: PASS`(콘텐츠 PR마다) | MS §10.3 L1506 · TEST_PLAN L215 | **도구 없음** — `tools/ci/check_core_untouched.sh` 파일 없음(find 0) | 없음 |
| 154 ② G-2 그 커밋에서 CI 전체 PASS | MS L1507 · TEST_PLAN L215 | CI는 있음. 단 콘텐츠 커밋에서 **지금 시험들이 깨진다**(C-4 — 견본 W2 이름 충돌·W1 고정 단언) | 없음 |
| 154 ③ G-3 `PLUG_REHEARSAL RESULT: PASS` | MS L1508(worktree + `rehearsal/sky_garden` 복사 → import → `--all` → 테스트 → ①~④ 비교) | **도구 없음**(`PLUG_REHEARSAL`은 문서 2개에만 — grep), 견본 `tests/fixtures/modules/rehearsal/` 없음, 예제 원본 `docs/module-system/examples/sky_garden/`은 있음 | 없음 |
| 154 ④ MT-170 · ⑤ MT-171 | MS L1861·1862 | 둘 다 소스 없음. MT-171 = 견본 커밋 3종(모듈만 추가 PASS / `core/` 한 줄 FAIL / **기존 모듈 수정 FAIL**) | 없음 |
| (C9 연결) G-1·G-3 표식을 C9가 판정 | TEST_PLAN L215 "세 표식 줄은 C9 판정 항목에 추가된다" · MS §9.5 L1446 "Phase 5부터 리허설 작업을 추가" | **§4.2 판정 표(L706~)에 행 없음 · judge_ci.py에 검사 없음 · ci_pipeline.py에 단계 없음** | — |

**사람 몫**: REQ-PROC-151~154 행에는 없다(전부 자동 — TEST_PLAN L928~931). 게이트 행 밖에서 P5에 걸리는 사람 일: MAN-SAFE-01(SAFE-802 "P4·P5·P6" — 월드별 콘텐츠 적합성, 작성자 아닌 사람, TEST_PLAN L1050) · 새 월드 화면 기준 그림(W2 순회 — "사람 확인 요청") · (선택) 새 월드 IP·아트 리뷰. G-RULE-3(L879): P4에서 이름 지정 승인으로 넘어온 기준(REQ-PROC-144 ③ 판정 불가 · 141 ③ · 144 ②④ 사람 확인 대기 — D-092)은 **P5 보고서에 "미해결 게이트"로 다시 적어야 한다**.

### A-2. 행 판정 예상(G-RULE-7 — 가장 나쁜 기준 값)

| 행 | 자동만으로 닿는 값 | 막는 것 |
|---|---|---|
| 151 | 통과 가능 | W2~W4 모듈 · IT-MR-01 열거화 · CT 표 4행 · MT-002 원형(+ rehearsal 견본) |
| 152 | 통과 가능 | MT-163·164·170·171 구현 · ③ 대응표(도구 또는 보고서) |
| 153 | 통과 가능 | **MT-007 기대 문구 결정(E-1)** — 정본 그대로면 원형이 3/4 구성에서 실패 |
| 154 | 통과 가능 | 도구 2개(G-1·G-3) + C9 연결 + 콘텐츠 PR 절차(E-7) + 견본 이름 충돌 해소(C-4) |

### A-3. E 게이트 증거(TEST_PLAN §5.6 L826~) — P5 보고서에 있어야 할 것

- VR-4 "변형 실행" 표: C절 P4 변형 12 ID + 숨은 P5 몫(UX-A10 전 월드 · IT-MR-01 · SCN-05 19주제) 행마다 원형 run_id. ※ §5.6이 적은 `check_required_tests.py --evidence`는 **여전히 코드에 없다**(인수 `--phase`·`--repo`만, L148~157) → Queen 수작업.
- G-1: 콘텐츠 병합마다 `CORE_UNTOUCHED RESULT:` 줄(병합 커밋·base·head) 목록 · G-3: 리허설 로그 + `PLUG_REHEARSAL RESULT:` 줄 · `verdict.json` SHA-256.
- 측정(기록형 — 게이트 아님): PERFORMANCE_PLAN L680 P5 행 = 4개 월드 부팅 `module_discover_ms` ≤ 300 ms(L413 예산) · BENCH-03 월드맵 · 리허설 모듈 넣기 전후 부팅 시간 비교.
- 사람 확인 대기: MAN-SAFE-01(새 3월드) · P4에서 넘어온 목록.

---

## B. 필수 ID 수(`--phase 5`) — `check_required_tests.py`로 계산

| 구분 | 수 | 근거 |
|---|---|---|
| P1 | 118(창 3: IT-SL-04 · IT-LO-06 · IT-LO-08) | `phase ≤ N ∧ adopted`(check_required_tests.py L177) |
| P2 | 9(창 2: SCN-01 · SCN-02) | 〃 |
| P3 | 301(창 4: UX-A03 · UX-A09 · ES-T05 · SCN-03) — INST-T01·T02 포함(`plan_decisions.json` `"INST": "adopted"`, 접두 키) | 〃 |
| P4 | 217 — RW-T08 포함(`"RW-T08": "adopted"` — D-073) | 〃 |
| P5 | 7(MT-160~164 · MT-170 · MT-171, 모두 headless) | extract_planned_tests.py `MT_P5 = range(160,172)` L33(MT 165번~169는 계획에 없음 — 범위만 넓음) |
| **합계 required** | **652** | 스크래치 실행 재현 |
| 조건부 보류 | 0 | `conditional_pending: []` |
| 창 모드 required | **9**(P5 새 창 ID 0) | R3는 창 ID를 `gdunit_wnd/` XML에서만 찾음(L191) → `--windowed` 없으면 R3 FAIL |
| 지금 소스에 없는 필수 | **4**: MT-163 · MT-164 · MT-170 · MT-171 | `missing_in_source` |
| 면제 | 0(`tests/waivers.json` `waivers: []`) | |
| 사라진 ID 경고 | 0(P4 게이트 증거 656과 같음) | `removed_since_last_gate: []` |

- **R 게이트가 잡지 않는 P5 요구**(ID 수에 안 보임): ① P4 변형 12 ID의 원형화(태그·함수 이름은 그대로라 R1~R3는 이미 통과 — 원형으로 바꿨는지는 VR-4 표로만 보인다) ② UX-A10 전 월드 · SCN-05 19주제 · IT-MR-01 4개(ID 그대로, 입력만 넓어짐) ③ G-1·G-3 표식(지금 C9 밖) ④ JSON Schema 내보내기(계획 ID 없음 — D-5).
- R5: TP-SOLVE 태그 함수 1(MT-120) · SOLVE_CASE 수 = stage_list 합(44 예정)은 C7 S1이 자동으로 따라간다(변경 불필요).

---

## C. 변형 원형 재실행 의무(VR-4, TEST_PLAN §5.7 L831~862)

### C-1. P4가 만든 변형 — 원형 P5(PHASE4_REPORT §3.2 · PHASE4_PLAN 부록 B-2 L179~189 · TEST_PLAN L854~862 · 시험 머리 주석 grep `원형은 P5` 9파일)

| ID | 파일:줄(태그) | 지금 입력 | 원형 입력 | 원형에 필요한 것 |
|---|---|---|---|---|
| MT-002 | tests/module/test_module_loading.gd:48 | `res://modules`(W1) + `fixtures/modules/valid` + `p3_engine`, FULL 세트 | 실제 `res://modules` 4개 + `rehearsal/` | W2~W4 · `tests/fixtures/modules/rehearsal/sky_garden`(없음) · 리허설 때 같은 id 중복 처리(E-3) |
| MT-006 | tests/integration/module/test_module_discovery.gd:57 | InMemory 견본 4개(sky_garden_min·alpha·beta·engine_lab), filter 4번 | 실제 4개(열거 — TEST_PLAN L214), filter 4번, 다른 폴더 읽기 0 | 실제 모듈을 기록형 소스로 싣는 길(지금 `ModuleFixturePatcher.load_base` 방식 그대로 가능 — 추정) |
| MT-007 | test_module_loading.gd:138 | 같은 견본 4개, 하나씩 뺌 | 실제 4개, 하나씩 뺀 4구성 | **기대 문구 결정**(E-1) |
| MT-150 | tests/integration/module/test_module_registry_flow.gd:91 | W1 + `valid` + 깨진 sky_garden_min → loaded 3 고정 목록 | 실제 4 + `resources_missing` 하나 → 4 loaded · 1 quarantined · 메인 메뉴 · 보고 파일 | 고정 목록 → 열거 |
| RW-T16 | tests/unit/progression/test_reward_calculator.gd:389 | `P4World` 출처 = W1 + 견본 `p4_w2/robo_factory` | 실제 `robo_factory` world.json 해금(W1 s10) | 실제 W2 · 견본 루트 제거(C-4) |
| IT-SM-08 | tests/integration/stage/test_stage_mission_flow.gd:358 | 〃 | 〃 | 〃 |
| IT-MR-02 | test_module_registry_flow.gd:268 | 실제 W1 ↔ 견본 W2(`W2_ENTRY` 상수 = 견본 hub 경로 L21) | 실제 W1 ↔ 실제 W2 | 경로를 레지스트리 `entry_scene`에서 읽게 |
| IT-MR-03 | 〃:299 | 견본 W2와 10회 왕복(node_count·고아·static_mem ≤ 8 MiB) | 실제 W2와 10회 왕복 | 실제 W2 허브가 더 무거워 8 MiB 한도 위험(추정) |
| LK-T04 | tests/integration/scene/test_scene_transition_leaks.gd:261 | 실제 W1 ↔ 견본 W2 — **L279가 경로 접두 `res://tests/fixtures/modules/p4_w2/robo_factory/`를 단언** | 실제 W1 ↔ 실제 W2 | 접두 단언을 `res://modules/robo_factory/`(레지스트리)로 |
| SCN-04◐ | tests/scenario/test_w1_playthrough.gd:55(L59 루트 · L160 "W2 열림") + 창 짝(ID 없음) tests/ui/test_w1_playthrough_windowed.gd:43 | W1 12 = 원형, "W2 열림"만 견본 카드 | 실제 W2 카드 열림 | 루트에서 견본 제거 |
| CT-T07 | tests/module/test_content_rules.gd:151(대체 루트 L9~11) | 견본 W2 해금 조건 | 실제 W2~W4 world.json 해금 = 표 `unlock_rule` | 표 W2~W4 행 · 대체 루트 삭제(코드 주석대로 "실제 모듈이 있으면 열거가 먼저" — 저절로 원형) |
| CT-T08 | 〃:198 + content_rules.json L5~6 | `release_worlds` = W1 | 출시 4개 월드 모두 표에 · `res://modules`에 | 표 4행 + `release_worlds` 4 |

### C-2. P1~P3 변형 중 원형(의 일부)이 P5인 것

| ID | 출처 | 지금(P4 원형) | P5 원형 | 필요한 것 |
|---|---|---|---|---|
| **UX-A10** | PHASE3_REPORT L62 "원형 P4·P5" · PHASE3_PLAN L96 "P4(W1)·P5(전 월드)" · 시험 머리 tests/integration/ui/test_puzzle_board_fit.gd L6~7 | W1 12 × 해상도 17 — `W1_ID`·`W1_STAGE_COUNT = 12` 고정(L49~51 · L261 · L274~279) | **모든 월드 44 스테이지 × 17** | 등록 월드 열거로 · W2~W4 보드 5×5~12×12(CT-T01)는 칸 크기 = 보고 줄(UI_UX_SPEC L1314 "10×10~16×16 = 보고 줄"), 꼭짓점은 엄격 |
| (P1) IT-LO-06 등 | 원형 P3·P4·P6 | — | P5 몫 없음 | — |

P1·P2 변형(IT-SL-01~03 · IT-LO-03·06)은 P3·P4에서 원형 완료, P5 몫 없음(PHASE4_REPORT §3.1).

### C-3. 변형 표에 없지만 P5에 입력이 넓어지는 ID(숨은 의무 — PHASE5_PLAN 표에 넣기를 권장)

| ID | 근거 | 지금 | P5 |
|---|---|---|---|
| IT-MR-01 | TEST_PLAN L383 · 시험 L237 "Phase 5부터 4개" | W1 하나 고정 단언(L245) | 4개 열거(+ 리허설 루트 +1) — REQ-PROC-151 ④ |
| SCN-05 | TEST_PLAN L592 "P5부터 원문 월드 주제 19개 전부 — PRD §7.1"(PRD L884) · 시험 머리 tests/scenario/test_learning_objectives.gd L9 | W1 주제 5 · `stages.size() == 12` 고정(L56) | 19주제 표 + 월드 열거(표에 없는 월드 = 경고 — G-3 ③과 맞추려면) |
| MT-120 · TP-SOLVE · S1 | X2 "P4(W1) / P5(전체)" | 열거 — 자동 | 44(+2 리허설) — 변경 불필요 |
| UX-A07 · UX-A11 | E-9 — `res://modules/*/locales` 열거(test_theme_tokens_fonts.gd L159~160) | 자동 | 자동 |

### C-4. **원형화를 막는 이름 충돌 — 견본 W2의 `module_id` = 실제 W2와 같은 `robo_factory`**

- `tests/fixtures/modules/p4_w2/robo_factory/`(builtin 기본 — `ResModuleSource._init` trust 기본 `builtin`, core/infrastructure/module/res_module_source.gd L20)와 실제 `modules/robo_factory`가 한 부팅에 같이 실리면 **둘 다 `ID_DUPLICATE_MODULE` 격리**(module_service.gd L235~245 — builtin ≥ 2면 모두).
- 두 루트를 같이 싣는 곳(grep `W2_ROOT|p4_w2|SAMPLE_W2_ROOT`): `tests/support/p4_shell.gd` L14 · `tests/support/p4_world_fixture.gd` L114~118 · `tests/integration/ui/screen_tour.gd` L33·62(AUTO-UXH·hit area가 씀) · `test_menu_p4.gd` L12·36 · `test_fh_menus.gd` · `test_module_registry_flow.gd` L255·271·302 · `test_scene_transition_leaks.gd` L265 · `test_stage_mission_flow.gd` · `test_reward_calculator.gd` · `test_w1_playthrough.gd` L59 · `tests/ui/test_w1_playthrough_windowed.gd` L43 · `tests/ui/test_shell_windowed.gd` · `tests/unit/tools/test_uxh_check.gd` L783·885·929 · `tools/development/auto_playcheck/p4_plans.gd` L13 · `run_p4_flow.sh` L7. (`test_puzzle_translation_keys.gd` L239는 견본 루트만 따로 읽어 충돌 없음.)
- 결과: **W2 콘텐츠 커밋(모듈만)에서 위 시험이 일제히 실패 → G-2 불가**, 그렇다고 같은 커밋에서 시험을 고치면 G-1 FAIL. → 시험 준비 PR이 **먼저** 필요(E-2).
- 같은 함정 하나 더: 실제 W2를 견본 폴더를 복사해 시작하면 `.import` uid가 겹친다(견본 `thumbnail.png.import` `uid="uid://dttmxv6l4a5hw"`) → MODULE_SYSTEM §10.1 1-b `strip_module_uids.py` 필수.

---

## D. CI·도구 변경 필요

### D-1. `--phase 5`에서 바뀌는 판정 — **R 요구 집합뿐**

- ci_pipeline.py에서 phase는 C8 인수(L168)·`BOKO_CI_PHASE` 환경(L100)·G1 경고(L203)에만 쓰인다. judge_ci.py의 phase 분기는 `DUE_PHASE`(L31 = MODULE_CLI 4 · I18N_CHECK 1 · SCENE_PERF_CHECK 2 · ASSET_CHECK 2 — **P5 항목 없음**)와 G1(L476)뿐. `test_project_settings.gd`의 `BOKO_CI_PHASE` 분기도 P5 항목 없음.
- 즉 지금 `--phase 5`로 돌리면 `--phase 4`와 달라지는 것은 C8 required 645 → 652(MT 7개)뿐이고, **G-1·G-3는 어디서도 판정되지 않는다**. 필요한 변경(권장):
  1. `tools/ci/check_core_untouched.sh`(G-1) · 리허설 도구(G-3, 예: `tools/ci/plug_rehearsal.py`) 새로.
  2. ci_pipeline.py에 리허설 단계(`--rehearsal` 또는 `--phase ≥ 5` 게이트 실행 때) — 표식 `PLUG_REHEARSAL RESULT:`.
  3. judge_ci.py에 검사 2개(예: `CU1` · `PR1`) + `DUE_PHASE`에 `Core-무변경: 5` · `PLUG_REHEARSAL: 5`(그 전엔 not_applicable, P5부터 없으면 fail — 기존 규칙 L5~6과 같은 방식). TEST_PLAN §4.2 표에 두 행.
  4. 자기 검증 견본(재생): `self_pr_pass` · `self_pr_diff_fail` · `self_pr_worlds_fail` · `self_cu_fail` 등(W1·G1 견본처럼 계획 표 밖 — §4.5 L759~).
  5. `run_windowed_gate.sh` L29 `--phase 4` → 5(+ 리허설).
  6. (선택) M8 "표식 `loaded` = 폴더 수"(151 ② 보강 — E-13).

### D-2. "Core diff = 0" 검사의 정의 — 무엇이 "Core"이고 기준 커밋을 어떻게 잡나

- **판정 대상 경로(정본끼리 다름 — E-11)**: ARCHITECTURE §13 P5 행 = "Core **디렉터리** diff = 0" · MODULE_SYSTEM §10.3 G-1 = "모든 경로가 `^modules/[a-z][a-z0-9_]{2,31}/`이고 그 모듈 폴더가 base에 없던 것" · §10.2 C-3 = `core/ presentation/ localization/ assets/ tools/ tests/ addons/ project.godot` 목록(docs/ 없음). 구현 기준은 G-1(가장 엄격 — `docs/`·`README.md`·`CHANGELOG.md`·`.gitignore`·`export_presets.cfg`도 위반, 기존 모듈 수정·삭제도 위반)을 권장.
- **명령(권장 꼴)**: `check_core_untouched.sh <base> [<head>]` = `git diff --name-only --no-renames <base>...<head>`(세 점 = merge-base 기준, `--no-renames`라 `core/` → `modules/` 이동은 `core/` 삭제로 잡힘) → 경로마다 정규식 + `git cat-file -e <base>:modules/<id>`가 실패(새 폴더)인지 + head에 `modules/<id>/manifest.json`이 있는지. 바뀐 파일 0개·`modules_added` 0개면 **FAIL**(공허 통과 금지 — 이 저장소의 일관된 규칙). 표식 `CORE_UNTOUCHED RESULT: PASS|FAIL changed=<n> violations=<v> modules_added=<ids>`, 외부 타임아웃 `tools/ci/to`.
- **기준 커밋**: 이 저장소는 작업자 브랜치를 main에 **no-ff 병합**한다(`git log --first-parent --merges` — 예: 6de6498 = a1175ca + 15f2bc6). 그래서 콘텐츠 병합 M마다 `check_core_untouched.sh M^1 M^2`(= 브랜치가 main에서 갈라진 뒤 바뀐 것 전부)가 자연스럽다. 브랜치를 main 최신에서 갈라 중간에 main을 섞지 않으면 tree(M) = tree(M^2)라 G-2(그 커밋 CI) = M의 CI. 게이트 때 콘텐츠 병합 목록을 다시 돌려 증거로(E-7).
- **"하나의 범위"(P5 시작..게이트)로 판정하는 안은 안 된다**: P5 중 `tests/module/content_rules.json`·문서·보고서 커밋이 반드시 끼므로 늘 FAIL.

### D-3. 플러그 리허설(G-3) 절차 — 정본 + 구현 때 막히는 곳

정본(MS L1508): `git worktree add` → `rehearsal/sky_garden`을 `modules/sky_garden/`로 복사 → `--import` → `check_modules --all` → 테스트 → ① 월드 수 = 전 + 1 ② 기존 4개 보고 항목 동일(`load_order` 제외) ③ 기존 testcase 이름·결과 동일(새 케이스 제외) ④ worktree `git status --porcelain` = `modules/sky_garden/`(+ 무시 파일)뿐.

| 막히는 곳 | 근거 | 권장 |
|---|---|---|
| 견본 사본 복사 → **uid 중복** | `tests/fixtures/modules/`는 가져오기 대상(.gdignore 없음 — p4_w2에 `.import` uid 있음) → 사본의 `thumbnail.png.import` uid가 원본과 겹침 → C3 `uid-duplicate`(LC-T32) | 사이드카 없는 `docs/module-system/examples/sky_garden/`에서 복사(또는 `strip_module_uids.py`) |
| MT-002 "+ `rehearsal/` 루트"와 리허설의 `modules/sky_garden` **같은 id 두 번** | 둘 다 builtin → `ID_DUPLICATE_MODULE` → 리허설 실행에서 MT-002 실패 → ③ diff | E-3 |
| worktree 실행의 G1 | sky_garden이 추적 안 된 파일 → `dirty` → `--phase ≥ 1`이면 G1 fail | worktree 안은 `--phase 0`으로 돌리고(R 요구 없음, G1 경고) ③은 XML 비교로 |
| ③ 비교 범위 | 정본은 "GdUnit XML" — 창 모드 언급 없음 | headless C6 XML만(창은 리허설에서 안 돌림 — 메모) |
| "전"(before) 값 | 정본은 따로 말 안 함 | 같은 게이트 run의 C5 보고서·C6 XML을 "전"으로 → 추가 C6는 1회 |
| 열거 시험이 5번째를 만날 때 | CT-T08(표에 없는 모듈 = 경고, 실패 아님)·CT-T03(표에 있는 모듈만 셈 — L61~75)은 안전 | P5에 넓히는 시험(SCN-05·UX-A10·IT-MR-01·MT-006·007·150)도 **"표에 없는 월드 = 경고, 고정 목록 금지"**로 만들어야 ③이 통과 |
| 예제 자체가 제품 검증기로 돌아 본 적 없음 | MS §13.3은 P0 Python 대조(check_examples.py)뿐 — "엔진에서의 기준 해답 실행" 미대조(L1974) | P5 첫 작업으로 `--source raw` FULL 실측(추정 위험: P4에 늘어난 규칙에 걸릴 수 있음) |

### D-4. 4모듈이 되면 C5·C6·W1 시간(추정)

P4 게이트 run `20261211T094528Z-6de6498-cm6w` 실측: 전체 1,769.7 s = C6 1,012.7 · W1 560.2 · W2 162.9 · C5 2.2 · 나머지 ≈ 32 s.

| 단계 | 지금 → P5 추정 | 근거 |
|---|---|---|
| C5(한도 300) | 2.2 → **약 6~12 s** | FULL 기준 해답 12 → 44 스테이지(2회 결정성) — 선형 가정 |
| C6(한도 5,000) | 1,012.7 → **약 1,060~1,150 s**(한도의 21~23 %) | `res://modules`를 싣는 suite 합이 P4에서 작다: board_fit 1.8 · registry_flow 2.6 · transition_leaks 2.5 · reference_solutions 0.1 · module_loading 0.6 · content_rules 0.1 · world_map 1.2 · fh_menus 2.2 … 무거운 suite(w1_playthrough 118.7 · camera 111.6 · puzzle_layout 91.6 · auto_p4_01 67.2)는 W1 고정. `TestServices` 기본 `module_sources = []`(tests/support/test_services.gd L50)라 열거 비용이 퍼지지 않음. 더해질 것: UX-A10 ×3.7 · MT-002/007 FULL 4모듈 · IT-MR-03 실제 W2 허브 왕복 · 새 MT-163(raw 예제 4개 하위 프로세스)·164·170·171 ≈ +20~40 s(test_module_cli 6개 = 19.8 s 참고). P5가 월드마다 끝까지 플레이 시험을 더하면 월드당 +100~120 s(SCN-04 118.7 s 참고) |
| W1(한도 2,900) | 560.2 → **약 560~620 s**(21 %) | 창 suite는 W1 흐름·화면 순회 중심(puzzle_layout_windowed 259.3 · w1_playthrough_windowed 153.3). 월드맵 카드 4개 정도만 늘어남 |
| **리허설(새 단계)** | — → **약 1,100~1,250 s** | worktree C1 import(8 s+) + C5 + C6 1회(5모듈) + 비교. 타임아웃은 안쪽 단계 한도 합(≈ 5,700 s)으로 시작해 실측 × 5로 다시(§4.1 규칙) |
| 게이트 전체 | 1,770 → **약 2,950~3,150 s** | 전체 상한은 없음(TEST_PLAN L701 "단계 타임아웃 합") — 보고서에 실측 합 |

### D-5. JSON Schema 내보내기(OD-27 c — D-093, "P5 · Should")

- 정본: MODULE_SYSTEM §13.1 L1883 = `validate_modules.gd -- --export-schema <dir>` → `docs/module-system/schema/*.schema.json`(draft 2020-12, manifest·world·stage·locale, **생성물 — 손으로 안 고침**, 정본은 검증기). U-MS-08 L1991.
- **기대하는 시험·도구: 없음.** `--export-schema`는 CLI에 없음(validate_modules.gd 인수 표 L214~264), 계획 ID 없음(MT 표 · TEST_PLAN 모두 grep 0), PRD REQ-MOD-047(L418) 수용 기준에도 스키마 없음(예제가 검증 통과 = MT-163이 맡음). → 지금대로면 **R 게이트에도 게이트 행에도 안 보이는 Should** — 조용히 빠질 수 있다(E-16).
- 도구·생성물이 `tools/`·`docs/`라 **콘텐츠 PR에 넣으면 G-1 FAIL** — Core 쪽 PR.

### D-6. 그 밖의 도구·견본

| 무엇 | 지금 | P5 |
|---|---|---|
| MT-163 | `--source raw` 있음(validate_modules.gd L114) | **정본 절차에 `--trust builtin`이 빠짐**: raw `docs/…` 루트의 기본 신뢰 = external(L111~112) + 예제 manifest `trust_level: "builtin"` → `SECURITY_TRUST_ESCALATION`(module_validator.gd L156~158) → sky_garden이 PASS 못 함(코드 추론 — 미실행). 또 "바이트 동일"은 예제 파일 목록 기준이어야(견본 쪽엔 Godot `.import`가 생김) — E-4·E-5 |
| MT-164 | `--list-codes` 있음 · `CODE_COUNT = 157` · `RUNTIME` 5(core/application/module/module_codes.gd L172~180) | 시험만 쓰면 됨 |
| MT-171 | — | 임시 git 저장소(격리 HOME 아래)에 견본 커밋 3종 + 하위 프로세스(test_module_cli.gd의 `SubprocessRunner` 방식). 같은 함수에 "모듈 삭제 = FAIL"·"빈 diff = FAIL" 갈래를 더하길 권장(새 ID 아님) |
| 콘텐츠 제작 도구 | `tools/development/content/make_w1_icons.gd`·`run_reference_solutions.gd`(W1 경로 기본값 L13) | W2~W4용 도구를 고치거나 더하면 `tools/` — **콘텐츠 PR과 분리** |
| `--baseline`(SV-5) | 사용법 오류로 거부(validate_modules.gd L261~262 "P4 미지원") | P5 필수 아님(MT 없음) — P8 릴리스 게이트 때 |
| selftest_live(REQ-TEST-901 "Phase 게이트마다") | 있음 | 새 검사 CU1·PR1 견본 포함해 P5 게이트에 다시 |

---

## E. 애매한 곳 · 질문(각각 권장안)

| # | 문제(근거) | 권장안 |
|---|---|---|
| **E-1** | **MT-007 원형이 정본대로면 실패**: W2·W3·W4 해금이 앞 월드 스테이지를 가리킨다(GAME_DESIGN §7.1 L538~541). 하나를 빼면 다음 월드에 `REF_UNLOCK_TARGET_MISSING` **경고가 붙어**(MODULE_SYSTEM L1135 · validate_set L118~124, 부팅 = 경고) 보고 항목이 달라진다 → W1·W2·W3를 뺀 3구성에서 "전체와 동일" 불성립. P4 변형은 서로 잠금이 없는 견본이라 안 보였다 | 기대를 "**허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고뿐, 상태 loaded 유지, 그 밖 동일**"로 정확히 단언(경고를 무시하지 않고 그 경고만 허용). MODULE_SYSTEM §8.3·§12.3 MT-007 문구 정정 = Queen |
| **E-2** | 견본 W2 `robo_factory` 이름 충돌(C-4) — W2 콘텐츠 커밋에서 G-2 불가 | **시험 준비 PR(tests·tools만, 콘텐츠 전)**: 견본 루트를 싣는 곳 모두 "`res://modules`에 같은 `module_id`가 있으면 견본 루트를 뺀다" 규칙 하나(CT-T07이 이미 쓰는 방식 — "실제 모듈이 먼저"), 견본 경로 상수(W2_ENTRY · LK-T04 접두)는 레지스트리에서 읽게, 고정 목록 단언(IT-MR-01 L245·L255~258 · MT-150 · SCN-05 L56 · UX-A10 L49~51)은 열거로. → W2 병합 순간 원형으로 바뀜. **정리 PR**(W2 뒤): `p4_w2` 견본·`P4 변형` 머리 주석 삭제(VR-4 "머리 주석을 지운다") |
| E-3 | MT-002 "`res://modules` + `rehearsal/`"과 G-3(같은 sky_garden이 `modules/`에도) → 리허설 실행에서 MT-002 중복 격리 | MT-002: `rehearsal/` 루트의 `module_id`가 이미 `res://modules`에 있으면 그 루트를 빼고 "열거 수 모두 loaded"로 단언(평소 = 4 + 1, 리허설 = 5) |
| E-4 | MT-163 절차에 `--trust builtin` 없음 → 예제가 `SECURITY_TRUST_ESCALATION`(D-6). §13.3 기대(LOC_URL_IN_TEXT "builtin 기준 경고")도 builtin 전제 | MS §12.3 MT-163 절차를 `--source raw --trust builtin --module …`로 정정(예제를 external로 바꾸는 안은 리허설 builtin과 어긋나 비권장) |
| E-5 | `rehearsal/sky_garden` "바이트 동일"(MS L1511) vs 견본 폴더엔 Godot가 `.import`를 만든다 | 비교 = 예제 쪽 파일 목록의 바이트 동일 + 견본 쪽 추가 파일은 `*.import`만 허용. G-3 복사 원본은 docs 예제 |
| **E-6** | MT-170 = 실제 리허설인가? 정본 기대 "`PLUG_REHEARSAL RESULT: PASS`, 월드 수 +1"(MS L1861). C6 안에서 C6를 다시 돌리면 시간 ×2·재귀 | **나눈다**: MT-170 = 리허설 비교기의 GdUnit 시험(작은 입력 — 전·후 보고서·XML 쌍으로 PASS / diff FAIL / 월드 수 FAIL / ④ 더러움 FAIL). 실제 G-3 = 게이트 실행의 리허설 단계 표식을 C9가 판정(PR1). TEST_PLAN L211 "MT-170 = 리허설 G-3" 문구 정정 |
| **E-7** | "Core MINOR 릴리스 PR"과 "데이터만 모듈 PR"을 이 저장소에서 어떻게 나눠 판정? | ① **콘텐츠 PR** = 월드 하나당 브랜치 `p5-content-<module_id>`(main 최신에서), `modules/<new>/`만, no-ff 병합 메시지에 표기. G-1 = `check_core_untouched.sh M^1 M^2`, G-2 = M에서 CI. ② **Core 쪽 PR**(Core MINOR · 시험 준비 · 도구 · 문서 · OD-26/27 기능) = G-1 대상 아님 — P5 보고서 "Core 쪽 변경 목록"에 PR마다 이유와 "월드 추가가 Core를 요구했나(예/아니오)"를 적는다. ③ Core MINOR는 **새 메커닉·블록이 필요할 때만**: `CoreInfo.CORE_VERSION`(지금 0.1.0 — core/domain/common/core_info.gd L6, P2~P4 동안 한 번도 안 올림) · project.godot 버전 · `since_core` · CHANGELOG를 같이 올리고, 콘텐츠 manifest `minimum_core_version`을 그 값으로. ④ 게이트 때 콘텐츠 병합 목록마다 G-1 재실행 → 증거 |
| E-8 | 콘텐츠 병합 순서: `--all` 세트 모드는 builtin의 `REF_UNLOCK_TARGET_MISSING`을 **오류**로(validate_set L115) → W3를 W2보다 먼저 넣으면 C5 FAIL | 순서 고정 W2 → W3 → W4 |
| E-9 | `content_rules.json` 행을 언제? 표에 있는데 모듈이 없으면 CT-T08 FAIL(L210~214), `next_world`가 없으면 CT-T07 FAIL(L166~167) → 표는 모듈 **뒤**. 그러면 CT 위반이 병합 뒤에 드러나 고치면 "기존 모듈 수정" | 콘텐츠 작업자가 병합 전에 같은 행을 임시 표로 로컬 확인(작업 메모에 결과), 병합 직후 시험 PR이 그 월드 행(`next_world`는 다음 월드가 있을 때) + 마지막에 `release_worlds` 4. 병합 뒤 고침은 "기존 모듈 수정 PR"(G-1 대상 아님 — 보고) |
| E-10 | IT-MR-01 · SCN-05 · UX-A10의 P5 몫이 P4 변형 표(§3.2)에 없다 | PHASE5_PLAN "원형 재실행" 표에 포함(C-2·C-3) |
| E-11 | "Core" 경계가 정본마다 다름(D-2) | G-1 정의 그대로(새 모듈 폴더 밖 전부 = 위반). ARCHITECTURE §13 P5 행 "Core 디렉터리"를 G-1 문구로 맞춤(문서만) |
| E-12 | OD-33이 정본마다 다른 상태: OPEN_DECISIONS L24 "OD-33 = 승인(2026-11-29)"인데 MODULE_SYSTEM §10.2 경계 상자(L1487)·ARCHITECTURE §13 P5 행은 "OD-33 확인 대기" | 정본 문구를 "OD-33 승인(D-…)"으로 정리(문서만, 판정 영향 없음) |
| E-13 | REQ-PROC-151 "loaded 4"를 기계가 안 본다(A-1 ②) | CT-T08 `release_worlds` 4개(이름) + "res://modules에 없다" 검사로 판정, 보고서에 근거로 적음. 선택: judge M8(`loaded` = 폴더 수) |
| E-14 | REQ-PROC-152 ③ "검증 7항목마다 오류 견본" 판정 도구 없음 | ID 없는 GdUnit 시험 하나(MS §3.3 7행 → 대표 코드 → 그 코드를 기대하는 MT 견본 ≥ 1, `test_isolation_report.gd`의 코드 표 대조와 같은 방식) — 또는 보고서 대응표(Queen) |
| E-15 | G-2 "그 커밋에서 CI 전체"(MS L1507) — 콘텐츠 병합마다 창 모드까지? 또 `--phase 5`면 R1이 MT-163·164·170·171을 요구 | 준비 PR에서 MT 4개·도구를 **먼저** 끝내고, 콘텐츠 병합마다 headless `--phase 5`(허용 실패 = 창 9 미실행뿐 — P4 D-089 방식, 보고서에 명시), 게이트 커밋에서 창 포함 전체 |
| E-16 | JSON Schema 내보내기에 계획 ID 없음(D-5) — Should가 소리 없이 빠질 위험 | **MT 165번 새로**(`--export-schema` 결정성 — 두 번 생성 바이트 같음 · 저장소 사본 = 재생성(손 편집 0) · 4모듈 + 예제가 구조 통과 · draft 2020-12 머리). 문서 변경 = MS §12.3 M 7 → 8 · "163케이스" → 164 · TEST_PLAN §2.4 M행·X11·R4 합계(추출기 `MT_P5`는 165를 이미 포함). 사용자 결정은 "넣음"이라 ID 추가는 축소가 아님 — Queen 결정 |
| E-17 | OD-26(별항구 s12 엔딩 + 3번 실패 뒤 "노바와 함께 풀기")은 Core 기능일 수 있음(엔딩 = W4 `completion.cutscene` 데이터 — GAME_DESIGN L545, 함께 풀기 = 힌트 흐름) | Core 쪽 PR로 분리, 월드 이름을 Core에 쓰지 않는 데이터 구동(R-8)이어야 "월드 추가에 Core 변경 불필요" 취지 유지 — 보고서에 따로 판정. 범위는 P5-PB |
| E-18 | Phase 표기: TEST_PLAN X11(L171) "MT-160~171(M) … P4 / P5"인데 §2.4 M행(L211)은 "P5 / P5", 범위 "160~171"은 12칸인데 ID는 7개 | 문구 정리(M = P5 / P5, "MT-160~164 · 170 · 171") — 판정 영향 없음 |
| E-19 | 기존 W1을 P5 중 고쳐야 하면? MT-171 정의상 "기존 모듈 수정 = FAIL" | 그런 PR은 콘텐츠 PR이 아님(G-1 대상 밖) — "기존 모듈 수정 PR"로 따로, 보고서에 사유. 콘텐츠 PR 안에서는 새 모듈만 |
| E-20 | 사람 몫: 게이트 행엔 없지만 MAN-SAFE-01(SAFE-802 P5)·새 월드 W2 기준 그림 | "사람 확인 대기" 목록에 넣고 G-RULE-3로 P4 미해결 항목과 함께 보고 |

---

## 부록 — 이번 조사에서 돌린 명령(모두 읽기 전용 · 스크래치 출력)

- `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/p5plan/planned.json`
- `python3 -I tools/ci/check_required_tests.py <scratch>/p5plan/run_p{4,5} --phase {4,5} --repo .`(스크래치 폴더에 `planned_tests.json` 복사본만 — `required_tests.json`도 스크래치에 생김)
- `build/ci/20261211T094528Z-6de6498-cm6w/{run.json, gdunit*/report_1/results.xml}` 읽기(단계·suite 시간)
- `git log --first-parent --merges`(병합 방식 확인 — 읽기만)
