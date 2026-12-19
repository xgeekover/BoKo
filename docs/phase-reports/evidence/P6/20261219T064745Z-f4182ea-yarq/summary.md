# CI 요약 — 20261219T064745Z-f4182ea-yarq

- 판정: **PASS** (failed_checks=0) · Phase 기준 `--phase 6`
- 시작·끝(UTC): 2026-12-19T06:47:45Z → 2026-12-19T08:44:56Z · 커밋 `f4182ea75587c8816423c197571d934d279d17be`
- 엔진 `4.7.2.stable.official.ed1daf0bf` · GdUnit4 `6.2.3` · Python `3.14.6`
- GdUnit4 testcase: 1883
- 해당 없음(아직 없는 도구 — 도입 Phase 전): 없음
- 경고(실패로 세지 않음): W2 사람 확인 요청 — 그림 차이 0 · 기준 없음(후보) 48 (w2/w2_report.md — 자동 실패 아님)

| 검사 | 판정 | 값 | 기대 | 근거 |
|---|---|---|---|---|
| V1 | pass | none | no timeout(124/137) | run.json stages |
| V2 | pass | all 0 | C0~C4·C6 exit 0 | run.json stages |
| V3 | pass | CHECK files=733 errors=0 push_error=True | CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true | logs/C2_check_scripts.log |
| V4 | pass | 1 | exactly 1 results.xml | gdunit/ |
| V5 | pass | 0 | <failure>+<error> elements = 0 | results.xml |
| V6 | pass | xml=1883 static=1883  | per suite <testcase> = func test_ | results.xml · tests/** |
| V8 | pass | skipped=0 elems=0 waivers=0 | 0 (waivers only) | results.xml |
| V7 | pass | 0 hits [] | no Parse Error/Failed to load script/SCRIPT ERROR | logs/C2~C6 |
| V9 | pass | fresh | new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end] | run.json |
| V10 | pass | C2=733 outside=733 | equal | logs/C2 · repo walk |
| V11 | pass | summary=1883 xml=1883 orphans=0 | 1 summary · count = XML · orphans 0 | logs/C6 |
| V12 | pass | C6=0 W1=0 | 0 PENDING marker lines in the C6 (and W1) log | logs/C6 · logs/W1 |
| W1 | pass | testcases=15 all V rules pass | W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/ | gdunit_wnd/ · logs/W1 |
| W2 | pass | W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none | W2 tour finished · every expected picture taken (diffs = human review, not fail) | w2/w2_report.json · logs/W2 |
| CU1 | pass | CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=- | G-1/G-1′ PASS for every declared content merge (≥1) · new modules covered | logs/CU_core_untouched.log |
| PR1 | pass | PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0 | PLUG_REHEARSAL RESULT: PASS (worlds +1, diffs 0) ×1 | logs/PR_plug_rehearsal.log |
| PI | pass | PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102 warnings=0 order=True | PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b | logs/C0b |
| L1 | pass | LAYER_CHECK RESULT: PASS violations=0 files=836 | LAYER_CHECK RESULT: PASS violations=0 (last line, ×1) | logs/C3 |
| T1 | pass | BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS; gdlint:not_enabled | C4 tool markers PASS | logs/C4_* |
| M1 | pass | 0 | within timeout | run.json |
| M2 | pass | 0 | exit 0 | run.json |
| M3 | pass | MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157 | PASS ×1 last line | logs/C5 |
| M4 | pass | report=ok | this run's boko.module_report | module_report.json |
| M5 | pass | report modules=4 dirs=4 errors=0 | equal · errors 0 | module_report.json |
| M6 | pass | MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157 | checks ≥ 157 · stages_solved = stage_list total | logs/C5 |
| M7 | pass | 0 | no load errors | logs/C5 |
| S1 | pass | {"stage_list_total": 44, "modules": 4, "cli_marker": "PASS", "cli_stages_solved": 44, "reference_solution_cases_passed": 44, "solve_case_failed": [], "status":  | stages = CLI = tests | solvability.json |
| R1 | pass | required=663 missing=0 | TEST_PLAN §5.3 | required_tests.json |
| R2 | pass | dup=0 orphan=0 placement=0 | TEST_PLAN §5.3 | required_tests.json |
| R3 | pass | not_executed=0 failed=0 | TEST_PLAN §5.3 | required_tests.json |
| R4 | pass | planned_total=664 | TEST_PLAN §5.3 | required_tests.json |
| R5 | pass | {"tp_solve": "checked", "bugs": [{"id": "BUG-0065", "ok": true}, {"id": "BUG-0066", "ok": true}, {"id": "BUG-0067", "ok": true}, {"id": "BUG-0068", "ok": true}, | TEST_PLAN §5.3 | required_tests.json |
| G1 | pass | commit=f4182ea75587 dirty=False phase=6 | phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only | run.json |

| 단계 | 종료 코드 | ms | 제한 s | 로그 |
|---|---|---|---|---|
| C0 | 0 | 76 | 30 | logs/C0_env.log |
| C0b | 0 | 77 | 60 | logs/C0b_pre_import.log |
| C1 | 0 | 5800 | 300 | logs/C1_import.log |
| C2 | 0 | 11811 | 120 | logs/C2_check_scripts.log |
| C3 | 0 | 6790 | 120 | logs/C3_layers.log |
| C4_brand | 0 | 1146 | 120 | logs/C4_brand.log |
| C4_i18n | 0 | 5109 | 120 | logs/C4_i18n.log |
| C4_scene_perf | 0 | 2004 | 120 | logs/C4_scene_perf.log |
| C4_asset | 0 | 1742 | 120 | logs/C4_asset.log |
| C4_extract | 0 | 75 | 120 | logs/C4_extract.log |
| CU | 0 | 2048 | 300 | logs/CU_core_untouched.log |
| C5 | 0 | 2776 | 300 | logs/C5_modules.log |
| C6 | 0 | 2830115 | 15000 | logs/C6_gdunit.log |
| PR | 0 | 3276512 | 16100 | logs/PR_plug_rehearsal.log |
| W1 | 0 | 684381 | 3400 | logs/W1_gdunit_wnd.log |
| W2 | 0 | 200599 | 1500 | logs/W2_ui_w2.log |
| C7 | 0 | 85 | 60 | logs/C7_solvability.log |
| C8 | 0 | 259 | 60 | logs/C8_required_tests.log |
