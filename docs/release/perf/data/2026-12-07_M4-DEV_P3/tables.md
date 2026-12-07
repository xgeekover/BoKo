### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 → 1920x940 | low | 29.5 (27.1–30.1, 5) | 31.1 / 52.2 / 60.3 | 16.1 (3.1–16.2, 5) | 59 | 1125 | 80628 | 0.0 | 399.2 (396.9–399.8, 5) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 → 1920x940 | medium | 29.6 (29.5–30.1, 5) | 31.4 / 51.6 / 58.7 | 16.4 (15.8–16.6, 5) | 56 | 1329 | 107265 | 0.0 | 397.5 (395.1–403.0, 5) | — |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 | low | 34.91 / 39.67 / 41.49 | 0.07 / 0.10 / 0.13 | 0.01 / 3.96 / 6.74 (0.000 / 0.000 / 0.000) | 4.46 / 9.47 / 13.30 | 미지원 | 33.3 (3.3) | 6.0 / 8.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 | medium | 34.16 / 40.00 / 41.28 | 0.07 / 0.09 / 0.10 | 0.01 / 3.43 / 6.40 (0.000 / 0.000 / 0.000) | 4.94 / 10.07 / 13.58 | 미지원 | 33.3 (3.3) | 8.0 / 10.0 (system) |

### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, — 요청 창, low)

