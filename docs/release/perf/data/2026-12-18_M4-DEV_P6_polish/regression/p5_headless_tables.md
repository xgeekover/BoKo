# P5 측정 정리(p5_tables.py — 표는 그대로 측정 기록에 옮긴다)

## 조건(실행마다 MC-1·MC-2 — 런처 conditions.json) · 빌드

| 벤치 | 묶음 | 창 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 기다린 s 최대 |
|---|---|---|---|---|---|---|---|---|
| BENCH-05 | real | headless | 20 | 20 | 20/20 | 20/20 | 14.0 (8.0–15.0) | 172 |
| BENCH-05 | rehearsal | headless | 5 | 5 | 5/5 | 5/5 | 13.0 (12.0–15.0) | 20 |
| BENCH-08 | real | headless | 5 | 5 | 5/5 | 5/5 | 15.0 (14.0–15.0) | 20 |
| BENCH-08 | rehearsal | headless | 5 | 5 | 5/5 | 5/5 | 14.0 (14.0–15.0) | 20 |

- 빌드(결과 build — 실행 수): `15fa4a3 dirty=False source=build_info.json` 35

## PT-01 판정 줄(judge_perf.py pt01 — 묶음 × 창마다)

- `PT01_RESULT[real_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80 · TRANSITION_BUDGETS: ok rows=31 over=0`
- `PT01_RESULT[rehearsal_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=25 · TRANSITION_BUDGETS: ok rows=9 over=0`

## PT-01 표(world_enter_ms first·cross · stage_exit_ms return — 전후 메모리 중앙값)

| 묶음·창 | 월드 | 진입 | 지표 | 실행 | 중앙값 ms (최소–최대) | 전 static/rss/resources | 후 static/rss/resources |
|---|---|---|---|---|---|---|---|
| real_headless | adventure_island | cross | world_enter_ms | 5 | 596.7 (596.5–596.9) | 0.0 / 268.0 / 344.0 | 0.0 / 268.6 / 338.0 |
| real_headless | adventure_island | first | world_enter_ms | 5 | 594.6 (594.5–596.2) | 0.0 / 240.7 / 332.0 | 0.0 / 249.5 / 328.0 |
| real_headless | adventure_island | return | stage_exit_ms | 10 | 792.9 (790.1–795.3) | 0.0 / 271.1 / 403.0 | 0.0 / 271.4 / 353.0 |
| real_headless | mystery_forest | cross | world_enter_ms | 5 | 596.3 (594.6–596.5) | 0.0 / 262.2 / 343.0 | 0.0 / 264.7 / 337.0 |
| real_headless | mystery_forest | first | world_enter_ms | 5 | 595.6 (595.0–597.0) | 0.0 / 240.5 / 332.0 | 0.0 / 251.6 / 328.0 |
| real_headless | mystery_forest | return | stage_exit_ms | 10 | 792.7 (790.0–795.4) | 0.0 / 265.8 / 394.0 | 0.0 / 266.3 / 336.0 |
| real_headless | robo_factory | cross | world_enter_ms | 5 | 596.8 (596.5–597.3) | 0.0 / 271.6 / 361.0 | 0.0 / 272.8 / 357.0 |
| real_headless | robo_factory | first | world_enter_ms | 5 | 594.7 (592.1–596.4) | 0.0 / 240.5 / 332.0 | 0.0 / 250.2 / 330.0 |
| real_headless | robo_factory | return | stage_exit_ms | 10 | 795.0 (792.0–795.1) | 0.0 / 261.7 / 390.5 | 0.0 / 262.1 / 337.5 |
| real_headless | space_adventure | cross | world_enter_ms | 5 | 596.4 (596.3–596.8) | 0.0 / 267.4 / 344.0 | 0.0 / 270.0 / 338.0 |
| real_headless | space_adventure | first | world_enter_ms | 5 | 595.6 (595.3–595.7) | 0.0 / 240.4 / 332.0 | 0.0 / 251.1 / 328.0 |
| real_headless | space_adventure | return | stage_exit_ms | 10 | 790.4 (789.7–791.2) | 0.0 / 263.9 / 388.5 | 0.0 / 264.3 / 332.0 |
| rehearsal_headless | adventure_island | cross | world_enter_ms | 5 | 596.5 (596.3–596.7) | 0.0 / 259.8 / 354.0 | 0.0 / 261.6 / 348.0 |
| rehearsal_headless | sky_garden | cross | world_enter_ms | 5 | 596.3 (595.3–596.8) | 0.0 / 261.8 / 356.0 | 0.0 / 261.8 / 350.0 |
| rehearsal_headless | sky_garden | first | world_enter_ms | 5 | 595.7 (594.9–595.9) | 0.0 / 240.7 / 332.0 | 0.0 / 246.4 / 328.0 |
| rehearsal_headless | sky_garden | return | stage_exit_ms | 10 | 792.7 (790.1–795.2) | 0.0 / 258.3 / 395.5 | 0.0 / 258.4 / 347.5 |

