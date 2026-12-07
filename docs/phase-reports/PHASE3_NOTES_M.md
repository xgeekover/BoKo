# Phase 3 메모 — P3-M 측정 (작업자 메모, 정본 아님)

> 지시: Queen → P3-M(2026-12-07), `PHASE3_STEP4_BRIEF.md` §3(1~5). 공통 규칙 = `PHASE3_STEP2_BRIEF.md` §1~§4 · `PHASE3_STEP3_BRIEF.md` §2.
> 읽은 것: PERFORMANCE_PLAN §1.2·§1.3·§3·§5.7·§5.10·§6·§7(BENCH-01·07·09)·§8(PT-AB)·§10.2 · TEST_PLAN §4.1(C6·W1 타임아웃 규칙)·§6.4·PB-T07 행 ·
> `docs/release/perf/MEASUREMENT_FORM.md` · `P2_M4_2026-12-05.md` + `data/2026-12-05_M4-DEV_P2/` · `WINDOWS_BENCH_HOWTO.md` · BRIEF D-037·D-054·D-056(C-14·C-15)·D-063 ·
> `PHASE3_NOTES_E.md`·`PHASE3_NOTES_G.md`(Q-G2)·`PHASE3_NOTES_H.md`(N-H05·N-H09·CR-H3) · `PHASE3_NOTES_D.md`(Q-D3·N-D-12). 시각은 UTC.
> 기준 커밋 `65518e5`(단계 4 조립 병합 + D-063). 브랜치 `worktree-agent-a8b68619655138860`.

## 0. 측정 조건 (정직하게)

- 이 Mac(Apple M4, 10스레드)에는 **프로젝트와 무관한 외부 부하**(다른 에이전트 세션·브라우저 자동화 `node`·`chrome-headless-shell`·`java`·가상 머신·
  Spotlight 색인)가 있다 — 끌 수 없다. Spotlight는 이 worktree가 큰 폴더(`build/ci/<run>/`)를 쓸 때도 깨어나는 것으로 보인다(측정 뒤마다 `mds_stores` 상위).
- 규칙(Queen 지시 §3): 측정 묶음 앞에 **1분 load ≤ 4.0**을 60 s 간격으로 기다림(묶음마다 최대 30분), 묶음 앞뒤로 `uptime`·CPU 상위 5개·Godot 실행 수 기록,
  안 내려가면 "부하 중(load x.x)"으로 적고 그 값으로 만든 타임아웃 제안은 **확정 아님**. (참고: PERFORMANCE_PLAN §3.1 MC-2는 macOS도 "10 s 시스템 CPU ≤ 15 %"
  — 벤치 런처가 그것을 본다. C6·W1·BENCH-07은 런처 밖이라 Queen의 load 규칙만 적용.) 측정 중 load는 30 s마다 따로 적었다(스크래치 `loadmon`).
- **화면 잠김**: 시작 때 `CGSSessionScreenIsLocked = Yes`(13:35Z). 창 항목은 실제로 그려지는지 확인한 뒤에만 값으로 쓴다.
- 시작 기록(13:35:54Z): load 12.72 / 10.82 / 10.01 · 상위 = `mds_stores` 78 % · `mds` 49 % · `mdworker_shared` ×3 37~38 %(**Spotlight 색인**) · Godot 0 · 잠김 Yes.
  → 13:39:02Z load 1분 2.26(색인 끝남)에서 첫 측정 시작.

## 1. 진행 표

| # | 항목 | 상태 | 비고 |
|---|---|---|---|
| 1 | C6·W1 실측 3회 → 타임아웃 제안 | 진행 중(C6) | W1 = 창 항목 — 아래 §3 |
| 2 | Q-G2 VM 단계 비용(BENCH-07 1,000회 + 원인 + 실제 퍼즐 프레임 비용) | 대기 | 측정 도구 초안 준비(스크래치) |
| 3 | BENCH-01 실제 퍼즐 + BENCH-09 A/B → PT-AB 보고서 | 대기 | 장면·견본 모듈·실행기 변경 초안 준비 |
| 4 | Windows 측정 zip 갱신 + HOWTO | 대기 | |
| 5 | 자동 점검 도구 창 실행(Q-D3) | 대기 | |
| — | 검증 run_ci --phase 3(headless) | 대기 | |

