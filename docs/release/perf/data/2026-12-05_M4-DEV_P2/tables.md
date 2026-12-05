### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제) | 1920 → 1920x940 | low | 37.6 (36.4–41.1, 5) | 26.5 / 32.1 / 33.4 | 29.5 (17.7–31.2, 5) | 0 | 105 | 8245 | 0.0 | 223.4 (211.9–224.0, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(실제) | 1920 → 1920x940 | medium | 35.7 (29.0–40.6, 5) | 27.9 / 33.1 / 33.8 | 29.3 (7.1–29.8, 5) | 0 | 172 | 15045 | 0.0 | 228.8 (191.8–229.3, 5) | 편차 초과 fps_avg 32.6 % > 15 %; 편차 초과 rss_peak_mib 16.4 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(실제) | 1920 → 1920x940 | high | 35.7 (32.3–38.5, 5) | 27.9 / 34.4 / 36.3 | 27.4 (8.5–29.4, 5) | 0 | 189 | 18786 | 0.0 | 220.1 (176.1–231.2, 5) | 편차 초과 fps_avg 17.5 % > 15 %; 편차 초과 rss_peak_mib 25.0 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(실제) | 1280 → 1280x720 | low | 39.0 (36.6–42.0, 5) | 25.2 / 32.0 / 32.8 | 30.0 (20.0–31.7, 5) | 0 | 100 | 8077 | 0.0 | 223.3 (212.4–224.3, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(실제) | 1280 → 1280x720 | medium | 37.0 (36.5–41.8, 5) | 26.8 / 32.3 / 33.3 | 28.9 (22.0–33.8, 5) | 0 | 170 | 14613 | 0.0 | 229.3 (228.6–230.0, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(실제) | 1280 → 1280x720 | high | 35.4 (34.4–36.4, 5) | 28.2 / 33.5 / 34.8 | 27.5 (27.3–28.3, 5) | 0 | 185 | 18564 | 0.0 | 230.5 (229.5–231.1, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1920 → 1920x940 | low | 38.2 (30.6–41.6, 5) | 26.3 / 30.4 / 30.9 | 31.8 (9.3–33.0, 5) | 0 | 43 | 46308 | 0.0 | 208.2 (196.8–208.5, 5) | 편차 초과 fps_avg 28.8 % > 15 %; MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1920 → 1920x940 | medium | 39.4 (36.8–40.9, 5) | 25.1 / 30.3 / 32.7 | 29.9 (14.9–31.2, 5) | 0 | 119 | 177890 | 0.0 | 211.8 (210.7–212.5, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1920 → 1920x940 | high | 35.7 (34.6–37.5, 5) | 27.5 / 32.9 / 34.5 | 28.4 (15.4–29.2, 5) | 0 | 176 | 254708 | 0.0 | 213.2 (171.0–213.3, 5) | 편차 초과 rss_peak_mib 19.8 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1280 → 1280x720 | low | 40.0 (38.3–41.3, 5) | 25.0 / 30.0 / 30.6 | 32.1 (31.2–32.3, 5) | 0 | 42 | 46186 | 0.0 | 208.0 (207.4–209.8, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1280 → 1280x720 | medium | 39.1 (37.8–42.2, 5) | 25.5 / 30.6 / 31.4 | 31.5 (30.2–32.4, 5) | 0 | 111 | 167386 | 0.0 | 212.3 (212.0–212.4, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-02 허브(대리) | 1280 → 1280x720 | high | 37.0 (36.2–38.0, 5) | 26.8 / 32.1 / 33.3 | 29.5 (26.3–29.7, 5) | 0 | 168 | 248914 | 0.0 | 213.7 (212.9–213.8, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1920 → 1920x940 | low | 36.6 (35.7–41.7, 5) | 27.1 / 32.8 / 33.3 | 29.3 (28.8–31.0, 5) | 0 | 135 | 20652 | 0.0 | 225.5 (225.4–226.7, 5) | 편차 초과 fps_avg 16.4 % > 15 %; MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1920 → 1920x940 | medium | 39.4 (29.2–42.2, 5) | 25.3 / 32.1 / 33.4 | 29.5 (8.5–30.2, 5) | 0 | 244 | 38700 | 0.0 | 229.9 (154.6–230.4, 5) | 편차 초과 fps_avg 32.9 % > 15 %; 편차 초과 rss_peak_mib 33.0 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1920 → 1920x940 | high | 37.1 (28.3–38.8, 5) | 26.6 / 34.6 / 36.3 | 26.7 (8.8–28.1, 5) | 0 | 342 | 56604 | 0.0 | 231.1 (176.4–232.0, 5) | 편차 초과 fps_avg 28.5 % > 15 %; 편차 초과 rss_peak_mib 24.1 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1280 → 1280x720 | low | 38.6 (36.0–41.7, 5) | 25.7 / 32.0 / 33.1 | 29.8 (29.3–30.5, 5) | 0 | 135 | 20652 | 0.0 | 226.3 (223.6–226.9, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1280 → 1280x720 | medium | 35.8 (35.5–38.7, 5) | 27.9 / 33.1 / 33.5 | 29.3 (22.0–29.4, 5) | 0 | 244 | 38700 | 0.0 | 230.3 (229.9–231.1, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-01 퍼즐(대리) | 1280 → 1280x720 | high | 36.1 (33.4–38.2, 5) | 27.7 / 33.8 / 35.8 | 27.0 (25.5–27.2, 5) | 0 | 342 | 56604 | 0.0 | 231.7 (191.3–232.8, 5) | 편차 초과 rss_peak_mib 17.9 % > 10 %; MC-2 부하 통제 실패 5/5 |
| BENCH-00 빈 장면 | 1920 → 1920x940 | low | 40.1 (39.7–42.4, 5) | 25.0 / 29.4 / 30.0 | 32.7 (32.6–33.4, 5) | 0 | 0 | 0 | 0.0 | 198.0 (197.8–198.5, 5) | MC-2 부하 통제 실패 5/5 |
| BENCH-00 빈 장면 | 1280 → 1280x720 | low | 43.0 (39.4–43.7, 5) | 23.9 / 28.5 / 29.5 | 33.2 (29.9–33.8, 5) | 0 | 0 | 0 | 0.0 | 198.0 (197.7–198.4, 5) | MC-2 부하 통제 실패 5/5 |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제) | 1920 | low | 6.56 / 12.63 / 14.86 | 0.88 / 1.32 / 2.59 | 0.23 / 0.47 / 1.14 (0.232 / 0.470 / 1.137) | 2.69 / 4.06 / 5.51 | 미지원 | 21.5 (2.1) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(실제) | 1920 | medium | 7.04 / 9.31 / 10.27 | 0.91 / 2.09 / 2.32 | 0.23 / 0.47 / 1.11 (0.234 / 0.471 / 1.110) | 1.99 / 4.07 / 6.41 | 미지원 | 20.9 (2.1) | 미측정(무효 5/5 실행 — MC-1·MC-2 · 샘플러 0; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(실제) | 1920 | high | 9.03 / 11.56 / 12.38 | 0.87 / 1.76 / 1.77 | 0.17 / 0.47 / 1.47 (0.171 / 0.472 / 1.471) | 2.81 / 6.46 / 9.02 | 미지원 | 19.4 (1.9) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(실제) | 1280 | low | 6.28 / 8.20 / 8.74 | 0.87 / 2.21 / 3.90 | 0.13 / 0.36 / 1.41 (0.130 / 0.363 / 1.409) | 0.91 / 3.39 / 5.41 | 미지원 | 13.1 (1.3) | 미측정(무효 5/5 실행 — 샘플러 0 · MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(실제) | 1280 | medium | 6.31 / 10.39 / 15.70 | 0.89 / 3.19 / 4.23 | 0.28 / 0.46 / 1.49 (0.279 / 0.458 / 1.487) | 2.56 / 3.94 / 7.73 | 미지원 | 22.6 (2.3) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(실제) | 1280 | high | 8.29 / 10.16 / 13.26 | 0.88 / 1.38 / 1.80 | 0.28 / 0.48 / 1.34 (0.279 / 0.477 / 1.341) | 4.08 / 6.03 / 9.93 | 미지원 | 25.9 (2.6) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1920 | low | 5.54 / 8.10 / 8.85 | 0.05 / 0.06 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.49 / 3.06 / 5.77 | 미지원 | 16.0 (1.6) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1920 | medium | 6.74 / 11.27 / 13.02 | 0.04 / 0.07 / 0.10 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 0.96 / 2.69 / 5.30 | 미지원 | 11.3 (1.1) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1920 | high | 8.34 / 12.51 / 12.94 | 0.05 / 0.09 / 0.19 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.27 / 5.61 / 9.43 | 미지원 | 14.2 (1.4) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1280 | low | 5.26 / 7.97 / 8.30 | 0.04 / 0.07 / 0.10 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.04 / 2.79 / 4.34 | 미지원 | 14.8 (1.5) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1280 | medium | 5.81 / 8.47 / 9.35 | 0.04 / 0.07 / 0.13 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.06 / 3.10 / 4.29 | 미지원 | 14.3 (1.4) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-02 허브(대리) | 1280 | high | 7.59 / 10.72 / 15.38 | 0.05 / 0.10 / 0.14 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.38 / 5.35 / 8.34 | 미지원 | 19.4 (1.9) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1920 | low | 7.72 / 10.62 / 13.51 | 0.04 / 0.07 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 4.14 / 4.88 / 8.14 | 미지원 | 21.3 (2.1) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1920 | medium | 8.12 / 11.41 / 12.41 | 0.04 / 0.06 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 1.34 / 5.44 / 8.86 | 미지원 | 12.9 (1.3) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1920 | high | 8.82 / 16.25 / 19.50 | 0.05 / 0.09 / 0.17 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 2.24 / 8.10 / 13.19 | 미지원 | 14.7 (1.5) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1280 | low | 7.84 / 10.09 / 11.96 | 0.04 / 0.07 / 0.09 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.14 / 4.89 / 7.33 | 미지원 | 19.4 (1.9) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1280 | medium | 8.46 / 10.91 / 11.90 | 0.05 / 0.07 / 0.11 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 4.17 / 5.61 / 8.48 | 미지원 | 23.1 (2.3) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-01 퍼즐(대리) | 1280 | high | 10.79 / 14.48 / 17.53 | 0.05 / 0.10 / 0.14 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.16 / 7.91 / 12.03 | 미지원 | 22.6 (2.3) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-00 빈 장면 | 1920 | low | 4.73 / 6.60 / 9.03 | 0.05 / 0.06 / 0.06 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 1.79 / 2.29 / 4.54 | 미지원 | 14.0 (1.4) | 미측정(무효 5/5 실행 — MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |
| BENCH-00 빈 장면 | 1280 | low | 4.10 / 6.75 / 8.43 | 0.04 / 0.05 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 1.01 / 1.86 / 2.90 | 미지원 | 11.4 (1.1) | 미측정(무효 5/5 실행 — 샘플러 0 · MC-1·MC-2; MC-2 5/5 · MC-1 0/5 실패, 모름 0·0) |

### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, 1920 요청 창, low)

| 구분 | n (계약) | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|
| 온시작(행렬 실행들) | 5 (5) | 757 (668–869, 5) | 401.2 (393.3–455.0, 5) | 37.6 (36.4–41.1, 5) | 33.4 | MC-2 부하 통제 실패 5/5 |
| 냉시작(새 사용자 폴더 — 셰이더 캐시 없음) | 5 (5) | 1593 (716–2709, 5) | 450.8 (414.2–983.8, 5) | 41.5 (35.5–41.8, 5) | 30.8 | 편차 초과 fps_avg 15.2 % > 15 %; 편차 초과 rss_peak_mib 19.8 % > 10 %; MC-2 부하 통제 실패 5/5 |
| 온시작(바로 다음 실행) | 5 (5) | 835 (669–1032, 5) | 416.6 (414.1–431.9, 5) | 41.5 (40.8–42.0, 5) | 30.9 | MC-2 부하 통제 실패 5/5 |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제) | 1920 | low | 1.0 | 882.8 (868.5–901.3, 3) | 1.10 / 1.41 / 1.80 | 3.11 / 4.70 / 6.70 | 0.22 / 0.29 / 1.63 | 0.00 / 0.02 / 0.40 (0.000 / 0.022 / 0.399) | 45.0 (4.5) | 미측정(무효 3/3 실행 — 샘플러 0 · MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 106 | 229.8 (227.9–230.8, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1920 | low | 0.75 | 333.4 (333.2–335.5, 3) | 2.71 / 4.50 / 4.93 | 5.13 / 7.55 / 7.56 | 0.83 / 2.31 / 5.00 | 0.00 / 0.15 / 0.35 (0.000 / 0.148 / 0.351) | 68.9 (6.9) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 102 | 227.3 (227.0–227.5, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1920 | low | 0.5 | 373.0 (372.3–688.1, 3) | 2.40 / 4.30 / 4.74 | 5.02 / 7.59 / 8.45 | 0.76 / 2.15 / 4.59 | 0.00 / 0.12 / 0.82 (0.000 / 0.117 / 0.822) | 68.9 (6.9) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 104 | 226.9 (226.3–227.1, 3) | 편차 초과 fps_avg 84.7 % > 15 %; MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1920 | medium | 1.0 | 275.9 (272.1–280.4, 3) | 3.46 / 5.34 / 5.83 | 5.61 / 9.52 / 9.97 | 1.01 / 2.35 / 7.54 | 0.00 / 0.16 / 0.68 (0.000 / 0.157 / 0.684) | 63.0 (6.3) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 175 | 231.2 (230.7–232.5, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1920 | high | 1.0 | 176.4 (175.5–178.2, 3) | 5.67 / 7.11 / 7.48 | 7.03 / 9.09 / 9.20 | 2.17 / 3.55 / 8.01 | 0.00 / 0.15 / 0.86 (0.000 / 0.153 / 0.860) | 61.3 (6.1) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 184 | 231.0 (229.0–232.6, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1280 | low | 1.0 | 1189.8 (1187.8–1196.1, 3) | 0.83 / 1.01 / 1.33 | 3.18 / 3.78 / 4.39 | 0.21 / 0.26 / 0.75 | 0.00 / 0.01 / 0.11 (0.000 / 0.015 / 0.113) | 56.7 (5.7) | 미측정(무효 3/3 실행 — 샘플러 0 · MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 98 | 234.4 (234.2–235.6, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1280 | medium | 1.0 | 408.3 (407.1–409.0, 3) | 2.14 / 4.03 / 4.55 | 4.37 / 6.63 / 6.81 | 0.67 / 1.81 / 4.84 | 0.00 / 0.11 / 0.41 (0.000 / 0.108 / 0.408) | 64.5 (6.5) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 158 | 233.0 (232.5–233.4, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(실제) | 1280 | high | 1.0 | 270.9 (267.7–278.4, 3) | 3.50 / 5.06 / 5.50 | 5.33 / 6.42 / 7.64 | 1.39 / 2.91 / 4.85 | 0.00 / 0.11 / 0.32 (0.000 / 0.110 / 0.318) | 67.3 (6.7) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 179 | 232.8 (230.8–232.9, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(대리) | 1920 | low | 0.75 | 320.6 (318.9–354.5, 3) | 3.23 / 4.17 / 4.83 | 5.34 / 8.44 / 9.45 | 1.12 / 1.90 / 7.38 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 65.4 (6.5) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 43 | 210.3 (208.3–211.9, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-02 허브(대리) | 1280 | low | 0.75 | 571.5 (545.4–591.9, 3) | 1.72 / 2.73 / 3.37 | 3.98 / 7.79 / 8.71 | 0.43 / 1.10 / 4.97 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 58.9 (5.9) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 42 | 213.4 (212.9–220.7, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-01 퍼즐(대리) | 1920 | low | 0.75 | 391.8 (391.3–423.4, 3) | 2.44 / 4.32 / 4.96 | 5.19 / 6.68 / 10.27 | 0.92 / 2.28 / 6.39 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 66.4 (6.6) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 135 | 229.3 (228.3–229.5, 3) | MC-2 부하 통제 실패 3/3 |
| BENCH-01 퍼즐(대리) | 1280 | low | 0.75 | 433.0 (433.0–449.5, 3) | 2.18 / 3.79 / 4.63 | 4.82 / 7.33 / 8.62 | 0.88 / 1.57 / 5.03 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 70.1 (7.0) | 미측정(무효 3/3 실행 — MC-1·MC-2; MC-2 3/3 · MC-1 0/3 실패, 모름 0·0) | 135 | 230.8 (230.7–230.9, 3) | MC-2 부하 통제 실패 3/3 |

gpu_bound_sweep: {"0.5": 2.403, "0.75": 2.714, "1.0": 1.101, "window": "1920", "reduction_1_to_0.5_pct": -118.3, "reduction_1_to_0.75_pct": -146.5}

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | 측정(빈 장면) | 2 · 10 |
| BENCH-01 | 퍼즐 최악 | 측정(대리 장면) | 8 · 36 |
| BENCH-02 | 허브 | 측정(대리 장면, 실제 장면) | 24 · 100 |
| BENCH-03 | 월드맵 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-04 | 메뉴 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |

### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 이 세션의 계획(plan.json): `{"real_use": 5, "headroom": 3, "sweep": 3, "cold": 5, "warm1": 5}`
- 반복 수 미달: 없음
- 편차 초과(fps_avg > 15 % · rss_peak_mib > 10 % — 모든 설정, 여유 측정 포함): 10개 설정 — BENCH-01 대리 real_use 1280 high rss_peak_mib 17.9 % · BENCH-01 대리 real_use 1920 high fps_avg 28.5 %, rss_peak_mib 24.1 % · BENCH-01 대리 real_use 1920 low 배율 0.75 fps_avg 16.4 % · BENCH-01 대리 real_use 1920 medium fps_avg 32.9 %, rss_peak_mib 33.0 % · BENCH-02 허브(실제) headroom 1920 low 배율 0.5 fps_avg 84.7 % · BENCH-02 허브(실제) real_use 1920 high fps_avg 17.5 %, rss_peak_mib 25.0 % · BENCH-02 허브(실제) real_use 1920 low 배율 0.75 cold fps_avg 15.2 %, rss_peak_mib 19.8 % · BENCH-02 허브(실제) real_use 1920 medium fps_avg 32.6 %, rss_peak_mib 16.4 % · BENCH-02 대리 real_use 1920 high rss_peak_mib 19.8 % · BENCH-02 대리 real_use 1920 low 배율 0.75 fps_avg 28.8 %
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 146개 중 통과 146 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(load_avg_1m_before; 기준 load_avg_1m_before ≤ 1.0 · cpu_load_pct_10s_before ≤ 15): 실행 146개 중 통과 0 · **부하 통제 실패 146** · 기록 없음 0 · 기다린 실행 146 · 값 최소 1.06 · 중앙값 1.92 · 최대 35.84
- GPU 사용률 대체 지표(gpu_util_pct): **미측정** — 유효 설정 0/34 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 56f8472 dirty=false source=build_info.json pck=01121fcca9be
  - 세션 20261205T020409Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T020959Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T022337Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T022522Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T022707Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T022852Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023037Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023222Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023410Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023555Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023741Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T023926Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024111Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024256Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024441Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024625Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024811Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T024956Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T025140Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T025331Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T025517Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T025705Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T025850Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030035Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030219Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030404Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030549Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030734Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T030919Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031104Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031248Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031433Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031618Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031803Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T031948Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T032133Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T032318Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T032503Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T032649Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T032834Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033020Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033205Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033350Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033535Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033719Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T033904Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034049Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034233Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034418Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034604Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034749Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T034934Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T035119Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T035303Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T035448Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T035633Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T035819Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040004Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040149Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040334Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040519Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040704Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T040850Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041035Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041221Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041407Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041552Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041737Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T041922Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042106Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042252Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042437Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042621Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042807Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T042952Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T043139Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T043332Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T043523Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T043708Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T043853Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044038Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044224Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044409Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044554Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044739Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T044924Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045109Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045254Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045438Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045623Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045808Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T045953Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T050138Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T050323Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T050508Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T050653Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T050838Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051023Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051208Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051353Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051538Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051723Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T051909Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052054Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052239Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052424Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052609Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052754Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T052939Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T053124Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T053309Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T053454Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T053639Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T053824Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054010Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054155Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054340Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054525Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054710Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T054854Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055039Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055224Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055408Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055553Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055738Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T055923Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060108Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060253Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060438Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060623Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060808Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T060953Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T061137Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T061323Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T061508Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T061653Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T061838Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062023Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062208Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062353Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062538Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062723Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T062908Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T063052Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T063237Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T063421Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
  - 세션 20261205T063606Z build_info.json: 커밋 56f8472 · dirty False · PCK SHA-256 01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 34개
  - BENCH-00 빈 장면 real_use 1280 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-00 빈 장면 real_use 1920 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 headroom 1280 low 배율 0.75 — MC-2 부하 통제 실패 3/3
  - BENCH-01 대리 headroom 1920 low 배율 0.75 — MC-2 부하 통제 실패 3/3
  - BENCH-01 대리 real_use 1280 high — 편차 초과 rss_peak_mib 17.9 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 real_use 1280 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 real_use 1280 medium — MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 real_use 1920 high — 편차 초과 fps_avg 28.5 % > 15 %; 편차 초과 rss_peak_mib 24.1 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 real_use 1920 low 배율 0.75 — 편차 초과 fps_avg 16.4 % > 15 %; MC-2 부하 통제 실패 5/5
  - BENCH-01 대리 real_use 1920 medium — 편차 초과 fps_avg 32.9 % > 15 %; 편차 초과 rss_peak_mib 33.0 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) headroom 1280 high — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1280 low — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1280 medium — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1920 high — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1920 low 배율 0.5 — 편차 초과 fps_avg 84.7 % > 15 %; MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1920 low 배율 0.75 — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1920 low — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) headroom 1920 medium — MC-2 부하 통제 실패 3/3
  - BENCH-02 허브(실제) real_use 1280 high — MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1280 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1280 medium — MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1920 high — 편차 초과 fps_avg 17.5 % > 15 %; 편차 초과 rss_peak_mib 25.0 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1920 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1920 low 배율 0.75 cold — 편차 초과 fps_avg 15.2 % > 15 %; 편차 초과 rss_peak_mib 19.8 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1920 low 배율 0.75 warm1 — MC-2 부하 통제 실패 5/5
  - BENCH-02 허브(실제) real_use 1920 medium — 편차 초과 fps_avg 32.6 % > 15 %; 편차 초과 rss_peak_mib 16.4 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 headroom 1280 low 배율 0.75 — MC-2 부하 통제 실패 3/3
  - BENCH-02 대리 headroom 1920 low 배율 0.75 — MC-2 부하 통제 실패 3/3
  - BENCH-02 대리 real_use 1280 high — MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 real_use 1280 low 배율 0.75 — MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 real_use 1280 medium — MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 real_use 1920 high — 편차 초과 rss_peak_mib 19.8 % > 10 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 real_use 1920 low 배율 0.75 — 편차 초과 fps_avg 28.8 % > 15 %; MC-2 부하 통제 실패 5/5
  - BENCH-02 대리 real_use 1920 medium — MC-2 부하 통제 실패 5/5
- 결과: {"COMPLETED": 146, "MISSING": 1}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.1.0", "export_preset": "bench_macos", "git_commit": "56f8472", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64", "source": "build_info.json"}
