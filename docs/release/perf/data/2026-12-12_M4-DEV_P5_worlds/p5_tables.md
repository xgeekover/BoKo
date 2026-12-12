# P5 측정 정리(p5_tables.py — 표는 그대로 측정 기록에 옮긴다)

## 조건(실행마다 MC-1·MC-2 — 런처 conditions.json) · 빌드

| 벤치 | 묶음 | 창 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 기다린 s 최대 |
|---|---|---|---|---|---|---|---|---|
| BENCH-03 | map | windowed | 6 | 6 | 6/6 | 6/6 | 2.0 (1.0–3.0) | 11 |
| BENCH-05 | real | headless | 20 | 20 | 20/20 | 20/20 | 2.0 (1.0–5.0) | 10 |
| BENCH-05 | real | windowed | 20 | 20 | 20/20 | 20/20 | 2.0 (1.0–6.0) | 11 |
| BENCH-05 | rehearsal | headless | 5 | 5 | 5/5 | 5/5 | 3.0 (1.0–14.0) | 11 |
| BENCH-05 | rehearsal | windowed | 5 | 5 | 5/5 | 5/5 | 2.0 (2.0–4.0) | 10 |
| BENCH-08 | real | windowed | 5 | 5 | 5/5 | 5/5 | 2.0 (2.0–7.0) | 11 |
| BENCH-08 | rehearsal | windowed | 5 | 5 | 5/5 | 5/5 | 4.0 (2.0–7.0) | 11 |

- 빌드(결과 build — 실행 수): `9b62ee1 dirty=False source=build_info.json` 66

## PT-01 판정 줄(judge_perf.py pt01 — 묶음 × 창마다)

- `PT01_RESULT[real_windowed]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80 · TRANSITION_BUDGETS: ok rows=31 over=0`
- `PT01_RESULT[real_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80 · TRANSITION_BUDGETS: ok rows=31 over=0`
- `PT01_RESULT[rehearsal_windowed]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=25 · TRANSITION_BUDGETS: ok rows=9 over=0`
- `PT01_RESULT[rehearsal_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=25 · TRANSITION_BUDGETS: ok rows=9 over=0`

## PT-01 표(world_enter_ms first·cross · stage_exit_ms return — 전후 메모리 중앙값)