## 2. 실행 기록

| 시각(UTC) | 명령 | 결과 |
|---|---|---|
| 13:35~13:39 | load 기다림(`waitload` 60 s 간격) | 13.06 → 4.25 → **2.49**(4회째) — Spotlight 색인 끝남 |
| 13:39:06~13:47:21 | `tools/ci/run_ci.sh --phase 3`(headless, 깨끗한 트리 `65518e5`) — **C6 측정 1** | run `20261207T133906Z-65518e5-x010` · `CI_VERDICT RESULT: FAIL failed_checks=1` = R3만(`not_executed=9 failed=0` — 창 모드 ID) · R1 `required=428 missing=0` · G1 `dirty=False` · testcase 1013 · **C6 476,207 ms** |
| 13:47~13:49 | load 기다림 | 8.82 → 4.92 → **3.10**(3회째) |
| 13:49:55~13:58:30 | 같은 명령 — **C6 측정 2**(메모 파일을 C0 동안 트리 밖에 두어 `dirty=False`) | run `20261207T134955Z-65518e5-bt3c` · 같은 판정(R3만, R1 missing 0, G1 dirty False) · testcase 1013 · **C6 498,170 ms — 부하 중**(13:51~13:56 load 22~30) |
| 13:58~14:04 | load 기다림 | 9.27 → 26.00 → 14.97 → 9.94 → 5.90 → 4.30 → **2.45**(7회째) |
| 14:04:49~14:12:56 | 같은 명령 — **C6 측정 3**(같은 방법으로 `dirty=False`) | run `20261207T140449Z-65518e5-8159` · 같은 판정(R3만 `not_executed=9 failed=0`, R1 `required=428 missing=0`, G1 dirty False) · testcase 1013 · **C6 467,954 ms** |

## 3. 항목 1 — C6·W1 실측

| 회 | run_id(커밋) | 앞 load 1분 | 측정 중 load(30 s 표본) · CPU 상위 | 뒤 load | C6 ms(testcase) | W1 ms | 비고 |
|---|---|---|---|---|---|---|---|
| 1 | `20261207T133906Z-65518e5-x010`(`65518e5`, 깨끗함) | 2.26 | 2.11~2.70(13:39~13:46), 끝 30 s에 바깥 `node` 3개 110~180 % → 6.39 | 7.79 | **476,207**(1013) | — | 끝 약 40 s 외부 부하 |
| 2 | `20261207T134955Z-65518e5-bt3c`(`65518e5`, 깨끗함) | 2.93 | **부하 중**: 13:50:56부터 9.8 → 22~30(13:51~13:56) → 9.2 — `chrome-headless-shell`·`node`·`java`·가상 머신·Spotlight(바깥) | 9.20 | **498,170**(1013) — **부하 중(load 22~30)** | — | 6분 남짓 큰 외부 부하 — 제안 근거에서 뺌 |
| 3 | `20261207T140449Z-65518e5-8159`(`65518e5`, 깨끗함) | 2.33 | 1.97~2.69(14:04~14:10), 14:10:51부터 바깥 `java` 130~370 % → 7.0~10.5(끝 약 2.5분) | 9.28 | **467,954**(1013) | — | 끝 약 2.5분 외부 부하 |

