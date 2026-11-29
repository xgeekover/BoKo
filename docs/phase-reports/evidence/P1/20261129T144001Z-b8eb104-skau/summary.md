# CI 요약 — 20261129T144001Z-b8eb104-skau

- 판정: **PASS** (failed_checks=0) · Phase 기준 `--phase 1`
- 시작·끝(UTC): 2026-11-29T14:40:01Z → 2026-11-29T14:41:43Z · 커밋 `b8eb1048d5a565b487731de9054e64456e3ca2b6`
- 엔진 `4.7.2.stable.official.ed1daf0bf` · GdUnit4 `6.2.3` · Python `3.14.6`
- GdUnit4 testcase: 424
- 해당 없음(아직 없는 도구 — 도입 Phase 전): M1, M2, M3, M4, M5, M6, M7, S1
- 경고(실패로 세지 않음): 없음

| 검사 | 판정 | 값 | 기대 | 근거 |
|---|---|---|---|---|
| V1 | pass | none | no timeout(124/137) | run.json stages |
| V2 | pass | all 0 | C0~C4·C6 exit 0 | run.json stages |
| V3 | pass | CHECK files=222 errors=0 push_error=True | CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true | logs/C2_check_scripts.log |
| V4 | pass | 1 | exactly 1 results.xml | gdunit/ |
| V5 | pass | 0 | <failure>+<error> elements = 0 | results.xml |
| V6 | pass | xml=424 static=424  | per suite <testcase> = func test_ | results.xml · tests/** |
| V8 | pass | skipped=0 elems=0 waivers=0 | 0 (waivers only) | results.xml |
| V7 | pass | 0 hits [] | no Parse Error/Failed to load script/SCRIPT ERROR | logs/C2~C6 |
| V9 | pass | fresh | new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end] | run.json |
| V10 | pass | C2=222 outside=222 | equal | logs/C2 · repo walk |
| V11 | pass | summary=424 xml=424 orphans=0 | 1 summary · count = XML · orphans 0 | logs/C6 |
| W1 | pass | testcases=4 all V rules pass | W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/ | gdunit_wnd/ · logs/W1 |
| PI | pass | PRE_IMPORT_CHECK RESULT: PASS violations=0 files=0 order=True | PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b | logs/C0b |
| L1 | pass | LAYER_CHECK RESULT: PASS violations=0 files=236 | LAYER_CHECK RESULT: PASS violations=0 (last line, ×1) | logs/C3 |
| T1 | pass | BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:n/a(due P2); ASSET_CHECK:n/a(due P2); gdlint:not_enabled | C4 tool markers PASS | logs/C4_* |
| M1 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M2 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M3 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M4 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M5 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M6 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M7 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| S1 | not_applicable | {"stage_list_total": 0, "modules": 0, "cli_marker": "ERROR", "cli_stages_solved": null, "reference_solution_cases_passed": 0, "status": "not_applicable"} | stages = CLI = tests | solvability.json |
| R1 | pass | required=118 missing=0 | TEST_PLAN §5.3 | required_tests.json |
| R2 | pass | dup=0 orphan=0 placement=0 | TEST_PLAN §5.3 | required_tests.json |
| R3 | pass | not_executed=0 failed=0 | TEST_PLAN §5.3 | required_tests.json |
| R4 | pass | planned_total=656 | TEST_PLAN §5.3 | required_tests.json |
| R5 | pass | {"tp_solve": "not_applicable", "bugs": []} | TEST_PLAN §5.3 | required_tests.json |
| G1 | pass | commit=b8eb1048d5a5 dirty=False phase=1 | phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only | run.json |

| 단계 | 종료 코드 | ms | 제한 s | 로그 |
|---|---|---|---|---|
| C0 | 0 | 256 | 30 | logs/C0_env.log |
| C0b | 0 | 45 | 60 | logs/C0b_pre_import.log |
| C1 | 0 | 3369 | 300 | logs/C1_import.log |
| C2 | 0 | 2207 | 120 | logs/C2_check_scripts.log |
| C3 | 0 | 1196 | 120 | logs/C3_layers.log |
| C4_brand | 0 | 420 | 120 | logs/C4_brand.log |
| C4_i18n | 0 | 706 | 120 | logs/C4_i18n.log |
| C4_scene_perf | skipped(tool_not_present) | 0 | 0 |  |
| C4_asset | skipped(tool_not_present) | 0 | 0 |  |
| C4_extract | 0 | 77 | 120 | logs/C4_extract.log |
| C5 | 3 | 24 | 300 | logs/C5_modules.log |
| C6 | 0 | 83403 | 900 | logs/C6_gdunit.log |
| W1 | 0 | 10829 | 1200 | logs/W1_gdunit_wnd.log |
| C7 | 0 | 48 | 60 | logs/C7_solvability.log |
| C8 | 0 | 78 | 60 | logs/C8_required_tests.log |
