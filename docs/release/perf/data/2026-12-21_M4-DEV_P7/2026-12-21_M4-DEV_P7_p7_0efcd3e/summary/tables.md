### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 1280 → 1280x720 | low | 32.1 (32.1–32.7, 3) | 32.7 / 41.8 / 42.6 | 22.9 (22.3–23.1, 3) | 0 | 87 | 9507 | 0.0 | 376.9 (376.0–377.1, 3) | 반복 수 미달 3/5 |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 → 1920x1080 | low | 32.3 (32.1–32.6, 5) | 32.9 / 41.8 / 42.5 | 23.1 (23.0–23.4, 5) | 0 | 86 | 9666 | 0.0 | 377.5 (376.3–378.6, 5) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 1280 → 1280x720 | low | 35.3 (35.2–35.3, 3) | 31.9 / 41.7 / 50.0 | 19.2 (18.6–19.6, 3) | 13 | 557 | 85959 | 0.0 | 508.1 (507.7–508.7, 3) | 반복 수 미달 3/5 |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 → 1920x1080 | low | 35.6 (35.2–36.2, 5) | 33.2 / 41.7 / 41.8 | 20.9 (20.3–21.6, 5) | 2 | 666 | 96094 | 0.0 | 484.5 (482.5–537.4, 5) | 편차 초과 rss_peak_mib 11.3 % > 10 % |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 → 1920x1080 | low | 36.3 (36.1–37.2, 5) | 31.1 / 41.7 / 43.4 | 19.9 (19.3–20.4, 5) | 4 | 546 | 90194 | 0.0 | 467.0 (465.9–467.2, 5) | — |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 → 1920x1080 | low | 41.5 (41.2–41.6, 5) | 25.0 / 30.6 / 33.3 | 29.1 (28.1–29.7, 5) | 0 | 89 | 10876 | 0.0 | 357.7 (357.0–358.6, 5) | — |
| BENCH-04 메뉴(실제) | 기본 → 1920x1080 | low | 44.2 (43.7–44.9, 5) | 25.0 / 27.9 / 30.6 | 31.1 (31.1–31.7, 5) | 0 | 29 | 2710 | 0.0 | 334.9 (334.5–335.4, 5) | — |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 1280 | low | 14.11 / 22.51 / 26.09 | 2.01 / 3.06 / 4.30 | 0.33 / 0.59 / 2.52 (0.326 / 0.588 / 2.521) | 2.71 / 3.86 / 4.65 | 미지원 | 32.1 (3.2) | 23.5 / 56.0 (system) |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 14.22 / 19.95 / 28.48 | 1.43 / 2.96 / 3.03 | 0.32 / 0.62 / 2.47 (0.323 / 0.616 / 2.466) | 3.05 / 4.24 / 4.87 | 미지원 | 32.4 (3.2) | 22.0 / 61.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 1280 | low | 24.43 / 30.66 / 36.98 | 0.09 / 0.11 / 0.17 | 0.01 / 3.90 / 6.48 (0.000 / 0.000 / 0.000) | 3.35 / 8.54 / 10.88 | 미지원 | 33.9 (3.4) | 11.0 / 30.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 21.86 / 27.84 / 56.23 | 0.09 / 0.10 / 0.11 | 0.01 / 3.73 / 5.98 (0.000 / 0.000 / 0.000) | 3.79 / 9.02 / 11.50 | 미지원 | 33.9 (3.4) | 10.0 / 35.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 22.22 / 27.84 / 51.77 | 0.09 / 0.10 / 0.12 | 0.02 / 3.90 / 7.49 (0.000 / 0.000 / 0.000) | 3.38 / 8.86 / 10.81 | 미지원 | 33.3 (3.3) | 10.0 / 33.0 (system) |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 | low | 9.04 / 14.29 / 18.83 | 0.06 / 0.08 / 0.08 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.34 / 4.24 / 4.92 | 미지원 | 22.3 (2.2) | 15.0 / 39.0 (system) |
| BENCH-04 메뉴(실제) | 기본 | low | 5.87 / 14.34 / 15.49 | 0.05 / 0.07 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.72 / 3.07 / 3.67 | 미지원 | 18.7 (1.9) | 15.0 / 39.0 (system) |

### 냉시작 / 온시작 (BENCH-08 부팅 · 옛 BENCH-02 허브 냉/온; 값 = 중앙값 (최소–최대, n) — engine_ms_at_menu = 엔진 시작 → 메인 메뉴 입력 가능, PERFORMANCE_PLAN §2.2 P7 초기 로딩 값)

