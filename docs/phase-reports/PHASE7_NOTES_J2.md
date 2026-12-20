# Phase 7 단계 3 — P7-J2 메모 (측정 판정 도구 고침 — D-143 Q-M-6 · D-139) (작업자 메모, 정본 아님)

- 작업자: P7-J2 · 기준 커밋 `3ba4a955`(`git merge-base --is-ancestor 3ba4a955 HEAD` 참 — 시작 HEAD = 기준 커밋, ff-merge 안 함) · 가지 = 이 worktree 가지(병합 · push 안 함 — Queen).
- 까닭: P7-M 1차 측정(M4 참고) 메모 `PHASE7_NOTES_M.md` 4.1절 J-1 ~ J-4 — RD-LOW 결과를 판정하기 **전에** 도구가 정본 입력대로 읽게 고친다(D-143 Q-M-6). **판정 규칙(한도 · 4값 의미) · 지표 정의 · 예산 값 · 반복 수는 바꾸지 않았다**(D-143: 값을 본 뒤 규칙을 바꾸지 않는다).
- 소유 = `tools/performance/judge_perf.py` · `tools/development/summarize_bench.py` · `tools/ci/check_required_tests.py` · 시험 `tests/unit/tools/test_judge_perf.gd` · `test_summarize_bench.gd` · `test_ci_tools_p7.gd` · 견본 `tests/fixtures/ci_selftest/ev_p7_complete` · `ev_p7_partial` · PERFORMANCE_PLAN §8 · TEST_PLAN §5.6(고친 줄 · 머리 판 · 변경 이력) · 이 메모. 계획 ID는 새로 만들지 않았다(665 그대로).
- 고치지 않음: 제품 코드 · 보관본 `docs/release/perf/data/2026-12-20_M4-DEV_P7/**` · 측정 보고서 · `RD_SESSION_GUIDE.md` · 실행기 `tests/performance/launcher/**` · `tests/performance/bench/**`(할 일 8 안 함 — 4절) · `docs/_shared/**` · 결함 파일 · INDEX.

## 1. 고친 것과 판별력

