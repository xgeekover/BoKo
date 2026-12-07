# 성능 측정 기록 — M4-DEV · P3(단계 6b M1 고친 뒤) · 2026-12-08

> `MEASUREMENT_FORM.md` 형식 **축약**(P3-K, Queen D-066 — 단계 6b 지시 4). 이 기록은 **M1 결함(PHASE3_REVIEW §2) 고친 뒤 VM 비용**을 고치기 전 값(P3-M
> `2026-12-07_M4-DEV_P3_puzzle_view_ab.md`·`data/2026-12-07_M4-DEV_P3/qg2/`, P3-I 메모 §4)과 **같은 벤치 명령**으로 비교한 것이다.
> 문서 이름 없는 `§`는 PERFORMANCE_PLAN의 절이다. **M4는 기준 기기가 아니다 — 모든 판정 칸 = 판정 불가**(§10.2·§3.3). 원문 §10 목표 대비 표·
> CPU/GPU 표는 이 기록의 범위가 아니다(VM 비용만 — 빠진 표는 "범위 밖", 측정한 것처럼 쓰지 않는다).

| 항목 | 값 |
|---|---|
| 기기 | 개발 머신 M4-DEV(등급 ref_dev — 기준 기기 아님): Apple M4(10스레드) · RAM 16 GiB · macOS 27.2 · Godot 4.7.2 headless(렌더 없음 — CPU 계측 구간만 유효) |
| 빌드 | 에디터 바이너리 headless(`tools/ci/g` — 격리 HOME) · 저장소 커밋 **`98c4720`**(1차) · **`8a89e86`**(2차 — 퍼즐 벤치 단계 합 칸만 더함, 제품 코드 같음) — 결과 `build.source = args`(벤치 빌드 아님, MC-6 판정 칸 = 판정 불가) |
| 제품 코드 | main `610c574`(단계 6a 병합 — P3-I C6-5 열쇠 세대 캐시 · C6-4 `frame_time_cap_ms` 2.0 · VM-P3 일부 · C6-1) — 그 뒤 이 측정 전까지 `core/**`·`presentation/**` 변경 없음 |
| 조건 | 측정 묶음 앞뒤 `uptime`·다른 Godot 수·화면 잠김 — `data/2026-12-08_M4-DEV_P3_vm_cost/conditions.txt`: **1분 load 1.67 ~ 2.33**(18:11~18:17Z, 모든 묶음 ≤ 4) · **다른 Godot 0**(매 묶음 앞뒤) · 화면 잠김 Yes. 프로젝트와 무관한 바깥 프로세스(가상 머신·브라우저 등 — 이름은 공개 저장소에 남기지 않음)는 끌 수 없었다 |
| 명령 | P3-M 메모 `PHASE3_NOTES_M.md` §4와 같다(아래 §1~§3 각 행) |
| 원자료 | `docs/release/perf/data/2026-12-08_M4-DEV_P3_vm_cost/` — `vm_profile_100.json` · `vm_microbench_1000_old_method.json`(BENCH-07 옛 방법 — VM-P5 전) · `puzzle_frame_cost_headless.json`(퍼즐 결과 축약 — 6만 프레임 원본은 `build/`(git 제외)) · `conditions.txt` |
| 기준 기기 측정 여부 | **없음 — M4만**(기준 저사양 Windows 측정은 사람 몫 — Windows zip, D-064 Q-M3) |
| 판정 | **판정 불가(기준 기기 아님)** — 아래 값은 전·후 비교(같은 기기·같은 명령)이지 예산 달성 판정이 아니다 |

## 1. 층별 분해 `vm_profile.gd`(reps 100) — µs/단계

명령: `tools/ci/to 900 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_profile.gd -- --reps=100 --out=res://build/scratch/k_m1/`(18:12:54~18:14:09Z, load 1.89 → 1.93).
L2 = 제품 조립(HeadlessRunner와 같은 조립)의 tick 루프만. **이 실행부터 L2 한도 사본은 `frame_time_cap_ms = 0`**(HeadlessRunner와 같게 — P3-I 메모 N-I-07·변경 요청 ④를 반영,
P3-I "후" 값의 maze L2 32.38은 상한 2.0이 VirtualClock 경로에 걸린 값이었다).