**정리(C6)**: 조용하게 시작한 1·3회 = 476.2 s · 468.0 s(차이 1.8 %), 큰 부하 2회 = 498.2 s(+5 %). C6은 거의 한 코어로 돌아(Godot 프로세스 25~100 %)
10스레드 기계의 바깥 부하가 시간을 크게 늘리지 않았다. 세 번 모두 **완전히 조용하지는 않았다**(1·3회도 끝 1~2.5분 바깥 부하 load 6~10).
- **제안 C6 타임아웃 = 2,400 s**(규칙 "실측 × 5" — 조용하게 시작한 실행의 최대 476.2 s × 5 = 2,381 s → 100 s 단위 올림). 지금 2,100 s는 476 × 5보다 작다
  (소요 비율 22.7 % — "50 % 넘으면 원인부터" 경고선 아래). 부하 실행(498.2 s × 5 = 2,491 s)까지 덮으려면 2,500 s — 부하 실행으로 타임아웃을 정하지
  않는다는 교훈에 따라 **2,400 s를 제안, 2,500 s는 참고**. 단계 6에서 TEST_PLAN §4.1 표·`tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`·`tools/ci/run_tests.sh`
  기본값을 같은 커밋에서(C-15). **조건 표시**: 1·3회는 시작 load ≤ 2.4, 측정 대부분 ≤ 2.7이지만 끝에 바깥 부하가 있었다 — 완전한 조용함이 아니므로
  "**잠정(부분 부하)**". 이 작업이 더한 시험(§6 — 퍼즐 장면 연기 시험 등)의 시간은 측정 값에 들지 않았다(측정은 `65518e5` 그대로) — 아래 검증 실행의
  C6(참고, 측정 아님)으로 늘어난 몫을 적는다.

### W1 (창 모드 GdUnit) — **창 실행 대기**

- 창이 그리는지 먼저 확인(14:20Z, 잠김 Yes): 스크래치 탐침(`--script` 창 1280×720, 상자 20개)은 `DisplayServer.window_can_draw()` = true · draw call 20 · 찍은 그림
  정상(색 46가지) — **그릴 때가 있다**. 벤치 실행기 창도 그렸다(퍼즐 장면 draw call 850, 그림 정상 — §5).
- **W1 측정 1**(14:51:48~14:54:25Z, 앞 load 1.54 · 뒤 2.57, 측정 중 1.5~3.0, 잠김 Yes): `tools/ci/run_tests.sh --windowed --report-dir res://build/scratch/w1_r1
  --timeout 1195`(= `ci_pipeline.py` W1 단계 명령, 격리 HOME) → **157,109 ms** · testcase 14 · 실패 9 = **P2 그리기 suite 4개**(`test_perf_windowed` 2 "the W1 window
  did not draw"·`test_explore_visuals` 2 "window never drew a frame (can_draw=false)") — P3-H 마지막 창 실행과 같은 현상. P3 창 suite(`test_puzzle_windowed`·
  `test_puzzle_layout_windowed`·`test_block_editor_scenarios`·`test_explore_scenarios`·`test_shell_windowed`)는 통과.
- 판단: 같은 실행 안에서도 창이 그리지 못한 구간이 있다 → 실패한 suite는 빨리 끝나 **W1 시간이 "모두 그린 W1"의 시간이 아니다**. 그래서 W1 값은 **참고**
  (157.1 s — P3-H의 잠긴 화면 W1 193~197 s와 같은 조건)로만 두고 **3회 측정·타임아웃 제안은 "창 실행 대기"**. 지금 W1 타임아웃 1,200 s는 참고 값의 7.6배.
- **잠금이 풀린 때 다시 돌릴 명령**(3회, 회마다 load ≤ 4.0 기다림 · 앞뒤 `uptime`·CPU 상위 5·Godot 0 기록, 다른 Godot 없음):
  `tools/ci/run_tests.sh --windowed --report-dir res://build/scratch/w1_r<n> --timeout 1195`(소요 = 바깥 벽시계; 또는 `tools/ci/run_ci.sh --phase 3 --windowed`의
  `run.json` W1 단계 ms) → 4개 P2 그리기 suite까지 통과한 실행만 값으로 → 제안 = 최대 × 5(100 s 단위 올림, 최소 표 값).

## 4. 항목 2 — Q-G2 VM 단계 비용 (headless, CPU만)

**측정 도구**(이 작업이 더함 — `b6efd0e`): `tests/performance/bench/vm_profile.gd`(층별 분해 — 판정 아님) · 퍼즐 실제 장면의 `--puzzle-program=busy`
(명령 없는 무한 반복 — 프레임마다 예산 200을 다 쓰는 프레임). BENCH-07(`vm_microbench.gd` 1,000회)은 P3-G 도구 그대로.