| 결함 | 고친 것 | 판별 시험(고치기 전 = 실패 — 2절) |
|---|---|---|
| **J-1** PT-01이 BENCH-05 아닌 실행을 셈 | `pt01_inputs()` — PT-01 입력 = BENCH-05 월드 전환 대본 결과만(§8 PT-01 절차). 결과 `bench_id`가 BENCH-05가 아니면(BENCH-02 허브 — 진입 표식 `world_enter_request → hub_interactive`가 있어 진입으로 세던 것 · BENCH-08 · BENCH-01 등) 그 bench_id로, BENCH-05인데 `settings.p6`가 참이면(⑦ P6 부분) `BENCH-05 p6`로 빼고 `pt01.json` `excluded_runs{까닭: 수}` · `results_read`(읽은 수)에 남긴다. `results` = 넣은 수. `pt01.md`에 "넣지 않은 실행" 줄. bench_id 없는 옛 · 손 견본 결과는 그대로 넣는다(P4 꼴). 표준 출력 줄 꼴 그대로 | `test_pt01_counts_only_bench05_transition_runs` — BENCH-05 5 + BENCH-02 marks 2 + BENCH-08 1(+ P6 ABORTED 1): `MET exact=ok … reps=ok transitions=5` · `results` 5 · `results_read` 8 · `excluded_runs` BENCH-02 2 · BENCH-08 1 · BENCH-05 p6 1 |
| **J-2** PT-04가 ⑧ 1280x720 행 때문에 `reps=short` | 세션 `plan.json`(`format boko.bench_plan` — 실행 폴더에서 위로 4단계 안, 두 런처 모두 씀)이 `plan: p7`이면 BENCH-01 · 02 실행 이름 창 태그(`-r<n>-<측정>-<태그>-`)가 `res_of(p7_small_window)`이고 그것이 `res_of(p7_window)`와 다를 때 = ⑧(`plan_part: small_window`, `planned_reps` = `reps.small_window`). pt04 묶음 열쇠 끝 칸 = 계획 부분 → ⑧ 행은 판정 행이 아님(판정 `-` · `reference_small_window` · 실행 < 계획이면 `reps_below_plan`) → 기기 `scenes` · `reps` · `card_missing`에 들지 않는다. 기기 행 `small_window_rows`, `pt04.md` ⑧ 설명 줄 · 열. **창 모드로 가르지 않는다**(① 창 세션 — ps1 `-Window WxH`). `plan.json`이 없거나 두 태그가 같으면 가를 근거가 없어 예전 동작 | `test_pt04_small_window_rows_are_reference_by_plan` — ① + ⑧ 3회: `MET scenes=4 reps=ok` · ⑧ 행 2(`-` · 3/3) · `card_missing` 없음 / ⑧ 2회: `reps_below_plan` / ① 창 1920 세션: MET / plan.json 없음: 예전 값(`UNDECIDABLE scenes=6 reps=short`) |
| **J-3** PT-06 스윕 1.0 점에 medium 섞임 | `SWEEP_QUALITY = "low"`(§2.4 ② — 0.75 점 = ① 여유 low 기본 배율이므로 세 점 모두 low). 다른 품질 여유 실행(③ medium — 기본 배율 1.0)은 스윕에서 빼고 스윕 행 `other_quality_runs`로 셈 · 행 `quality` 칸, `pt06.md` 스윕 표 "품질" · "다른 품질(뺀 실행)" 열 | `test_pt06_sweep_compares_same_quality_only` — low 1.0 p50 20 + medium 1.0 p50 40: 1.0 실행 3 · p50 20.0 · 감소 0.5 = 40.0 % · `other_quality_runs` 3 |
| **J-4** summarize 냉/온 표가 BENCH-08을 안 봄 | `TAG_RE` 종류에 `boot(_…)`, 장면 키 `boot:<묶음>`(boot_real → `boot:real` "부팅(실제)"). 결과 `content_stats` `engine_ms_at_menu` · `engine_ms_at_start` · `boot_ms` · `boot_outcome` · `discover_cold.ms` · `discover_warm.ms`를 읽는다. 부팅 실행은 장면 프레임 설정 · 판정 표(`configs` · `runs`)에 넣지 않고(예전과 같음) `boot_configs`(장면 · 창 · 품질 · 냉/온 · 드라이버마다 중앙값 (최소–최대, n) · 계약 = 냉/온 각 5 · 점검: 반복 수 미달 · 완료 아님 · MC-1 · MC-2 · `boot_outcome ≠ started`) · `boot_runs`로 summary.json에 낸다. tables.md "냉시작 / 온시작" 표 = BENCH-08 행 + 옛 BENCH-02 허브 냉/온 행(값 그대로, 부팅 칸 `—`), 둘 다 없을 때만 "미측정" | `test_boot_real_cold_warm_rows_are_in_cold_warm_table` — 냉 5 · 온 5: `BENCH-08 부팅(실제) · 냉시작 … \| 5 (5) \| 1762 (1724–1780, 5) \| 533.0 …` · 온 `1744 (1675–2033, 5)` · `boot_configs` 2 · `configs` · `runs`에 BENCH-08 없음 / 온 4 + 옛 BENCH-02 냉 1: `4 (5)` · "반복 수 미달 4/5" · BENCH-02 행 함께 |
| **PT02 E 게이트**(D-139) | `EVIDENCE_SPEC[7]`에 `PT02`(`pt02.json` · `format boko.pt02_verdict` · `docs/release/perf` 재귀 · 경로에 `_P7`) — PT03 ~ PT06과 같은 꼴(있는지 · format만). 행 REQ-PROC-173(메모리 누수 확인 — 노드 수 · orphan 정확 기준이 PT-02)에 `PT02`. 견본 `ev_p7_complete`에 `pt02.json` · expected `PT02 PRESENT`, `ev_p7_partial` expected `PT02 NOT_RUN`. 명세 출처 줄 `v0.7.31` | `test_evidence_pt02_item` — 바른 파일 `PRESENT files=1` · 173 행에 PT02 / 틀린 format `INCOMPLETE missing_fields [format]` / `_P7` 없는 경로 · 파일 없음 `NOT_RUN` + judge_ci 자기 검증 `ev_p7_complete` · `ev_p7_partial` live-evidence |

## 2. 고치기 전 실패 확인

새 시험을 먼저 쓰고 **고치기 전 도구**(기준 커밋 `3ba4a955`의 세 도구)로 돌렸다 — `run_tests.sh … --add test_judge_perf.gd --add test_summarize_bench.gd --add test_ci_tools_p7.gd`(격리 HOME `build/scratch/J2/home`): **38 cases · 0 errors · 47 failures**, 실패 = 새 시험 6개만(기존 32개는 PASSED). 첫 실행은 없는 키 접근 runtime error로 단정 전에 멈춰서(5 errors) 시험을 `.get(키, 기본값)`으로 고쳐 다시 돌린 값이다.

