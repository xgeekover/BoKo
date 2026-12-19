# Phase 7 단계 1 — P7-L 메모 (장시간 · 누수 · 판정) (작업자 메모, 정본 아님)

## 0. BENCH-06 `soak` 진입 꼴 — P7-K가 런처 · 실행기를 여기에 맞춘다 (가장 먼저 적음)

기존 `bench_worlds.gd`(BENCH-05 네 월드) 꼴을 그대로 따른다 — 실행기가 장면을 인스턴스하고, 장면이 준비(= 대본 전부)를 끝낼 때까지 측정을 미룬다.

| 칸 | 꼴 |
|---|---|
| 장면 | `res://tests/performance/bench/bench_soak.tscn`(루트 `Node`, 스크립트 `bench_soak.gd`) |
| 실행기 연결(K — `bench_runner.gd`) | `--bench=BENCH-06` → 늘 이 장면(`SOAK_SCENE` — BENCH-03 · 05 · 08처럼 `--scene=` 무시) · `SCENE_BENCHES`에 `BENCH-06` · `_on_finished`에서 `root.has_method(&"bench_soak")`면 **결과 최상위 칸 `soak` = `root.call(&"bench_soak")`**(PERFORMANCE_PLAN 7.2절 ②) |
| 장면이 스스로 읽는 인수 | `OS.get_cmdline_user_args()`에서 직접(실행기 `parse_args`를 고칠 필요 없음): `--soak-s=<초>`(기본 **7200** = 2 h · M4 시험 운전 1800) · `--soak-laps=<n>`(기본 **20** — 시간이 끝나도 이 바퀴까지, 단 상한 = `soak_s + 540 s`) |
| 실행기가 넘기는 것(그대로) | `bench_prepare(args)`의 `quality`(기본 `low`) · `bench_out`(검사점 파일 자리 — 런처가 실행 폴더를 준다. 없으면 `user://bench/results/`) · `run_id` |
| 장면 함수 | `bench_prepare(args: Dictionary)` · `bench_ready_max_s() -> float`(= `soak_s + 540 + 180` — 부팅 여유 포함) · `bench_is_ready() -> bool`(모든 바퀴가 끝나면 true → 그 뒤 실행기 워밍업 + 측정 창 = **마지막 월드맵 대기**, 기본 3 s + 30 s 그대로) · `bench_failed() -> String`(대본이 막히면 까닭 — 실행기가 ABORTED) · `bench_soak() -> Dictionary`(아래 `soak` 칸) · `bench_stats() -> Dictionary`(`content_stats` — 요약만) · `bench_marks() -> Array[Dictionary]`(측정 창 앞 표식 — `soak_start` · `soak_checkpoint` · `soak_end`) · `bench_cleanup()` |
| 결과 칸 `soak` | `{format: "boko.soak", laps, duration_s, soak_s_requested, laps_min, stopped: "done"\|"time_cap"\|"failed", world_order: [...], stages: {world: stage}, checkpoints: [검사점…]}` |
| 검사점(바퀴 끝 월드맵 대기 — 전환 끝 + 2 s) | `{lap, t_ms(엔진 시계 Time.get_ticks_msec), wall_s(soak 시작 뒤 초), lap_ms, node_count, object_count, resource_count, orphan_nodes, static_mib, video_mib, event_connections(EventManager.connection_count), error_lines(ERROR · SCRIPT · SHADER 엔진 로그 누계), warn_lines, presentation_timeouts, hook_errors, locale}` — 7.2절 ② 칸 + 안정성 셈 |
| 검사점 파일 | `<bench_out>/soak_checkpoints.jsonl` — 검사점마다 한 줄(`"format": "boko.soak_checkpoint"` + 위 칸)을 **바로 덧붙인다**(크래시가 나도 앞 검사점이 남게) |
| 표준 출력 표식 | `BOKO_MARK soak_start t=<ms> soak_s=<n> laps_min=<n>` · `BOKO_MARK soak_checkpoint t=<ms> lap=<n> nodes=<n> orphans=<n> conns=<n> resources=<n> static_mib=<x>` · `BOKO_MARK soak_end t=<ms> laps=<n> stopped=<…>` |
| 런처(K) | `--plan soak`(sh · ps1 같은 이름) = BENCH-06 × 1 · `real_use` · `low` · 전체 화면(PERFORMANCE_PLAN 2.4절) · **외부 시간 제한 = soak_s + 600 s**(기본 7800 s = 2 h 10 m — 7.1절) · 실행 이름 조각 `soak`(예 `<stamp>-BENCH-06soak-r1-real_use`) · 런처 인수 `--soak-s`(ps1 `-SoakS`)를 실행기에 `--soak-s=`로 넘김(시험 운전 · 리허설) |
| 판정 | `python3 -I tools/performance/judge_perf.py pt05 <세션 폴더>` — 실행 폴더의 `<run_id>.json`(`soak` 칸) · `soak_checkpoints.jsonl` · `rss.csv`(`t_s,rss_kib[,peak_kib]`) · `stdout.log`(ERROR · `presentation_timeout` · `HOOK_` 줄) · `timeout.json` · `conditions.json` · 세션 `device.json`(결과 JSON이 없을 때 = 크래시 — 등급을 여기서) |
| RSS 맞춤 | 엔진에 RSS API가 없다(B5-E3) → 검사점 `t_ms`(엔진 시계) ↔ `rss.csv` `t_s`(런처 시계 — 프로세스 시작 차 1 s 안쪽) 가장 가까운 표본. `marks.jsonl`(바깥 시각)이 있으면 그것을 먼저 |
| K 연결 전(지금 실행기 그대로) | `--bench=BENCH-02 --scene=res://tests/performance/bench/bench_soak.tscn --soak-s=…`도 돈다(실행기가 `--scene=` 장면을 인스턴스) — 결과 `bench_id`가 BENCH-02로 찍히고 `soak` 칸이 없으므로 **시험 운전 전용**. `judge_perf.py pt05`는 `soak_checkpoints.jsonl`로 읽는다(벤치 번호가 아니라 soak 자료로 가림) |

(이 절 아래는 작업이 끝날 때까지 단계마다 갱신)

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 커밋 `c998796` 조상 확인 · 브리프 · 계약 읽음 |
| 1. BENCH-06 진입 꼴(이 메모 0절) | 완료 | 먼저 커밋 |
| 2. `bench_soak.gd` · `.tscn` | 진행 중 | |
| 3. LK-T11 | 대기 | |
| 4. `judge_perf.py` pt03 · pt04 · pt05 · pt06 + 시험 | 대기 | |
| 5. `run_scn06_repeat.sh` | 대기 | |
| 6. M4 짧은 soak 시험 운전 | 대기 | |
| 7. 끝 CI(`--phase 6` · `--phase 7`) · R1 · R2 · 추출 | 대기 | |
