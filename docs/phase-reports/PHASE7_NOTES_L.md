# Phase 7 단계 1 — P7-L 메모 (장시간 · 누수 · 판정) (작업자 메모, 정본 아님)

## 0. BENCH-06 `soak` 진입 꼴 — P7-K가 런처 · 실행기를 여기에 맞춘다 (가장 먼저 적음)

기존 `bench_worlds.gd`(BENCH-05 네 월드) 꼴을 그대로 따른다 — 실행기가 장면을 인스턴스하고, 장면이 준비(= 대본 전부)를 끝낼 때까지 측정을 미룬다.

| 칸 | 꼴 |
|---|---|
| 장면 | `res://tests/performance/bench/bench_soak.tscn`(루트 `Node`, 스크립트 `bench_soak.gd`) |
| 실행기 연결(K — `bench_runner.gd`) | `--bench=BENCH-06` → 늘 이 장면(`SOAK_SCENE` — BENCH-03 · 05 · 08처럼 `--scene=` 무시) · `SCENE_BENCHES`에 `BENCH-06` · `_on_finished`에서 `root.has_method(&"bench_soak")`면 **결과 최상위 칸 `soak` = `root.call(&"bench_soak")`**(PERFORMANCE_PLAN 7.2절 ②) |
| 장면이 스스로 읽는 인수 | 엔진 인수(`OS.get_cmdline_args()` — `--` 앞)와 사용자 인수(`OS.get_cmdline_user_args()` — `--` 뒤)를 함께 본다(같은 키가 여럿이면 뒤의 것 — N-L01, 실행기 `parse_args`를 고칠 필요 없음): `--soak-s=<초>`(기본 **7200** = 2 h · M4 시험 운전 1800) · `--soak-laps=<n>`(기본 **20** — 시간이 끝나도 이 바퀴까지, 단 상한 = `soak_s + 540 s`) · `--soak-pass=stages`(44스테이지 메모리 패스 — 아래 행, N-L07) |
| 실행기가 넘기는 것(그대로) | `bench_prepare(args)`의 `quality`(기본 `low`) · `bench_out`(검사점 파일 자리 — 런처가 실행 폴더를 준다. 없으면 `user://bench/results/`) · `run_id` |
| 장면 함수 | `bench_prepare(args: Dictionary)` · `bench_ready_max_s() -> float`(= `soak_s + 540 + 180` — 부팅 여유 포함, 스테이지 패스 = 3600 + 180) · `bench_is_ready() -> bool`(모든 바퀴가 끝나면 true → 그 뒤 실행기 워밍업 + 측정 창 = **마지막 월드맵 대기**, 기본 3 s + 30 s 그대로) · `bench_failed() -> String`(대본이 막히면 까닭 — 실행기가 ABORTED) · `bench_soak() -> Dictionary`(아래 `soak` 칸) · `bench_stats() -> Dictionary`(`content_stats` — 요약만) · `bench_marks() -> Array[Dictionary]`(측정 창 앞 표식 — `soak_start` · `soak_checkpoint` · `soak_end`) · `bench_cleanup()` |
| 결과 칸 `soak` | `{format: "boko.soak", mode: "laps"\|"stages", laps, duration_s, soak_s_requested, laps_min, stopped: "done"\|"time_cap"\|"failed"\|"stage_pass", world_order: [...], stages: {world: stage}, checkpoint_file, checkpoints: [검사점…]}` (+ 스테이지 패스면 `stage_pass_file` · `stage_pass: [줄…]`) |
| 검사점(바퀴 끝 월드맵 대기 — 전환 끝 + 2 s, 노드 · 객체 수가 20틀 같을 때까지 상한 3 s) | `{format: "boko.soak_checkpoint", lap, t_ms(엔진 시계 Time.get_ticks_msec), wall_s(soak 시작 뒤 초), lap_ms, node_count, object_count, resource_count, orphan_nodes, static_mib, video_mib, rss_mib(`ps`/`tasklist` — 참고), event_connections(EventManager.connection_count), error_lines(ERROR · SCRIPT · SHADER 엔진 로그 누계), warn_lines, presentation_timeouts, hook_errors, locale, stable, stable_wait_ms}` — 7.2절 ② 칸 + 안정성 셈 |
| 검사점 파일 | `<bench_out>/soak_checkpoints.jsonl` — 검사점마다 한 줄을 **바로 덧붙인다**(크래시가 나도 앞 검사점이 남게). 스테이지 패스는 `<bench_out>/soak_stage_pass.jsonl` |
| 표준 출력 표식 | `BOKO_MARK soak_start t=<ms> soak_s=<n> laps_min=<n>` · `BOKO_MARK soak_checkpoint t=<ms> lap=<n> nodes=<n> orphans=<n> conns=<n> resources=<n> static_mib=<x>` · `BOKO_MARK soak_end t=<ms> laps=<n> stopped=<…>` · 스테이지 패스 `BOKO_MARK soak_stage t=<ms> kind=<map_start\|hub_first\|hub_after_stage\|map_end> stage=<id> nodes=<n> orphans=<n> rss_mib=<x>` |
| 런처(K) | `--plan soak`(sh · ps1 같은 이름) = BENCH-06 × 1 · `real_use` · `low` · 전체 화면(PERFORMANCE_PLAN 2.4절) · **외부 시간 제한 = soak_s + 600 s**(기본 7800 s = 2 h 10 m — 7.1절) · 실행 이름 조각 `soak`(예 `<stamp>-BENCH-06soak-r1-real_use`) · 런처 인수 `--soak-s`(ps1 `-SoakS`)를 실행기에 `--soak-s=`로 넘김(시험 운전 · 리허설). 스테이지 패스를 돌리려면 `--soak-pass=stages`를 넘길 칸(변경 요청 3) |
| 판정 | `python3 -I tools/performance/judge_perf.py pt05 <세션 폴더>` — 실행 폴더의 `<run_id>.json`(`soak` 칸) · `soak_checkpoints.jsonl` · `rss.csv`(`t_s,rss_kib[,peak_kib][,footprint_kib]` — v0.6.1 footprint 열, 검사점 가장 가까운 표본 ±8 s) · `stdout.log`(ERROR · `presentation_timeout` · `HOOK_` 줄) · `timeout.json` · `conditions.json` · 세션 `device.json`(결과 JSON이 없을 때 = 크래시 — 등급을 여기서). 스테이지 패스 실행(`soak.mode = "stages"` · `content_stats.cycle = "soak_stage_pass"`)은 pt03 · pt04 · pt05 · pt06 어디에도 넣지 않는다 |
| RSS 맞춤 | 엔진에 RSS API가 없다(B5-E3) → 검사점 `t_ms`(엔진 시계) ↔ `rss.csv` `t_s`(런처 시계 — 프로세스 시작 차 1 s 안쪽) 가장 가까운 표본(±2.5 s). `rss.csv`가 없으면 검사점의 `rss_mib` |
| K 연결 전(지금 실행기 그대로) | `--bench=BENCH-02 --scene=res://tests/performance/bench/bench_soak.tscn` + `--window-args "… --soak-s=… --soak-laps=…"`(엔진 인수)로 돈다 — 결과 `bench_id`가 BENCH-02로 찍히고 `soak` 칸이 없으므로 **시험 운전 전용**. `judge_perf.py pt05`는 `soak_checkpoints.jsonl`로 soak 자료를 가린다(벤치 번호가 아니라) |

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 커밋 `c998796` 조상 확인 · 브리프 · 계약 읽음 |
| 1. BENCH-06 진입 꼴(이 메모 0절) | 완료 | 먼저 커밋 `a996a63` |
| 2. `bench_soak.gd` · `.tscn` · `.uid` | 완료 | `9fc2458` · `b01c579`(엔진 인수) · `54b058d`(44스테이지 패스 · 기준 해답 채우기 SoakFill) — headless · 창 smoke 4절 |
| 3. LK-T11 | 완료 | `bbf3d9f` — headless 1회 통과(4절) |
| 4. `judge_perf.py` pt03 · pt04 · pt05 · pt06 + 시험 | 완료 | `cd88568` · `54b058d`(PERFORMANCE_PLAN 0.6.1 footprint — D-131, main `41ad507` 병합 `2f4e095`) — `test_judge_perf.gd` 11/11 |
| 5. `run_scn06_repeat.sh` | 완료 | `c0967d6` · `13539d9`(E 게이트 이름 규칙 C-T-3) — 실제 2회 PASS(4절) |
| 6. M4 짧은 soak 시험 운전 | 완료 | 6절 |
| 7. 끝 CI(`--phase 6` · `--phase 7`) · R1 · R2 · 추출 | 완료 | 7절 — 예상한 FAIL 2(PR1 · R3 창 9) · required failed 0 · LK-T11 통과 |

