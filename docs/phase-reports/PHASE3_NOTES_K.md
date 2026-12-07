# Phase 3 단계 6b — P3-K 도구·시험 인프라·측정·정본 마무리 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P3-K(2026-12-08, 단계 6b 유일한 작업자). 읽은 것: `PHASE3_STEP6_BRIEF.md`(§2 D-065 · §3 C6-1~C6-7 · §4.5 · §5) · `docs/_shared/BRIEF.md` D-066 ·
> `PHASE3_STEP6_INVENTORY.md`(§2.2 "W3 도구·시험 인프라" 행 · §1 표) · `PHASE3_NOTES_{I,J,L,N}.md`(변경 요청) · `PHASE3_NOTES_M.md`(측정 명령·전 값) · `PHASE3_REVIEW.md` §3(R-β 변이 표).
> 시작 커밋 `610c574`(main — 빨리 감기 필요 없음). 시각은 UTC(이 Mac 시계 = UTC+9). Godot = 격리 HOME(`tools/ci/g`, 저장소 밖 스크래치).

## 1. 진행 표

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | 목록 W3 행 항목 | 진행 중(§2.1) | |
| 2 | C6-7 R-14 강화(규칙·견본·LC-T16) | **완료** | `04870f6` |
| 3 | CR-M5 C6 2,400 s(한 커밋) | **완료** | `257b027` |
| 4 | M1 고친 뒤 측정 | headless **완료**(§3) · 창 BENCH-01 여유 측정 = 대기(벤치 빌드와 함께) | `98c4720` · `8a89e86` |
| 5 | VM-P5 BENCH-07 방법 · PB-T07 · 정본 수치 | 대기 | |
| 6 | R-β 변이 18 다시 돌리기 | 대기 | |
| 7 | D3 검사 도구 규칙(CR-J5) | 대기 | |
| 8 | 정본 마무리(D-066) | 대기 | |
| 9 | S-OBS | **완료** | `7d4138f` |
| 10 | Windows 측정 zip | 대기 | |

## 2. 항목별 처리

### 2.1 목록 W3 행(`PHASE3_STEP6_INVENTORY.md` §1 행 번호)

| # | ID | 처리 | 상태 |
|---|---|---|---|
| 3 | R-A3(R-14 규칙·견본) | 아래 2.2 | 완료 |
| 18 | R-D6(문서 갈래) | Q4 = (a)(시험 갈래 — P3-I가 SC-T18을 실제 컨트롤러 보고서로) → TEST_PLAN SC-T18 문구 "EC-T18·T19의 보고서" 그대로가 맞다 | 해당 없음(문구 불변) |
| 24 | VM-P5 · CR-M3 | (진행) | 대기 |
| 25 | M1-측정 | §3 | headless 완료 |
| 28 | CR-M5 · C-15 | TEST_PLAN §4.1 C6 행 2400 s(+ 변경 이력 0.7.9) · `ci_pipeline.py` `TIMEOUTS["C6"]` · `run_tests.sh` 기본값·머리 주석 — 한 커밋 | 완료 `257b027` |
| 29 | W1-TO | 지시대로 바꾸지 않음(잠금 풀린 화면 실측 뒤 — Queen 게이트) | 보류 |
| 69 | V-REQ5(json 갈래) | (진행) | 대기 |
| 79 | CR-F4 | (진행) | 대기 |
| 80 | D-REQ1 | `assets/THIRD_PARTY.md` 머리 = PS-T08 지금 규칙(`addons/**`·`assets/**` 모든 파일 = 표 행 또는 자체 제작 접두어, TEST_PLAN v0.7.7 C-13) + 변경 이력 한 행 | 완료 `7d4138f` |
| 81 | D-REQ3 | `summarize_bench.py` 머리 주석·`MC2_KEYS` 주석·요약 문장 = macOS·Windows 10 s CPU ≤ 15 % · Linux 1분 load ≤ 1.0(판정 코드 그대로) + 문장 단언(`test_conditions_and_build_provenance_are_reported` 함수 안) | 완료 `7d4138f` |
| 82 | D-REQ5 | TEST_PLAN C6 행 "지금 24개, `MIN_TESTS` 24 — 24 아래면 실패" | 완료 `257b027` |
| 83 | CR-G3 | (진행) | 대기 |
| 84 | Q-F3 | Q16 = (b) 도구 변경 없음(D-063 Q-H1 운영으로 닫음) | 해당 없음 |
| 85 | S-OBS | 아래 2.3 | 완료 `7d4138f` |
| 86 | N-D-09 | Q18 = (b) 그대로 | 해당 없음 |

