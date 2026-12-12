### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-03 월드맵(실제 — 섬 8개) | 1920 → 1920x1080 | low | 34.9 (34.7–41.7, 3) | 27.8 / 31.3 / 34.2 | 27.9 (27.0–30.2, 3) | 0 | 80 | 9818 | 0.0 | 333.0 (332.7–333.1, 3) | 반복 수 미달 3/5; 편차 초과 fps_avg 19.9 % > 15 % |
| BENCH-03 월드맵(실제 — 섬 8개) | 1280 → 1280x720 | low | 36.2 (36.2–42.1, 3) | 27.8 / 31.2 / 31.3 | 29.9 (27.8–32.0, 3) | 0 | 55 | 5112 | 0.0 | 333.2 (332.8–333.4, 3) | 반복 수 미달 3/5; 편차 초과 fps_avg 16.1 % > 15 % |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-03 월드맵(실제 — 섬 8개) | 1920 | low | 7.61 / 17.73 / 18.87 | 0.05 / 0.06 / 0.07 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.40 / 3.94 / 4.54 | 미지원 | 18.5 (1.9) | 11.0 / 13.0 (system) |
| BENCH-03 월드맵(실제 — 섬 8개) | 1280 | low | 7.26 / 17.34 / 18.66 | 0.05 / 0.06 / 0.06 | 0.00 / 0.00 / 0.00 (0.000 / 0.000 / 0.000) | 3.02 / 3.44 / 4.40 | 미지원 | 18.5 (1.9) | 10.0 / 10.0 (system) |

### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, — 요청 창, low)

| 구분 | n (계약) | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |
|---|---|---|---|---|---|---|
| 냉시작·온시작 | **미측정** — 이 세션에 냉/온 실행 없음 | — | — | — | — | — |

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

gpu_bound_sweep: {}

### 실행별 10 ms 넘는 프레임 (frame_ms > 10 ms — 수 · % · 몰림 간격 = 이웃한 두 초과 프레임 사이 프레임 수 중앙값 / 최솟값; 기록용, 판정 아님)

| 실행 | 측정 | 창 | 품질 | 프레임 | 10 ms 넘는 프레임 수 | % | 몰림 간격 중앙값 / 최소 (프레임) |
|---|---|---|---|---|---|---|---|
| 20261212T112041Z-BENCH-03worldmap-r1-real_use-1280-low | real_use | 1280 | low | 1087 | 1084 | 99.72 | 1 / 1 |
| 20261212T112138Z-BENCH-03worldmap-r1-real_use-1920-low | real_use | 1920 | low | 1046 | 1044 | 99.81 | 1 / 1 |
| 20261212T113238Z-BENCH-03worldmap-r2-real_use-1280-low | real_use | 1280 | low | 1263 | 1258 | 99.60 | 1 / 1 |
| 20261212T113334Z-BENCH-03worldmap-r2-real_use-1920-low | real_use | 1920 | low | 1251 | 1249 | 99.84 | 1 / 1 |
| 20261212T114431Z-BENCH-03worldmap-r3-real_use-1280-low | real_use | 1280 | low | 1087 | 1085 | 99.82 | 1 / 1 |
| 20261212T114528Z-BENCH-03worldmap-r3-real_use-1920-low | real_use | 1920 | low | 1042 | 1039 | 99.71 | 1 / 1 |

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-01 | 퍼즐 최악 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-02 | 허브 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-03 | 월드맵 | 측정(실제 장면) | 2 · 6 |
| BENCH-04 | 메뉴 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |

### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 이 세션의 계획(plan.json): `{"real_use": 5, "map": 3}`
- 반복 수 미달: 2개 설정 — BENCH-03 월드맵(실제 — 섬 8개) real_use 1280 low 배율 0.75 n=3/5 · BENCH-03 월드맵(실제 — 섬 8개) real_use 1920 low 배율 0.75 n=3/5
- 편차 초과(fps_avg > 15 % · rss_peak_mib > 10 % — 모든 설정, 여유 측정 포함): 2개 설정 — BENCH-03 월드맵(실제 — 섬 8개) real_use 1280 low 배율 0.75 fps_avg 16.1 % · BENCH-03 월드맵(실제 — 섬 8개) real_use 1920 low 배율 0.75 fps_avg 19.9 %
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 6개 중 통과 6 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux load_avg_1m_before ≤ 1.0): 실행 6개 중 통과 6 · **부하 통제 실패 0** · 기록 없음 0 · 기다린 실행 6 · 값 최소 1.00 · 중앙값 2.00 · 최대 3.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 2/2 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 9b62ee1 dirty=false source=build_info.json pck=73d1edc05c6a
  - 세션 20261212T111044Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111136Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111241Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111340Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111431Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111525Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111614Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111714Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111807Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111854Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T111944Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112013Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112041Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112138Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112235Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112328Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112435Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112534Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112627Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112722Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112811Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T112910Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113004Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113051Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113140Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113209Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113238Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113334Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113431Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113523Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113628Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113728Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113820Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T113915Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114003Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114103Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114157Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114244Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114334Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114402Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114431Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114528Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114625Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114718Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114825Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T114924Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115017Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115112Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115201Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115301Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115354Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115442Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115531Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115600Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115629Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115722Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115828Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T115928Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120019Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120115Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120203Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120303Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120358Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120445Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120534Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
  - 세션 20261212T120603Z build_info.json: 커밋 9b62ee1 · dirty False · PCK SHA-256 73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 2개
  - BENCH-03 월드맵(실제 — 섬 8개) real_use 1280 low 배율 0.75 — 반복 수 미달 3/5; 편차 초과 fps_avg 16.1 % > 15 %
  - BENCH-03 월드맵(실제 — 섬 8개) real_use 1920 low 배율 0.75 — 반복 수 미달 3/5; 편차 초과 fps_avg 19.9 % > 15 %
- 결과: {"COMPLETED": 6}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "2560x1440@144", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.2.2", "export_preset": "bench_macos", "git_commit": "9b62ee1", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a", "source": "build_info.json"}