## 2. 벗어남 · 정한 것 (N-L)

- **N-L01 soak 인수 자리**: 장면이 엔진 인수(`--` 앞)도 읽는다. K 연결 전 `run_bench.sh`에는 사용자 인수(`--` 뒤)를 더할 칸이 없어 시험 운전은 `--window-args`에 싣는다. 같은 키가 둘이면 뒤의 것.
- **N-L02 soak 바퀴 몸짓**: "미션 수락"은 `services.missions.accept(mission)` → `services.game.enter_stage(stage)`(공개 API — `bench_worlds.gd` 선례). NPC 대화 · 미션 패널은 거치지 않는다. Run/Stop/Reset 50회는 `control_bar`의 단추 신호(`pressed.emit()`) · 첫 월드에서만. 일시정지 메뉴는 첫 월드 **허브**에서 `InputManager.trigger(&"ui_back")` → 「계속」(월드맵에는 일시정지가 없다). 기준 해답 = `BenchTransition.reference_program`(★3) 3배속.
- **N-L03 L-4 기울기**: 20바퀴 · 2 h를 다 채우지 못한 실행은 기울기를 판정하지 않고 참고(`reference_*`)로만 적는다 — 사유 `laps_short` · `duration_short`(판정 값 UNDECIDABLE). 기준 = 3바퀴 끝(예열 2바퀴), L-4 = 바퀴 끝 표본의 최소제곱 기울기 MiB/h.
- **N-L04 판정 줄**: 기기 행마다 한 줄(`PT0N_RESULT: <값> device=<class> … id=<device_id>`), **기준 기기(low) 줄이 늘 마지막**(자료가 없어도 NO_DATA 행 — pt05는 leak · stability = `unknown`). 마지막 줄이 게이트가 읽는 줄. normal 결과가 없으면 UNDECIDABLE `no_reference_device` 행.
- **N-L05 정적 메모리 0**: 릴리스 템플릿 벤치 빌드는 `Performance.MEMORY_STATIC` = 0(P2 ~ P6 기록 그대로 · 이번 시험 운전도 0.0) → L-4 · L-5의 정적 기준을 잴 수 없다. 판정 도구는 `static_unsupported`로 UNDECIDABLE(달성이라 하지 않음) — **Queen 결정 요청 1**.
- **N-L06 LK-T11 저장 준비**: 픽스처 `p4_w1_through_s10.json`(W1 s10까지) + **제품 흐름**(공개 API · ★3 기준 해답)으로 W1 나머지 · W2 · W3를 다음 월드가 열릴 때까지 깬다(VR-2 — 저장 문서를 손으로 고치지 않음). `progression.mark_world_entered` · `P4Shell.mark_stage_guides_seen`으로 첫 진입 컷신 · 안내를 건넌다. 바퀴 = 월드맵 → 허브 → 첫 스테이지 → 허브 → 월드맵(출시 네 월드), 8바퀴, 기준 = 3바퀴 끝, L-1 · L-2 · L-3 · L-6 **정확 일치**(Q-S-10).
- **N-L07 44스테이지 메모리 패스 자리(PT-02 절차 칸 "어디서 돌지는 P7-L이 정해")**: **BENCH-06 장면을 `--soak-pass=stages`로 한 번 따로 돈다**(soak 바퀴와 다른 실행 · 같은 벤치 빌드 · 같은 저장 씨앗). 월드마다 허브 첫 검사점 → 스테이지 목록 차례로 진입 · 기준 해답 · 허브 검사점(`node_delta_vs_hub_first` · orphan · resource · RSS) → 월드맵. 돌릴 곳 = **M4(P7-M 측정 기록)** 1회면 된다 — PT-02 정확 기준(노드 수 · orphan)은 기기와 무관하고, RD-LOW 메모리는 BENCH-05 네 월드 · PT-05 soak가 잰다. 판정은 측정 기록에서(판정 도구 pt 명령은 없음 — PT-02는 §8 판정 도구 범위 밖).
- **N-L08 시험 운전 MC-1 우회**: 다른 작업자의 Godot 프로세스가 돌고 있어 MC-1(측정 중 다른 Godot 없음)을 못 지킨다 → `--process-list-file build/scratch/L/empty_ps.txt --mc-wait 0` + 태그 `-mc1override`. 그 실행의 `conditions.json` MC-1 값은 **실제가 아니다**(시간 값 참고 — 브리프 그대로).
- **N-L09 SCN-06 되풀이 꼴**: 실행마다 **새 격리 HOME**(`BOKO_GODOT_HOME` — `user://`가 통째로 새로 = 시험 루트 `user://test/scn_06/` · 잠금 · 셰이더 캐시를 넘겨받지 않음), 가져오기(`--import`)는 처음 한 번 따로(세지 않음), 시작 때 추적 파일이 바뀌어 있으면 멈춤(`--allow-dirty`면 `dirty=true`로 적고 돈다), 끝날 때 HEAD가 다르면 FAIL. 결과 = 작업 폴더 `scn06_repeat.json`(`boko.scn06_repeat`) · `.md` + **기록 `docs/release/perf/<YYYY-MM-DD>_<device_id>_P7_scn06.md · .json`**(칸 실행자 · 일시 · 커밋 · 결과 · 기기 — P7-T C-T-3 E 게이트 항목 SCN06-3RUN이 이 이름 · 칸으로 찾는다, 같은 날 다른 실행이면 끝에 `_<HHMMSSZ>`) + **원자료 사본 `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/scn06_<run_id>/run<i>_results.xml`**(SHA-256 = 사본) · 마지막 줄 `SCN06_REPEAT RESULT: PASS|FAIL runs=… passed=… commit=… dirty=… run_id=…`. `--device-id`(기본 M4-DEV) · `--executor`(측정 작업자가 적음) · `--record-dir` · `--from-out`(실행 없이 작업 폴더로 기록만 다시). 경로는 저장소 기준 상대만.
- **N-L13 판정 출력 자리(P7-T C-T-3)**: `judge_perf.py pt03 ~ pt06`의 `--out` 기본 = 첫 입력 폴더(경로에 `_P7` — §7.3 세션 이름 `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>`), 경로에 `_P7`이 없으면 그 아래 `judge_P7/`. `--out`에 `_P7`이 없으면 경고(E 게이트가 못 찾음).
- **N-L11 기준 해답 채우기(벤치)**: `BenchPuzzle.set_program`은 main만 넣어 함수를 쓰는 W4 s02 ~ s04 · s12를 못 푼다(스테이지 패스 첫 smoke에서 s02 · s03이 120 s 시간 초과). 벤치 빌드는 `tests/support`를 빼고 내보내므로 `tests/support/program_fill.gd`(ProgramFill)를 `bench_soak.gd` 안 `SoakFill`로 **사본**을 둔다(soak 바퀴 · 스테이지 패스 둘 다 이것을 씀). 원본이 바뀌면 같이 고쳐야 한다.
- **N-L12 footprint 판정(PERFORMANCE_PLAN 0.6.1 — D-131)**: pt05 L-4 · L-5에 `footprint_mib`(rss.csv `footprint_kib`)를 RSS와 같은 한도로 — 둘 다 만족해야 통과, 열이 없거나 기준 뒤 검사점 하나라도 ±8 s 안 표본이 없으면 `footprint_missing` → L-4 · L-5 판정 불가(어김이 따로 있으면 그대로 NOT_MET). ±8 s = macOS 15 s 간격 허용의 반 + 여유(1 s 간격이면 가장 가까운 표본). pt03 판정 값 = 실행마다 max(RSS 최대, footprint 최대)의 중앙값, 한 실행이라도 footprint가 없으면 그 행은 RSS만(`memory_basis = rss_only` · 표 "기준" 열).
- **N-L10 검사점 칸 더함**: 7.2절 ②에 없는 칸(`rss_mib` · `wall_s` · `lap_ms` · `stable` · `stable_wait_ms` · `locale` · `warn_lines` · `presentation_timeouts` · `hook_errors`)과 결과 칸(`mode` · `soak_s_requested` · `laps_min` · `stopped` · `world_order` · `stages` · `checkpoint_file`) — 변경 요청 1.

