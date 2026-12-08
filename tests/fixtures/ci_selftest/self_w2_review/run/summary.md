# CI 요약 — selftest-self_w2_review

- 판정: **PASS** (failed_checks=0) · Phase 기준 `--phase 0`
- 시작·끝(UTC): 2026-11-29T05:05:22Z → 2026-11-29T05:05:43Z · 커밋 `nogit`
- 엔진 `4.7.2.stable.official.ed1daf0bf` · GdUnit4 `6.2.3` · Python `3.14.6`
- GdUnit4 testcase: 93
- 해당 없음(아직 없는 도구 — 도입 Phase 전): M1, M2, M3, M4, M5, M6, M7, S1
- 경고(실패로 세지 않음): W2 사람 확인 요청 — 그림 차이 2 · 기준 없음(후보) 1 (w2/w2_report.md — 자동 실패 아님)

| 검사 | 판정 | 값 | 기대 | 근거 |
|---|---|---|---|---|
| V1 | pass | none | no timeout(124/137) | run.json stages |
| V2 | pass | all 0 | C0~C4·C6 exit 0 | run.json stages |
| V3 | pass | CHECK files=83 errors=0 push_error=True | CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true | logs/C2_check_scripts.log |
| V4 | pass | 1 | exactly 1 results.xml | gdunit/ |
| V5 | pass | 0 | <failure>+<error> elements = 0 | results.xml |
| V6 | pass | xml=93 static=93  | per suite <testcase> = func test_ | results.xml · tests/** |
| V8 | pass | skipped=0 elems=0 waivers=0 | 0 (waivers only) | results.xml |
| V7 | pass | 0 hits [] | no Parse Error/Failed to load script/SCRIPT ERROR | logs/C2~C6 |
| V9 | pass | fresh | new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end] | run.json |
| V10 | pass | C2=83 outside=83 | equal | logs/C2 · repo walk |
| V11 | pass | summary=93 xml=93 orphans=0 | 1 summary · count = XML · orphans 0 | logs/C6 |
| W1 | pass | testcases=3 all V rules pass | W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/ | gdunit_wnd/ · logs/W1 |
| W2 | pass | W2_RESULT: PASS shots=8 expected=8 review=2 candidates=1 waiting=world_map,reward missing=none | W2 tour finished · every expected picture taken (diffs = human review, not fail) | w2/w2_report.json · logs/W2 |
| PI | pass | PRE_IMPORT_CHECK RESULT: PASS violations=0 files=0 order=True | PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b | logs/C0b |
| L1 | pass | LAYER_CHECK RESULT: PASS violations=0 files=84 | LAYER_CHECK RESULT: PASS violations=0 (last line, ×1) | logs/C3 |
| T1 | pass | BRAND_CHECK:PASS; I18N_CHECK:n/a(due P1); SCENE_PERF_CHECK:n/a(due P2); ASSET_CHECK:n/a(due P2); gdlint:not_enabled | C4 tool markers PASS | logs/C4_* |
| M1 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M2 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M3 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M4 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M5 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M6 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| M7 | not_applicable | MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0 | module CLI (due P4) | logs/C5 |
| S1 | not_applicable | {"stage_list_total": 0, "modules": 0, "cli_marker": "ERROR", "cli_stages_solved": null, "reference_solution_cases_passed": 0, "status": "not_applicable"} | stages = CLI = tests | solvability.json |
| R1 | pass | required=0 missing=0 | TEST_PLAN §5.3 | required_tests.json |
| R2 | pass | dup=0 orphan=0 placement=0 | TEST_PLAN §5.3 | required_tests.json |
| R3 | pass | not_executed=0 failed=0 | TEST_PLAN §5.3 | required_tests.json |
| R4 | pass | planned_total=656 | TEST_PLAN §5.3 | required_tests.json |
| R5 | pass | {"tp_solve": "not_applicable", "bugs": []} | TEST_PLAN §5.3 | required_tests.json |
| G1 | pass | commit=nogit dirty=False phase=0 | phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only | run.json |

| 단계 | 종료 코드 | ms | 제한 s | 로그 |
|---|---|---|---|---|
| C0 | 0 | 32 | 30 | logs/C0_env.log |
| C0b | 0 | 23 | 60 | logs/C0b_pre_import.log |
| C1 | 0 | 2382 | 300 | logs/C1_import.log |
| C2 | 0 | 591 | 120 | logs/C2_check_scripts.log |
| C3 | 0 | 430 | 120 | logs/C3_layers.log |
| C4_brand | 0 | 205 | 120 | logs/C4_brand.log |
| C4_i18n | skipped(tool_not_present) | 0 | 0 |  |
| C4_scene_perf | skipped(tool_not_present) | 0 | 0 |  |
| C4_asset | skipped(tool_not_present) | 0 | 0 |  |
| C4_extract | 0 | 47 | 120 | logs/C4_extract.log |
| C5 | 3 | 21 | 300 | logs/C5_modules.log |
| C6 | 0 | 17339 | 900 | logs/C6_gdunit.log |
| W1 | 0 | 17339 | 1200 | logs/W1_gdunit_wnd.log |
| W2 | 0 | 17339 | 1500 | logs/W2_ui_w2.log |
| C7 | 0 | 48 | 60 | logs/C7_solvability.log |
| C8 | 0 | 47 | 60 | logs/C8_required_tests.log |