### 2.2 C6-7 R-14 ②(편집기·HUD의 `get_world`)

- 규칙: `layer_rules.json` `forbidden_calls_from`에 `res://presentation/editor/`·`res://presentation/hud/` 항목 `{rule: "R-14", methods: ["get_world"], note}`.
  검사기(`layer_check_core.gd`)는 이 키의 항목마다 선택 칸 `rule`(없으면 R-19 — 기존 항목 그대로)을 읽어 위반 줄의 규칙 번호로 쓴다 — 잡는 법은 R-19와 같다
  (`.get_world(` 호출 · 괄호 없는 참조 `.get_world` · 이름 문자열 `"get_world"`/`&"get_world"` — AR §2.4 R-14 ②의 "메서드 이름 기준").
- 견본 `tests/fixtures/layer_check/lc_t16_world/`(LC-T16 **같은 ID 안** — 계획 ID 불변): 위반 4(편집기 호출·저장한 참조·이름 문자열 + HUD 호출) /
  통과: 디버거·세션 질의(`get_goal_status`·`cloud_params`·`get_step_info`) · 비슷한 다른 이름(`get_world_3d()`·`get_world_environment`·변수 `world_size`) ·
  `presentation/puzzle/`의 `get_world()`(대상 밖 — AR §2.4).
- 지금 main(`610c574` 뒤): 실제 프로젝트 검사(`test_real_project_has_no_layer_violations`) 위반 0 — P3-J CR-J2와 같음.
- TEST_PLAN LC-T16 행에 ② 문구(P3-L 변경 요청 2). 정본 AR §2.4 JSON 요지·"켠다" 문구는 정본 마무리(항목 8)에서.

### 2.3 S-OBS(Q17 (a))

- `extract_planned_tests.py` `name` = 이름 칸 **첫 백틱 쌍 안** `test_…`(새 함수 `test_name`). 전에는 앞뒤 백틱만 떼어 꼬리가 붙었다.
- 전·후 추출 비교(같은 트리, `python3 -I tools/ci/extract_planned_tests.py --out …` 두 번): **합계 656 = 656 · ID 순서 같음 · name 밖 칸(phase·mode·section·line·conditional) 모두 같음 ·
  Phase ≤ 3 비조건부 426 = 426**(R1 요구 428은 CI `required_tests.json`으로 확인 — §4) · 바뀐 name 22개(RW-T08·RW-T14·IT-SL-04·07~12·IT-LO-02·06·08·ES-T05·12~14·SCN-01~06)는
  모두 "옛 값의 첫 백틱 앞까지"와 같음 · 남은 꼬리 0. `name`은 판정기(C8·C9)가 읽지 않는다(grep) — R 게이트 영향 없음.
- ID 없는 시험 `test_ci_selftest.gd::test_planned_test_names_are_the_first_backtick_pair`(하위 프로세스로 추출기 — 꼬리 0, SCN-03 이름·모드 windowed·Phase 3, RW-T08 이름).

## 3. 측정 — M1 고친 뒤(지시 4)

기록 = **`docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md`**(원자료 `docs/release/perf/data/2026-12-08_M4-DEV_P3_vm_cost/`).