## PT-02 스테이지(가장 큰·작은 보드 · 다음 스테이지)

| 창 | 묶음 | 월드 | 고름 | 스테이지(칸 · 안개) | 지표 | 진입 | 실행(실패) | 중앙값 ms (최소–최대) | 예산 ms | 전환 중 최대 프레임 ms 최대 | 덮개 밖 > 100 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| headless | real | adventure_island | big | s11 (42 · -) | stage_enter_ms | first | 5 (0) | 793.8 (793.8–793.9) | 1500 | 28.1 | 0 |
| headless | real | adventure_island | big | s11 (42 · -) | stage_exit_ms | return | 5 (0) | 795.1 (794.8–795.3) | 2000 | 26.5 | 0 |
| headless | real | adventure_island | next | s02 (9 · -) | stage_enter_ms | next | 5 (0) | 795.1 (795.0–795.4) | 1500 | 18.5 | 0 |
| headless | real | adventure_island | next | s02 (9 · -) | stage_exit_ms | return | 5 (0) | 790.2 (790.1–791.0) | 2000 | 25.3 | 0 |
| headless | real | adventure_island | small | s01 (9 · -) | stage_enter_ms | hub | 5 (0) | 794.7 (794.5–795.3) | 1500 | 24.0 | 0 |
| headless | real | mystery_forest | big | s05 (49 · 안개) | stage_enter_ms | first | 5 (0) | 793.8 (793.7–793.9) | 1500 | 32.0 | 0 |
| headless | real | mystery_forest | big | s05 (49 · 안개) | stage_exit_ms | return | 5 (0) | 795.3 (794.9–795.4) | 2000 | 28.0 | 0 |
| headless | real | mystery_forest | next | s08 (30 · -) | stage_enter_ms | next | 5 (0) | 794.9 (794.8–794.9) | 1500 | 26.7 | 0 |
| headless | real | mystery_forest | next | s08 (30 · -) | stage_exit_ms | return | 5 (0) | 790.2 (790.0–790.5) | 2000 | 27.8 | 0 |
| headless | real | mystery_forest | small | s07 (27 · 안개) | stage_enter_ms | hub | 5 (0) | 794.8 (794.6–795.4) | 1500 | 30.9 | 0 |
| headless | real | robo_factory | big | s10 (42 · -) | stage_enter_ms | first | 5 (0) | 793.8 (793.7–794.1) | 1500 | 35.9 | 0 |
| headless | real | robo_factory | big | s10 (42 · -) | stage_exit_ms | return | 5 (0) | 795.0 (792.0–795.1) | 2000 | 60.6 | 0 |
| headless | real | robo_factory | small | s09 (15 · -) | stage_enter_ms | hub | 5 (0) | 795.0 (790.6–795.1) | 1500 | 85.0 | 0 |
| headless | real | robo_factory | small | s09 (15 · -) | stage_exit_ms | return | 5 (0) | 795.0 (793.1–795.0) | 2000 | 26.1 | 0 |
| headless | real | space_adventure | big | s05 (63 · -) | stage_enter_ms | first | 5 (0) | 793.7 (793.5–793.9) | 1500 | 30.4 | 0 |
| headless | real | space_adventure | big | s05 (63 · -) | stage_exit_ms | return | 5 (0) | 790.8 (789.7–791.2) | 2000 | 23.0 | 0 |
| headless | real | space_adventure | next | s02 (30 · -) | stage_enter_ms | next | 5 (0) | 794.9 (794.6–794.9) | 1500 | 24.5 | 0 |
| headless | real | space_adventure | next | s02 (30 · -) | stage_exit_ms | return | 5 (0) | 790.0 (789.9–790.9) | 2000 | 23.5 | 0 |
| headless | real | space_adventure | small | s01 (24 · -) | stage_enter_ms | hub | 5 (0) | 794.7 (794.5–795.0) | 1500 | 27.9 | 0 |
| headless | rehearsal | sky_garden | big | s02 (15 · -) | stage_enter_ms | first | 5 (0) | 794.6 (794.4–794.8) | 1500 | 27.5 | 0 |
| headless | rehearsal | sky_garden | big | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 795.0 (794.9–795.2) | 2000 | 6.2 | 0 |
| headless | rehearsal | sky_garden | next | s02 (15 · -) | stage_enter_ms | next | 5 (0) | 794.9 (794.5–795.0) | 1500 | 20.3 | 0 |
| headless | rehearsal | sky_garden | next | s02 (15 · -) | stage_exit_ms | return | 5 (0) | 790.2 (790.1–790.5) | 2000 | 7.1 | 0 |
| headless | rehearsal | sky_garden | small | s01 (15 · -) | stage_enter_ms | hub | 5 (0) | 794.6 (794.6–795.0) | 1500 | 27.4 | 0 |