## 3. 변경 요청 (소유 밖 — 적기만)

1. **PERFORMANCE_PLAN 7.2절 ② `soak` 칸**: 0절 표의 결과 칸 · 검사점 칸 이름(N-L10)을 정본에 옮긴다.
2. **PERFORMANCE_PLAN PT-02 절차 칸**: "44스테이지 한 번씩 메모리 패스 = BENCH-06 장면 `--soak-pass=stages` 실행 1회(soak 바퀴와 다른 실행) · 자료 `soak_stage_pass.jsonl` · M4(P7-M) 1회"(N-L07)를 칸 끝 괄호 자리에 적는다.
3. **P7-K(실행기 · 런처)**: `bench_runner.gd` `SOAK_SCENE` · `SCENE_BENCHES` · 결과 최상위 `soak` = `bench_soak()` · 런처 `--plan soak` + `--soak-s`(ps1 `-SoakS`) 넘김 — 0절 그대로. 더해서 스테이지 패스용 `--soak-pass=stages` 넘김(예 `--plan soak-stages` 또는 런처 인수 `--soak-pass`).
4. ~~P7-K(런처) — macOS RSS 열~~ → **반영됨(Queen D-131 · PERFORMANCE_PLAN 0.6.1 · BUG-0094)**: 런처 `rss.csv` `footprint_kib` 열 = P7-K, 판정 = P7-L(`54b058d` — N-L12).
5. **PERFORMANCE_PLAN §8 머리 — 판정 줄 꼴**: 기기 행마다 한 줄 · 마지막 줄 = low(N-L04)를 정본 문장으로.
6. **TEST_PLAN LK-T11 행**: 시간 제한 600000 ms 그대로(실측 87.9 s × 5 = 440 s), 저장 준비 = N-L06 문장을 행에 더한다.