- **조건**: 18:11:43~18:17:08Z — 1분 load **1.67 ~ 2.33**(모든 묶음 ≤ 4) · 다른 Godot **0**(묶음마다 앞뒤 `pgrep -i godot`) · 화면 잠김 Yes · 앞뒤 `uptime` 기록(`conditions.txt`).
- **먼저 반영**: P3-I ④ — `vm_profile.gd` L2 한도 사본 `frame_time_cap_ms = 0`(HeadlessRunner와 같게) · P3-J CR-J1 — `bench_puzzle.gd`가 제품 `_process`를 끄지 않고
  SceneManager에 실행기 표본기를 넣어 PuzzleStage(`vm_sim`)·화면(`editor` + 표시 시계)이 스스로 잰다(`98c4720`) + 측정 창 단계 합(`8a89e86`).
- **전 → 후**(같은 명령 — P3-M 메모 §4):

| 무엇 | 전 | 후 |
|---|---|---|
| `vm_profile` L2 최악 보드 forever(µs/단계) | 547.80(P3-M) · 549.67(P3-I 전) | **20.30** |
| `vm_profile` L2 작은 보드 forever_change 2×1 | 19.80 · 20.00 | **12.39** |
| `world.state_key()` 최악 보드(µs) | 1,562 | **0.948** |
| 실제 퍼즐 busy — VM이 돈 프레임 `vm_sim_ms` | 예산 200 프레임 **109.6 ms**(107.7–111.2, 87개) | **1.42 ms**(3회 중앙값 1.422 · 1.420 · 1.417, 최대 3.15~3.47) |
| 실제 퍼즐 busy — µs/단계 | 548 | **22.5 · 22.7 · 22.8** |
| 실제 퍼즐 worst(BENCH-01 300노드 3배속) — VM이 돈 프레임 | 76개 2~4.1 ms | 77개 **중앙값 2.26 ms**(최대 2.38; 1차 최대 4.80) — **그대로**(명령마다 열쇠 재직렬화 — VM-P1 (b) 몫, 결정 요청 §7) |
| BENCH-07 옛 방법 worst → budget_low | 33.99 → 58 | 34.76 → 57 |

- 판정 = 판정 불가(M4 — 기준 기기 아님).

## 4. 실제로 돌린 명령과 결과