| 묶음·창 | 월드 | 진입 | 지표 | 실행 | 중앙값 ms (최소–최대) | 전 static/rss/resources | 후 static/rss/resources |
|---|---|---|---|---|---|---|---|
| real_headless | adventure_island | cross | world_enter_ms | 5 | 596.8 (596.7–597.0) | 0.0 / 250.7 / 310.0 | 0.0 / 251.0 / 303.0 |
| real_headless | adventure_island | first | world_enter_ms | 5 | 596.2 (595.8–596.3) | 0.0 / 225.5 / 306.0 | 0.0 / 233.7 / 301.0 |
| real_headless | adventure_island | return | stage_exit_ms | 10 | 793.5 (790.9–795.9) | 0.0 / 255.4 / 353.0 | 0.0 / 256.0 / 303.0 |
| real_headless | mystery_forest | cross | world_enter_ms | 5 | 596.9 (596.7–597.0) | 0.0 / 246.3 / 310.0 | 0.0 / 246.6 / 303.0 |
| real_headless | mystery_forest | first | world_enter_ms | 5 | 596.2 (596.1–596.2) | 0.0 / 225.5 / 306.0 | 0.0 / 234.2 / 301.0 |
| real_headless | mystery_forest | return | stage_exit_ms | 10 | 793.0 (791.0–795.5) | 0.0 / 245.9 / 360.5 | 0.0 / 246.8 / 303.0 |
| real_headless | robo_factory | cross | world_enter_ms | 5 | 597.1 (596.7–597.1) | 0.0 / 256.2 / 310.0 | 0.0 / 256.5 / 305.0 |
| real_headless | robo_factory | first | world_enter_ms | 5 | 596.3 (596.1–596.4) | 0.0 / 225.5 / 306.0 | 0.0 / 233.8 / 303.0 |
| real_headless | robo_factory | return | stage_exit_ms | 10 | 795.7 (795.5–795.9) | 0.0 / 245.8 / 358.0 | 0.0 / 246.1 / 305.0 |
| real_headless | space_adventure | cross | world_enter_ms | 5 | 596.7 (595.9–596.8) | 0.0 / 250.3 / 310.0 | 0.0 / 250.5 / 303.0 |
| real_headless | space_adventure | first | world_enter_ms | 5 | 596.0 (595.7–596.7) | 0.0 / 225.5 / 306.0 | 0.0 / 233.5 / 301.0 |
| real_headless | space_adventure | return | stage_exit_ms | 10 | 791.2 (790.9–791.8) | 0.0 / 246.2 / 358.5 | 0.0 / 246.6 / 302.0 |
| real_windowed | adventure_island | cross | world_enter_ms | 5 | 873.6 (841.0–884.3) | 0.0 / 374.7 / 310.0 | 0.0 / 377.3 / 303.0 |
| real_windowed | adventure_island | first | world_enter_ms | 5 | 961.3 (922.5–1005.2) | 0.0 / 324.3 / 306.0 | 0.0 / 352.3 / 301.0 |
| real_windowed | adventure_island | return | stage_exit_ms | 10 | 1056.3 (993.9–1132.6) | 0.0 / 377.1 / 353.0 | 0.0 / 378.8 / 303.0 |
| real_windowed | mystery_forest | cross | world_enter_ms | 5 | 870.5 (817.1–924.4) | 0.0 / 373.9 / 310.0 | 0.0 / 377.3 / 303.0 |
| real_windowed | mystery_forest | first | world_enter_ms | 5 | 926.8 (918.8–971.9) | 0.0 / 324.4 / 306.0 | 0.0 / 355.7 / 301.0 |
| real_windowed | mystery_forest | return | stage_exit_ms | 10 | 1053.7 (933.6–1116.1) | 0.0 / 376.6 / 360.5 | 0.0 / 379.2 / 303.0 |
| real_windowed | robo_factory | cross | world_enter_ms | 5 | 863.9 (839.3–896.1) | 0.0 / 378.7 / 310.0 | 0.0 / 382.2 / 305.0 |
| real_windowed | robo_factory | first | world_enter_ms | 5 | 917.3 (871.7–923.3) | 0.0 / 324.4 / 306.0 | 0.0 / 354.4 / 303.0 |
| real_windowed | robo_factory | return | stage_exit_ms | 10 | 1083.2 (1058.8–1100.5) | 0.0 / 377.0 / 358.0 | 0.0 / 376.5 / 305.0 |
| real_windowed | space_adventure | cross | world_enter_ms | 5 | 858.8 (813.6–905.8) | 0.0 / 379.9 / 310.0 | 0.0 / 382.1 / 303.0 |
| real_windowed | space_adventure | first | world_enter_ms | 5 | 932.5 (905.4–973.6) | 0.0 / 324.5 / 306.0 | 0.0 / 351.4 / 301.0 |
| real_windowed | space_adventure | return | stage_exit_ms | 10 | 1059.9 (1011.6–1129.1) | 0.0 / 370.9 / 358.5 | 0.0 / 369.7 / 302.0 |
| rehearsal_headless | adventure_island | cross | world_enter_ms | 5 | 596.9 (596.8–597.0) | 0.0 / 245.3 / 312.0 | 0.0 / 246.7 / 305.0 |
| rehearsal_headless | sky_garden | cross | world_enter_ms | 5 | 596.9 (596.2–597.0) | 0.0 / 246.8 / 312.0 | 0.0 / 246.8 / 307.0 |
| rehearsal_headless | sky_garden | first | world_enter_ms | 5 | 596.2 (595.9–596.3) | 0.0 / 225.9 / 306.0 | 0.0 / 231.8 / 303.0 |
| rehearsal_headless | sky_garden | return | stage_exit_ms | 10 | 793.3 (790.5–796.0) | 0.0 / 243.8 / 355.0 | 0.0 / 243.9 / 307.0 |
| rehearsal_windowed | adventure_island | cross | world_enter_ms | 5 | 850.1 (822.3–876.3) | 0.0 / 361.1 / 312.0 | 0.0 / 367.3 / 305.0 |
| rehearsal_windowed | sky_garden | cross | world_enter_ms | 5 | 864.8 (811.1–895.5) | 0.0 / 367.1 / 312.0 | 0.0 / 365.5 / 307.0 |
| rehearsal_windowed | sky_garden | first | world_enter_ms | 5 | 896.7 (880.5–930.8) | 0.0 / 325.3 / 306.0 | 0.0 / 343.9 / 303.0 |
| rehearsal_windowed | sky_garden | return | stage_exit_ms | 10 | 999.5 (943.2–1033.3) | 0.0 / 363.1 / 355.0 | 0.0 / 360.0 / 307.0 |