**개발 실행(부하 중 load 15~24, reps 5 — 값은 방향만, 표 근거 아님 — `build/scratch/vmprof_dev.log`)**에서 이미 보인 것:
무한 반복 열쇠(`world.state_key()` — 보드 스냅숏 깊은 복사 + 정규 JSON)가 보드 크기를 따라 커진다: 6×6·엔티티 0 = 18.7 µs → **16×16·엔티티 128(BENCH-01 견본)
= 1,635 µs**. 그래서 같은 `forever{v1 += 1}`이 2×1 보드 20 µs/단계 → 최악 보드 **554 µs/단계**(반복 머리 3단계마다 열쇠 1번). 조용한 값은 아래.

### 4.1 조용한 측정 묶음(14:46:34~14:51:19Z, 앞 load 3.49 → 측정 중 2.27·1.95·1.88 · Godot 0 · 스크래치 `build/scratch/qg2b/`)

| 무엇 | 명령 | 결과 |
|---|---|---|
| **BENCH-07** 1,000회(C-14 측정 실행) | `tools/ci/to 600 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_microbench.gd -- --reps=1000 --out=res://build/scratch/qg2b/` | `vm_us_per_step` = **no_command_loop 12.08 · sense_worst 17.42 · maze 33.99 · nested_12 33.12 µs** · worst 33.99 → `frame_step_budget_low` 58 (72 s) |
| Phase 0 시제품(같은 때) | `tools/ci/to 180 tools/ci/g --headless --path docs/coding-system/prototype --script res://vm_proto.gd` | `forever{change v}` 감지 끔 **3.04** · 감지 켬 **3.97** · 미로 **5.40 µs/단계**(2026-11-28 기록 3.1 / 4.1 / 5.5와 같음 — 기계는 그대로다) |
| 층별 분해 reps 100 | `… --script res://tests/performance/bench/vm_profile.gd -- --reps=100 --out=res://build/scratch/qg2b/` | 아래 표 |
| 실제 퍼즐 — 예산을 다 쓰는 프레임 | `bench_runner.tscn -- --bench=BENCH-01 --scene=…/bench_puzzle.tscn --puzzle-program=busy --warmup=1 --window=10`(headless 에디터 바이너리) | 200단계 프레임 87개: `vm_sim_ms`(= controller.tick 한 번) **중앙값 109.6 ms (107.7–111.2)** · `editor_ms`(refresh_run_view) 최대 0.18 ms |
| 실제 퍼즐 — BENCH-01 300노드 프로그램 3배속 | 같은 장면 `--puzzle-program=worst --window=20` | 프레임 대부분 `vm_sim_ms` ≤ 0.002 ms(표현 대기), **반복 머리가 든 프레임 76개 2~4.1 ms**(최대 4.13), 프레임당 VM 단계 최대 8 · `editor_ms` 최대 1.68 ms |

층별 µs/단계(같은 프로그램·같은 단계 수 — L0·L1 값에는 안쪽 계측 `Time.get_ticks_usec` 3번 ≈ 0.14 µs 포함):

| 프로그램(단계/실행) | L0 VM만(step / 명령 적용) | L1 + 디버거(on_step 몫) | L1s + step_info 구독(CR-H3) | **L2 제품 조립(tick 루프만)** | 시제품 |
|---|---|---|---|---|---|
| no_command_loop (3,241) | 7.22 (7.03 / 0) | 11.15 (+3.74) | 15.82 | **11.72** | — |
| sense_worst (1,641) | 9.21 (9.03 / 0) | 16.36 (+6.33) | 18.51 | **16.70** | 4.1(감지 최악) |
| maze (57) | 19.42 (16.45 / 2.54) | 28.73 (+7.61) | 34.31 | **31.05** | 5.4~5.5 |
| nested_12 (23) | 8.76 (8.24 / 0.26) | 13.51 (+4.55) | 19.84 | **15.08** | — |
| forever_change 2×1 보드 (10,000) | 14.11 (13.92 / 0) | 18.72 (+4.09) | 23.55 | **19.80** | **3.97**(같은 프로그램, 감지 켬) |
| forever_change **최악 보드 16×16·엔티티 128** (10,000, 3회) | 537.50 | 546.49 | 585.05 | **547.80** | — |