## 4. 실행한 명령 · 결과 (요약 — 경로는 저장소 기준)

| 무엇 | 명령(요지) | 결과 |
|---|---|---|
| soak headless smoke | `tools/ci/g --headless … bench_runner.tscn -- --bench=BENCH-02 --scene=…bench_soak.tscn --soak-s=20 --soak-laps=2` | COMPLETED · 2바퀴(바퀴 ≈ 27 s) · 노드 132 → 127 · orphan 0 · 연결 8 · 자원 366 → 365 · RSR 100/100 · 일시정지 2/2 · 기준 해답 RESULT 8 |
| soak 창 smoke(벤치 빌드) | `build/macos_bench_local/run_bench.sh … --window-args "--windowed --resolution 1920x1080 --soak-s=20 --soak-laps=1"` | COMPLETED · frames_drawn = frames(1332 — 화면 잠김 아님) · 바퀴 ≈ 38 s · 노드 127 · orphan 0 · 연결 8 · 자원 365 · static 0.0(릴리스) · video 45.05 MiB |
| 스테이지 패스 headless smoke | `tools/ci/g --headless … bench_runner.tscn -- --bench=BENCH-02 --scene=…bench_soak.tscn --soak-pass=stages` | 1회째(`BenchPuzzle.set_program`): W4 s02 · s03 기준 해답 120 s 시간 초과(함수 빠짐 — N-L11) → 멈춤. **2회째(SoakFill) COMPLETED · 50줄(월드맵 2 · 허브 첫 4 · 스테이지 44) · 44/44 RESULT · orphan 0 · 모두 안정**. **관찰(PT-02 자료 — P7-M 몫)**: W1 허브만 스테이지 뒤 `node_count`가 허브 첫 값보다 **적다**(s04 · s05 −1, s07 ~ s12 −5 — 두 번 다 같음, 늘지 않음). W2 · W3 · W4 허브는 44스테이지 내내 0. 원인 확인 안 함(첫 진입 때만 있는 노드 — 안내 표시 등 추정). PT-02 정확 기준 "= 허브 첫 값"을 글자대로 읽으면 W1은 어김 |
| 벤치 빌드 | `tools/development/build_windows_bench.sh --step verify` · `--step macos-local` | `PASS verified`(sha512 일치 — 템플릿은 주 checkout `build/godot_templates/`에서 복제) · `PASS macos_local_ready`(build_info commit `b01c579` dirty=false) |
| LK-T11 | `tools/ci/run_tests.sh --add res://tests/integration/scene/test_long_cycle_leaks.gd` | 1회째 FAIL = 내 시험 버그(흐름 이름 `world_map` ↔ "WORLD_MAP" 비교) → `at_map` 불로 고침 → **2회째 PASSED 87.9 s**(준비 84.1 s + 8바퀴 ≈ 4 s) · 바퀴마다 orphan 0 · 노드 110 · 연결 8 · 자원 524 · 객체 3487(모두 같음) |
| 판정 도구 시험 | `tools/ci/run_tests.sh --add res://tests/unit/tools/test_judge_perf.gd` | **11/11 통과**(pt01 5 + P7 6) · 돌연변이 점검: 한도 3개(L6 자원 2 → 10 · FPS 편차 0.15 → 0.50 · 2 h → 60 s)를 바꾸면 3개 실패 → 되돌림. footprint(0.6.1) 뒤 다시 **11/11**(RSS 평탄 · footprint +2 MiB/바퀴 → NOT_MET L-4 · L-5 / 열 없는 옛 결과 → pt05 UNDECIDABLE `footprint_missing` · pt03 `rss_only` / footprint 1100 > 1024 → pt03 NOT_MET) |
| soak headless smoke(SoakFill 뒤) | 위와 같음(`--soak-s=20 --soak-laps=2`) | COMPLETED · 2바퀴 · RSR 100/100 · 기준 해답 RESULT 8 · 일시정지 2/2 · orphan 0 · 연결 8(디버그 엔진이라 static 208 MiB가 찍힘 — 릴리스 0과 대조) |
| SCN-06 되풀이 스크립트 | `tools/performance/run_scn06_repeat.sh --dry-run` · 잘못된 인수 | 계획 줄 + 기록 이름 + `SCN06_REPEAT RESULT: DRY_RUN` · `--runs 0` · 저장소 밖 `--out` · 잘못된 `--device-id` · 빈 `--from-out` = 종료 2 |
| SCN-06 되풀이 **실제** | `tools/performance/run_scn06_repeat.sh --runs 2`(깨끗한 트리 `118b61a` — 다른 작업자 부하 중, 시간 참고) | **PASS 2/2** — 실행 1: 426.4 s · 종료 0 · testcase 1 · XML SHA-256 `f9beaff4…e895` / 실행 2: 415.6 s · 종료 0 · `54467457…ab7e` (실행마다 새 HOME · 같은 커밋). 이름 규칙 뒤 같은 작업 폴더를 `--from-out --record-dir build/scratch/L/evrepo/docs/release/perf`로 다시 써 `check_required_tests.py --evidence --phase 7 --repo build/scratch/L/evrepo` → **SCN06-3RUN 있음 · PERF-DATA 있음**(나머지 항목은 미실행 — 견본 저장소라 당연). 3회 실측은 게이트 커밋에서 P7-M 몫 |
| 판정 도구 시험(이름 규칙 뒤) | 같음 | **12/12** — 새 `test_p7_default_outputs_follow_evidence_names`(기본 `--out` 자리 · 경고 · SCN-06 기록 이름 · 칸을 실제 E 게이트 검사기가 PT05 · SCN06-3RUN 있음, PT03 미실행 대조) |