## PT-02 스테이지(가장 큰·작은 보드 · 다음 스테이지)

| 창 | 묶음 | 월드 | 고름 | 스테이지(칸 · 안개) | 지표 | 진입 | 실행(실패) | 중앙값 ms (최소–최대) | 예산 ms | 전환 중 최대 프레임 ms 최대 | 덮개 밖 > 100 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| headless | real | adventure_island | big | s11 (42 · -) | stage_enter_ms | first | 5 (0) | 794.9 (794.3–795.1) | 1500 | 25.1 | 0 |
| headless | real | adventure_island | big | s11 (42 · -) | stage_exit_ms | return | 5 (0) | 795.7 (795.5–795.9) | 2000 | 23.4 | 0 |
| headless | real | adventure_island | next | s02 (9 · -) | stage_enter_ms | next | 5 (0) | 795.3 (795.1–795.7) | 1500 | 16.8 | 0 |
| headless | real | adventure_island | next | s02 (9 · -) | stage_exit_ms | return | 5 (0) | 791.2 (790.9–791.4) | 2000 | 23.8 | 0 |
| headless | real | adventure_island | small | s01 (9 · -) | stage_enter_ms | hub | 5 (0) | 795.4 (795.2–795.9) | 1500 | 22.0 | 0 |
| headless | real | mystery_forest | big | s05 (49 · 안개) | stage_enter_ms | first | 5 (0) | 794.7 (794.1–795.0) | 1500 | 30.3 | 0 |
| headless | real | mystery_forest | big | s05 (49 · 안개) | stage_exit_ms | return | 5 (0) | 795.4 (794.0–795.5) | 2000 | 28.3 | 0 |
| headless | real | mystery_forest | next | s08 (30 · -) | stage_enter_ms | next | 5 (0) | 795.4 (794.7–795.5) | 1500 | 24.2 | 0 |
| headless | real | mystery_forest | next | s08 (30 · -) | stage_exit_ms | return | 5 (0) | 791.5 (791.0–791.9) | 2000 | 25.2 | 0 |
| headless | real | mystery_forest | small | s07 (27 · 안개) | stage_enter_ms | hub | 5 (0) | 795.8 (794.8–796.0) | 1500 | 33.1 | 0 |
| headless | real | robo_factory | big | s10 (42 · -) | stage_enter_ms | first | 5 (0) | 794.9 (794.6–795.0) | 1500 | 27.8 | 0 |
| headless | real | robo_factory | big | s10 (42 · -) | stage_exit_ms | return | 5 (0) | 795.7 (795.5–795.8) | 2000 | 24.8 | 0 |
| headless | real | robo_factory | small | s09 (15 · -) | stage_enter_ms | hub | 5 (0) | 795.3 (795.2–795.6) | 1500 | 25.5 | 0 |
| headless | real | robo_factory | small | s09 (15 · -) | stage_exit_ms | return | 5 (0) | 795.7 (795.5–795.9) | 2000 | 23.5 | 0 |
| headless | real | space_adventure | big | s05 (63 · -) | stage_enter_ms | first | 5 (0) | 794.8 (794.3–795.0) | 1500 | 28.8 | 0 |
| headless | real | space_adventure | big | s05 (63 · -) | stage_exit_ms | return | 5 (0) | 791.1 (790.9–791.8) | 2000 | 19.3 | 0 |
| headless | real | space_adventure | next | s02 (30 · -) | stage_enter_ms | next | 5 (0) | 795.5 (795.2–795.7) | 1500 | 23.0 | 0 |
| headless | real | space_adventure | next | s02 (30 · -) | stage_exit_ms | return | 5 (0) | 791.2 (791.0–791.5) | 2000 | 19.8 | 0 |
| headless | real | space_adventure | small | s01 (24 · -) | stage_enter_ms | hub | 5 (0) | 795.4 (795.2–795.6) | 1500 | 25.6 | 0 |
| headless | rehearsal | sky_garden | big | s02 (15 · -) | stage_enter_ms | first | 5 (0) | 795.7 (794.8–795.8) | 1500 | 26.5 | 0 |
| headless | rehearsal | sky_garden | big | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 795.8 (795.2–796.0) | 2000 | 5.6 | 0 |
| headless | rehearsal | sky_garden | next | s02 (15 · -) | stage_enter_ms | next | 5 (0) | 795.3 (794.8–795.6) | 1500 | 18.0 | 0 |
| headless | rehearsal | sky_garden | next | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 791.1 (790.5–791.4) | 2000 | 5.6 | 0 |
| headless | rehearsal | sky_garden | small | s01 (15 · -) | stage_enter_ms | hub | 5 (0) | 795.2 (795.1–795.3) | 1500 | 24.9 | 0 |
| windowed | real | adventure_island | big | s11 (42 · -) | stage_enter_ms | first | 5 (0) | 1002.4 (969.6–1012.3) | 1500 | 312.5 | 0 |
| windowed | real | adventure_island | big | s11 (42 · -) | stage_exit_ms | return | 5 (0) | 1073.8 (1063.6–1132.6) | 2000 | 407.2 | 0 |
| windowed | real | adventure_island | next | s02 (9 · -) | stage_enter_ms | next | 5 (0) | 1020.0 (988.3–1029.9) | 1500 | 322.8 | 0 |
| windowed | real | adventure_island | next | s02 (9 · -) | stage_exit_ms | return | 5 (0) | 1008.3 (993.9–1049.1) | 2000 | 341.2 | 0 |
| windowed | real | adventure_island | small | s01 (9 · -) | stage_enter_ms | hub | 5 (0) | 993.5 (939.2–1030.5) | 1500 | 326.3 | 0 |
| windowed | real | mystery_forest | big | s05 (49 · 안개) | stage_enter_ms | first | 5 (0) | 1056.4 (1027.0–1071.3) | 1500 | 395.3 | 0 |
| windowed | real | mystery_forest | big | s05 (49 · 안개) | stage_exit_ms | return | 5 (0) | 1090.7 (1058.1–1116.1) | 2000 | 400.4 | 0 |
| windowed | real | mystery_forest | next | s08 (30 · -) | stage_enter_ms | next | 5 (0) | 1028.1 (979.4–1042.5) | 1500 | 322.9 | 0 |
| windowed | real | mystery_forest | next | s08 (30 · -) | stage_exit_ms | return | 5 (0) | 1017.7 (933.6–1049.3) | 2000 | 337.9 | 0 |
| windowed | real | mystery_forest | small | s07 (27 · 안개) | stage_enter_ms | hub | 5 (0) | 996.7 (967.9–1025.1) | 1500 | 308.9 | 0 |
| windowed | real | robo_factory | big | s10 (42 · -) | stage_enter_ms | first | 5 (0) | 1066.4 (1040.3–1093.2) | 1500 | 395.8 | 0 |
| windowed | real | robo_factory | big | s10 (42 · -) | stage_exit_ms | return | 5 (0) | 1078.2 (1058.8–1096.0) | 2000 | 407.3 | 0 |
| windowed | real | robo_factory | small | s09 (15 · -) | stage_enter_ms | hub | 5 (0) | 1066.1 (1036.3–1109.0) | 1500 | 395.7 | 0 |
| windowed | real | robo_factory | small | s09 (15 · -) | stage_exit_ms | return | 5 (0) | 1091.6 (1074.0–1100.5) | 2000 | 407.3 | 0 |
| windowed | real | space_adventure | big | s05 (63 · -) | stage_enter_ms | first | 5 (0) | 996.3 (979.9–1021.9) | 1500 | 323.0 | 0 |
| windowed | real | space_adventure | big | s05 (63 · -) | stage_exit_ms | return | 5 (0) | 1024.9 (1011.6–1063.8) | 2000 | 390.0 | 0 |
| windowed | real | space_adventure | next | s02 (30 · -) | stage_enter_ms | next | 5 (0) | 1015.5 (969.6–1052.3) | 1500 | 322.8 | 0 |
| windowed | real | space_adventure | next | s02 (30 · -) | stage_exit_ms | return | 5 (0) | 1105.4 (1043.3–1129.1) | 2000 | 396.8 | 0 |
| windowed | real | space_adventure | small | s01 (24 · -) | stage_enter_ms | hub | 5 (0) | 1093.6 (1069.0–1128.1) | 1500 | 402.7 | 0 |
| windowed | rehearsal | sky_garden | big | s02 (15 · -) | stage_enter_ms | first | 5 (0) | 1001.5 (983.4–1018.5) | 1500 | 319.4 | 0 |
| windowed | rehearsal | sky_garden | big | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 1010.5 (989.3–1033.3) | 2000 | 298.7 | 0 |
| windowed | rehearsal | sky_garden | next | s02 (15 · -) | stage_enter_ms | next | 5 (0) | 981.1 (969.0–1023.2) | 1500 | 315.9 | 0 |
| windowed | rehearsal | sky_garden | next | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 958.5 (943.2–1010.4) | 2000 | 298.8 | 0 |
| windowed | rehearsal | sky_garden | small | s01 (15 · -) | stage_enter_ms | hub | 5 (0) | 1035.4 (989.7–1056.0) | 1500 | 319.4 | 0 |