연산 단가(µs, 2만 회 평균): `world.state_key()` 6×6·엔티티 0 **16.7** / 최악 보드 **1,562** · `vm._state_key()`(6×6) **21.1** · `world.snapshot()` 1.2 / 최악 51.2 ·
`dbg.get_step_info()` 4.5 · `world.sense(blocked)` 3.4 · `StepResult.new` 0.74 · `TraceEntry.new` 0.83 · `vm.get_call_stack` 0.41 · `vm.get_innermost_loop_id` 0.47 ·
`vm.get_variables`(복사) 0.15 · `world.evaluate_goals` 1.8 · 실행 기록 2,000개가 찬 뒤 `append+pop_front` 0.62(안 찼을 때 0.17) · `program.find_node` 0.27.
긴 실행 500단계 묶음(forever_change L1): 1~6번째 17.7~18.1 → 7번째부터 18.8~19.2(실행 기록 2,000개가 차서 앞에서 버리기 시작 — +1.2 µs/단계, +6 %).

**원인(시제품 3~6 µs vs 지금 12~18 µs — Q-G2)** — 같은 프로그램(forever_change)에서 3.97 → 19.80 µs(×5)를 나누면:
1. **무한 반복 열쇠(VM-E1, `_state_key` → `BoardSimulation.state_key()` = 스냅숏 깊은 복사 + `to_dict` + 정규 JSON)**: 반복 머리(UNTIL·FOREVER)마다 1번.
   6×6 빈 보드에서도 21 µs(시제품 열쇠 약 2.8 µs의 7배 — 보드 전체를 JSON으로 만든다) → forever_change(머리 3단계마다)에서 **약 7 µs/단계 = L0의 절반**.
   보드가 크면 지배적이다: 최악 보드 1,562 µs/열쇠 → **548 µs/단계 → 실제 퍼즐에서 예산 200단계 프레임 = 110 ms**(M4 — 2.0 ms 예산의 55배, 화면이 9 FPS로
   멈춘 듯 보인다). 명령이 있는 BENCH-01 프로그램도 반복 머리 프레임마다 2~4 ms(예산 2.0 ms 초과).
2. **VM 단계마다의 할당·순회**(L0 나머지 약 7 µs): 세는 단계마다 `StepResult.new`(0.74) · `get_call_stack()`(PackedStringArray 새로 — 0.41, 머리·식마다) ·
   `_enclosing_statement()` 순회 · `MsgCodec.get_str` 사전 조회(블록 정의 execution — 식마다 2번). 시제품에는 없던 결과 객체·호출 스택 복사다.
3. **디버거 on_step**(L1 − L0 = +3.7~7.6 µs/단계): 단계마다 `vm.get_variables()` 복사 · `get_innermost_loop_id()` 순회 · `TraceEntry.new` · `_block_id_of`(find_node) ·
   블록별 횟수 사전 · `trace_appended.emit` · 2,000개 뒤 `pop_front`(Array 앞에서 버리기 — O(n), +1.2 µs).
4. 컨트롤러·디스패처·표현(L2 − L1 = +0.6~2.3 µs/단계) — 작다. **step_info 구독(CR-H3)**은 +4.5~6 µs/단계(`get_step_info` 1번 = 4.5 µs) — P3-H N-H05(화면이
   구독하지 않고 프레임마다 1번 당겨 씀)가 이미 피했다 — 맞는 선택이었다는 근거.
5. (측정 방법) BENCH-07의 maze·nested_12 33~34 µs는 **실행마다의 고정 비용**(검증·prepare·보고서 — 빈 프로그램 조립 비용으로 다 빠지지 않음)이 짧은
   프로그램(57·23단계)에 얹힌 값이다 — tick 루프만 재면 31.05·15.08. 그래서 BENCH-07 `worst`(→ `frame_step_budget_low` 58)는 단계 비용이 아니라 짧은 실행의
   조립 비용에 끌려간다 → 제안 VM-P5.