## 안개 셰이더 첫 컴파일 끊김(D-098 — 안개 스테이지 진입)

| 창 | 월드 | 안개 스테이지 | 진입 | 프로세스 첫 안개 | 실행 | 전환 ms 중앙값 (최소–최대) | 최대 프레임 ms 중앙값 (최소–최대) | > 100 ms 프레임 합 | 그중 덮개 밖 |
|---|---|---|---|---|---|---|---|---|---|
| headless | mystery_forest | s05 | first | 예 | 5 | 793.8 (793.7–793.9) | 31.3 (31.1–32.0) | 0 | 0 |
| headless | mystery_forest | s07 | hub | 아니오 | 5 | 794.8 (794.6–795.4) | 29.5 (29.3–30.9) | 0 | 0 |

## 부팅 · module_discover_ms(BENCH-08 — 제품 조립 새 ModuleService의 discover_all) · BENCH-05 냉 boot_ms

| 출처 | 묶음(모듈 수) | 창 | 실행 | discover 냉 ms 중앙값 (최소–최대) | discover 온 ms | 셸 boot_ms | 엔진 시작→메뉴 ms | 등록 |
|---|---|---|---|---|---|---|---|---|
| BENCH-05 | real(4) | headless | 20 | — | — | 491.8 (480.2–542.1) | — | 4 |
| BENCH-05 | rehearsal(5) | headless | 5 | — | — | 490.9 (489.1–493.5) | — | 5 |
| BENCH-08 | real(4) | headless | 5 | 65.9 (63.7–66.7) | 64.7 (64.0–67.6) | 478.8 (471.3–484.1) | 1310.0 (1276.0–1344.0) | 4 |
| BENCH-08 | rehearsal(5) | headless | 5 | 67.1 (66.8–70.0) | 67.3 (66.8–67.9) | 481.6 (473.8–482.5) | 1311.0 (1310.0–1327.0) | 5 |

## 월드맵(BENCH-03 — 섬 8개)

| 창(요청) | 실행 | 섬 | 배치 | 쪽 크기 · 쪽 수 | 쪽 넘김 | map_enter_ms | fps_avg 중앙값 | frame p95 / p99 / max ms | 50 ms 끊김 | static 최대 MiB | draw calls 중앙값 | 썸네일(벤치 로드) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|