## 안개 셰이더 첫 컴파일 끊김(D-098 — 안개 스테이지 진입)

| 창 | 월드 | 안개 스테이지 | 진입 | 프로세스 첫 안개 | 실행 | 전환 ms 중앙값 (최소–최대) | 최대 프레임 ms 중앙값 (최소–최대) | > 100 ms 프레임 합 | 그중 덮개 밖 |
|---|---|---|---|---|---|---|---|---|---|
| headless | mystery_forest | s05 | first | 예 | 5 | 794.7 (794.1–795.0) | 29.0 (28.7–30.3) | 0 | 0 |
| headless | mystery_forest | s07 | hub | 아니오 | 5 | 795.8 (794.8–796.0) | 28.1 (27.7–33.1) | 0 | 0 |
| windowed | mystery_forest | s05 | first | 예 | 5 | 1056.4 (1027.0–1071.3) | 354.3 (350.7–395.3) | 5 | 0 |
| windowed | mystery_forest | s07 | hub | 아니오 | 5 | 996.7 (967.9–1025.1) | 305.4 (278.3–308.9) | 5 | 0 |

## 부팅 · module_discover_ms(BENCH-08 — 제품 조립 새 ModuleService의 discover_all) · BENCH-05 냉 boot_ms

| 출처 | 묶음(모듈 수) | 창 | 실행 | discover 냉 ms 중앙값 (최소–최대) | discover 온 ms | 셸 boot_ms | 엔진 시작→메뉴 ms | 등록 |
|---|---|---|---|---|---|---|---|---|
| BENCH-05 | real(4) | headless | 20 | — | — | 458.6 (451.2–465.0) | — | 4 |
| BENCH-05 | real(4) | windowed | 20 | — | — | 508.5 (492.1–544.4) | — | 4 |
| BENCH-05 | rehearsal(5) | headless | 5 | — | — | 457.7 (453.4–478.3) | — | 5 |
| BENCH-05 | rehearsal(5) | windowed | 5 | — | — | 521.1 (502.0–558.7) | — | 5 |
| BENCH-08 | real(4) | windowed | 5 | 59.5 (57.7–63.5) | 58.1 (57.5–61.3) | 487.9 (482.4–504.0) | 1463.0 (1446.0–1530.0) | 4 |
| BENCH-08 | rehearsal(5) | windowed | 5 | 63.8 (60.6–72.3) | 60.9 (60.5–65.1) | 482.0 (464.7–552.5) | 1465.0 (1451.0–1502.0) | 5 |

## 월드맵(BENCH-03 — 섬 8개)

| 창(요청) | 실행 | 섬 | 배치 | 쪽 크기 · 쪽 수 | 쪽 넘김 | map_enter_ms | fps_avg 중앙값 | frame p95 / p99 / max ms | 50 ms 끊김 | static 최대 MiB | draw calls 중앙값 | 썸네일(벤치 로드) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| windowed 1280-low → 1280x720 | 3 | 8 | Compact | 4 · 2 | 5,5,4 | 651.5 (631.0–665.8) | 36.2 | 31.2 / 31.3 / 41.682 | 0 | 0 | 55.0 | 8 |
| windowed 1920-low → 1920x1080 | 3 | 8 | Regular | 6 · 2 | 3,3,4 | 658.4 (655.1–669.1) | 34.9 | 31.3 / 34.2 / 42.038 | 0 | 0 | 80.0 | 8 |