| 시험 | 고치기 전 값 |
|---|---|
| J-1 (BENCH-02 · 08 섞임) | `PT01_RESULT: REFERENCE_ONLY exact=unknown budget=ok reps=short device=low transitions=7` · results 8 · 표에 robo_factory/first 2행 |
| J-1 (+ P6 ABORTED) | `PT01_RESULT: NOT_MET exact=fail budget=ok reps=short device=low transitions=7` |
| J-2 | `PT04_RESULT: UNDECIDABLE device=low scenes=6 reps=short` · `card_missing ["BENCH-01 puzzle:A:run: closed"]` · 1280 행 = BENCH-01 UNDECIDABLE(card_part · worst `card_missing=closed`) · BENCH-02 UNDECIDABLE |
| J-3 | 1.0 점 실행 6 · p50 30.0 · 감소 0.5 = 60.0 % · `other_quality_runs` 없음 |
| J-4 | 표 "냉시작·온시작 \| **미측정** — 이 세션에 냉/온 실행 없음" · `boot_configs` 없음 |
| PT02 | judge_ci 자기 검증 `ev_p7_complete … MISMATCH live-evidence PT02=None(want PRESENT)` · `ev_p7_partial … PT02=None(want NOT_RUN)` · 직접 실행 `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=9 …`(PT02 없음) · REQ-PROC-173 행에 PT02 없음 |

고친 뒤 같은 세 파일: **38 cases · 0 errors · 0 failures**(5절).

## 3. 보관본 다시 판정 (`2026-12-20_M4-DEV_P7` — 보관본 · 보고서는 고치지 않음)

전 = 기준 커밋 도구 사본(`git show 3ba4a955:<도구>`), 후 = 고친 도구. 출력 = `build/j2_P7_before/` · `build/j2_P7_after/`(커밋 안 함). 입력 = 보관본 `…_p7_437af16` · `…_soak_437af16` · `…_soak_437af16-2`(stages), `--budgets tests/performance/budgets.json`. ref_dev 줄만 적는다 — normal · low 줄(UNDECIDABLE · NO_DATA)은 전 · 후 모두 같다.

| 명령 · 입력 | 전 | 후 |
|---|---|---|
| `pt01` p7 전체 | `REFERENCE_ONLY exact=unknown budget=ok reps=ok device=ref_dev transitions=100`(results 140 · exact_unknown 20) | `REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80`(results 20 · results_read 140 · 뺀 실행 BENCH-01 28 · BENCH-02 20 · BENCH-03 8 · BENCH-04 8 · BENCH-05 p6 6 · BENCH-08 10 · BENCH-09 40) |
| ↳ robo_factory 첫 진입 행 | 25 실행 · 759.1 (739.0–1147.0) | 5 실행 · 759.1 (745.6–765.1) — BENCH-02 허브 20 실행이 빠짐 |
| `pt01` BENCH-05만 | `REFERENCE_ONLY exact=ok … transitions=80` | 같음 |
| `TRANSITION_BUDGETS` | `ok rows=31 over=0 device=ref_dev` | 같음 |
| `pt02` stages | `MET device=ref_dev worlds=4 increased=0 decreased=1` · `PT02_OVERALL: MET devices=ref_dev` | 같음 |
| `pt03` p7 | `REFERENCE_ONLY device=ref_dev scenes=13 over_design=1` | 같음 |
| `pt03` p7 + soak + stages | `REFERENCE_ONLY device=ref_dev scenes=14 over_design=2` | 같음 |
| `pt04` p7 | `REFERENCE_ONLY device=ref_dev scenes=6 reps=short`(card_missing `BENCH-01 puzzle:A:run: closed` — ⑧ 1280 행) | `REFERENCE_ONLY device=ref_dev scenes=4 reps=ok`(flags 없음 · ⑧ 참고 행 2 — BENCH-01 · 02 각 3/3, fps_avg 39.7 · 34.3) |
| `pt05` soak | `MET device=ref_dev laps=186 leak=ok stability=ok` | 같음 |
| `pt06` p7 | `COMPLETE device=ref_dev scenes=4 over=0` | 같음(줄) |
| ↳ 스윕 BENCH-01 | p50 1.0 / 0.75 / 0.5 = 5.194 / 4.857 / 4.730 · 감소 6.5 / 8.9 % · 병목 "혼합(경계 사이)" · 1.0 실행 6 | 4.725 / 4.857 / 4.730 · 감소 −2.8 / −0.1 % · 병목 "CPU 한계" · 1.0 실행 3 · 다른 품질 3 |
| ↳ 스윕 BENCH-02 | 4.48 / 4.453 / 4.137 · 감소 0.6 / 7.7 % · "혼합(경계 사이)" · 1.0 실행 6 | 3.776 / 4.453 / 4.137 · 감소 −17.9 / −9.6 % · "CPU 한계" · 1.0 실행 3 · 다른 품질 3 |
| `summarize_bench.py` p7 냉/온 표 | "냉시작·온시작 \| **미측정** — 이 세션에 냉/온 실행 없음" | 냉 `1762 (1724–1780, 5)` · boot_ms 538.8 · discover_cold 64.2 / 온 `1744 (1675–2033, 5)` · 524.9 · 63.7 — 점검 없음(보고서 값과 같음). `configs` · `checks` · `runs`(104) · 스윕(low만 — 3.776)은 전과 똑같다 |

