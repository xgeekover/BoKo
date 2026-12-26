# CI 요약 — 20261225T223609Z-03efd3a-1lin

- 판정: **PASS** (failed_checks=0) · Phase 기준 `--phase 8`
- 시작·끝(UTC): 2026-12-25T22:36:09Z → 2026-12-26T01:52:40Z · 커밋 `03efd3a9da5fdec45606a50d75d02eb3be9d3781`
- 엔진 `4.7.2.stable.official.ed1daf0bf` · GdUnit4 `6.2.3` · Python `3.14.6`
- GdUnit4 testcase: 2472
- 해당 없음(아직 없는 도구 — 도입 Phase 전): 없음
- 경고(실패로 세지 않음): W2 사람 확인 요청 — 그림 차이 0 · 기준 없음(후보) 48 (w2/w2_report.md — 자동 실패 아님); PL1 tracked path max 255 > 230 chars (255 files) — Windows clone needs a folder ≤ 3 chars or core.longpaths (D-145)

| 검사 | 판정 | 값 | 기대 | 근거 |
|---|---|---|---|---|
| V1 | pass | none | no timeout(124/137) | run.json stages |
| V2 | pass | all 0 | C0~C4·C6 exit 0 | run.json stages |
| V3 | pass | CHECK files=904 errors=0 push_error=True | CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true | logs/C2_check_scripts.log |
| V4 | pass | 1 | exactly 1 results.xml | gdunit/ |
| V5 | pass | 0 | <failure>+<error> elements = 0 | results.xml |
| V6 | pass | xml=2472 static=2472  | per suite <testcase> = func test_ | results.xml · tests/** |
| V8 | pass | skipped=0 elems=0 waivers=0 | 0 (waivers only) | results.xml |
| V7 | pass | 0 hits [] | no Parse Error/Failed to load script/SCRIPT ERROR | logs/C2~C6 |
| V9 | pass | fresh | new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end] | run.json |
| V10 | pass | C2=904 outside=904 | equal | logs/C2 · repo walk |
| V11 | pass | summary=2472 xml=2472 orphans=0 | 1 summary · count = XML · orphans 0 | logs/C6 |
| V12 | pass | C6=0 W1=0 | 0 PENDING marker lines in the C6 (and W1) log | logs/C6 · logs/W1 |
| W1 | pass | testcases=16 all V rules pass | W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/ | gdunit_wnd/ · logs/W1 |
| W2 | pass | W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none judged=48 skipped=none | W2 tour finished · every expected picture taken (diffs = human review, not fail; sizes the monitor cannot hold = skipped, warn) | w2/w2_report.json · logs/W2 |
| CU1 | pass | CORE_UNTOUCHED_LIST RESULT: PASS merges=9 pass=9 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=- | G-1/G-1′ PASS for every declared content merge (≥1) · new modules covered | logs/CU_core_untouched.log |
| PR1 | pass | PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0 | PLUG_REHEARSAL RESULT: PASS (worlds +1, diffs 0) ×1 | logs/PR_plug_rehearsal.log |
| PI | pass | PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102 warnings=0 order=True | PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b | logs/C0b |
| L1 | pass | LAYER_CHECK RESULT: PASS violations=0 files=1014 | LAYER_CHECK RESULT: PASS violations=0 (last line, ×1) | logs/C3 |
| T1 | pass | BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS; gdlint:not_enabled | C4 tool markers PASS | logs/C4_* |
| PL1 | warn | PATH_LENGTH RESULT: WARN max=255 limit=230 over=255 files=12206 clone_root_budget=3 source=git longest=docs/release/perf/data/2026-12-20_RD-LOW-01_P7/2026-12-20 | PATH_LENGTH RESULT: PASS (tracked path max ≤ limit) — WARN = warning only (Windows MAX_PATH 260, D-145) | logs/C4_paths.log |
| M1 | pass | 0 | within timeout | run.json |
| M2 | pass | 0 | exit 0 | run.json |
| M3 | pass | MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157 | PASS ×1 last line | logs/C5 |
| M4 | pass | report=ok | this run's boko.module_report | module_report.json |
| M5 | pass | report modules=4 dirs=4 errors=0 | equal · errors 0 | module_report.json |
| M6 | pass | MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157 | checks ≥ 157 · stages_solved = stage_list total | logs/C5 |
| M7 | pass | 0 | no load errors | logs/C5 |
| S1 | pass | {"stage_list_total": 44, "modules": 4, "cli_marker": "PASS", "cli_stages_solved": 44, "reference_solution_cases_passed": 44, "solve_case_failed": [], "status":  | stages = CLI = tests | solvability.json |
| R1 | pass | required=665 missing=0 | TEST_PLAN §5.3 | required_tests.json |
| R2 | pass | dup=0 orphan=0 placement=0 | TEST_PLAN §5.3 | required_tests.json |
| R3 | pass | not_executed=0 failed=0 | TEST_PLAN §5.3 | required_tests.json |
| R4 | pass | planned_total=665 | TEST_PLAN §5.3 | required_tests.json |
| R5 | pass | {"tp_solve": "checked", "bugs": [{"id": "BUG-0064", "ok": true, "source": "gdunit_wnd"}, {"id": "BUG-0065", "ok": true}, {"id": "BUG-0066", "ok": true}, {"id":  | TEST_PLAN §5.3 | required_tests.json |
| G1 | pass | commit=03efd3a9da5f dirty=False phase=8 | phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only | run.json |

| 단계 | 종료 코드 | ms | 제한 s | 로그 |
|---|---|---|---|---|
| C0 | 0 | 98 | 30 | logs/C0_env.log |
| C0b | 0 | 77 | 60 | logs/C0b_pre_import.log |
| C1 | 0 | 6733 | 300 | logs/C1_import.log |
| C2 | 0 | 15303 | 120 | logs/C2_check_scripts.log |
| C3 | 0 | 8541 | 120 | logs/C3_layers.log |
| C4_brand | 0 | 3809 | 120 | logs/C4_brand.log |
| C4_i18n | 0 | 7052 | 120 | logs/C4_i18n.log |
| C4_scene_perf | 0 | 2510 | 120 | logs/C4_scene_perf.log |
| C4_asset | 0 | 2130 | 120 | logs/C4_asset.log |
| C4_extract | 0 | 77 | 120 | logs/C4_extract.log |
| C4_paths | 0 | 74 | 120 | logs/C4_paths.log |
| CU | 0 | 3215 | 300 | logs/CU_core_untouched.log |
| C5 | 0 | 3108 | 300 | logs/C5_modules.log |
| C6 | 0 | 4746725 | 21000 | logs/C6_gdunit.log |
| PR | 0 | 5193144 | 22100 | logs/PR_plug_rehearsal.log |
| W1 | 0 | 1588590 | 7500 | logs/W1_gdunit_wnd.log |
| W2 | 0 | 209485 | 1500 | logs/W2_ui_w2.log |
| C7 | 0 | 47 | 60 | logs/C7_solvability.log |
| C8 | 0 | 261 | 60 | logs/C8_required_tests.log |