| 프로그램(단계/실행) | 전 L2 — P3-M(`65518e5`) | 전 L2 — P3-I(`565e9fe`) | **후 L2 — 이 측정** | 후 L0 / L1 / L1s |
|---|---|---|---|---|
| maze (57) | 31.05 | 30.64 | **31.58** | 19.38 / 29.60 / 33.47 |
| sense_worst (1,641) | 16.70 | 17.43 | **16.05** | 8.49 / 15.75 / 17.18 |
| no_command_loop (3,241) | 11.72 | 11.79 | **10.99** | 6.53 / 10.45 / 13.51 |
| nested_12 (23) | 15.08 | 15.52 | **14.87** | 7.90 / 12.83 / 17.47 |
| forever_change 2×1 (10,000) | 19.80 | 20.00 | **12.39** | 7.43 / 11.62 / 14.37 |
| **forever_change 최악 보드 16×16·엔티티 128** (10,000) | **547.80** | **549.67** | **20.30** | 14.74 / 18.35 / 21.34 |

연산 단가(µs, 2만 회): `world.state_key()` 최악 보드 **0.948**(전 1,562 — 같은 세대 재사용) · 6×6 0.138(전 16.7) · `vm._state_key()`(6×6) 4.22(전 21.1) · `world.snapshot()` 최악 51.5 ·
`dbg.get_step_info()`(maze) 2.71(전 4.5) · `vm.get_call_stack` 0.106(전 0.41).

## 2. BENCH-07 옛 방법(`vm_microbench.gd` 1,000회 — VM-P5로 방법을 바꾸기 **전** 마지막 값)

명령: `tools/ci/to 600 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_microbench.gd -- --reps=1000 --out=res://build/scratch/k_m1/`(18:11:46~18:12:54Z, load 1.70 → 1.89).

| `vm_us_per_step` | 전 — P3-M | 후 — 이 측정 |
|---|---|---|
| maze | 33.99 | 34.76 |
| nested_12 | 33.12 | 31.84 |
| no_command_loop | 12.08 | 11.24 |
| sense_worst | 17.42 | 16.49 |
| worst → `frame_step_budget_low` | 33.99 → 58 | 34.76 → 57 |

옛 방법은 짧은 실행의 조립 비용(maze 실행마다 준비 177 µs)에 끌리고 최악 보드가 묶음에 없어 M1을 보지 못한다(P3-M 메모 §4 ⑤) — 그래서 VM-P5로 방법을 바꿨다(PERFORMANCE_PLAN §7.1 BENCH-07, TEST_PLAN PB-T07).

**BENCH-07 방법 v2 첫 값**(tick 루프만 + 최악 보드 forever — 커밋 `9459ef8`, 18:25:42~18:26:52Z, load 1.59 → 1.83, 다른 Godot 0 · 원자료 `vm_microbench_1000_v2.json`): 같은 명령
`tools/ci/to 900 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_microbench.gd -- --reps=1000 --out=res://build/scratch/k_m3/`.

| `vm_us_per_step`(v2) | 값 | 조립 µs/실행 |
|---|---|---|
| maze | 31.37 | 393 |
| sense_worst | 15.93 | 580 |
| no_command_loop | 10.89 | 362 |
| nested_12 | 14.64 | 606 |
| forever_worst_board(10회) | 20.32 | 1,833 |
| worst → `frame_step_budget_low` | 31.37 → **63** | — |

v1과는 비교하지 않는다(방법이 다르다 — PB-T07 이력도 새로 시작).

## 3. 실제 퍼즐 장면 — 한 프레임 VM 비용(`vm_sim_ms` = 그 프레임 `ExecutionController.tick` 시간)