**고침 제안(단계 6 — 고치지 않았다)**:
- **VM-P1(가장 큼) 무한 반복 열쇠를 싸게**: 보드 몫 = 실행 중 바뀌는 것만(배우 칸·방향·높이·가방·자원 + 엔티티 상태·있음 + tick mod L)을 짧은 문자열/정수 배열로,
  그리고 **보드가 바뀔 때만 다시 만든다**(BoardSimulation에 상태 세대 번호 — apply_command·tick이 올림, 같은 세대면 저장한 열쇠). 명령 없는 반복은 보드가
  안 바뀌므로 열쇠 보드 몫 = 0. 기대: 최악 보드 busy 548 → 15 µs/단계 안팎(110 ms → 3 ms/프레임), 작은 보드도 −7 µs/단계. 판별 유지: VM-T42~T44(tick mod L)·
  SIM-T43~T51·EC-T33·T34·DBG-T10 — 같은 상태 = 같은 열쇠(정적 데이터는 한 실행 안에서 그대로라 빼도 동치).
- **VM-P2 tick 시간 상한(PERFORMANCE_PLAN §5.7 대안 AP-PP-3 채택)**: 단계 예산 200에 더해 한 tick 안에서 `ClockPort`로 2.0 ms를 넘으면 그 프레임은 멈춤(DET-4 —
  결정성은 step() 순서로만 정해져 그대로). 단계 비용이 보드에 따라 30배 넘게 달라서(11.7 ~ 548 µs) **단계 수만으로는 프레임 시간을 묶을 수 없다**:
  저사양 조정식 `clamp(floor(2000 / µs), 50, 200)`은 최악 보드에서 50단계 × 548 µs = 27 ms.
- **VM-P3 단계마다 할당 줄이기**: 호출 스택은 CALL 프레임을 넣고 뺄 때만 고쳐 공유(PackedStringArray 복사 없음), 둘러싼 문장 id는 STMT·LOOP 프레임을 넣을 때 기억,
  블록 정의의 kind·op는 레지스트리에서 한 번 풀어 둔 값.
- **VM-P4 디버거 게으르게**: 변수 복사·가장 안쪽 반복은 `get_step_info()`가 불릴 때 계산(디버거가 VM을 쥐고 있음), 실행 기록은 고리 버퍼(앞에서 버리기 O(1)),
  문장 → 블록 id는 실행 시작 때 한 번 표로.
- **VM-P5 BENCH-07 방법**: tick 루프만 재기(vm_profile L2 방식) + 묶음에 "최악 보드 forever" 추가(열쇠 비용이 보드를 따른다 — CE §5.12 묶음에 없음). PB-T07의
  직전 값 비교도 그 값으로. (이 도구는 P3-G 정의 그대로 두었다 — 바꾸면 PB-T07 기록 값이 달라진다.)
- 기대 효과 합(추정): VM-P1·P3·P4로 작은 보드 단계당 약 20 → 8~10 µs, 최악 보드 548 → 10~15 µs. 저사양(3~5배 느림 가정)에서도 VM-P2가 프레임을 2 ms로 묶는다.

## 6. 항목 4 — Windows 측정 zip 갱신 + HOWTO

| 시각(UTC) | 명령 | 결과 |
|---|---|---|
| 14:42 | 이전 작업자(P2-M) worktree의 템플릿 tpz를 `cp -c`(APFS 복제)로 이 worktree `build/godot_templates/4.7.2-stable/download/`에 — 체크섬 파일은 복사하지 않음 | 1,281,349,702 B |
| 14:42 | `tools/development/build_windows_bench.sh --step fetch` | tpz "already present — not downloading again", `SHA512-SUMS.txt`(5,682 B)만 공식 릴리스에서 새로 받음 |
| 14:43 | `… --step verify` → `… --step install` | `sha512 match=true`(공식 `ca4d71c4…` = 계산 값), SHA-256 `f298490b…248011` · 격리 HOME에 windows 템플릿 2개 + version.txt |
| 14:55 | (깨끗한 커밋 `75dabdd`) `… --step macos-local` → `… --step export` | PASS · **`build/windows_bench/BoKo_bench_windows_75dabdd.zip` 43,058,017 B, SHA-256 `5df2895e50a56bb231e9ddce4d6b184b86ab7c405d49955293b1f4f59af81b9b`** · build_info 커밋 `75dabdd` · `git_dirty: false` · `git_untracked: []` · 알려진 무해 줄 6 · zip 안 7파일(`unzip -t` 이상 없음) · `BoKo_bench.exe` `d34d36f3…`(옛 zip과 같은 공식 템플릿) · **PCK `a663dbfe…8b84` = 같은 커밋 macOS 벤치 빌드 PCK와 같은 해시** · zip 안 `run_bench.ps1` = 저장소 파일(CRLF만 다름 — `cmp`) |