- 스윕 병목 칸이 "혼합" → "CPU 한계"로 바뀐다(`SWEEP_CPU_PCT` ≤ 5 % 규칙 그대로 — 섞인 medium 값이 빠져서). 보고서 `2026-12-20_M4-DEV_P7_m1.md` PT-06 표는 사람 판단으로 "GPU 채움 한계 아님"이라 적고 "도구 = 혼합(경계 사이)"를 함께 적었다 — 보고서는 고치지 않았다(다음 보고서부터 도구 값이 사람 판단과 같아진다).

## 4. 할 일 8 (Q-M-5 — `bench_soak.gd` 허브 노드 목록 요약): **안 함**

D-143 Q-M-5(PT-02 노드 줄어듦 — adventure_island 허브 −1 · −5 — 계측, 단계 3 도구 작업자 몫 · 선택). 넣으면 스테이지 패스(`--soak-pass stages`, 실기 창 실행)로 줄이 실제로 나오는지 확인해야 하는데 이 작업에서는 그 실행을 하지 않는다 — 확인 없이 벤치 코드를 바꾸지 않았다. 다음 M4 · RD-LOW 스테이지 패스를 돌리는 작업에 함께 배정하는 편이 낫다(PT-02 판정에는 영향 없음 — 줄어듦은 통과 + `decreased` 표시).

## 5. 정본 글 바꾼 줄

- **PERFORMANCE_PLAN 0.6.3 → 0.6.4**: 머리 1줄 · 작성 칸 판 목록 · §8 명령 줄(`pt01`은 그대로 → 입력 = BENCH-05 대본 결과만, 다른 벤치 · P6 부분은 `excluded_runs`) · §8 JSON 칸 줄(v0.6.4 칸 → 이 메모 1절) · 판정 표 `pt04` 입력 칸(⑧ 참고 행 — `plan.json`) · `pt06` 입력 칸(스윕 low만) · §12.4 변경 이력 0.6.4 한 줄. 판정식 · 한도 · 출력 줄 꼴은 그대로.
- **TEST_PLAN 0.7.30 → 0.7.31**: 머리 1줄 · 작성 칸 판 목록 · §5.6 P7 항목 줄(`PT02` 더함) · 행 줄(173 행에 PT02) · 견본 줄(`ev_p7_complete` pt02.json) · 변경 이력 0.7.31 한 줄. 계획 ID · 합계 665 그대로.

## 6. 관찰 (규칙은 그대로 — 바꾸지 않음)

- **O-1 pt04 여유 행 배율 섞임**: pt04 묶음 열쇠에 배율이 없어 BENCH-01 · 02 low 여유 행 = ① 여유 + ② 스윕 1.0 · 0.5(보관본 9 실행). 여유 행은 판정 칸 `-`라 판정 · 줄에 들지 않는다.
- **O-2 pt06 표에 ③ · ⑧ 행**: pt06 표(보고형)는 입력 ① ② 밖의 ③ medium 여유 · ⑧ 1280 실사용 행도 적는다(`scenes` · `COMPLETE` · `over`에는 영향 없음 — 보관본 전 · 후 같음).
- **O-3 스윕 해상도**: 스윕은 해상도로 가르지 않는다. §2.4 "기기 기본 해상도가 1920×1080보다 크면 1920×1080 전체 화면도" 세션이면 ② 세 점에 두 해상도가 섞일 수 있다(M4 보관본은 2560x1440 하나뿐이라 영향 없음).
- **O-4 ⑧ 가르기 근거**: ⑧은 `plan.json` 없이는 가르지 않는다(옛 세션 · 손으로 모은 폴더 = 예전 동작 `reps=short`). `p7_window`와 `p7_small_window`가 같은 해상도(`-Window 1280x720`)면 실행 이름으로는 ①과 ⑧을 가를 수 없다(실행 이름이 같은 꼴) — 그 경우도 예전 동작.

