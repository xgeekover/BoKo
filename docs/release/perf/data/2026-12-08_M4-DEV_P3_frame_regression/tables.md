### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|

### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, — 요청 창, low)

| 구분 | n (계약) | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|
| 냉시작·온시작 | **미측정** — 이 세션에 냉/온 실행 없음 | — | — | — | — | — |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | low | 0.75 | 284.6 (279.1–289.1, 3) | 3.27 / 4.84 / 7.71 | 8.91 / 11.77 / 12.38 | 1.39 / 2.13 / 5.01 | 0.00 / 0.01 / 2.11 (0.000 / 0.000 / 0.000) | 62.3 (6.2) | 52.0 / 56.0 (system) | 452 | 408.8 (405.3–410.0, 3) | 반복 수 미달 3/5 |
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | medium | 1.0 | 282.6 (280.4–285.1, 3) | 3.35 / 4.70 / 7.33 | 8.15 / 10.15 / 10.97 | 1.67 / 2.28 / 3.29 | 0.00 / 0.01 / 2.21 (0.000 / 0.000 / 0.000) | 68.6 (6.9) | 67.0 / 72.0 (system) | 659 | 410.5 (410.4–411.4, 3) | 반복 수 미달 3/5 |

gpu_bound_sweep: {}

### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)

| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | low | 0.002 / 0.003 / 1.606 | 0.001 / 0.004 / 1.417 | 0.00 / 0.01 / 2.11 | 1.39 / 2.13 / 5.01 | 0 / 7 | 0 | 0 | 401436 | 반복 수 미달 3/5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | medium | 0.002 / 0.003 / 1.744 | 0.001 / 0.004 / 1.164 | 0.00 / 0.01 / 2.21 | 1.67 / 2.28 / 3.29 | 0 / 7 | 0 | 0 | 713664 | 반복 수 미달 3/5 |

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-01 | 퍼즐 최악 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-02 | 허브 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-03 | 월드맵 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-04 | 메뉴 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | 측정(실제 장면) | 2 · 6 |

### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 반복 수 미달: 2개 설정 — BENCH-09 퍼즐(실제) A 실행 중 headroom 1920 low 배율 0.75 n=3/5 · BENCH-09 퍼즐(실제) A 실행 중 headroom 1920 medium n=3/5
- 편차 초과: 없음(fps_avg 15 % · rss_peak_mib 10 % — 판단한 설정 2개 전부, 여유 측정 포함)
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 6개 중 통과 6 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux load_avg_1m_before ≤ 1.0): 실행 6개 중 통과 6 · **부하 통제 실패 0** · 기록 없음 0 · 기다린 실행 6 · 값 최소 4.00 · 중앙값 5.00 · 최대 6.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 2/2 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 0e175d9 dirty=false source=build_info.json pck=a5023a211a8e
  - 세션 20261207T210452Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
  - 세션 20261207T210539Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
  - 세션 20261207T210624Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
  - 세션 20261207T210709Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
  - 세션 20261207T210754Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
  - 세션 20261207T210839Z build_info.json: 커밋 0e175d9 · dirty False · PCK SHA-256 a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 2개
  - BENCH-09 퍼즐(실제) A 실행 중 headroom 1920 low 배율 0.75 — 반복 수 미달 3/5
  - BENCH-09 퍼즐(실제) A 실행 중 headroom 1920 medium — 반복 수 미달 3/5
- 결과: {"COMPLETED": 6}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.1.0", "export_preset": "bench_macos", "git_commit": "0e175d9", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "a5023a211a8eabe3392b512be8536d96d96ac3cf8bc167dadb93b5200db05db0", "source": "build_info.json"}