- 앞서 만든 zip(`2f1700d`·`388b06b`)은 같은 날 코드를 고치기 전 것이라 지웠다(사용자에게 건넨 적 없음). zip은 `build/`(git 제외 — `.gitignore` `build/**/*`)에만 있다 —
  **커밋하지 않았다**. 사용자에게 건넬 파일 = 위 zip 하나(D-054 — 사용자가 나중에 Windows에서 돌린다).
- zip 안 계획(`run_bench.ps1 -Plan all` 기본): P2 23번 + P3 45번 = 68번 약 75분(`-Plan p2`/`-Plan p3`로 나눠 돌릴 수 있음, `-Quick` 약 15분 연습용).
  읽어주세요.txt "약 75분". **ps1 자체는 이번에도 Windows에서 돌려 보지 못했다**(PowerShell 없음 — 같은 논리의 `run_bench.sh`·`run_matrix.sh`는 시험으로 확인).
- 퍼즐 장면이 **내보낸 빌드에서** 도는지: 같은 커밋의 macOS 벤치 빌드(공식 macOS 릴리스 템플릿 + 같은 PCK)로 BENCH-01(A)·BENCH-09(B)를 창으로 돌려 COMPLETED ·
  모듈 perf_worst가 PCK 안에서 발견·검증됨(`modules discovered loaded=1`) — §5 M4 측정이 바로 이 빌드다.
- `WINDOWS_BENCH_HOWTO.md` 고침: 받을 파일(이름·크기·SHA-256) · 시간(약 75분) · 퍼즐 화면 설명(비교용 B 모양 포함) · 나눠 돌리기 · 개발자 P3-M 절.

## 8. 실제 / Mock·비교용 구분

| 무엇 | 실제(제품 코드·데이터) | Mock·비교용·측정 도구(제품 아님) |
|---|---|---|
| BENCH-01 실제 퍼즐 장면 | 제품 셸 main.tscn·App.boot·CompositionRoot(프로필 bench) · ModuleService · StageManager · SceneManager PUZZLE · CodingEditorScreen · BlockEditor · BoardFrame SubViewport · PuzzleStage · BoardPresenter · 절차 보코 리그 · ExecutionController·디버거·BoardSimulation | 견본 모듈 `tests/performance/fixtures/modules/perf_worst`(측정용 콘텐츠 — 모듈 형식) · 벤치 장면 `bench_puzzle.gd`(들어가는 길·계측·다시 실행 — 머리 주석 ①~④) |
| BENCH-09 방식 A | 위와 같음(제품 배치) | — |
| **BENCH-09 방식 B** | 같은 PuzzleStage·보드·프로그램 | **비교용 Mock**: 루트 뷰포트가 퍼즐 World3D를 그림 + 비교용 카메라(FRUSTUM 투영 오프셋) + SubViewport 3D 끔 — `bench_puzzle.gd` `_make_layout_b`(제품에 들어가지 않음, 벤치 빌드에만) |
| Q-G2 분해 | ProgramInterpreter·ExecutionDebugger·ExecutionController·BoardSimulation·HeadlessRunner 조립 | `vm_profile.gd`(측정 도구 — 제품을 부르기만, L2는 HeadlessRunner.run 본문을 옮겨 tick 루프만 잼) · `bench_puzzle_programs.gd` busy 프로그램 |
| 비교 기준 | — | Phase 0 시제품 `docs/coding-system/prototype/vm_proto.gd`(Mock — CE §5.12) |