명령(1회): `tools/ci/to 120 tools/ci/g --headless --path . res://tests/performance/bench/bench_runner.tscn -- --bench=BENCH-01 --scene=res://tests/performance/bench/bench_puzzle.tscn --puzzle-program=busy --warmup=1 --window=10 --quality=low --bench-out=res://build/scratch/k_m1b/ --run-id=k_busy_<n> --device-id=M4-DEV --build-commit=8a89e86`
(worst = `--puzzle-program=worst --window=20`). 벤치는 이제 제품 `_process`를 끄지 않는다 — 제품 PuzzleStage·화면이 `vm_sim`·`editor`를 잰다(CR-M1·CR-J1, P3-K `98c4720`).
P3-M은 같은 일을 벤치가 직접 불러 쟀다(같은 tick·같은 순서 — 값 비교 가능).

| 프로그램 | 전 — P3-M(`2f1700d`, 14:50Z load 1.9) | **후 — 이 측정**(2차 `8a89e86` 3회, 18:16~18:17Z load 1.83~1.95 · 1차 `98c4720` 3회 같은 값) |
|---|---|---|
| **busy**(명령 없는 끝나지 않는 반복 — 최악 보드) | 예산 200단계를 다 쓴 프레임 87개: **중앙값 109.6 ms (107.7–111.2)** = 548 µs/단계 | VM이 돈 프레임(1,672 · 1,686 · 1,701개): **중앙값 1.42 · 1.42 · 1.42 ms**(최소 1.05, p95 1.47, 최대 3.27 · 3.15 · 3.47) · 프레임당 단계 최대 93 · 82 · 90(상한 C6-4가 묶음 — 예산 200에 닿는 프레임 0) · **22.5 · 22.7 · 22.8 µs/단계**(측정 창 `vm_sim` 합 ÷ 단계 합) · 2 ms 넘는 프레임 10 · 11 · 11개(VM 프레임의 0.6 %), 3 ms 넘음 4 · 2 · 7, 4 ms 넘음 0 |
| **worst**(BENCH-01 300노드, 3배속 — 명령이 있는 반복) | 반복 머리가 든 프레임 76개 2~4.1 ms(최대 4.13), 프레임당 단계 최대 8 | VM이 돈 프레임 77개: **중앙값 2.26 ms**(최소 1.70, 최대 2.38; 1차 76개 중앙값 2.30 · 최대 4.80) · 2 ms 넘는 프레임 76개 · 프레임당 단계 최대 7 · 1,332 µs/단계 |

- `editor_ms`(화면 반영): busy p95 0.001 · 최대 0.10~0.27 ms, worst 최대 1.24~1.69 ms(전 P3-M 1.68 ms).
- **해석**: ① 명령 없는 반복(M1의 109.6 ms 프레임)은 **세대 캐시(C6-5)로 단계 비용 548 → 22.6 µs, 상한(C6-4)으로 프레임 1.4 ms**(× 1/77) — "화면이 9 FPS로 멈춘 듯" 결함은 사라졌다. 상한은 `now_msec()` 1 ms 해상도라 실제 끊김은 1~2 ms(중앙값 1.42), 드물게 3.5 ms까지(측정 창의 0.6 %).
  ② **명령이 있는 반복은 그대로다**(2.26 ms, 76개 > 2 ms — 전과 같은 수): 명령마다 보드가 바뀌어 세대가 오르므로 반복 머리 열쇠를 다시 직렬화한다(최악 보드 약 1.56 ms/열쇠 — `world.state_key()` 새 세대). **단계 하나가 상한(2 ms)보다 크면 상한이 그 단계를 나누지 못한다**(DET-4 — 단계 사이에서만 끊는다).
  이것이 VM-P1 (b)(열쇠 = 실행 중 바뀌는 상태만)가 줄일 몫이다 → P3-K 메모 결정 요청(Queen D-066 "VM-P1 (b) 안 함 — P3-K 측정 뒤 재검토").

## 4. BENCH-01 실제 퍼즐 창 여유 측정 — P3-M 값 대비 회귀

(아래 P3-K 메모 §3 — 창이 그렸는지(`frames_drawn`) 확인한 뒤 채운다)