| 벤치 · 구분 | 창 · 품질 | n (계약) | 엔진 시작 → 메뉴 입력 engine_ms_at_menu (ms) | 셸 boot_ms | 모듈 발견 discover_cold ms | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-08 부팅(실제) · 냉시작(새 사용자 폴더 — 셰이더 캐시 없음) | 기본 · low | 5 (5) | 1798 (1790–1813, 5) | 631.8 (598.5–638.8, 5) | 60.8 (59.7–61.0, 5) | 1928 (1899–1942, 5) | 14.6 (14.2–14.9, 5) | 100.9 (99.1–102.5, 5) | 28.1 | — |
| BENCH-08 부팅(실제) · 온시작(바로 다음 실행) | 기본 · low | 5 (5) | 1780 (1778–1812, 5) | 622.9 (602.0–631.1, 5) | 60.0 (59.7–60.8, 5) | 1912 (1910–1941, 5) | 14.5 (14.3–14.9, 5) | 103.1 (99.1–104.7, 5) | 25.1 | — |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 1.0 | 386.4 (371.1–390.9, 3) | 2.44 / 4.81 / 5.66 | 6.01 / 7.20 / 9.82 | 0.23 / 0.32 / 1.12 | 0.00 / 0.03 / 0.56 (0.000 / 0.031 / 0.563) | 39.4 (3.9) | 71.0 / 74.0 (system) | 62 | 383.6 (383.3–383.7, 3) | — |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 0.75 | 280.5 (274.0–359.5, 3) | 3.53 / 5.70 / 7.21 | 6.68 / 10.40 / 10.96 | 0.48 / 1.76 / 3.20 | 0.00 / 0.05 / 1.51 (0.000 / 0.054 / 1.507) | 44.0 (4.4) | 72.0 / 75.0 (system) | 85 | 379.7 (379.5–380.7, 3) | 편차 초과 fps_avg 30.5 % > 15 % |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 0.5 | 294.7 (290.9–295.2, 3) | 3.39 / 5.41 / 6.93 | 6.50 / 9.00 / 11.25 | 0.47 / 1.58 / 3.33 | 0.00 / 0.05 / 1.43 (0.000 / 0.054 / 1.428) | 45.0 (4.5) | 72.0 / 75.0 (system) | 85 | 380.1 (379.4–381.6, 3) | — |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | medium | 1.0 | 274.5 (270.7–281.3, 3) | 3.69 / 5.88 / 7.22 | 7.22 / 9.23 / 11.30 | 0.44 / 1.25 / 2.94 | 0.00 / 0.05 / 1.19 (0.000 / 0.048 / 1.193) | 41.1 (4.1) | 77.0 / 79.0 (system) | 139 | 386.4 (386.0–387.1, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 1.0 | 214.6 (211.7–216.6, 3) | 4.29 / 6.83 / 10.59 | 11.59 / 14.88 / 37.22 | 1.90 / 3.07 / 5.66 | 0.00 / 0.08 / 2.56 (0.000 / 0.000 / 0.000) | 66.1 (6.6) | 52.0 / 57.0 (system) | 665 | 482.7 (480.3–483.6, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 0.75 | 214.3 (213.0–214.4, 3) | 4.29 / 6.86 / 10.50 | 11.54 / 13.79 / 35.56 | 1.88 / 3.10 / 6.12 | 0.00 / 0.08 / 2.60 (0.000 / 0.000 / 0.000) | 66.1 (6.6) | 51.0 / 56.0 (system) | 665 | 482.6 (481.7–483.5, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 0.5 | 215.3 (215.0–216.3, 3) | 4.27 / 6.79 / 10.17 | 11.86 / 14.04 / 36.30 | 1.89 / 3.06 / 5.91 | 0.00 / 0.08 / 2.85 (0.000 / 0.000 / 0.000) | 66.1 (6.6) | 50.0 / 53.0 (system) | 665 | 481.8 (481.1–483.1, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | medium | 1.0 | 206.9 (206.9–209.0, 3) | 4.54 / 6.75 / 9.58 | 10.68 / 13.72 / 33.85 | 2.24 / 3.33 / 4.48 | 0.00 / 0.08 / 2.81 (0.000 / 0.000 / 0.000) | 70.0 (7.0) | 63.0 / 66.0 (system) | 894 | 485.8 (484.3–486.3, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 247.8 (247.0–250.3, 3) | 3.63 / 6.28 / 9.26 | 11.13 / 12.90 / 37.01 | 1.56 / 2.65 / 5.27 | 0.00 / 0.01 / 2.77 (0.000 / 0.000 / 0.000) | 65.2 (6.5) | 53.0 / 57.0 (system) | 546 | 468.8 (467.4–469.2, 3) | — |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 | low | 0.75 | 461.5 (461.0–464.8, 3) | 1.89 / 3.97 / 4.87 | 5.37 / 8.25 / 8.97 | 0.63 / 1.54 / 2.87 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 57.0 (5.7) | 76.0 / 80.0 (system) | 89 | 360.4 (360.4–360.5, 3) | — |
| BENCH-04 메뉴(실제) | 기본 | low | 0.75 | 445.8 (435.1–446.8, 3) | 1.90 / 3.93 / 4.97 | 5.39 / 7.13 / 11.06 | 0.52 / 1.52 / 2.74 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 56.3 (5.6) | 76.5 / 80.0 (system) | 29 | 338.8 (338.6–339.5, 3) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 기본 | low | 0.75 | 214.1 (211.6–216.0, 5) | 4.37 / 6.74 / 10.04 | 10.95 / 13.53 / 35.56 | 2.08 / 3.14 / 4.39 | 0.00 / 0.08 / 2.61 (0.000 / 0.000 / 0.000) | 69.4 (6.9) | 66.0 / 69.0 (system) | 664 | 484.3 (483.1–484.9, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 기본 | medium | 1.0 | 227.5 (223.9–229.5, 5) | 4.18 / 6.28 / 8.64 | 9.50 / 11.56 / 34.55 | 2.20 / 2.96 / 4.28 | 0.00 / 0.07 / 2.44 (0.000 / 0.000 / 0.000) | 72.3 (7.2) | 75.5 / 78.0 (system) | 891 | 486.1 (485.3–487.1, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 260.8 (257.9–263.6, 5) | 3.51 / 5.83 / 8.47 | 9.65 / 12.76 / 31.66 | 1.69 / 2.57 / 5.46 | 0.00 / 0.01 / 2.44 (0.000 / 0.000 / 0.000) | 69.4 (6.9) | 69.0 / 73.0 (system) | 544 | 467.2 (465.6–468.2, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | 기본 | medium | 1.0 | 268.3 (265.0–271.8, 5) | 3.43 / 5.55 / 7.54 | 8.68 / 10.90 / 33.14 | 1.77 / 2.38 / 3.55 | 0.00 / 0.01 / 2.26 (0.000 / 0.000 / 0.000) | 70.9 (7.1) | 75.0 / 77.0 (system) | 775 | 467.9 (467.4–469.2, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 기본 | low | 0.75 | 214.5 (214.5–215.3, 5) | 4.28 / 6.79 / 10.49 | 11.58 / 14.50 / 36.69 | 1.88 / 3.09 / 6.14 | 0.00 / 0.08 / 3.25 (0.000 / 0.000 / 0.000) | 66.1 (6.6) | 51.0 / 56.0 (system) | 666 | 482.2 (480.8–483.5, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 기본 | medium | 1.0 | 207.9 (206.3–214.0, 5) | 4.54 / 6.69 / 9.68 | 10.54 / 13.26 / 34.46 | 2.24 / 3.26 / 4.29 | 0.00 / 0.08 / 2.80 (0.000 / 0.000 / 0.000) | 70.3 (7.0) | 63.0 / 66.0 (system) | 894 | 486.0 (484.1–487.4, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 246.0 (244.3–254.5, 5) | 3.65 / 6.36 / 9.41 | 11.05 / 13.60 / 33.19 | 1.57 / 2.61 / 5.50 | 0.00 / 0.01 / 3.09 (0.000 / 0.000 / 0.000) | 65.2 (6.5) | 53.0 / 57.0 (system) | 546 | 466.8 (465.8–468.4, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | medium | 1.0 | 246.7 (246.3–250.3, 5) | 3.75 / 6.02 / 8.43 | 9.68 / 11.86 / 31.84 | 1.89 / 2.84 / 3.89 | 0.00 / 0.01 / 2.47 (0.000 / 0.000 / 0.000) | 70.5 (7.0) | 67.0 / 71.0 (system) | 778 | 468.2 (468.0–469.3, 5) | — |

### 메모리 — RSS · footprint 최대 (바깥 표본, MiB; 값 = 실행별 최대의 중앙값 (최소–최대, n) — PERFORMANCE_PLAN v0.6.1 footprint_mib)

| 장면 | 측정 | 창 | 품질 | render_scale | RSS 최대 MiB | footprint 최대 MiB | footprint 표본 있는 실행 |
|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | real_use | 1280 | low | 0.75 | 376.9 (376.0–377.1, 3) | 385.0 (384.2–391.2, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | real_use | 기본 | low | 0.75 | 377.5 (376.3–378.6, 5) | 436.9 (428.6–438.1, 5) | 5 / 5 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1280 | low | 0.75 | 508.1 (507.7–508.7, 3) | 504.1 (503.3–504.4, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 기본 | low | 0.75 | 484.5 (482.5–537.4, 5) | 527.6 (526.5–581.0, 5) | 5 / 5 |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | real_use | 기본 | low | 0.75 | 467.0 (465.9–467.2, 5) | 514.3 (513.7–515.4, 5) | 5 / 5 |
| BENCH-03 월드맵(실제 — 섬 8개) | real_use | 기본 | low | 0.75 | 357.7 (357.0–358.6, 5) | 417.0 (415.0–418.5, 5) | 5 / 5 |
| BENCH-04 메뉴(실제) | real_use | 기본 | low | 0.75 | 334.9 (334.5–335.4, 5) | 391.7 (390.9–395.0, 5) | 5 / 5 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 1.0 | 383.6 (383.3–383.7, 3) | 437.0 (437.0–437.5, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 0.75 | 379.7 (379.5–380.7, 3) | 441.0 (436.7–442.0, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 0.5 | 380.1 (379.4–381.6, 3) | 435.7 (435.5–438.4, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | medium | 1.0 | 386.4 (386.0–387.1, 3) | 479.6 (478.7–479.8, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 1.0 | 482.7 (480.3–483.6, 3) | 514.7 (513.3–515.2, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.75 | 482.6 (481.7–483.5, 3) | 529.0 (527.7–530.0, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.5 | 481.8 (481.1–483.1, 3) | 517.9 (516.3–519.3, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 1.0 | 485.8 (484.3–486.3, 3) | 591.3 (589.8–594.9, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 468.8 (467.4–469.2, 3) | 514.6 (514.5–515.6, 3) | 3 / 3 |
| BENCH-03 월드맵(실제 — 섬 8개) | headroom | 기본 | low | 0.75 | 360.4 (360.4–360.5, 3) | 419.3 (418.5–419.8, 3) | 3 / 3 |
| BENCH-04 메뉴(실제) | headroom | 기본 | low | 0.75 | 338.8 (338.6–339.5, 3) | 396.2 (395.9–398.1, 3) | 3 / 3 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | low | 0.75 | 484.3 (483.1–484.9, 5) | 548.0 (547.2–549.5, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | medium | 1.0 | 486.1 (485.3–487.1, 5) | 596.1 (591.4–596.2, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 467.2 (465.6–468.2, 5) | 532.0 (530.0–532.6, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 1.0 | 467.9 (467.4–469.2, 5) | 582.2 (581.0–582.4, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.75 | 482.2 (480.8–483.5, 5) | 527.7 (527.1–529.7, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 1.0 | 486.0 (484.1–487.4, 5) | 592.7 (591.2–593.2, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 466.8 (465.8–468.4, 5) | 514.8 (513.5–515.7, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 1.0 | 468.2 (468.0–469.3, 5) | 579.9 (578.9–581.2, 5) | 5 / 5 |

gpu_bound_sweep: {"0.5": 3.387, "0.75": 3.526, "1.0": 2.44, "window": null, "reduction_1_to_0.5_pct": -38.8, "reduction_1_to_0.75_pct": -44.5, "scene": "hub:robo_factory"}
gpu_bound_sweep[hub:robo_factory]: {"0.5": 3.387, "0.75": 3.526, "1.0": 2.44, "window": null, "reduction_1_to_0.5_pct": -38.8, "reduction_1_to_0.75_pct": -44.5}
gpu_bound_sweep[puzzle:A:run]: {"0.5": 4.271, "0.75": 4.278, "1.0": 4.29, "window": null, "reduction_1_to_0.5_pct": 0.4, "reduction_1_to_0.75_pct": 0.3}

### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)

| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.002 / 0.004 / 2.152 | 0.001 / 0.079 / 1.300 | 0.00 / 0.08 / 2.85 | 1.89 / 3.06 / 5.91 | 0 / 7 | 0 | 1 | 213696 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.002 / 0.004 / 2.174 | 0.001 / 0.079 / 1.325 | 0.00 / 0.08 / 2.60 | 1.88 / 3.10 / 6.12 | 0 / 7 | 0 | 1 | 480816 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.002 / 0.004 / 2.199 | 0.001 / 0.077 / 1.324 | 0.00 / 0.08 / 2.56 | 1.90 / 3.07 / 5.66 | 0 / 7 | 0 | 1 | 854784 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 0.002 / 0.004 / 2.176 | 0.001 / 0.077 / 1.111 | 0.00 / 0.08 / 2.81 | 2.24 / 3.33 / 4.48 | 0 / 10 | 0 | 1 | 854784 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1280 | low | 0.009 / 2.043 / 3.429 | 0.005 / 2.389 / 3.586 | 0.01 / 3.90 / 6.48 | 3.35 / 8.54 / 10.88 | 3 / 7 | 0 | 1 | 183312 | 반복 수 미달 3/5 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 기본 | low | 0.009 / 1.976 / 3.976 | 0.004 / 2.313 / 3.468 | 0.01 / 3.73 / 5.98 | 3.79 / 9.02 / 11.50 | 3 / 7 | 0 | 1 | 480816 | 편차 초과 rss_peak_mib 11.3 % > 10 % |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.002 / 0.003 / 2.180 | 0.000 / 0.004 / 1.325 | 0.00 / 0.01 / 2.77 | 1.56 / 2.65 / 5.27 | 0 / 10 | 0 | 1 | 480816 | — |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | real_use | 기본 | low | 0.010 / 2.109 / 5.185 | 0.004 / 2.552 / 3.735 | 0.02 / 3.90 / 7.49 | 3.38 / 8.86 / 10.81 | 3 / 7 | 0 | 1 | 480816 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | low | 0.002 / 0.004 / 2.162 | 0.001 / 0.078 / 1.148 | 0.00 / 0.08 / 2.61 | 2.08 / 3.14 / 4.39 | 0 / 7 | 0 | 1 | 480816 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | medium | 0.002 / 0.003 / 2.083 | 0.001 / 0.064 / 0.999 | 0.00 / 0.07 / 2.44 | 2.20 / 2.96 / 4.28 | 0 / 8 | 0 | 1 | 854784 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.002 / 0.003 / 1.916 | 0.000 / 0.004 / 1.125 | 0.00 / 0.01 / 2.44 | 1.69 / 2.57 / 5.46 | 0 / 7 | 0 | 1 | 480816 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 0.001 / 0.003 / 2.123 | 0.000 / 0.003 / 0.933 | 0.00 / 0.01 / 2.26 | 1.77 / 2.38 / 3.55 | 0 / 10 | 0 | 1 | 854784 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.002 / 0.004 / 2.466 | 0.001 / 0.079 / 1.343 | 0.00 / 0.08 / 3.25 | 1.88 / 3.09 / 6.14 | 0 / 7 | 0 | 1 | 480816 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 0.002 / 0.004 / 2.199 | 0.001 / 0.078 / 1.136 | 0.00 / 0.08 / 2.80 | 2.24 / 3.26 / 4.29 | 0 / 10 | 0 | 1 | 854784 | — |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.002 / 0.003 / 2.452 | 0.000 / 0.004 / 1.341 | 0.00 / 0.01 / 3.09 | 1.57 / 2.61 / 5.50 | 0 / 7 | 0 | 1 | 480816 | — |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 0.002 / 0.003 / 1.882 | 0.001 / 0.004 / 1.145 | 0.00 / 0.01 / 2.47 | 1.89 / 2.84 / 3.89 | 0 / 7 | 0 | 1 | 854784 | — |

### PT-AB 퍼즐 3D 배치 A/B (BENCH-09 — Δ = (A p50 − B p50) / B p50, 설정별 실행 중앙값끼리; 판정 값 = 여유 측정, 재검토 문턱 +10 %)

| 구간 | 측정 | 창 | 품질 | A p50 ms (n) | B(Mock) p50 ms (n) | Δ p50 | A p95 | B p95 | Δ p95 | 같은 방향 | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 실행 중 | headroom | 기본 | low | 4.278 (5) | 4.371 (5) | -2.1 % | 6.787 | 6.738 | +0.7 % | 아니오 | — |
| 실행 중 | headroom | 기본 | medium | 4.537 (5) | 4.184 (5) | +8.4 % | 6.688 | 6.279 | +6.5 % | 예 | — |
| 실행 중 · 카드 닫힘 | headroom | 기본 | low | 3.653 (5) | 3.51 (5) | +4.1 % | 6.36 | 5.835 | +9.0 % | 예 | — |
| 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 3.748 (5) | 3.432 (5) | +9.2 % | 6.019 | 5.549 | +8.5 % | 예 | — |

### 실행별 10 ms 넘는 프레임 (frame_ms > 10 ms — 수 · % · 몰림 간격 = 이웃한 두 초과 프레임 사이 프레임 수 중앙값 / 최솟값; 기록용, 판정 아님)

| 실행 | 측정 | 창 | 품질 | 프레임 | 10 ms 넘는 프레임 수 | % | 몰림 간격 중앙값 / 최소 (프레임) |
|---|---|---|---|---|---|---|---|
| 20261220T225723Z-BENCH-01puzzleA_run-r1-real_use-fs-low | real_use | 기본 | low | 1068 | 968 | 90.64 | 1 / 1 |
| 20261220T225819Z-BENCH-01puzzleA_run_closed-r1-real_use-fs-low | real_use | 기본 | low | 1086 | 977 | 89.96 | 1 / 1 |
| 20261220T225915Z-BENCH-01puzzleA_run-r1-headroom-fs-low | headroom | 기본 | low | 6433 | 81 | 1.26 | 34 / 1 |
| 20261220T230010Z-BENCH-01puzzleA_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 7410 | 55 | 0.74 | 45 / 1 |
| 20261220T230106Z-BENCH-02hub_robo_factory-r1-real_use-fs-low | real_use | 기본 | low | 975 | 973 | 99.79 | 1 / 1 |
| 20261220T230204Z-BENCH-02hub_robo_factory-r1-headroom-fs-low | headroom | 기본 | low | 8417 | 16 | 0.19 | 1 / 1 |
| 20261220T230303Z-BENCH-03worldmap-r1-real_use-fs-low | real_use | 기본 | low | 1249 | 1190 | 95.28 | 1 / 1 |
| 20261220T230400Z-BENCH-03worldmap-r1-headroom-fs-low | headroom | 기본 | low | 13831 | 0 | 0.00 | — |
| 20261220T230457Z-BENCH-04menu-r1-real_use-fs-low | real_use | 기본 | low | 1343 | 1224 | 91.14 | 1 / 1 |
| 20261220T230553Z-BENCH-04menu-r1-headroom-fs-low | headroom | 기본 | low | 13374 | 1 | 0.01 | — |
| 20261220T230649Z-BENCH-01puzzleA_run-r1-headroom-fs-low-s1.0 | headroom | 기본 | low | 6439 | 79 | 1.23 | 35.5 / 1 |
| 20261220T230744Z-BENCH-02hub_robo_factory-r1-headroom-fs-low-s1.0 | headroom | 기본 | low | 11133 | 1 | 0.01 | — |
| 20261220T230843Z-BENCH-01puzzleA_run-r1-headroom-fs-low-s0.5 | headroom | 기본 | low | 6449 | 71 | 1.10 | 33.5 / 1 |
| 20261220T230939Z-BENCH-02hub_robo_factory-r1-headroom-fs-low-s0.5 | headroom | 기본 | low | 8841 | 2 | 0.02 | 1757 / 1757 |
| 20261220T231037Z-BENCH-01puzzleA_run-r1-headroom-fs-medium | headroom | 기본 | medium | 6270 | 53 | 0.85 | 39.5 / 1 |
| 20261220T231133Z-BENCH-02hub_robo_factory-r1-headroom-fs-medium | headroom | 기본 | medium | 8122 | 1 | 0.01 | — |
| 20261220T231232Z-BENCH-09puzzleA_run-r1-headroom-fs-low | headroom | 기본 | low | 6434 | 87 | 1.35 | 35 / 1 |
| 20261220T231327Z-BENCH-09puzzleA_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 7635 | 46 | 0.60 | 43 / 1 |
| 20261220T231423Z-BENCH-09puzzleB_run-r1-headroom-fs-low | headroom | 기본 | low | 6481 | 66 | 1.02 | 38 / 1 |
| 20261220T231519Z-BENCH-09puzzleB_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 7884 | 16 | 0.20 | 242 / 1 |
| 20261220T231615Z-BENCH-09puzzleA_run-r1-headroom-fs-medium | headroom | 기본 | medium | 6238 | 48 | 0.77 | 38 / 1 |
| 20261220T231711Z-BENCH-09puzzleA_run_closed-r1-headroom-fs-medium | headroom | 기본 | medium | 7388 | 26 | 0.35 | 152 / 1 |
| 20261220T231806Z-BENCH-09puzzleB_run-r1-headroom-fs-medium | headroom | 기본 | medium | 6749 | 19 | 0.28 | 217.5 / 1 |
| 20261220T231902Z-BENCH-09puzzleB_run_closed-r1-headroom-fs-medium | headroom | 기본 | medium | 8154 | 3 | 0.04 | 2683.5 / 926 |
| 20261220T232736Z-BENCH-01puzzleA_run-r1-real_use-1280-low | real_use | 1280 | low | 1056 | 967 | 91.57 | 1 / 1 |
| 20261220T232831Z-BENCH-02hub_robo_factory-r1-real_use-1280-low | real_use | 1280 | low | 964 | 963 | 99.90 | 1 / 1 |
| 20261220T232930Z-BENCH-01puzzleA_run-r2-real_use-fs-low | real_use | 기본 | low | 1056 | 969 | 91.76 | 1 / 1 |
| 20261220T233025Z-BENCH-01puzzleA_run_closed-r2-real_use-fs-low | real_use | 기본 | low | 1117 | 991 | 88.72 | 1 / 1 |
| 20261220T233121Z-BENCH-01puzzleA_run-r2-headroom-fs-low | headroom | 기본 | low | 6429 | 83 | 1.29 | 35.5 / 1 |
| 20261220T233217Z-BENCH-01puzzleA_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 7509 | 56 | 0.75 | 42 / 1 |
| 20261220T233313Z-BENCH-02hub_robo_factory-r2-real_use-fs-low | real_use | 기본 | low | 978 | 976 | 99.80 | 1 / 1 |
| 20261220T233412Z-BENCH-02hub_robo_factory-r2-headroom-fs-low | headroom | 기본 | low | 10787 | 0 | 0.00 | — |
| 20261220T233510Z-BENCH-03worldmap-r2-real_use-fs-low | real_use | 기본 | low | 1246 | 1186 | 95.18 | 1 / 1 |
| 20261220T233607Z-BENCH-03worldmap-r2-headroom-fs-low | headroom | 기본 | low | 13943 | 0 | 0.00 | — |
| 20261220T233704Z-BENCH-04menu-r2-real_use-fs-low | real_use | 기본 | low | 1347 | 1225 | 90.94 | 1 / 1 |
| 20261220T233800Z-BENCH-04menu-r2-headroom-fs-low | headroom | 기본 | low | 13406 | 0 | 0.00 | — |
| 20261220T233855Z-BENCH-01puzzleA_run-r2-headroom-fs-low-s1.0 | headroom | 기본 | low | 6351 | 80 | 1.26 | 32 / 1 |
| 20261220T233951Z-BENCH-02hub_robo_factory-r2-headroom-fs-low-s1.0 | headroom | 기본 | low | 11591 | 1 | 0.01 | — |
| 20261220T234050Z-BENCH-01puzzleA_run-r2-headroom-fs-low-s0.5 | headroom | 기본 | low | 6491 | 76 | 1.17 | 35 / 1 |
| 20261220T234146Z-BENCH-02hub_robo_factory-r2-headroom-fs-low-s0.5 | headroom | 기본 | low | 8728 | 6 | 0.07 | 4 / 1 |
| 20261220T234244Z-BENCH-01puzzleA_run-r2-headroom-fs-medium | headroom | 기본 | medium | 6207 | 55 | 0.89 | 35.5 / 1 |
| 20261220T234340Z-BENCH-02hub_robo_factory-r2-headroom-fs-medium | headroom | 기본 | medium | 8439 | 14 | 0.17 | 2 / 1 |
| 20261220T234439Z-BENCH-09puzzleA_run-r2-headroom-fs-low | headroom | 기본 | low | 6460 | 80 | 1.24 | 27 / 1 |
| 20261220T234534Z-BENCH-09puzzleA_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 7368 | 66 | 0.90 | 42 / 1 |
| 20261220T234630Z-BENCH-09puzzleB_run-r2-headroom-fs-low | headroom | 기본 | low | 6403 | 64 | 1.00 | 39 / 1 |
| 20261220T234726Z-BENCH-09puzzleB_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 7825 | 25 | 0.32 | 143 / 1 |
| 20261220T234822Z-BENCH-09puzzleA_run-r2-headroom-fs-medium | headroom | 기본 | medium | 6245 | 50 | 0.80 | 37 / 1 |
| 20261220T234918Z-BENCH-09puzzleA_run_closed-r2-headroom-fs-medium | headroom | 기본 | medium | 7395 | 26 | 0.35 | 222 / 1 |
| 20261220T235013Z-BENCH-09puzzleB_run-r2-headroom-fs-medium | headroom | 기본 | medium | 6885 | 18 | 0.26 | 229 / 1 |
| 20261220T235109Z-BENCH-09puzzleB_run_closed-r2-headroom-fs-medium | headroom | 기본 | medium | 8061 | 3 | 0.04 | 939 / 148 |
| 20261220T235942Z-BENCH-01puzzleA_run-r2-real_use-1280-low | real_use | 1280 | low | 1060 | 967 | 91.23 | 1 / 1 |
| 20261221T000038Z-BENCH-02hub_robo_factory-r2-real_use-1280-low | real_use | 1280 | low | 981 | 978 | 99.69 | 1 / 1 |
| 20261221T000136Z-BENCH-01puzzleA_run-r3-real_use-fs-low | real_use | 기본 | low | 1072 | 977 | 91.14 | 1 / 1 |
| 20261221T000232Z-BENCH-01puzzleA_run_closed-r3-real_use-fs-low | real_use | 기본 | low | 1097 | 970 | 88.42 | 1 / 1 |
| 20261221T000328Z-BENCH-01puzzleA_run-r3-headroom-fs-low | headroom | 기본 | low | 6390 | 77 | 1.21 | 29.5 / 1 |
| 20261221T000424Z-BENCH-01puzzleA_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 7435 | 65 | 0.87 | 39 / 1 |
| 20261221T000520Z-BENCH-02hub_robo_factory-r3-real_use-fs-low | real_use | 기본 | low | 964 | 962 | 99.79 | 1 / 1 |
| 20261221T000618Z-BENCH-02hub_robo_factory-r3-headroom-fs-low | headroom | 기본 | low | 8221 | 4 | 0.05 | 2 / 1 |
| 20261221T000716Z-BENCH-03worldmap-r3-real_use-fs-low | real_use | 기본 | low | 1236 | 1185 | 95.87 | 1 / 1 |
| 20261221T000813Z-BENCH-03worldmap-r3-headroom-fs-low | headroom | 기본 | low | 13846 | 2 | 0.01 | 1861 / 1861 |
| 20261221T000910Z-BENCH-04menu-r3-real_use-fs-low | real_use | 기본 | low | 1326 | 1221 | 92.08 | 1 / 1 |
| 20261221T001006Z-BENCH-04menu-r3-headroom-fs-low | headroom | 기본 | low | 13054 | 1 | 0.01 | — |
| 20261221T001102Z-BENCH-01puzzleA_run-r3-headroom-fs-low-s1.0 | headroom | 기본 | low | 6500 | 74 | 1.14 | 34 / 1 |
| 20261221T001158Z-BENCH-02hub_robo_factory-r3-headroom-fs-low-s1.0 | headroom | 기본 | low | 11727 | 0 | 0.00 | — |
| 20261221T001256Z-BENCH-01puzzleA_run-r3-headroom-fs-low-s0.5 | headroom | 기본 | low | 6460 | 68 | 1.05 | 35 / 1 |
| 20261221T001352Z-BENCH-02hub_robo_factory-r3-headroom-fs-low-s0.5 | headroom | 기본 | low | 8858 | 18 | 0.20 | 1 / 1 |
| 20261221T001451Z-BENCH-01puzzleA_run-r3-headroom-fs-medium | headroom | 기본 | medium | 6209 | 61 | 0.98 | 34.5 / 1 |
| 20261221T001546Z-BENCH-02hub_robo_factory-r3-headroom-fs-medium | headroom | 기본 | medium | 8236 | 0 | 0.00 | — |
| 20261221T001645Z-BENCH-09puzzleA_run-r3-headroom-fs-low | headroom | 기본 | low | 6435 | 75 | 1.17 | 34 / 1 |
| 20261221T001741Z-BENCH-09puzzleA_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 7493 | 59 | 0.79 | 42 / 1 |
| 20261221T001837Z-BENCH-09puzzleB_run-r3-headroom-fs-low | headroom | 기본 | low | 6349 | 67 | 1.06 | 37 / 1 |
| 20261221T001932Z-BENCH-09puzzleB_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 7738 | 31 | 0.40 | 245.5 / 1 |
| 20261221T002028Z-BENCH-09puzzleA_run-r3-headroom-fs-medium | headroom | 기본 | medium | 6420 | 42 | 0.65 | 38 / 1 |
| 20261221T002124Z-BENCH-09puzzleA_run_closed-r3-headroom-fs-medium | headroom | 기본 | medium | 7509 | 18 | 0.24 | 252 / 1 |
| 20261221T002220Z-BENCH-09puzzleB_run-r3-headroom-fs-medium | headroom | 기본 | medium | 6827 | 12 | 0.18 | 488 / 1 |
| 20261221T002315Z-BENCH-09puzzleB_run_closed-r3-headroom-fs-medium | headroom | 기본 | medium | 7951 | 5 | 0.06 | 645.5 / 146 |
| 20261221T003150Z-BENCH-01puzzleA_run-r3-real_use-1280-low | real_use | 1280 | low | 1058 | 969 | 91.59 | 1 / 1 |
| 20261221T003246Z-BENCH-02hub_robo_factory-r3-real_use-1280-low | real_use | 1280 | low | 963 | 960 | 99.69 | 1 / 1 |
| 20261221T003344Z-BENCH-01puzzleA_run-r4-real_use-fs-low | real_use | 기본 | low | 1066 | 973 | 91.28 | 1 / 1 |
| 20261221T003440Z-BENCH-01puzzleA_run_closed-r4-real_use-fs-low | real_use | 기본 | low | 1085 | 970 | 89.40 | 1 / 1 |
| 20261221T003536Z-BENCH-02hub_robo_factory-r4-real_use-fs-low | real_use | 기본 | low | 968 | 967 | 99.90 | 1 / 1 |
| 20261221T003634Z-BENCH-03worldmap-r4-real_use-fs-low | real_use | 기본 | low | 1247 | 1182 | 94.79 | 1 / 1 |
| 20261221T003731Z-BENCH-04menu-r4-real_use-fs-low | real_use | 기본 | low | 1325 | 1221 | 92.15 | 1 / 1 |
| 20261221T003827Z-BENCH-09puzzleA_run-r4-headroom-fs-low | headroom | 기본 | low | 6436 | 73 | 1.13 | 34.5 / 1 |
| 20261221T003923Z-BENCH-09puzzleA_run_closed-r4-headroom-fs-low | headroom | 기본 | low | 7331 | 65 | 0.89 | 39 / 1 |
| 20261221T004018Z-BENCH-09puzzleB_run-r4-headroom-fs-low | headroom | 기본 | low | 6423 | 70 | 1.09 | 37 / 1 |
| 20261221T004114Z-BENCH-09puzzleB_run_closed-r4-headroom-fs-low | headroom | 기본 | low | 7753 | 35 | 0.45 | 42.5 / 1 |
| 20261221T004210Z-BENCH-09puzzleA_run-r4-headroom-fs-medium | headroom | 기본 | medium | 6191 | 68 | 1.10 | 37 / 1 |
| 20261221T004306Z-BENCH-09puzzleA_run_closed-r4-headroom-fs-medium | headroom | 기본 | medium | 7491 | 23 | 0.31 | 145 / 1 |
| 20261221T004401Z-BENCH-09puzzleB_run-r4-headroom-fs-medium | headroom | 기본 | medium | 6717 | 19 | 0.28 | 174 / 1 |
| 20261221T004457Z-BENCH-09puzzleB_run_closed-r4-headroom-fs-medium | headroom | 기본 | medium | 8013 | 4 | 0.05 | 199 / 150 |
| 20261221T005039Z-BENCH-01puzzleA_run-r5-real_use-fs-low | real_use | 기본 | low | 1087 | 980 | 90.16 | 1 / 1 |
| 20261221T005135Z-BENCH-01puzzleA_run_closed-r5-real_use-fs-low | real_use | 기본 | low | 1089 | 980 | 89.99 | 1 / 1 |
| 20261221T005231Z-BENCH-02hub_robo_factory-r5-real_use-fs-low | real_use | 기본 | low | 963 | 961 | 99.79 | 1 / 1 |
| 20261221T005329Z-BENCH-03worldmap-r5-real_use-fs-low | real_use | 기본 | low | 1247 | 1186 | 95.11 | 1 / 1 |
| 20261221T005426Z-BENCH-04menu-r5-real_use-fs-low | real_use | 기본 | low | 1312 | 1215 | 92.61 | 1 / 1 |
| 20261221T005521Z-BENCH-09puzzleA_run-r5-headroom-fs-low | headroom | 기본 | low | 6444 | 70 | 1.09 | 35 / 1 |
| 20261221T005617Z-BENCH-09puzzleA_run_closed-r5-headroom-fs-low | headroom | 기본 | low | 7382 | 59 | 0.80 | 40 / 1 |
| 20261221T005713Z-BENCH-09puzzleB_run-r5-headroom-fs-low | headroom | 기본 | low | 6451 | 50 | 0.78 | 40 / 1 |
| 20261221T005809Z-BENCH-09puzzleB_run_closed-r5-headroom-fs-low | headroom | 기본 | low | 7908 | 16 | 0.20 | 326 / 1 |
| 20261221T005905Z-BENCH-09puzzleA_run-r5-headroom-fs-medium | headroom | 기본 | medium | 6214 | 54 | 0.87 | 34 / 1 |
| 20261221T010001Z-BENCH-09puzzleA_run_closed-r5-headroom-fs-medium | headroom | 기본 | medium | 7402 | 23 | 0.31 | 249 / 1 |
| 20261221T010056Z-BENCH-09puzzleB_run-r5-headroom-fs-medium | headroom | 기본 | medium | 6835 | 15 | 0.22 | 334 / 1 |
| 20261221T010152Z-BENCH-09puzzleB_run_closed-r5-headroom-fs-medium | headroom | 기본 | medium | 8050 | 3 | 0.04 | 78 / 5 |

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-01 | 퍼즐 최악 | 측정(실제 장면) | 8 · 28 |
| BENCH-02 | 허브 | 측정(실제 장면) | 6 · 20 |
| BENCH-03 | 월드맵 | 측정(실제 장면) | 2 · 8 |
| BENCH-04 | 메뉴 | 측정(실제 장면) | 2 · 8 |
| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | 측정(비교용 Mock(방식 B), 실제 장면) | 8 · 40 |

### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 이 세션의 계획(plan.json): `{"real_use": 5, "headroom": 3, "sweep": 3, "medium_headroom": 3, "pt_ab": 5, "worlds": 5, "cold": 5, "warm1": 5, "p6": 3, "small_window": 3}`
- 반복 수 미달: 2개 설정 — BENCH-01 퍼즐(실제) A 실행 중 real_use 1280 low 배율 0.75 n=3/5 · BENCH-02 허브(실제 월드 — robo_factory) real_use 1280 low 배율 0.75 n=3/5
- 편차 초과(fps_avg > 15 % · rss_peak_mib > 10 % — 모든 설정, 여유 측정 포함): 2개 설정 — BENCH-01 퍼즐(실제) A 실행 중 real_use low 배율 0.75 rss_peak_mib 11.3 % · BENCH-02 허브(실제 월드 — robo_factory) headroom low 배율 0.75 fps_avg 30.5 %
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 104개 중 통과 104 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux load_avg_1m_before ≤ 1.0): 실행 104개 중 통과 104 · **부하 통제 실패 0** · 기록 없음 0 · 기다린 실행 104 · 값 최소 3.00 · 중앙값 4.00 · 최대 9.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 26/26 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 0efcd3e dirty=false source=build_info.json pck=2a1d6a0e97eb
  - 세션 20261220T225723Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T225819Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T225915Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230010Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230106Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230204Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230303Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230400Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230457Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230553Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230649Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230744Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230843Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T230939Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231037Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231133Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231232Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231327Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231423Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231519Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231615Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231711Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231806Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231902Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T231958Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232050Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232155Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232254Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232346Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232415Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232444Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232600Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232736Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232831Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T232930Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233025Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233121Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233217Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233313Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233412Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233510Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233607Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233704Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233800Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233855Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T233951Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234050Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234146Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234244Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234340Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234439Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234534Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234630Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234726Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234822Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T234918Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235013Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235109Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235205Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235257Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235402Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235501Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235552Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235621Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235651Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235806Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261220T235942Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000038Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000136Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000232Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000328Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000424Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000520Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000618Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000716Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000813Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T000910Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001006Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001102Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001158Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001256Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001352Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001451Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001546Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001645Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001741Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001837Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T001932Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002028Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002124Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002220Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002315Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002411Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002504Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002608Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002708Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002759Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002828Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T002857Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003014Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003150Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003246Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003344Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003440Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003536Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003634Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003731Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003827Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T003923Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004018Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004114Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004210Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004306Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004401Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004457Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004553Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004645Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004750Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004849Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T004941Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005010Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005039Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005135Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005231Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005329Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005426Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005521Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005617Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005713Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005809Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T005905Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010001Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010056Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010152Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010248Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010340Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010445Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010544Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010635Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
  - 세션 20261221T010705Z build_info.json: 커밋 0efcd3e · dirty False · PCK SHA-256 2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 4개
  - BENCH-01 퍼즐(실제) A 실행 중 real_use 1280 low 배율 0.75 — 반복 수 미달 3/5
  - BENCH-01 퍼즐(실제) A 실행 중 real_use low 배율 0.75 — 편차 초과 rss_peak_mib 11.3 % > 10 %
  - BENCH-02 허브(실제 월드 — robo_factory) headroom low 배율 0.75 — 편차 초과 fps_avg 30.5 % > 15 %
  - BENCH-02 허브(실제 월드 — robo_factory) real_use 1280 low 배율 0.75 — 반복 수 미달 3/5
- 결과: {"COMPLETED": 104}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.3.3", "export_preset": "bench_macos", "git_commit": "0efcd3e", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "2a1d6a0e97eb1a7606613b80387b434929c095f17463f86d884de7c3b74f446c", "source": "build_info.json"}
