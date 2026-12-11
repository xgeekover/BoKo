# CI 요약 — 20261211T094528Z-6de6498-cm6w

- 판정: **PASS** (failed_checks=0) · Phase 기준 `--phase 4`
- 시작·끝(UTC): 2026-12-11T09:45:28Z → 2026-12-11T10:14:57Z · 커밋 `6de649869c604df363630ac3cf2e965d142f6a9a`
- 엔진 `4.7.2.stable.official.ed1daf0bf` · GdUnit4 `6.2.3` · Python `3.14.6`
- GdUnit4 testcase: 1467
- 해당 없음(아직 없는 도구 — 도입 Phase 전): 없음
- 경고(실패로 세지 않음): W2 사람 확인 요청 — 그림 차이 0 · 기준 없음(후보) 48 (w2/w2_report.md — 자동 실패 아님)

| 검사 | 판정 | 값 | 기대 | 근거 |
|---|---|---|---|---|
| V1 | pass | none | no timeout(124/137) | run.json stages |
| V2 | pass | all 0 | C0~C4·C6 exit 0 | run.json stages |
| V3 | pass | CHECK files=591 errors=0 push_error=True | CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true | logs/C2_check_scripts.log |
| V4 | pass | 1 | exactly 1 results.xml | gdunit/ |
| V5 | pass | 0 | <failure>+<error> elements = 0 | results.xml |
| V6 | pass | xml=1467 static=1467  | per suite <testcase> = func test_ | results.xml · tests/** |
| V8 | pass | skipped=0 elems=0 waivers=0 | 0 (waivers only) | results.xml |
| V7 | pass | 0 hits [] | no Parse Error/Failed to load script/SCRIPT ERROR | logs/C2~C6 |
| V9 | pass | fresh | new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end] | run.json |
| V10 | pass | C2=591 outside=591 | equal | logs/C2 · repo walk |
| V11 | pass | summary=1467 xml=1467 orphans=0 | 1 summary · count = XML · orphans 0 | logs/C6 |
| V12 | pass | C6=0 W1=0 | 0 PENDING marker lines in the C6 (and W1) log | logs/C6 · logs/W1 |
| W1 | pass | testcases=15 all V rules pass | W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/ | gdunit_wnd/ · logs/W1 |
| W2 | pass | W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none | W2 tour finished · every expected picture taken (diffs = human review, not fail) | w2/w2_report.json · logs/W2 |
| PI | pass | PRE_IMPORT_CHECK RESULT: PASS violations=0 files=27 warnings=0 order=True | PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b | logs/C0b |
| L1 | pass | LAYER_CHECK RESULT: PASS violations=0 files=675 | LAYER_CHECK RESULT: PASS violations=0 (last line, ×1) | logs/C3 |
| T1 | pass | BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS; gdlint:not_enabled | C4 tool markers PASS | logs/C4_* |
| M1 | pass | 0 | within timeout | run.json |
| M2 | pass | 0 | exit 0 | run.json |
| M3 | pass | MODULE_VALIDATOR RESULT: PASS modules=1 loaded=1 quarantined=0 disabled=0 errors=0 warnings=0 stages_solved=12 checks=157 | PASS ×1 last line | logs/C5 |
| M4 | pass | report=ok | this run's boko.module_report | module_report.json |
| M5 | pass | report modules=1 dirs=1 errors=0 | equal · errors 0 | module_report.json |
| M6 | pass | MODULE_VALIDATOR RESULT: PASS modules=1 loaded=1 quarantined=0 disabled=0 errors=0 warnings=0 stages_solved=12 checks=157 | checks ≥ 157 · stages_solved = stage_list total | logs/C5 |
| M7 | pass | 0 | no load errors | logs/C5 |
| S1 | pass | {"stage_list_total": 12, "modules": 1, "cli_marker": "PASS", "cli_stages_solved": 12, "reference_solution_cases_passed": 12, "solve_case_failed": [], "status":  | stages = CLI = tests | solvability.json |
| R1 | pass | required=645 missing=0 | TEST_PLAN §5.3 | required_tests.json |
| R2 | pass | dup=0 orphan=0 placement=0 | TEST_PLAN §5.3 | required_tests.json |
| R3 | pass | not_executed=0 failed=0 | TEST_PLAN §5.3 | required_tests.json |
| R4 | pass | planned_total=656 | TEST_PLAN §5.3 | required_tests.json |
| R5 | pass | {"tp_solve": "checked", "bugs": [], "tp_solve_tagged_functions": 1} | TEST_PLAN §5.3 | required_tests.json |
| G1 | pass | commit=6de649869c60 dirty=False phase=4 | phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only | run.json |

| 단계 | 종료 코드 | ms | 제한 s | 로그 |
|---|---|---|---|---|
| C0 | 0 | 278 | 30 | logs/C0_env.log |
| C0b | 0 | 75 | 60 | logs/C0b_pre_import.log |
| C1 | 0 | 8044 | 300 | logs/C1_import.log |
| C2 | 0 | 8225 | 120 | logs/C2_check_scripts.log |
| C3 | 0 | 6054 | 120 | logs/C3_layers.log |
| C4_brand | 0 | 1141 | 120 | logs/C4_brand.log |
| C4_i18n | 0 | 4183 | 120 | logs/C4_i18n.log |
| C4_scene_perf | 0 | 1843 | 120 | logs/C4_scene_perf.log |
| C4_asset | 0 | 1461 | 120 | logs/C4_asset.log |
| C4_extract | 0 | 76 | 120 | logs/C4_extract.log |
| C5 | 0 | 2205 | 300 | logs/C5_modules.log |
| C6 | 0 | 1012705 | 5000 | logs/C6_gdunit.log |
| W1 | 0 | 560202 | 2800 | logs/W1_gdunit_wnd.log |
| W2 | 0 | 162946 | 1500 | logs/W2_ui_w2.log |
| C7 | 0 | 43 | 60 | logs/C7_solvability.log |
| C8 | 0 | 202 | 60 | logs/C8_required_tests.log |