## 5. Queen 결정 요청

1. **PT-05 L-4 · L-5 정적 기준 vs 릴리스 템플릿(`MEMORY_STATIC` = 0)**: (가) 릴리스 벤치 빌드의 PT-05는 RSS 기준(L-4 RSS 기울기 · L-5 RSS)과 L-1 · L-2 · L-3 · L-6만 판정하고 정적 기준은 "릴리스 빌드에서 잴 수 없음"으로 정본에 적는다, (나) 정적 기준을 재려고 디버그 템플릿 soak 빌드를 따로 만든다(M4 1회). P7-L 제안 = (가) + M4에서 headless 디버그 실행(LK-T11 꼴 — 정적 값이 나옴)을 참고로.
2. **L-4 기울기 참고 규칙(N-L03)** 확인 — 20바퀴 · 2 h 미만이면 기울기는 판정하지 않는다.
3. **M4 PT-05 측정 조건**: 6절 — 다른 작업자가 도는 동안 M4는 스왑 1 GB · 압축이 걸려 `ps` RSS가 바퀴마다 떨어진다. PT-05 M4 측정(P7-M)은 **다른 작업이 없을 때** + footprint 열(D-131 — P7-K)이 들어간 뒤가 맞다.
4. **PT-02 W1 허브 노드 수(4절 관찰)**: 허브로 돌아온 `node_count`가 첫 값보다 줄어드는 것(−1 · −5)을 "= 첫 값" 기준에서 어김으로 볼지(정확 기준 글자 그대로), "첫 값 이하"로 읽을지 — P7-M 측정 전에 정해야 한다.

