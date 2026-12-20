### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 1280 → 1280x720 | low | 34.3 (33.9–34.5, 3) | 29.3 / 33.3 / 34.9 | 26.4 (25.0–27.8, 3) | 0 | 87 | 9787 | 0.0 | 374.2 (374.1–376.6, 3) | 반복 수 미달 3/5; MC-2 부하 통제 실패 1/3 |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 → 2560x1440 | low | 32.4 (31.4–32.8, 5) | 31.3 / 34.3 / 34.8 | 27.8 (23.0–28.7, 5) | 0 | 87 | 9787 | 0.0 | 384.9 (384.0–385.3, 5) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 1280 → 1280x720 | low | 39.7 (39.1–39.9, 3) | 27.8 / 34.7 / 41.7 | 21.1 (19.5–26.7, 3) | 2 | 557 | 94023 | 0.0 | 521.4 (517.5–521.7, 3) | 반복 수 미달 3/5 |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 → 2560x1440 | low | 38.0 (35.9–42.9, 5) | 28.4 / 33.3 / 34.7 | 26.3 (20.2–27.3, 5) | 1 | 665 | 103841 | 0.0 | 510.0 (506.8–562.4, 5) | 편차 초과 fps_avg 18.3 % > 15 %; 편차 초과 rss_peak_mib 10.9 % > 10 % |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 → 2560x1440 | low | 38.9 (38.9–43.8, 5) | 27.8 / 31.3 / 33.6 | 26.7 (25.6–32.7, 5) | 1 | 546 | 98238 | 0.0 | 490.1 (489.7–491.3, 5) | — |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 → 2560x1440 | low | 39.0 (38.6–39.7, 5) | 27.8 / 27.8 / 28.7 | 32.5 (28.7–33.5, 5) | 0 | 89 | 10876 | 0.0 | 358.8 (358.2–358.9, 5) | — |
| BENCH-04 메뉴(실제) | 기본 → 2560x1440 | low | 41.3 (40.5–42.0, 5) | 27.8 / 27.8 / 28.8 | 32.2 (30.4–34.2, 5) | 0 | 29 | 2710 | 0.0 | 343.1 (343.0–343.7, 5) | — |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 1280 | low | 8.56 / 16.40 / 18.51 | 0.59 / 0.92 / 1.44 | 0.10 / 0.15 / 0.72 (0.102 / 0.151 / 0.725) | 0.66 / 0.78 / 3.77 | 미지원 | 12.8 (1.3) | 미측정(무효 1/3 실행 — MC-1·MC-2; MC-2 1/3 · MC-1 0/3 실패, 모름 0·0) |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 8.87 / 12.59 / 18.02 | 0.59 / 1.02 / 2.62 | 0.10 / 0.14 / 0.77 (0.103 / 0.142 / 0.769) | 0.78 / 0.89 / 2.59 | 미지원 | 12.8 (1.3) | 27.0 / 75.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 1280 | low | 11.70 / 27.46 / 40.39 | 0.04 / 0.08 / 0.09 | 0.01 / 1.20 / 4.66 (0.000 / 0.000 / 0.000) | 1.72 / 2.47 / 10.35 | 미지원 | 16.5 (1.6) | 19.0 / 29.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 9.86 / 25.29 / 36.33 | 0.03 / 0.07 / 0.08 | 0.01 / 1.16 / 3.88 (0.000 / 0.000 / 0.000) | 1.95 / 2.38 / 8.39 | 미지원 | 16.4 (1.6) | 22.0 / 44.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 9.28 / 17.52 / 34.05 | 0.03 / 0.05 / 0.05 | 0.01 / 1.15 / 2.76 (0.000 / 0.000 / 0.000) | 1.64 / 1.88 / 4.75 | 미지원 | 14.7 (1.5) | 20.0 / 41.0 (system) |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 | low | 4.61 / 16.40 / 16.72 | 0.02 / 0.03 / 0.04 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 0.80 / 0.99 / 3.22 | 미지원 | 6.5 (0.7) | 20.0 / 39.0 (system) |
| BENCH-04 메뉴(실제) | 기본 | low | 5.16 / 16.38 / 16.81 | 0.01 / 0.02 / 0.03 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 0.66 / 0.81 / 2.61 | 미지원 | 6.4 (0.6) | 20.0 / 37.0 (system) |

### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, — 요청 창, low)