## 7. Queen 결정 요청

1. **O-3** — RD-LOW가 1920×1080보다 큰 화면이면 스윕 · pt06 행을 해상도로도 가를지(지금은 pt04만 해상도로 가름).
2. **O-1 · O-2** — pt04 여유 행 · pt06 행 열쇠에 배율을 넣을지, pt06 표의 ③ · ⑧ 행에 참고 표시를 붙일지(판정 값에는 영향 없음 — 표 읽기 문제).
3. **O-4** — RD-LOW 세션 지시서에 "①을 1280x720 창으로 돌리지 않는다"를 적을지(그 경우 ⑧과 구별 불가), 또는 런처가 ⑧ 실행 이름에 구분 조각을 넣게 할지(실행기 소유 — 이번엔 안 고침).
4. **PT02 E 게이트 꼴** — 지금은 다른 PT 항목처럼 있는지 · `format`만 본다. `overall` 칸(게이트 값 — D-139)을 필수 칸으로 볼지, PT02를 TEST-027(저사양 환경) 행에도 넣을지.

## 8. 실행한 명령 · 결과 (경로는 저장소 기준 · 격리 HOME `build/scratch/J2/home`)

| 명령 | 결과 |
|---|---|
| 고치기 전 — `tools/ci/run_tests.sh --report-dir res://build/scratch/J2/before … --add test_judge_perf.gd --add test_summarize_bench.gd --add test_ci_tools_p7.gd` | 38 cases · 0 errors · 47 failures(새 시험 6개) — 2절 |
| 고친 뒤 — 같은 세 파일(`--report-dir res://build/scratch/J2/after`) | 38 cases · 0 errors · 0 failures |
| `tools/ci/run_tests.sh --add res://tests/unit/tools`(전체 도구 시험 26 파일 — `test_bench_launcher_p7.gd` 5/5 포함) | 208 cases · 0 errors · 0 failures · 종료 0 |
| `python3 -I tools/ci/judge_ci.py --selftest tests/fixtures/ci_selftest` | `CI_SELFTEST RESULT: PASS cases=55 mismatches=0`(`ev_p7_complete` · `ev_p7_partial` live-evidence OK) |
| 보관본 다시 판정(`build/scratch/J2/rejudge.sh` — 전 · 후) | 3절 |
| `python3 -I tools/ci/check_required_tests.py --evidence --phase 7 --repo .`(이 저장소) | `EVIDENCE_ITEM PT02 PRESENT files=1`(보관본 `…_soak_437af16-2/pt02.json`) · `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=10 present=7 incomplete=0 not_run=3`(SCN06-3RUN · GATE-RUN · PHASE-REPORT — 아직 없음) |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py`(뒤 `git checkout docs/_shared/review/r2/out/`) · `extract_planned_tests.py` | R1 종료 0(192/192) · R2 종료 0 · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` — 커밋 전 작업 트리 |

## 9. 끝 점검 (커밋된 깨끗한 트리 `93144f42` — 그 뒤 커밋은 이 메모뿐)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 7` | run_id `20261220T070754Z-93144f4-ikli` · `CI_VERDICT RESULT: FAIL failed_checks=3` = **예상한 셋만**: PR1 `PR:not_run` · R3 `not_executed=10 failed=0`(창 시험 — BUG-0064 · ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · SCN-02 · SCN-03 · UX-A03 · UX-A09, 모두 `(windowed)`) · R5 `BUG-0064`(`gdunit_wnd` — 창 결과 없음)만. C0 ~ C7 종료 0 · C6 1943 cases · `<failure>+<error>` 0 · V1 ~ V12 · CU1 · PI · L1 · T1 pass |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `checks=192 passed=192 findings=0` · R1 ALL PASS |
| `python3 docs/_shared/review/r2/run_all.py` 뒤 `git checkout docs/_shared/review/r2/out/` | 종료 0 · 트리 깨끗 |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out <임시>` | `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