## 6. M4 짧은 soak 시험 운전 (벤치 빌드 · 창 1920×1080 · low · 1800 s)

**결론(먼저 — Queen에게 바로 알림): 메모리가 바퀴마다 늘어난다. 단 `ps` RSS로는 안 보이고 `phys_footprint`로 보인다 — 약 +12 ~ 14 MB/바퀴(P6 기록 +13 MiB/바퀴와 같은 크기).**

- 실행: `build/macos_bench_local/run_bench.sh --exe build/macos_bench_local/BoKo_bench --home build/scratch/L/bench_home --bench BENCH-02 --scene res://tests/performance/bench/bench_soak.tscn --rep 1 --measurement real_use --quality low --device-id M4-DEV --device-class ref_dev --window-args "--windowed --resolution 1920x1080 --soak-s=1800 --soak-laps=20" --timeout 2700 --tag soaktrial-mc1override --process-list-file build/scratch/L/empty_ps.txt --mc-wait 0 --out build/perf/L_soak_trial` — 벤치 빌드 커밋 `b01c579`(dirty=false), 화면 잠김 아님(창 smoke frames_drawn = frames).
- 조건: 다른 작업자 Godot 프로세스 5개 · load 6.8 ~ 8.4 · 스왑 1,029 MB 사용 · 메모리 여유 53 %(N-L08 — 시간 값 참고).
- **바퀴 끝 월드맵 검사점(1 ~ 41바퀴)**: node 127 · object 3026 ~ 3030 · resource 365 · orphan 0 · EventManager 연결 8 · video 45.05 MiB — **모두 평탄**. error · warn · presentation_timeout · HOOK = 0. static_mib = 0.0(N-L05). 바퀴 ≈ 39 s(중앙값 · 36.9 ~ 46.6 — 부하).
- **`ps` RSS(검사점 `rss_mib` = 런처 `rss.csv`와 같은 출처)**: 1바퀴 458 → 2바퀴 478 → 3바퀴 384 → … → 40바퀴 243 MiB로 **떨어진다**(예열 뒤 기울기 −85 MiB/h). macOS는 압축 · 스왑한 쪽을 RSS에서 빼므로 메모리 압박 아래 RSS는 누수를 가린다 — 같은 순간 RSS 252 MiB · `phys_footprint` 902 MB.
- **`footprint -p`(phys_footprint — 압축분 포함) 15 s 표본(34바퀴부터 — 이 현상을 본 뒤 붙임, `build/scratch/L/footprint.csv`)**: 수명 최대값(peak) 953 MB(34바퀴) → 1,038 MB(40바퀴) = 6바퀴 +85 MB ≈ **+14 MB/바퀴**, 바퀴 안 저점 930(35) → 976 ~ 1,002(40). 1바퀴 RSS 458 MiB(압축 전)에서 33바퀴 902 MB까지도 ≈ +14 MB/바퀴. 2 h(≈ 180바퀴)면 L-4(RSS 기울기 10 MiB/h) · L-5(+32 MiB)를 크게 넘는 크기.
- **원인 후보(확인 안 함 — 고치지 않음, 소유 O · Core)**: 객체 · 자원 · 노드 수가 평탄하므로 Godot 객체 누수가 아니라 엔진 · 드라이버 쪽 버퍼로 보인다. ① **곡 스트림** — 월드마다 곡이 바뀔 때 만드는 `AudioStreamPlaybackOggVorbis` · 디코더 버퍼가 남는 경우(곡 자원 자체는 Core 범위 캐시 다섯 곡 7.5 MB로 끝이 있다 — PB C-7). ② **리그** — 허브에 들어갈 때마다 보코 리그 · 꾸미기 메시 · 스킨을 새로 만들고, RenderingServer RID(메시 · 재질 · uniform set · 스켈레톤)가 늦게 풀리거나 안 풀리는 경우. ③ **재질 캐시** — 복제 재질 · 셰이더 변형 · Metal 파이프라인 캐시(`phys_footprint`에는 Metal 버퍼도 든다). ④ 이 대본만의 몫 — 바퀴마다 언어 ko → en → ko 전환(글꼴 · 글자 모양 캐시), Run/Stop/Reset 50회(실행 기록 · 되돌리기 기록).
- **다음(제안 — Queen 배정)**: 같은 대본에서 몫을 하나씩 끈 짧은 실행(곡 끔 · 언어 전환 끔 · RSR 끔)과 `phys_footprint` 바퀴 표본으로 몫을 가른다. 런처 macOS `rss.csv`에 footprint 열(변경 요청 4). PT-05 M4 측정은 다른 작업이 없을 때(결정 요청 3).
- **끝**: 44바퀴 · 1,829.7 s · `stopped = done` · 결과 COMPLETED(측정 창 fps_avg 37.7 — 부하, 참고) · 런처 exit 0 · timeout 0(mc2 = LOAD_CONTROL_FAILED — 부하, N-L08). 검사점 1 ~ 44바퀴 모두 위 값 그대로(node 127 · resource 365 · orphan 0 · 연결 8 · 오류 0).
- **footprint 표본 꼴(Queen 요청 — 커밋 안 함)**: `build/scratch/L/soak_trial_footprint.csv` = `t_s,rss_kib,footprint_kib,footprint_peak_kib,laps_done`(29표본 · 15 s 간격 · 34 ~ 44바퀴 · `t_s` = 런처 시계 — 같은 순간 `ps` RSS를 런처 `rss.csv`와 맞춰 어긋남 중앙값으로 옮김). 원본 = `build/scratch/L/footprint.csv`(UTC). 바퀴 끝 검사점에 맞춘 footprint(±8 s):

  | 바퀴 | 35 | 36 | 37 | 38 | 39 | 40 | 41 | 42 | 43 | 44 |
  |---|---|---|---|---|---|---|---|---|---|---|
  | footprint MB | 957 | 928 | 981 | 992 | 1,009 | 976 | 1,002 | 1,038 | 1,053 | 1,061 |
  | ps RSS MiB | 231 | 230 | 236 | 245 | 247 | 243 | 199 | 201 | 195 | 208 |

  최소제곱 기울기 ≈ **+1,090 MB/h ≈ +12.7 MB/바퀴**(바퀴 ≈ 42 s), 수명 최대값 953 → 1,075 MB(10바퀴 +122 MB). 같은 구간 RSS 기울기 −89.5 MiB/h(떨어짐). 바퀴 안 최소/최대(34 → 44): 947/948 → 1,061/1,062.