| 구분 | n (계약) | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|
| 냉시작·온시작 | **미측정** — 이 세션에 냉/온 실행 없음 | — | — | — | — | — |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 1.0 | 262.4 (166.9–264.0, 3) | 3.78 / 7.04 / 7.95 | 7.81 / 11.04 / 15.17 | 0.28 / 0.44 / 2.62 | 0.00 / 0.07 / 0.73 (0.000 / 0.074 / 0.729) | 34.9 (3.5) | 미측정(무효 1/3 실행 — MC-1·MC-2; MC-2 1/3 · MC-1 0/3 실패, 모름 0·0) | 69 | 391.3 (294.5–393.2, 3) | 편차 초과 fps_avg 37.0 % > 15 %; 편차 초과 rss_peak_mib 25.2 % > 10 %; MC-2 부하 통제 실패 1/3 |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 0.75 | 227.2 (217.2–228.7, 3) | 4.45 / 7.39 / 8.42 | 8.41 / 13.32 / 27.07 | 0.72 / 0.93 / 7.00 | 0.00 / 0.08 / 0.65 (0.000 / 0.079 / 0.648) | 43.1 (4.3) | 78.0 / 81.0 (system) | 81 | 387.3 (386.5–387.7, 3) | — |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | low | 0.5 | 230.9 (218.6–246.1, 3) | 4.14 / 7.80 / 8.91 | 8.74 / 11.30 / 14.26 | 0.69 / 0.93 / 4.26 | 0.00 / 0.08 / 0.99 (0.000 / 0.082 / 0.990) | 42.7 (4.3) | 77.0 / 79.0 (system) | 81 | 386.8 (386.2–389.1, 3) | — |
| BENCH-02 허브(실제 월드 — robo_factory) | 기본 | medium | 1.0 | 201.5 (190.0–230.6, 3) | 5.04 / 8.07 / 9.04 | 9.52 / 13.02 / 13.98 | 0.53 / 0.75 / 4.34 | 0.00 / 0.08 / 0.98 (0.000 / 0.084 / 0.981) | 36.5 (3.7) | 81.0 / 84.0 (system) | 138 | 393.4 (392.3–394.3, 3) | 편차 초과 fps_avg 20.1 % > 15 % |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 1.0 | 195.1 (101.1–196.0, 3) | 4.72 / 7.33 / 8.89 | 9.64 / 14.73 / 36.43 | 1.78 / 2.07 / 7.77 | 0.00 / 0.08 / 2.85 (0.000 / 0.000 / 0.000) | 56.4 (5.6) | 미측정(무효 1/3 실행 — MC-1·MC-2; MC-2 1/3 · MC-1 0/3 실패, 모름 0·0) | 665 | 508.9 (379.1–511.1, 3) | 편차 초과 fps_avg 48.6 % > 15 %; 편차 초과 rss_peak_mib 25.9 % > 10 %; MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 0.75 | 187.5 (184.1–195.1, 3) | 4.86 / 7.56 / 9.14 | 9.48 / 12.79 / 37.62 | 1.82 / 2.19 / 7.25 | 0.00 / 0.08 / 2.00 (0.000 / 0.000 / 0.000) | 55.4 (5.5) | 미측정(무효 1/3 실행 — MC-1·MC-2; MC-2 1/3 · MC-1 0/3 실패, 모름 0·0) | 665 | 508.9 (507.5–511.8, 3) | MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | low | 0.5 | 193.9 (170.1–195.6, 3) | 4.73 / 7.31 / 8.95 | 9.49 / 13.67 / 34.31 | 1.76 / 2.06 / 7.43 | 0.00 / 0.08 / 2.07 (0.000 / 0.000 / 0.000) | 55.5 (5.5) | 65.0 / 68.0 (system) | 665 | 510.9 (509.4–512.2, 3) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 기본 | medium | 1.0 | 171.3 (170.3–178.6, 3) | 5.22 / 8.38 / 10.26 | 10.72 / 14.12 / 36.22 | 2.35 / 2.77 / 10.45 | 0.00 / 0.09 / 2.71 (0.000 / 0.000 / 0.000) | 61.3 (6.1) | 미측정(무효 1/3 실행 — MC-1·MC-2; MC-2 1/3 · MC-1 0/3 실패, 모름 0·0) | 893 | 510.7 (510.0–511.9, 3) | MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 219.4 (206.6–224.0, 3) | 4.01 / 7.01 / 8.54 | 9.31 / 14.88 / 34.21 | 1.49 / 1.77 / 6.56 | 0.00 / 0.07 / 2.33 (0.000 / 0.000 / 0.000) | 53.6 (5.4) | 67.0 / 70.0 (system) | 546 | 492.3 (492.2–492.5, 3) | — |
| BENCH-03 월드맵(실제 — 섬 8개) | 기본 | low | 0.75 | 349.7 (342.5–355.4, 3) | 2.32 / 5.53 / 6.29 | 6.80 / 10.07 / 11.17 | 0.80 / 1.01 / 5.15 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 45.0 (4.5) | 82.0 / 83.0 (system) | 89 | 360.9 (359.9–361.1, 3) | — |
| BENCH-04 메뉴(실제) | 기본 | low | 0.75 | 377.1 (344.4–383.5, 3) | 2.13 / 5.47 / 6.52 | 6.81 / 10.47 / 10.93 | 0.63 / 0.81 / 7.06 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 40.9 (4.1) | 83.5 / 86.0 (system) | 29 | 345.5 (345.5–345.8, 3) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 기본 | low | 0.75 | 177.5 (169.7–207.7, 5) | 5.09 / 7.82 / 9.61 | 10.49 / 15.91 / 35.44 | 2.39 / 2.74 / 10.03 | 0.00 / 0.08 / 2.65 (0.000 / 0.000 / 0.000) | 63.1 (6.3) | 73.0 / 74.0 (system) | 664 | 511.4 (508.8–512.3, 5) | 편차 초과 fps_avg 21.4 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 기본 | medium | 1.0 | 181.3 (175.2–208.6, 5) | 4.87 / 7.90 / 9.45 | 10.53 / 17.16 / 38.14 | 2.43 / 2.82 / 9.83 | 0.00 / 0.08 / 2.45 (0.000 / 0.000 / 0.000) | 65.2 (6.5) | 74.0 / 76.0 (system) | 891 | 511.4 (509.1–513.7, 5) | 편차 초과 fps_avg 18.4 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 204.9 (188.5–254.6, 5) | 4.19 / 7.69 / 9.16 | 9.79 / 13.51 / 35.59 | 2.07 / 2.41 / 8.69 | 0.00 / 0.07 / 2.62 (0.000 / 0.000 / 0.000) | 64.5 (6.5) | 73.0 / 76.0 (system) | 544 | 493.1 (491.9–494.7, 5) | 편차 초과 fps_avg 32.3 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | 기본 | medium | 1.0 | 203.2 (197.5–210.8, 5) | 4.20 / 7.83 / 9.01 | 10.31 / 13.78 / 36.52 | 2.10 / 2.47 / 9.47 | 0.00 / 0.08 / 2.33 (0.000 / 0.000 / 0.000) | 64.0 (6.4) | 74.5 / 77.0 (system) | 775 | 493.2 (493.0–494.3, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 기본 | low | 0.75 | 188.7 (183.2–218.2, 5) | 4.79 / 7.63 / 9.21 | 9.71 / 16.20 / 35.31 | 1.79 / 2.13 / 8.01 | 0.00 / 0.08 / 2.33 (0.000 / 0.000 / 0.000) | 54.5 (5.5) | 미측정(무효 1/5 실행 — MC-1·MC-2; MC-2 1/5 · MC-1 0/5 실패, 모름 0·0) | 665 | 510.1 (507.2–512.2, 5) | 편차 초과 fps_avg 18.6 % > 15 %; MC-2 부하 통제 실패 1/5 |
| BENCH-09 퍼즐(실제) A 실행 중 | 기본 | medium | 1.0 | 173.8 (170.7–203.4, 5) | 5.23 / 8.00 / 9.87 | 10.67 / 14.68 / 34.93 | 2.32 / 2.67 / 9.10 | 0.00 / 0.09 / 2.87 (0.000 / 0.000 / 0.000) | 60.9 (6.1) | 72.0 / 74.0 (system) | 893 | 512.0 (509.4–513.9, 5) | 편차 초과 fps_avg 18.8 % > 15 % |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | low | 0.75 | 221.2 (212.2–259.2, 5) | 4.02 / 6.92 / 8.40 | 9.23 / 13.24 / 33.92 | 1.50 / 1.78 / 7.21 | 0.00 / 0.07 / 2.30 (0.000 / 0.000 / 0.000) | 54.1 (5.4) | 67.0 / 70.0 (system) | 546 | 491.8 (489.7–493.5, 5) | 편차 초과 fps_avg 21.3 % > 15 % |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | 기본 | medium | 1.0 | 201.5 (194.7–240.4, 5) | 4.33 / 7.57 / 8.88 | 9.64 / 16.08 / 34.72 | 1.99 / 2.30 / 8.32 | 0.00 / 0.08 / 2.06 (0.000 / 0.000 / 0.000) | 61.3 (6.1) | 72.0 / 74.0 (system) | 777 | 494.4 (493.9–496.2, 5) | 편차 초과 fps_avg 22.7 % > 15 % |

### 메모리 — RSS · footprint 최대 (바깥 표본, MiB; 값 = 실행별 최대의 중앙값 (최소–최대, n) — PERFORMANCE_PLAN v0.6.1 footprint_mib)

| 장면 | 측정 | 창 | 품질 | render_scale | RSS 최대 MiB | footprint 최대 MiB | footprint 표본 있는 실행 |
|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제 월드 — robo_factory) | real_use | 1280 | low | 0.75 | 374.2 (374.1–376.6, 3) | 380.1 (380.0–381.6, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | real_use | 기본 | low | 0.75 | 384.9 (384.0–385.3, 5) | 512.3 (504.0–515.7, 5) | 5 / 5 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1280 | low | 0.75 | 521.4 (517.5–521.7, 3) | 502.0 (501.2–504.7, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 기본 | low | 0.75 | 510.0 (506.8–562.4, 5) | 608.2 (591.5–647.4, 5) | 5 / 5 |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | real_use | 기본 | low | 0.75 | 490.1 (489.7–491.3, 5) | 588.4 (584.5–600.1, 5) | 5 / 5 |
| BENCH-03 월드맵(실제 — 섬 8개) | real_use | 기본 | low | 0.75 | 358.8 (358.2–358.9, 5) | 487.0 (486.8–490.9, 5) | 5 / 5 |
| BENCH-04 메뉴(실제) | real_use | 기본 | low | 0.75 | 343.1 (343.0–343.7, 5) | 471.9 (471.7–473.6, 5) | 5 / 5 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 1.0 | 391.3 (294.5–393.2, 3) | 512.3 (504.9–531.8, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 0.75 | 387.3 (386.5–387.7, 3) | 518.1 (517.5–518.3, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | low | 0.5 | 386.8 (386.2–389.1, 3) | 511.7 (505.9–514.0, 3) | 3 / 3 |
| BENCH-02 허브(실제 월드 — robo_factory) | headroom | 기본 | medium | 1.0 | 393.4 (392.3–394.3, 3) | 565.9 (564.9–567.8, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 1.0 | 508.9 (379.1–511.1, 3) | 587.7 (585.9–592.0, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.75 | 508.9 (507.5–511.8, 3) | 612.0 (610.4–612.4, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.5 | 510.9 (509.4–512.2, 3) | 597.6 (577.2–598.1, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 1.0 | 510.7 (510.0–511.9, 3) | 706.0 (705.5–707.4, 3) | 3 / 3 |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 492.3 (492.2–492.5, 3) | 597.5 (597.0–601.8, 3) | 3 / 3 |
| BENCH-03 월드맵(실제 — 섬 8개) | headroom | 기본 | low | 0.75 | 360.9 (359.9–361.1, 3) | 493.6 (491.9–495.5, 3) | 3 / 3 |
| BENCH-04 메뉴(실제) | headroom | 기본 | low | 0.75 | 345.5 (345.5–345.8, 3) | 479.5 (474.0–480.5, 3) | 3 / 3 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | low | 0.75 | 511.4 (508.8–512.3, 5) | 650.1 (644.8–655.6, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | medium | 1.0 | 511.4 (509.1–513.7, 5) | 707.6 (704.8–710.3, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 493.1 (491.9–494.7, 5) | 633.6 (631.4–635.6, 5) | 5 / 5 |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 1.0 | 493.2 (493.0–494.3, 5) | 697.4 (693.9–700.3, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.75 | 510.1 (507.2–512.2, 5) | 611.3 (609.2–612.1, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 1.0 | 512.0 (509.4–513.9, 5) | 705.6 (699.6–706.0, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.75 | 491.8 (489.7–493.5, 5) | 597.8 (596.1–599.5, 5) | 5 / 5 |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 1.0 | 494.4 (493.9–496.2, 5) | 692.2 (691.7–695.3, 5) | 5 / 5 |

gpu_bound_sweep: {"0.5": 4.137, "0.75": 4.453, "1.0": 3.776, "window": null, "reduction_1_to_0.5_pct": -9.6, "reduction_1_to_0.75_pct": -17.9, "scene": "hub:robo_factory"}
gpu_bound_sweep[hub:robo_factory]: {"0.5": 4.137, "0.75": 4.453, "1.0": 3.776, "window": null, "reduction_1_to_0.5_pct": -9.6, "reduction_1_to_0.75_pct": -17.9}
gpu_bound_sweep[puzzle:A:run]: {"0.5": 4.73, "0.75": 4.786, "1.0": 4.725, "window": null, "reduction_1_to_0.5_pct": -0.1, "reduction_1_to_0.75_pct": -1.3}

### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)

| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.003 / 0.005 / 1.547 | 0.002 / 0.076 / 1.223 | 0.00 / 0.08 / 2.07 | 1.76 / 2.06 / 7.43 | 0 / 7 | 0 | 1 | 379680 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.003 / 0.006 / 1.721 | 0.001 / 0.079 / 1.013 | 0.00 / 0.08 / 2.00 | 1.82 / 2.19 / 7.25 | 0 / 7 | 0 | 1 | 854784 | MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.003 / 0.005 / 2.320 | 0.001 / 0.077 / 1.593 | 0.00 / 0.08 / 2.85 | 1.78 / 2.07 / 7.77 | 0 / 8 | 0 | 1 | 999530 | 편차 초과 fps_avg 48.6 % > 15 %; 편차 초과 rss_peak_mib 25.9 % > 10 %; MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 0.003 / 0.006 / 1.631 | 0.002 / 0.083 / 1.177 | 0.00 / 0.09 / 2.71 | 2.35 / 2.77 / 10.45 | 0 / 7 | 0 | 1 | 1520064 | MC-2 부하 통제 실패 1/3 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1280 | low | 0.004 / 0.689 / 2.311 | 0.003 / 0.801 / 3.228 | 0.01 / 1.20 / 4.66 | 1.72 / 2.47 / 10.35 | 3 / 10 | 0 | 1 | 183312 | 반복 수 미달 3/5 |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 기본 | low | 0.004 / 0.682 / 3.275 | 0.003 / 0.718 / 1.313 | 0.01 / 1.16 / 3.88 | 1.95 / 2.38 / 8.39 | 3 / 7 | 0 | 1 | 854784 | 편차 초과 fps_avg 18.3 % > 15 %; 편차 초과 rss_peak_mib 10.9 % > 10 % |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.003 / 0.005 / 1.781 | 0.001 / 0.072 / 1.181 | 0.00 / 0.07 / 2.33 | 1.49 / 1.77 / 6.56 | 0 / 8 | 0 | 1 | 854784 | — |
| BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘 | real_use | 기본 | low | 0.004 / 0.681 / 1.778 | 0.003 / 0.708 / 1.764 | 0.01 / 1.15 / 2.76 | 1.64 / 1.88 / 4.75 | 3 / 7 | 0 | 1 | 854784 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | low | 0.003 / 0.005 / 2.156 | 0.002 / 0.079 / 1.406 | 0.00 / 0.08 / 2.65 | 2.39 / 2.74 / 10.03 | 0 / 8 | 0 | 1 | 854784 | 편차 초과 fps_avg 21.4 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 기본 | medium | 0.003 / 0.005 / 2.210 | 0.002 / 0.075 / 1.237 | 0.00 / 0.08 / 2.45 | 2.43 / 2.82 / 9.83 | 0 / 8 | 0 | 1 | 1520064 | 편차 초과 fps_avg 18.4 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.003 / 0.005 / 2.192 | 0.001 / 0.073 / 1.460 | 0.00 / 0.07 / 2.62 | 2.07 / 2.41 / 8.69 | 0 / 9 | 0 | 1 | 854784 | 편차 초과 fps_avg 32.3 % > 15 % |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 0.003 / 0.004 / 1.929 | 0.001 / 0.074 / 1.116 | 0.00 / 0.08 / 2.33 | 2.10 / 2.47 / 9.47 | 0 / 9 | 0 | 1 | 1520064 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | low | 0.003 / 0.005 / 2.186 | 0.002 / 0.076 / 1.122 | 0.00 / 0.08 / 2.33 | 1.79 / 2.13 / 8.01 | 0 / 8 | 0 | 1 | 854784 | 편차 초과 fps_avg 18.6 % > 15 %; MC-2 부하 통제 실패 1/5 |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 기본 | medium | 0.003 / 0.005 / 2.258 | 0.002 / 0.086 / 1.242 | 0.00 / 0.09 / 2.87 | 2.32 / 2.67 / 9.10 | 0 / 7 | 0 | 1 | 1520064 | 편차 초과 fps_avg 18.8 % > 15 % |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | low | 0.003 / 0.004 / 2.150 | 0.001 / 0.070 / 1.117 | 0.00 / 0.07 / 2.30 | 1.50 / 1.78 / 7.21 | 0 / 9 | 0 | 1 | 854784 | 편차 초과 fps_avg 21.3 % > 15 % |
| BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 0.003 / 0.005 / 1.760 | 0.001 / 0.075 / 1.067 | 0.00 / 0.08 / 2.06 | 1.99 / 2.30 / 8.32 | 0 / 7 | 0 | 1 | 1520064 | 편차 초과 fps_avg 22.7 % > 15 % |

### PT-AB 퍼즐 3D 배치 A/B (BENCH-09 — Δ = (A p50 − B p50) / B p50, 설정별 실행 중앙값끼리; 판정 값 = 여유 측정, 재검토 문턱 +10 %)

| 구간 | 측정 | 창 | 품질 | A p50 ms (n) | B(Mock) p50 ms (n) | Δ p50 | A p95 | B p95 | Δ p95 | 같은 방향 | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 실행 중 | headroom | 기본 | low | 4.786 (5) | 5.093 (5) | -6.0 % | 7.633 | 7.816 | -2.3 % | 예 | A: 편차 초과 fps_avg 18.6 % > 15 %; A: MC-2 부하 통제 실패 1/5; B: 편차 초과 fps_avg 21.4 % > 15 % |
| 실행 중 | headroom | 기본 | medium | 5.229 (5) | 4.868 (5) | +7.4 % | 8.0 | 7.897 | +1.3 % | 예 | A: 편차 초과 fps_avg 18.8 % > 15 %; B: 편차 초과 fps_avg 18.4 % > 15 % |
| 실행 중 · 카드 닫힘 | headroom | 기본 | low | 4.023 (5) | 4.191 (5) | -4.0 % | 6.923 | 7.69 | -10.0 % | 예 | A: 편차 초과 fps_avg 21.3 % > 15 %; B: 편차 초과 fps_avg 32.3 % > 15 % |
| 실행 중 · 카드 닫힘 | headroom | 기본 | medium | 4.327 (5) | 4.199 (5) | +3.0 % | 7.572 | 7.825 | -3.2 % | 아니오 | A: 편차 초과 fps_avg 22.7 % > 15 % |

### 실행별 10 ms 넘는 프레임 (frame_ms > 10 ms — 수 · % · 몰림 간격 = 이웃한 두 초과 프레임 사이 프레임 수 중앙값 / 최솟값; 기록용, 판정 아님)

| 실행 | 측정 | 창 | 품질 | 프레임 | 10 ms 넘는 프레임 수 | % | 몰림 간격 중앙값 / 최소 (프레임) |
|---|---|---|---|---|---|---|---|
| 20261220T005222Z-BENCH-01puzzleA_run-r1-real_use-fs-low | real_use | 기본 | low | 1287 | 1181 | 91.76 | 1 / 1 |
| 20261220T005338Z-BENCH-01puzzleA_run_closed-r1-real_use-fs-low | real_use | 기본 | low | 1314 | 1203 | 91.55 | 1 / 1 |
| 20261220T005555Z-BENCH-01puzzleA_run-r1-headroom-fs-low | headroom | 기본 | low | 5854 | 13 | 0.22 | 276 / 2 |
| 20261220T005700Z-BENCH-01puzzleA_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 6720 | 9 | 0.13 | 484.5 / 137 |
| 20261220T005756Z-BENCH-02hub_robo_factory-r1-real_use-fs-low | real_use | 기본 | low | 941 | 939 | 99.79 | 1 / 1 |
| 20261220T005854Z-BENCH-02hub_robo_factory-r1-headroom-fs-low | headroom | 기본 | low | 6517 | 15 | 0.23 | 66.5 / 1 |
| 20261220T005952Z-BENCH-03worldmap-r1-real_use-fs-low | real_use | 기본 | low | 1159 | 1094 | 94.39 | 1 / 1 |
| 20261220T010119Z-BENCH-03worldmap-r1-headroom-fs-low | headroom | 기본 | low | 10492 | 3 | 0.03 | 2082 / 2061 |
| 20261220T010216Z-BENCH-04menu-r1-real_use-fs-low | real_use | 기본 | low | 1260 | 1132 | 89.84 | 1 / 1 |
| 20261220T010311Z-BENCH-04menu-r1-headroom-fs-low | headroom | 기본 | low | 11505 | 2 | 0.02 | 4545 / 4545 |
| 20261220T010417Z-BENCH-01puzzleA_run-r1-headroom-fs-low-s1.0 | headroom | 기본 | low | 5853 | 13 | 0.22 | 286.5 / 45 |
| 20261220T010522Z-BENCH-02hub_robo_factory-r1-headroom-fs-low-s1.0 | headroom | 기본 | low | 7872 | 5 | 0.06 | 783 / 1 |
| 20261220T010641Z-BENCH-01puzzleA_run-r1-headroom-fs-low-s0.5 | headroom | 기본 | low | 5870 | 13 | 0.22 | 169.5 / 1 |
| 20261220T010736Z-BENCH-02hub_robo_factory-r1-headroom-fs-low-s0.5 | headroom | 기본 | low | 6560 | 15 | 0.23 | 88 / 1 |
| 20261220T010835Z-BENCH-01puzzleA_run-r1-headroom-fs-medium | headroom | 기본 | medium | 5140 | 71 | 1.38 | 38 / 1 |
| 20261220T010930Z-BENCH-02hub_robo_factory-r1-headroom-fs-medium | headroom | 기본 | medium | 5701 | 22 | 0.39 | 124 / 19 |
| 20261220T011029Z-BENCH-09puzzleA_run-r1-headroom-fs-low | headroom | 기본 | low | 5661 | 29 | 0.51 | 83 / 1 |
| 20261220T011124Z-BENCH-09puzzleA_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 7004 | 5 | 0.07 | 1286.5 / 143 |
| 20261220T011230Z-BENCH-09puzzleB_run-r1-headroom-fs-low | headroom | 기본 | low | 5779 | 26 | 0.45 | 122 / 1 |
| 20261220T011326Z-BENCH-09puzzleB_run_closed-r1-headroom-fs-low | headroom | 기본 | low | 6147 | 23 | 0.37 | 125 / 1 |
| 20261220T011722Z-BENCH-09puzzleA_run-r1-headroom-fs-medium | headroom | 기본 | medium | 5213 | 36 | 0.69 | 86 / 1 |
| 20261220T012018Z-BENCH-09puzzleA_run_closed-r1-headroom-fs-medium | headroom | 기본 | medium | 6089 | 15 | 0.25 | 174.5 / 1 |
| 20261220T012154Z-BENCH-09puzzleB_run-r1-headroom-fs-medium | headroom | 기본 | medium | 5272 | 49 | 0.93 | 74 / 1 |
| 20261220T012320Z-BENCH-09puzzleB_run_closed-r1-headroom-fs-medium | headroom | 기본 | medium | 6098 | 29 | 0.48 | 196.5 / 1 |
| 20261220T013517Z-BENCH-01puzzleA_run-r1-real_use-1280-low | real_use | 1280 | low | 1191 | 1055 | 88.58 | 1 / 1 |
| 20261220T013633Z-BENCH-02hub_robo_factory-r1-real_use-1280-low | real_use | 1280 | low | 1019 | 1018 | 99.90 | 1 / 1 |
| 20261220T013731Z-BENCH-01puzzleA_run-r2-real_use-fs-low | real_use | 기본 | low | 1078 | 972 | 90.17 | 1 / 1 |
| 20261220T013827Z-BENCH-01puzzleA_run_closed-r2-real_use-fs-low | real_use | 기본 | low | 1167 | 1060 | 90.83 | 1 / 1 |
| 20261220T013923Z-BENCH-01puzzleA_run-r2-headroom-fs-low | headroom | 기본 | low | 5626 | 22 | 0.39 | 114 / 1 |
| 20261220T014029Z-BENCH-01puzzleA_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 6583 | 11 | 0.17 | 109.5 / 19 |
| 20261220T014134Z-BENCH-02hub_robo_factory-r2-real_use-fs-low | real_use | 기본 | low | 971 | 969 | 99.79 | 1 / 1 |
| 20261220T014302Z-BENCH-02hub_robo_factory-r2-headroom-fs-low | headroom | 기본 | low | 6862 | 7 | 0.10 | 203 / 1 |
| 20261220T014401Z-BENCH-03worldmap-r2-real_use-fs-low | real_use | 기본 | low | 1171 | 1099 | 93.85 | 1 / 1 |
| 20261220T014458Z-BENCH-03worldmap-r2-headroom-fs-low | headroom | 기본 | low | 10276 | 9 | 0.09 | 43 / 5 |
| 20261220T014554Z-BENCH-04menu-r2-real_use-fs-low | real_use | 기본 | low | 1256 | 1129 | 89.89 | 1 / 1 |
| 20261220T014650Z-BENCH-04menu-r2-headroom-fs-low | headroom | 기본 | low | 11312 | 11 | 0.10 | 54 / 2 |
| 20261220T014746Z-BENCH-01puzzleA_run-r2-headroom-fs-low-s1.0 | headroom | 기본 | low | 5880 | 13 | 0.22 | 173.5 / 1 |
| 20261220T014841Z-BENCH-02hub_robo_factory-r2-headroom-fs-low-s1.0 | headroom | 기본 | low | 7920 | 0 | 0.00 | — |
| 20261220T014939Z-BENCH-01puzzleA_run-r2-headroom-fs-low-s0.5 | headroom | 기본 | low | 5818 | 14 | 0.24 | 165 / 20 |
| 20261220T015035Z-BENCH-02hub_robo_factory-r2-headroom-fs-low-s0.5 | headroom | 기본 | low | 7383 | 9 | 0.12 | 287 / 1 |
| 20261220T015203Z-BENCH-01puzzleA_run-r2-headroom-fs-medium | headroom | 기본 | medium | 5359 | 22 | 0.41 | 118 / 1 |
| 20261220T015259Z-BENCH-02hub_robo_factory-r2-headroom-fs-medium | headroom | 기본 | medium | 6918 | 13 | 0.19 | 167 / 1 |
| 20261220T015358Z-BENCH-09puzzleA_run-r2-headroom-fs-low | headroom | 기본 | low | 6547 | 14 | 0.21 | 131 / 1 |
| 20261220T015453Z-BENCH-09puzzleA_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 7778 | 6 | 0.08 | 608 / 388 |
| 20261220T015548Z-BENCH-09puzzleB_run-r2-headroom-fs-low | headroom | 기본 | low | 6231 | 7 | 0.11 | 682.5 / 128 |
| 20261220T015644Z-BENCH-09puzzleB_run_closed-r2-headroom-fs-low | headroom | 기본 | low | 7639 | 13 | 0.17 | 508.5 / 1 |
| 20261220T015739Z-BENCH-09puzzleA_run-r2-headroom-fs-medium | headroom | 기본 | medium | 6103 | 17 | 0.28 | 217.5 / 1 |
| 20261220T015835Z-BENCH-09puzzleA_run_closed-r2-headroom-fs-medium | headroom | 기본 | medium | 7212 | 13 | 0.18 | 238 / 20 |
| 20261220T015930Z-BENCH-09puzzleB_run-r2-headroom-fs-medium | headroom | 기본 | medium | 6258 | 14 | 0.22 | 172 / 21 |
| 20261220T020026Z-BENCH-09puzzleB_run_closed-r2-headroom-fs-medium | headroom | 기본 | medium | 5924 | 27 | 0.46 | 130.5 / 1 |
| 20261220T021453Z-BENCH-01puzzleA_run-r2-real_use-1280-low | real_use | 1280 | low | 1197 | 1072 | 89.56 | 1 / 1 |
| 20261220T021608Z-BENCH-02hub_robo_factory-r2-real_use-1280-low | real_use | 1280 | low | 1035 | 1032 | 99.71 | 1 / 1 |
| 20261220T022158Z-BENCH-01puzzleA_run-r3-real_use-fs-low | real_use | 기본 | low | 1135 | 1029 | 90.66 | 1 / 1 |
| 20261220T022515Z-BENCH-01puzzleA_run_closed-r3-real_use-fs-low | real_use | 기본 | low | 1168 | 1060 | 90.75 | 1 / 1 |
| 20261220T022621Z-BENCH-01puzzleA_run-r3-headroom-fs-low | headroom | 기본 | low | 5524 | 39 | 0.71 | 78 / 1 |
| 20261220T023208Z-BENCH-01puzzleA_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 6198 | 64 | 1.03 | 13 / 1 |
| 20261220T023414Z-BENCH-02hub_robo_factory-r3-real_use-fs-low | real_use | 기본 | low | 973 | 971 | 99.79 | 1 / 1 |
| 20261220T023722Z-BENCH-02hub_robo_factory-r3-headroom-fs-low | headroom | 기본 | low | 6815 | 13 | 0.19 | 151 / 1 |
| 20261220T023821Z-BENCH-03worldmap-r3-real_use-fs-low | real_use | 기본 | low | 1167 | 1098 | 94.09 | 1 / 1 |
| 20261220T023928Z-BENCH-03worldmap-r3-headroom-fs-low | headroom | 기본 | low | 10665 | 3 | 0.03 | 1778 / 1237 |
| 20261220T024025Z-BENCH-04menu-r3-real_use-fs-low | real_use | 기본 | low | 1217 | 1112 | 91.37 | 1 / 1 |
| 20261220T024131Z-BENCH-04menu-r3-headroom-fs-low | headroom | 기본 | low | 10333 | 1 | 0.01 | — |
| 20261220T024347Z-BENCH-01puzzleA_run-r3-headroom-fs-low-s1.0 | headroom | 기본 | low | 3035 | 971 | 31.99 | 1 / 1 |
| 20261220T024939Z-BENCH-02hub_robo_factory-r3-headroom-fs-low-s1.0 | headroom | 기본 | low | 5006 | 597 | 11.93 | 1 / 1 |
| 20261220T025536Z-BENCH-01puzzleA_run-r3-headroom-fs-low-s0.5 | headroom | 기본 | low | 5103 | 115 | 2.25 | 14.5 / 1 |
| 20261220T030123Z-BENCH-02hub_robo_factory-r3-headroom-fs-low-s0.5 | headroom | 기본 | low | 6927 | 16 | 0.23 | 212 / 2 |
| 20261220T030533Z-BENCH-01puzzleA_run-r3-headroom-fs-medium | headroom | 기본 | medium | 5108 | 60 | 1.17 | 37 / 1 |
| 20261220T031121Z-BENCH-02hub_robo_factory-r3-headroom-fs-medium | headroom | 기본 | medium | 6044 | 14 | 0.23 | 253 / 109 |
| 20261220T031631Z-BENCH-09puzzleA_run-r3-headroom-fs-low | headroom | 기본 | low | 5495 | 29 | 0.53 | 109 / 12 |
| 20261220T032218Z-BENCH-09puzzleA_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 6365 | 22 | 0.35 | 145 / 1 |
| 20261220T032323Z-BENCH-09puzzleB_run-r3-headroom-fs-low | headroom | 기본 | low | 5090 | 95 | 1.87 | 34.5 / 1 |
| 20261220T032429Z-BENCH-09puzzleB_run_closed-r3-headroom-fs-low | headroom | 기본 | low | 5654 | 40 | 0.71 | 90 / 19 |
| 20261220T032555Z-BENCH-09puzzleA_run-r3-headroom-fs-medium | headroom | 기본 | medium | 5121 | 51 | 1.00 | 77.5 / 1 |
| 20261220T032931Z-BENCH-09puzzleA_run_closed-r3-headroom-fs-medium | headroom | 기본 | medium | 5938 | 25 | 0.42 | 120 / 33 |
| 20261220T033057Z-BENCH-09puzzleB_run-r3-headroom-fs-medium | headroom | 기본 | medium | 5256 | 53 | 1.01 | 79.5 / 1 |
| 20261220T033153Z-BENCH-09puzzleB_run_closed-r3-headroom-fs-medium | headroom | 기본 | medium | 5946 | 58 | 0.98 | 45 / 2 |
| 20261220T034117Z-BENCH-01puzzleA_run-r3-real_use-1280-low | real_use | 1280 | low | 1174 | 1042 | 88.76 | 1 / 1 |
| 20261220T034243Z-BENCH-02hub_robo_factory-r3-real_use-1280-low | real_use | 1280 | low | 1029 | 1026 | 99.71 | 1 / 1 |
| 20261220T034341Z-BENCH-01puzzleA_run-r4-real_use-fs-low | real_use | 기본 | low | 1141 | 1037 | 90.89 | 1 / 1 |
| 20261220T034438Z-BENCH-01puzzleA_run_closed-r4-real_use-fs-low | real_use | 기본 | low | 1169 | 1062 | 90.85 | 1 / 1 |
| 20261220T034534Z-BENCH-02hub_robo_factory-r4-real_use-fs-low | real_use | 기본 | low | 983 | 982 | 99.90 | 1 / 1 |
| 20261220T034632Z-BENCH-03worldmap-r4-real_use-fs-low | real_use | 기본 | low | 1182 | 1102 | 93.23 | 1 / 1 |
| 20261220T034729Z-BENCH-04menu-r4-real_use-fs-low | real_use | 기본 | low | 1241 | 1131 | 91.14 | 1 / 1 |
| 20261220T034825Z-BENCH-09puzzleA_run-r4-headroom-fs-low | headroom | 기본 | low | 5594 | 34 | 0.61 | 110 / 1 |
| 20261220T034941Z-BENCH-09puzzleA_run_closed-r4-headroom-fs-low | headroom | 기본 | low | 6528 | 13 | 0.20 | 218 / 25 |
| 20261220T035036Z-BENCH-09puzzleB_run-r4-headroom-fs-low | headroom | 기본 | low | 5217 | 66 | 1.27 | 41 / 1 |
| 20261220T035132Z-BENCH-09puzzleB_run_closed-r4-headroom-fs-low | headroom | 기본 | low | 6064 | 32 | 0.53 | 45 / 1 |
| 20261220T035227Z-BENCH-09puzzleA_run-r4-headroom-fs-medium | headroom | 기본 | medium | 5244 | 46 | 0.88 | 88 / 1 |
| 20261220T035323Z-BENCH-09puzzleA_run_closed-r4-headroom-fs-medium | headroom | 기본 | medium | 5841 | 30 | 0.51 | 121 / 17 |
| 20261220T035418Z-BENCH-09puzzleB_run-r4-headroom-fs-medium | headroom | 기본 | medium | 5438 | 25 | 0.46 | 146.5 / 1 |
| 20261220T035514Z-BENCH-09puzzleB_run_closed-r4-headroom-fs-medium | headroom | 기본 | medium | 6324 | 11 | 0.17 | 364 / 43 |
| 20261220T040130Z-BENCH-01puzzleA_run-r5-real_use-fs-low | real_use | 기본 | low | 1145 | 1038 | 90.66 | 1 / 1 |
| 20261220T040226Z-BENCH-01puzzleA_run_closed-r5-real_use-fs-low | real_use | 기본 | low | 1170 | 1060 | 90.60 | 1 / 1 |
| 20261220T040322Z-BENCH-02hub_robo_factory-r5-real_use-fs-low | real_use | 기본 | low | 973 | 970 | 99.69 | 1 / 1 |
| 20261220T040420Z-BENCH-03worldmap-r5-real_use-fs-low | real_use | 기본 | low | 1191 | 1103 | 92.61 | 1 / 1 |
| 20261220T040517Z-BENCH-04menu-r5-real_use-fs-low | real_use | 기본 | low | 1229 | 1130 | 91.94 | 1 / 1 |
| 20261220T040613Z-BENCH-09puzzleA_run-r5-headroom-fs-low | headroom | 기본 | low | 5797 | 13 | 0.22 | 369.5 / 117 |
| 20261220T040708Z-BENCH-09puzzleA_run_closed-r5-headroom-fs-low | headroom | 기본 | low | 6638 | 11 | 0.17 | 489 / 27 |
| 20261220T040804Z-BENCH-09puzzleB_run-r5-headroom-fs-low | headroom | 기본 | low | 5326 | 35 | 0.66 | 80 / 1 |
| 20261220T040900Z-BENCH-09puzzleB_run_closed-r5-headroom-fs-low | headroom | 기본 | low | 6292 | 14 | 0.22 | 198 / 1 |
| 20261220T040955Z-BENCH-09puzzleA_run-r5-headroom-fs-medium | headroom | 기본 | medium | 5190 | 54 | 1.04 | 37 / 1 |
| 20261220T041051Z-BENCH-09puzzleA_run_closed-r5-headroom-fs-medium | headroom | 기본 | medium | 6044 | 25 | 0.41 | 110.5 / 1 |
| 20261220T041206Z-BENCH-09puzzleB_run-r5-headroom-fs-medium | headroom | 기본 | medium | 5451 | 26 | 0.48 | 123 / 1 |
| 20261220T041302Z-BENCH-09puzzleB_run_closed-r5-headroom-fs-medium | headroom | 기본 | medium | 6233 | 15 | 0.24 | 169 / 1 |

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
- 편차 초과(fps_avg > 15 % · rss_peak_mib > 10 % — 모든 설정, 여유 측정 포함): 11개 설정 — BENCH-01 퍼즐(실제) A 실행 중 headroom low fps_avg 48.6 %, rss_peak_mib 25.9 % · BENCH-01 퍼즐(실제) A 실행 중 real_use low 배율 0.75 fps_avg 18.3 %, rss_peak_mib 10.9 % · BENCH-02 허브(실제 월드 — robo_factory) headroom low fps_avg 37.0 %, rss_peak_mib 25.2 % · BENCH-02 허브(실제 월드 — robo_factory) headroom medium fps_avg 20.1 % · BENCH-09 퍼즐(실제) A 실행 중 headroom low 배율 0.75 fps_avg 18.6 % · BENCH-09 퍼즐(실제) A 실행 중 headroom medium fps_avg 18.8 % · BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 headroom low 배율 0.75 fps_avg 21.3 % · BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 headroom medium fps_avg 22.7 % · BENCH-09 퍼즐 B(Mock 비교용) 실행 중 headroom low 배율 0.75 fps_avg 21.4 % · BENCH-09 퍼즐 B(Mock 비교용) 실행 중 headroom medium fps_avg 18.4 % · BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 headroom low 배율 0.75 fps_avg 32.3 %
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 104개 중 통과 104 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux load_avg_1m_before ≤ 1.0): 실행 104개 중 통과 98 · **부하 통제 실패 6** · 기록 없음 0 · 기다린 실행 104 · 값 최소 6.00 · 중앙값 15.00 · 최대 93.00
- GPU 사용률 대체 지표(gpu_util_pct): **일부 측정** — 유효 설정 20/26 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 437af16 dirty=false source=build_info.json pck=2c10b2047209
  - 세션 20261220T005222Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005338Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005555Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005700Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005756Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005854Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T005952Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010119Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010216Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010311Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010417Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010522Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010641Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010736Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010835Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T010930Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T011029Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T011124Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T011230Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T011326Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T011722Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012018Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012154Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012320Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012636Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012738Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T012902Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013000Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013049Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013118Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013157Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013313Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013517Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013633Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013731Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013827Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T013923Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014029Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014134Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014302Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014401Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014458Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014554Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014650Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014746Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014841Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T014939Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015035Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015203Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015259Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015358Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015453Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015548Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015644Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015739Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015835Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T015930Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020026Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020122Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020213Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020317Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020414Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020523Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T020623Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T021033Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T021158Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T021453Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T021608Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T022158Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T022515Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T022621Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T023208Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T023414Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T023722Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T023821Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T023928Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T024025Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T024131Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T024347Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T024939Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T025536Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T030123Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T030533Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T031121Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T031631Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T032218Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T032323Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T032429Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T032555Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T032931Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033057Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033153Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033248Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033350Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033454Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033551Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033640Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033709Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033738Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T033944Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034117Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034243Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034341Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034438Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034534Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034632Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034729Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034825Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T034941Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035036Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035132Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035227Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035323Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035418Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035514Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035620Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035711Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035815Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T035913Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040033Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040101Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040130Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040226Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040322Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040420Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040517Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040613Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040708Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040804Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040900Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T040955Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041051Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041206Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041302Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041358Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041449Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041553Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041650Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041740Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
  - 세션 20261220T041808Z build_info.json: 커밋 437af16 · dirty False · PCK SHA-256 2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 15개
  - BENCH-01 퍼즐(실제) A 실행 중 headroom low 배율 0.75 — MC-2 부하 통제 실패 1/3
  - BENCH-01 퍼즐(실제) A 실행 중 headroom low — 편차 초과 fps_avg 48.6 % > 15 %; 편차 초과 rss_peak_mib 25.9 % > 10 %; MC-2 부하 통제 실패 1/3
  - BENCH-01 퍼즐(실제) A 실행 중 headroom medium — MC-2 부하 통제 실패 1/3
  - BENCH-01 퍼즐(실제) A 실행 중 real_use 1280 low 배율 0.75 — 반복 수 미달 3/5
  - BENCH-01 퍼즐(실제) A 실행 중 real_use low 배율 0.75 — 편차 초과 fps_avg 18.3 % > 15 %; 편차 초과 rss_peak_mib 10.9 % > 10 %
  - BENCH-02 허브(실제 월드 — robo_factory) headroom low — 편차 초과 fps_avg 37.0 % > 15 %; 편차 초과 rss_peak_mib 25.2 % > 10 %; MC-2 부하 통제 실패 1/3
  - BENCH-02 허브(실제 월드 — robo_factory) headroom medium — 편차 초과 fps_avg 20.1 % > 15 %
  - BENCH-02 허브(실제 월드 — robo_factory) real_use 1280 low 배율 0.75 — 반복 수 미달 3/5; MC-2 부하 통제 실패 1/3
  - BENCH-09 퍼즐(실제) A 실행 중 headroom low 배율 0.75 — 편차 초과 fps_avg 18.6 % > 15 %; MC-2 부하 통제 실패 1/5
  - BENCH-09 퍼즐(실제) A 실행 중 headroom medium — 편차 초과 fps_avg 18.8 % > 15 %
  - BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 headroom low 배율 0.75 — 편차 초과 fps_avg 21.3 % > 15 %
  - BENCH-09 퍼즐(실제) A 실행 중 · 카드 닫힘 headroom medium — 편차 초과 fps_avg 22.7 % > 15 %
  - BENCH-09 퍼즐 B(Mock 비교용) 실행 중 headroom low 배율 0.75 — 편차 초과 fps_avg 21.4 % > 15 %
  - BENCH-09 퍼즐 B(Mock 비교용) 실행 중 headroom medium — 편차 초과 fps_avg 18.4 % > 15 %
  - BENCH-09 퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘 headroom low 배율 0.75 — 편차 초과 fps_avg 32.3 % > 15 %
- 결과: {"COMPLETED": 104}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "2560x1440@144", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.3.2", "export_preset": "bench_macos", "git_commit": "437af16", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "2c10b2047209d615ee0374002cd86daf0aa7b13c43091b68c48548d2a204d4c0", "source": "build_info.json"}