| 때(UTC) | 명령 | 결과 |
|---|---|---|
| 18:0x | `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(CR-M5 고친 트리) | `exit=0` · `checks=192 passed=192 findings=0` · R1 ALL PASS |
| 18:09 | `tools/ci/to 400 tools/ci/g --headless --path . --import` | 첫 번 **종료 139**(가져오기 중 엔진 비정상 종료 — `Pretendard-Regular.otf` 다시 가져오기 줄에서) → 같은 명령 다시 종료 0. 코드와 무관한 1회성으로 봄(기록만) |
| 18:09 | GdUnit `test_bench_runner_smoke.gd`(첫 번 — 내 시험 들여쓰기 오류 `Parse Error`) → 고친 뒤 | 4/4 통과 |
| 18:11~18:15 | 측정 1차(§3 — `vm_microbench` 1000 · `vm_profile` 100 · busy ×3 · worst) | 모두 종료 0 |
| 18:16~18:17 | 측정 2차(busy ×3 · worst — 단계 합 칸 추가 뒤) | 모두 종료 0 |
| 18:17 | GdUnit `test_layer_rules.gd`·`test_summarize_bench.gd`·`test_ci_selftest.gd` | 61/61 통과(실제 프로젝트 계층 검사 위반 0 포함) |
| 18:2x | 도구 변이 K01~K09(§5.1) | 9/9 잡힘 · 끝난 뒤 `git status` = 이 메모만(코드 되돌림 확인) |

## 5. 변이 표

도구: 스크래치 변이 실행기(파일 한 곳을 글자 그대로 바꿈 → 그 시험 파일만 GdUnit headless → 실패 확인 → `git checkout -- <파일>`). 커밋한 깨끗한 트리에서.

### 5.1 도구 변이(바꾼 도구마다 2개 이상)

| # | 도구(`파일:줄`) | 변이 | 시험 | 실패 출력(한 줄) |
|---|---|---|---|---|
| K01 | `tools/development/layer_check_core.gd:909` | 항목의 `rule` 칸 무시(늘 R-19) | LC-T16 `test_r14_editor_must_not_reference_engine` | `LC-T16 ② bad list … presentation->- R-19 get_world`(기대 R-14) |
| K02 | `tools/development/layer_rules.json:296` | HUD 항목 빠짐(편집기만) | 같은 시험 | `LC-T16 ② bad list`(위반 3 — `presentation/hud/board_overlay.gd:5` 없음) |
| K03 | `tools/development/layer_check_core.gd:698` | 이름 문자열 판정이 R-19만 | 같은 시험 | `LC-T16 ② bad list`(`coding_editor_screen.gd:7` `call(&"get_world")` 없음) |
| K04 | `tests/performance/bench/bench_puzzle.gd:167` | 벤치가 제품 `_process`를 끔(P3-M 꼴) | `test_puzzle_scene_runs_layout_a_and_b` | `Expecting to be greater than: 0.000000 but was 0.000000`(vm_sim·editor 0, 표시 시계 0) |
| K05 | `tests/performance/bench/bench_puzzle.gd:154` | 표본기를 SceneManager에 안 넣음 | 같은 시험 | `Expecting to be greater than: 0.000000 but was 0.000000`(vm_sim_ms 최대 0) |
| K06 | `tools/development/summarize_bench.py:723` | MC-2 옛 문장 | `test_conditions_and_build_provenance_are_reported` | `Expecting: '### 프레임·draw call…' … contains '기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux …'` |
| K07 | `tools/development/summarize_bench.py:723` | `%` 이스케이프 빠짐 | `test_summarize_bench.gd` 6개 | `Traceback … summarize_bench.py … main()`(형식 오류) |
| K08 | `tools/ci/extract_planned_tests.py:140` | 옛 이름 꼴(앞뒤 백틱만) | `test_planned_test_names_are_the_first_backtick_pair` | `name tails: RW-T08=test_persistence_bonus_once\` (**조건부** …` |
| K09 | `tools/ci/extract_planned_tests.py:151` | 백틱까지 이름에 | 같은 시험 | ``name tails: REG-T01=`test_core_catalog_loads_and_freezes` …`` |

### 5.2 R-β 변이 18 다시 돌리기

(진행)

## 6. 변경 요청

(진행)

## 7. 결정 요청

| # | 무엇 | 선택지 · 권장 |
|---|---|---|
| K-Q1 | **VM-P1 (b)**(열쇠 = 실행 중 바뀌는 상태만) — D-066 "P3-K 측정 뒤 재검토" | 측정(§3): 명령 없는 반복은 C6-5·C6-4로 1.4 ms 프레임(해결). **명령 있는 반복은 그대로** — 최악 보드에서 반복 머리 한 단계 ≈ 1.6~2.3 ms(명령마다 세대가 올라 보드 전체를 다시 직렬화), 상한(C6-4)은 단계를 나누지 못해 그런 프레임이 2.26 ms(BENCH-01 300노드 3배속, 20 s 창에 76개 > 2 ms). (a) P3 그대로 — 최악 보드(16×16·엔티티 128)는 측정용 견본이고 W1 실제 보드는 ≤ 8×8(작은 보드 열쇠 ≈ 17 µs), 기준 기기 측정(PT-AB·BENCH-01) 뒤 P6 성능 다듬기에서 (b) / (b) 지금 — AR §5.2·DM TP-7·CE VM-E2a·SIM-T52 개정 + 완전성 논증. **권장 (a)** — 실제 콘텐츠 보드에서 2 ms를 넘는지 기준 기기로 먼저 보고, 정의를 바꾸는 큰 변경은 그 근거로 |