| 구분 | n (계약) | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|
| 냉시작·온시작 | **미측정** — 이 세션에 냉/온 실행 없음 | — | — | — | — | — |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 1920 | low | 0.75 | 214.1 (204.9–217.8, 5) | 4.19 / 6.29 / 16.68 | 17.01 / 20.34 / 25.60 | 2.61 / 3.33 / 10.68 | 0.00 / 0.01 / 3.07 (0.000 / 0.000 / 0.000) | 77.1 (7.7) | 49.0 / 58.0 (system) | 1124 | 406.4 (393.5–406.6, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 1920 | medium | 1.0 | 215.8 (212.7–217.3, 5) | 4.20 / 6.26 / 16.79 | 17.06 / 20.52 / 21.00 | 2.74 / 3.44 / 5.98 | 0.00 / 0.01 / 3.07 (0.000 / 0.000 / 0.000) | 80.8 (8.1) | 55.0 / 66.0 (system) | 1329 | 402.0 (399.3–406.3, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | 1920 | low | 0.75 | 326.5 (320.4–332.0, 5) | 2.99 / 3.59 / 4.17 | 4.93 / 7.42 / 8.67 | 1.77 / 2.20 / 4.91 | 0.00 / 0.00 / 0.02 (0.000 / 0.000 / 0.000) | 74.0 (7.4) | 61.0 / 64.0 (system) | 731 | 389.2 (388.0–392.3, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | 1920 | medium | 1.0 | 323.8 (322.6–327.6, 5) | 3.01 / 3.56 / 4.16 | 5.01 / 6.96 / 8.36 | 1.91 / 2.31 / 6.83 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 77.1 (7.7) | 71.0 / 73.0 (system) | 941 | 390.0 (388.0–391.6, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | low | 0.75 | 219.5 (216.3–222.0, 5) | 4.25 / 5.98 / 16.30 | 16.65 / 18.81 / 20.16 | 2.39 / 3.08 / 6.59 | 0.00 / 0.01 / 3.25 (0.000 / 0.000 / 0.000) | 73.1 (7.3) | 35.5 / 44.0 (system) | 1128 | 402.9 (399.1–403.8, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | medium | 1.0 | 204.5 (202.4–207.3, 5) | 4.47 / 6.64 / 16.89 | 17.07 / 18.75 / 21.92 | 2.72 / 3.46 / 6.22 | 0.00 / 0.01 / 3.10 (0.000 / 0.000 / 0.000) | 76.2 (7.6) | 47.0 / 56.0 (system) | 1331 | 401.1 (390.4–404.1, 5) | — |
| BENCH-09 퍼즐(실제) A 편집만 | 1920 | low | 0.75 | 293.2 (287.7–305.3, 5) | 3.25 / 5.13 / 5.98 | 5.89 / 8.35 / 12.16 | 1.42 / 2.44 / 5.03 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 66.3 (6.6) | 42.0 / 46.0 (system) | 733 | 388.7 (376.2–389.1, 5) | — |
| BENCH-09 퍼즐(실제) A 편집만 | 1920 | medium | 1.0 | 303.4 (295.8–311.9, 5) | 3.20 / 4.59 / 5.21 | 5.82 / 8.30 / 8.98 | 1.30 / 1.97 / 3.20 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 69.2 (6.9) | 49.0 / 53.0 (system) | 943 | 389.2 (367.9–390.8, 5) | — |

gpu_bound_sweep: {}

### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)

| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1920 | low | 0.006 / 2.357 / 4.568 | 0.001 / 1.903 / 3.417 | 0.01 / 3.96 / 6.74 | 4.46 / 9.47 / 13.30 | 3 / 8 | 0 | 0 | 401436 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1920 | medium | 0.006 / 2.029 / 4.493 | 0.001 / 1.749 / 3.066 | 0.01 / 3.43 / 6.40 | 4.94 / 10.07 / 13.58 | 3 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 1920 | low | 0.002 / 0.004 / 2.365 | 0.000 / 0.001 / 1.229 | 0.00 / 0.01 / 3.07 | 2.61 / 3.33 / 10.68 | 0 / 8 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 1920 | medium | 0.001 / 0.004 / 2.357 | 0.000 / 0.001 / 1.009 | 0.00 / 0.01 / 3.07 | 2.74 / 3.44 / 5.98 | 0 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | headroom | 1920 | low | 0.000 / 0.001 / 0.005 | 0.000 / 0.001 / 0.007 | 0.00 / 0.00 / 0.02 | 1.77 / 2.20 / 4.91 | 0 / 0 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | headroom | 1920 | medium | 0.000 / 0.001 / 0.008 | 0.000 / 0.001 / 0.010 | 0.00 / 0.00 / 0.01 | 1.91 / 2.31 / 6.83 | 0 / 0 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | low | 0.001 / 0.004 / 2.520 | 0.000 / 0.001 / 1.032 | 0.00 / 0.01 / 3.25 | 2.39 / 3.08 / 6.59 | 0 / 8 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | medium | 0.002 / 0.004 / 2.397 | 0.000 / 0.001 / 1.077 | 0.00 / 0.01 / 3.10 | 2.72 / 3.46 / 6.22 | 0 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐(실제) A 편집만 | headroom | 1920 | low | 0.000 / 0.001 / 0.006 | 0.000 / 0.001 / 0.005 | 0.00 / 0.00 / 0.01 | 1.42 / 2.44 / 5.03 | 0 / 0 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐(실제) A 편집만 | headroom | 1920 | medium | 0.000 / 0.001 / 0.009 | 0.000 / 0.001 / 0.007 | 0.00 / 0.00 / 0.01 | 1.30 / 1.97 / 3.20 | 0 / 0 | 0 | 0 | 713664 | — |

### PT-AB 퍼즐 3D 배치 A/B (BENCH-09 — Δ = (A p50 − B p50) / B p50, 설정별 실행 중앙값끼리; 판정 값 = 여유 측정, 재검토 문턱 +10 %)

| 구간 | 측정 | 창 | 품질 | A p50 ms (n) | B(Mock) p50 ms (n) | Δ p50 | A p95 | B p95 | Δ p95 | 같은 방향 | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 편집만 | headroom | 1920 | low | 3.252 (5) | 2.99 (5) | +8.8 % | 5.133 | 3.588 | +43.1 % | 예 | — |
| 편집만 | headroom | 1920 | medium | 3.203 (5) | 3.012 (5) | +6.3 % | 4.595 | 3.562 | +29.0 % | 예 | — |
| 실행 중 | headroom | 1920 | low | 4.246 (5) | 4.189 (5) | +1.4 % | 5.978 | 6.288 | -4.9 % | 아니오 | — |
| 실행 중 | headroom | 1920 | medium | 4.474 (5) | 4.196 (5) | +6.6 % | 6.643 | 6.258 | +6.2 % | 예 | — |

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-01 | 퍼즐 최악 | 측정(실제 장면) | 2 · 10 |
| BENCH-02 | 허브 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-03 | 월드맵 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-04 | 메뉴 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | 측정(비교용 Mock(방식 B), 실제 장면) | 8 · 40 |

### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 이 세션의 계획(plan.json): `{"real_use": 5, "headroom": 0, "pt_ab": 5}`
- 반복 수 미달: 없음
- 편차 초과: 없음(fps_avg 15 % · rss_peak_mib 10 % — 판단한 설정 10개 전부, 여유 측정 포함)
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 50개 중 통과 50 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 load_avg_1m_before ≤ 1.0 · cpu_load_pct_10s_before ≤ 15): 실행 50개 중 통과 50 · **부하 통제 실패 0** · 기록 없음 0 · 기다린 실행 50 · 값 최소 4.00 · 중앙값 6.00 · 최대 15.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 10/10 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): faeb934 dirty=false source=build_info.json pck=bd511c995238
  - 세션 20261207T150126Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150244Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150349Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150445Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150550Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150646Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150742Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150838Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150933Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151029Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151124Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151220Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151316Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151412Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151507Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151623Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151719Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151815Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151910Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152016Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152112Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152208Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152304Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152400Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152455Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152551Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152647Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152742Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152838Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152934Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153030Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153126Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153222Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153317Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153412Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153508Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153604Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153700Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153756Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153852Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153948Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154043Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154139Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154234Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154329Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154425Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154521Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154617Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154713Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154809Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 없음
- 결과: {"COMPLETED": 50}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.1.0", "export_preset": "bench_macos", "git_commit": "faeb934", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf", "source": "build_info.json"}