- **판정 도구(0.6.1 규칙)**: `python3 -I tools/performance/judge_perf.py pt05 build/perf/L_soak_trial` → `PT05_RESULT: UNDECIDABLE device=ref_dev laps=44 leak=unknown stability=ok id=M4-DEV`(사유 `duration_short` — 30분 · L-4 참고: RSS −88.3 MiB/h `reference_ok` · footprint 열 없음 → L-4 · L-5 `unknown`) · 마지막 줄 `PT05_RESULT: NO_DATA device=low …`. 이 실행 런처에는 footprint 열이 없으므로 판정 도구도 footprint 증가를 못 본다 — 0.6.1 규칙대로 "판정 불가"가 맞게 나옴(RSS만 보고 달성이라 하지 않음).
- 원인 가르기는 하지 않는다(Queen — L 병합 뒤 새 작업자, BUG-0094).

## 7. 끝 점검 (커밋된 깨끗한 트리 `7a0b509` — 그 뒤 커밋은 이 메모뿐)

| 무엇 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 6` | run_id `20261219T113049Z-7a0b509-lf37` · `CI_VERDICT RESULT: FAIL failed_checks=2` = **PR1 `not_run` · R3 창 9개 `not_executed`**(예상한 FAIL — 창 모드 ID · 플러그 리허설은 이 CI 밖) · required 663 · failed 0 · missing_in_source 0 · testcase **1,897 · 실패 0 · 오류 0** · C6 3,342 s(다른 작업자 부하) |
| `tools/ci/run_ci.sh --phase 7` | run_id `20261219T122730Z-7a0b509-huy9` · `CI_VERDICT RESULT: FAIL failed_checks=2` = 같은 둘(PR1 · R3 창 9) · required **664** · failed 0 · missing_in_source 0 · **LK-T11 실행 · 통과**(`test_long_cycle_leaks` 87.0 s — not_executed · missing에 없음) · testcase 1,897 · 실패 0 · C6 2,919 s |
| R1 · R2 · 추출 | R1 종료 0(`R1 ALL PASS` · checks 192 · findings 0) · R2 종료 0(출력 폴더는 `git checkout`으로 되돌림) · `extract_planned_tests.py` → `PLANNED_TESTS RESULT: PASS total=665 r4=pass` — 이 7절을 적은 트리에서 |

- 첫 `--phase 6` 시도(`118b61a`)는 P7-T 병합(이름 규칙 C-T-3) 요청이 와서 C6 도중 멈췄다(트리를 바꿔야 해서) — 위 두 실행이 최종.
