# P6 측정 표(p6_tables.py — M4-DEV 참고(기준 기기 아님))

## ④ 조건

| 부분 | 창 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 대본 실패 |
|---|---|---|---|---|---|---|---|
| music | 1920x1080 | 4 | 4 | 4/4 | 4/4 | 15.0 (15.0–15.0) | 없음 |
| status | 1280x720 | 5 | 5 | 5/5 | 5/5 | 15.0 (13.0–15.0) | 없음 |
| status | 1920x1080 | 4 | 4 | 4/4 | 4/4 | 14.5 (13.0–15.0) | 없음 |
| ui | 1280x720 | 5 | 5 | 5/5 | 5/5 | 15.0 (15.0–15.0) | 없음 |
| ui | 1920x1080 | 5 | 5 | 5/5 | 5/5 | 15.0 (15.0–15.0) | 없음 |

- 빌드(결과 build — 실행 수): `15fa4a3 dirty=False source=build_info.json` 23
## ① UI-016 틀

**창 1280x720** (5회 — 최대 · p99 = 실행마다 값의 중앙값 (최소–최대), 틀 수 = 5회 합; 덮개 = 전환 덮개 · 로딩 화면이 덮은 틀)

| 구간 | 종류 | 실행 | 길이 ms 중앙값 | 틀 수(밖) | 최대 ms(밖) | p99 ms(밖) | > 33.3 ms(밖) | > 50 ms(밖) | 덮개 안 틀 수 | 덮개 안 최대 ms | 덮개 안 > 50 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| idle_main | baseline | 5 | 2001.0 | 958 | 14.6 (14.2–17.3) | 14.2 (14.1–15.0) | 0 | 0 | 0 | — | 0 |
| t_main_map | transition | 5 | 1618.1 | 630 | 98.0 (96.0–98.3) | 14.4 (13.9–15.7) | 5 | 5 | 105 | 14.88 | 0 |
| idle_map | baseline | 5 | 2010.6 | 785 | 31.2 (27.7–38.0) | 26.0 (21.6–29.5) | 2 | 0 | 0 | — | 0 |
| t_map_hub | transition | 5 | 2476.1 | 352 | 30.3 (25.5–38.1) | 29.3 (25.4–36.0) | 2 | 0 | 30 | 456.14 | 10 |
| t_hub_stage | transition | 5 | 3010.1 | 501 | 28.3 (28.1–28.5) | 28.0 (27.9–28.2) | 0 | 0 | 59 | 307.99 | 5 |
| puzzle_run | transition | 5 | 984.1 | 200 | 31.6 (29.0–35.2) | 31.2 (27.2–32.7) | 1 | 0 | 0 | — | 0 |
| reward | transition | 5 | 5823.0 | 1182 | 52.1 (48.6–52.2) | 33.8 (30.3–35.9) | 14 | 4 | 0 | — | 0 |
| t_reward_hub | transition | 5 | 2587.2 | 369 | 29.9 (27.9–32.8) | 29.0 (27.7–31.9) | 0 | 0 | 51 | 424.84 | 10 |
| modal_settings_open | modal | 5 | 1590.4 | 279 | 111.5 (110.0–118.8) | 68.7 (58.9–72.5) | 5 | 5 | 0 | — | 0 |
| modal_settings_close | modal | 5 | 1003.5 | 185 | 30.9 (28.5–32.1) | 30.4 (28.4–31.5) | 0 | 0 | 0 | — | 0 |
| modal_character_status_open | modal | 5 | 1524.3 | 277 | 52.4 (51.5–55.9) | 43.1 (39.6–44.7) | 9 | 5 | 0 | — | 0 |
| modal_character_status_close | modal | 5 | 1001.8 | 186 | 29.1 (27.7–30.9) | 28.9 (26.8–30.9) | 0 | 0 | 0 | — | 0 |
| modal_learning_guide_open | modal | 5 | 1545.2 | 278 | 66.8 (64.8–67.9) | 48.0 (42.2–48.2) | 5 | 5 | 0 | — | 0 |
| modal_learning_guide_close | modal | 5 | 1020.7 | 186 | 30.2 (30.0–37.8) | 30.1 (29.6–35.2) | 1 | 0 | 0 | — | 0 |
| modal_break_reminder_open | modal | 5 | 1517.5 | 290 | 32.3 (31.6–40.2) | 31.7 (30.0–35.9) | 2 | 0 | 0 | — | 0 |
| modal_break_reminder_close | modal | 5 | 1003.5 | 186 | 28.8 (26.3–31.6) | 28.7 (26.0–30.6) | 0 | 0 | 0 | — | 0 |
| boko_idle | action | 5 | 2013.8 | 374 | 29.2 (25.8–34.3) | 29.0 (25.6–32.5) | 1 | 0 | 0 | — | 0 |
| boko_walk | action | 5 | 3017.1 | 561 | 29.6 (27.8–35.4) | 29.2 (27.2–34.0) | 2 | 0 | 0 | — | 0 |
| boko_jump | action | 5 | 2548.4 | 478 | 31.4 (29.3–34.0) | 28.9 (27.2–31.3) | 1 | 0 | 0 | — | 0 |
| boko_success | action | 5 | 1521.0 | 285 | 28.8 (24.7–30.7) | 28.7 (24.7–30.7) | 0 | 0 | 0 | — | 0 |
| boko_fail | action | 5 | 1513.7 | 287 | 29.0 (26.4–31.4) | 28.8 (25.1–30.1) | 0 | 0 | 0 | — | 0 |
| notice_achievement | notice | 5 | 3507.5 | 663 | 30.9 (30.4–31.7) | 29.2 (26.8–31.0) | 0 | 0 | 0 | — | 0 |
| notice_bell | notice | 5 | 2535.0 | 477 | 31.0 (26.9–33.2) | 28.9 (25.8–30.9) | 0 | 0 | 0 | — | 0 |

**창 1920x1080** (5회 — 최대 · p99 = 실행마다 값의 중앙값 (최소–최대), 틀 수 = 5회 합; 덮개 = 전환 덮개 · 로딩 화면이 덮은 틀)

| 구간 | 종류 | 실행 | 길이 ms 중앙값 | 틀 수(밖) | 최대 ms(밖) | p99 ms(밖) | > 33.3 ms(밖) | > 50 ms(밖) | 덮개 안 틀 수 | 덮개 안 최대 ms | 덮개 안 > 50 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| idle_main | baseline | 5 | 2006.2 | 956 | 16.5 (14.3–20.3) | 14.7 (14.1–17.0) | 0 | 0 | 0 | — | 0 |
| t_main_map | transition | 5 | 1610.8 | 632 | 97.1 (96.1–98.7) | 14.4 (14.1–15.1) | 5 | 5 | 105 | 17.2 | 0 |
| idle_map | baseline | 5 | 2013.7 | 711 | 37.3 (34.1–37.8) | 27.7 (24.0–34.7) | 7 | 0 | 0 | — | 0 |
| t_map_hub | transition | 5 | 2476.0 | 343 | 31.3 (25.6–38.6) | 30.8 (25.4–36.2) | 5 | 0 | 29 | 461.05 | 10 |
| t_hub_stage | transition | 5 | 3013.6 | 492 | 33.5 (30.1–36.2) | 30.9 (27.3–34.5) | 4 | 0 | 60 | 306.6 | 5 |
| puzzle_run | transition | 5 | 982.2 | 196 | 29.7 (24.9–41.5) | 29.6 (24.9–41.1) | 3 | 0 | 0 | — | 0 |
| reward | transition | 5 | 5823.0 | 1175 | 52.1 (45.1–52.1) | 36.3 (29.0–38.3) | 17 | 4 | 0 | — | 0 |
| t_reward_hub | transition | 5 | 2600.9 | 366 | 30.8 (27.6–31.3) | 30.0 (27.4–30.8) | 0 | 0 | 50 | 383.45 | 10 |
| modal_settings_open | modal | 5 | 1600.7 | 271 | 109.7 (107.0–116.1) | 69.8 (58.4–79.7) | 21 | 5 | 0 | — | 0 |
| modal_settings_close | modal | 5 | 1007.0 | 179 | 30.7 (27.4–44.6) | 30.6 (26.7–43.9) | 17 | 0 | 0 | — | 0 |
| modal_character_status_open | modal | 5 | 1521.0 | 267 | 59.0 (55.9–69.7) | 44.6 (42.6–67.8) | 25 | 6 | 0 | — | 0 |
| modal_character_status_close | modal | 5 | 1013.5 | 180 | 30.9 (25.2–39.9) | 30.7 (25.1–39.6) | 20 | 0 | 0 | — | 0 |
| modal_learning_guide_open | modal | 5 | 1555.9 | 269 | 67.6 (63.3–75.1) | 49.7 (40.6–60.3) | 21 | 5 | 0 | — | 0 |
| modal_learning_guide_close | modal | 5 | 1014.0 | 182 | 30.4 (26.9–49.2) | 30.4 (26.3–47.3) | 8 | 0 | 0 | — | 0 |
| modal_break_reminder_open | modal | 5 | 1530.4 | 285 | 36.7 (29.6–48.5) | 35.0 (28.5–44.5) | 10 | 0 | 0 | — | 0 |
| modal_break_reminder_close | modal | 5 | 1007.1 | 183 | 30.7 (29.6–35.0) | 30.6 (29.2–34.1) | 1 | 0 | 0 | — | 0 |
| boko_idle | action | 5 | 2012.6 | 360 | 31.3 (31.0–41.8) | 30.9 (30.4–37.8) | 14 | 0 | 0 | — | 0 |
| boko_walk | action | 5 | 3020.9 | 528 | 36.4 (31.5–45.4) | 36.0 (30.8–42.3) | 67 | 0 | 0 | — | 0 |
| boko_jump | action | 5 | 2537.6 | 461 | 34.8 (29.6–35.9) | 29.5 (28.7–35.4) | 19 | 0 | 0 | — | 0 |
| boko_success | action | 5 | 1507.6 | 278 | 30.8 (27.7–33.1) | 30.1 (27.6–31.0) | 0 | 0 | 0 | — | 0 |
| boko_fail | action | 5 | 1503.0 | 277 | 30.4 (29.2–32.0) | 29.3 (28.9–30.4) | 0 | 0 | 0 | — | 0 |
| notice_achievement | notice | 5 | 3507.0 | 648 | 29.8 (29.4–36.8) | 29.1 (28.1–33.4) | 2 | 0 | 0 | — | 0 |
| notice_bell | notice | 5 | 2542.2 | 465 | 32.1 (30.6–42.0) | 31.4 (29.5–37.8) | 4 | 0 | 0 | — | 0 |

- 대본 확인(실행마다): 1280x720|bell_picked = [True, True, True, True, True] · 1280x720|reference_run = ['ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s'] · 1280x720|reward_anim_ms = [4771, 4821, 4802, 4808, 4809] · 1280x720|toast_achievement = ['core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run'] · 1280x720|walk_distance_m = [7.45, 7.45, 7.55, 7.45, 7.5] · 1920x1080|bell_picked = [True, True, True, True, True] · 1920x1080|reference_run = ['ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s', 'ENDING 0.9s'] · 1920x1080|reward_anim_ms = [4768, 4792, 4809, 4826, 4819] · 1920x1080|toast_achievement = ['core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run', 'core.ach_first_run'] · 1920x1080|walk_distance_m = [7.5, 7.5, 7.5, 7.5, 7.5]

## ② 보코 상태 열고 닫기

| 창 | 바탕 | 실행 | resource_count 처음 → 열림 → 닫힘 마지막 (5회 중앙값) | 닫힘 10번이 처음 ±2 안 | node 처음 → 열림 → 닫힘 | object 처음 → 닫힘 | static MiB 처음 → 닫힘 마지막 | RSS MiB 처음 → 열림 최대 → 닫힘 마지막 | SubViewport 열림 → 닫힘 | 미리보기 해제(뷰포트 · 리그) | 열림 틀 최대 ms(밖) · > 33.3 · > 50 | 닫힘 틀 최대 ms · > 50 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720 | 허브 | 5 | 328.0 → 340.0 → 328.0 | 50/50 (차 최소 0 · 최대 0) | 569.0 → 701.0 → 569.0 | 3425.0 → 3432.0 | 0.0 → 0.0 | 374.8 → 382.6 → 378.1 | 1 → 0 | 50/50 · 50/50 | 66.5 · 129 · 8 | 61.65 · 2 |
| 1280x720 | 월드맵 | 5 | 333.0 → 339.0 → 332.0 | 50/50 (차 최소 -1 · 최대 0) | 132.0 → 259.0 → 127.0 | 2771.0 → 2759.0 | 0.0 → 0.0 | 340.8 → 354.1 → 353.2 | 1 → 0 | 50/50 · 50/50 | 206.34 · 99 · 52 | 53.48 · 1 |
| 1920x1080 | 허브 | 4 | 328.0 → 340.0 → 328.0 | 40/40 (차 최소 0 · 최대 0) | 569.0 → 701.0 → 569.0 | 3425.0 → 3432.0 | 0.0 → 0.0 | 374.3 → 380.8 → 379.5 | 1 → 0 | 40/40 · 40/40 | 56.23 · 51 · 5 | 44.29 · 0 |
| 1920x1080 | 월드맵 | 4 | 333.0 → 339.0 → 332.0 | 40/40 (차 최소 -1 · 최대 0) | 132.0 → 259.0 → 127.0 | 2770.0 → 2758.0 | 0.0 → 0.0 | 340.6 → 354.2 → 353.2 | 1 → 0 | 40/40 · 40/40 | 196.55 · 81 · 42 | 46.95 · 0 |

- 1920x1080 20261218T140939Z-BENCH-05p6_status-r4-real_use-1920-low 검사점 흐름(resource_count · RSS MiB): map_before 333/340.5 · map_open_01 340/350.8 · map_closed_01 333/349.8 · map_open_02 340/351.4 · map_closed_02 333/350.4 · map_open_03 340/351.6 · map_closed_03 333/350.7 · map_open_04 340/352.0 · map_closed_04 333/351.1 · map_open_05 339/352.7 · map_closed_05 332/351.7 · map_open_06 339/353.2 · map_closed_06 332/352.2 · map_open_07 339/353.4 · map_closed_07 332/352.5 · map_open_08 339/353.7 · map_closed_08 332/352.7 · map_open_09 339/353.9 · map_closed_09 332/353.0 · map_open_10 339/354.2 · map_closed_10 332/353.2 · hub_before 328/374.3 · hub_open_01 340/379.0 · hub_closed_01 328/377.7 · hub_open_02 340/379.2 · hub_closed_02 328/377.8 · hub_open_03 340/379.2 · hub_closed_03 328/377.9 · hub_open_04 340/379.3 · hub_closed_04 328/377.9 · hub_open_05 340/379.3 · hub_closed_05 328/377.9 · hub_open_06 340/379.5 · hub_closed_06 328/378.2 · hub_open_07 340/379.5 · hub_closed_07 328/378.2 · hub_open_08 340/379.5 · hub_closed_08 328/378.2 · hub_open_09 340/379.5 · hub_closed_09 328/378.2 · hub_open_10 340/379.8 · hub_closed_10 328/378.5
- 1280x720 20261218T141707Z-BENCH-05p6_status-r5-real_use-1280-low 검사점 흐름(resource_count · RSS MiB): map_before 333/340.8 · map_open_01 340/351.2 · map_closed_01 333/350.1 · map_open_02 340/352.1 · map_closed_02 333/351.1 · map_open_03 340/352.4 · map_closed_03 333/351.4 · map_open_04 340/352.8 · map_closed_04 333/351.8 · map_open_05 339/352.9 · map_closed_05 332/351.9 · map_open_06 339/353.1 · map_closed_06 332/352.2 · map_open_07 339/353.4 · map_closed_07 332/352.4 · map_open_08 339/353.7 · map_closed_08 332/352.8 · map_open_09 339/353.9 · map_closed_09 332/352.9 · map_open_10 339/354.1 · map_closed_10 332/353.2 · hub_before 328/374.3 · hub_open_01 340/379.0 · hub_closed_01 328/377.7 · hub_open_02 340/379.1 · hub_closed_02 328/377.8 · hub_open_03 340/379.1 · hub_closed_03 328/377.8 · hub_open_04 340/379.2 · hub_closed_04 328/377.8 · hub_open_05 340/379.2 · hub_closed_05 328/377.8 · hub_open_06 340/379.2 · hub_closed_06 328/377.9 · hub_open_07 340/379.3 · hub_closed_07 328/377.9 · hub_open_08 340/379.3 · hub_closed_08 328/377.9 · hub_open_09 340/379.3 · hub_closed_09 328/377.9 · hub_open_10 340/379.4 · hub_closed_10 328/378.1

## ③ 음악

| 검사점 | 재생 곡 | RSS MiB 중앙값 (최소–최대) | 처음(menu) 대비 RSS 차 중앙값 | static MiB 중앙값 | resource_count 중앙값 | 캐시에 든 곡 수 |
|---|---|---|---|---|---|---|
| menu | core.music.title | 334.2 (334.1–335.8) | 0.0 | 0.0 | 322.0 | 1.0 |
| map_start | core.music.title | 340.4 (340.1–342.1) | 6.1 | 0.0 | 333.0 | 1.0 |
| switch_core.music.island | core.music.island | 340.9 (340.5–342.7) | 6.6 | 0.0 | 335.0 | 2.0 |
| back_from_core.music.island | core.music.title | 341.1 (340.7–342.9) | 6.8 | 0.0 | 335.0 | 2.0 |
| switch_core.music.factory | core.music.factory | 342.1 (341.7–343.9) | 7.9 | 0.0 | 337.0 | 3.0 |
| back_from_core.music.factory | core.music.title | 342.4 (341.9–344.1) | 8.1 | 0.0 | 337.0 | 3.0 |
| switch_core.music.forest | core.music.forest | 344.6 (344.2–346.5) | 10.4 | 0.0 | 339.0 | 4.0 |
| back_from_core.music.forest | core.music.title | 344.8 (344.3–346.6) | 10.6 | 0.0 | 339.0 | 4.0 |
| switch_core.music.space | core.music.space | 347.4 (346.9–349.1) | 13.1 | 0.0 | 341.0 | 5.0 |
| back_from_core.music.space | core.music.title | 347.5 (347.0–349.2) | 13.2 | 0.0 | 340.0 | 5.0 |
| hub_adventure_island_l1 | core.music.island | 376.9 (375.9–378.3) | 42.4 | 0.0 | 334.0 | 5.0 |
| puzzle_adventure_island_l1 | core.music.island | 383.7 (383.1–385.4) | 49.3 | 0.0 | 380.0 | 5.0 |
| map_after_adventure_island_l1 | core.music.title | 384.5 (326.5–386.0) | 50.1 | 0.0 | 342.0 | 5.0 |
| hub_robo_factory_l1 | core.music.factory | 389.5 (326.8–392.5) | 55.2 | 0.0 | 336.0 | 5.0 |
| puzzle_robo_factory_l1 | core.music.factory | 392.9 (301.5–395.8) | 58.6 | 0.0 | 388.0 | 5.0 |
| map_after_robo_factory_l1 | core.music.title | 390.9 (300.6–394.0) | 56.7 | 0.0 | 342.0 | 5.0 |
| hub_mystery_forest_l1 | core.music.forest | 394.5 (304.4–397.7) | 60.3 | 0.0 | 334.0 | 5.0 |
| puzzle_mystery_forest_l1 | core.music.forest | 396.5 (306.6–399.8) | 62.2 | 0.0 | 386.0 | 5.0 |
| map_after_mystery_forest_l1 | core.music.title | 394.6 (305.1–397.8) | 60.4 | 0.0 | 342.0 | 5.0 |
| hub_space_adventure_l1 | core.music.space | 396.6 (307.1–399.6) | 62.4 | 0.0 | 334.0 | 5.0 |
| puzzle_space_adventure_l1 | core.music.space | 401.3 (312.5–404.3) | 67.0 | 0.0 | 396.0 | 5.0 |
| map_after_space_adventure_l1 | core.music.title | 398.0 (309.1–400.9) | 63.7 | 0.0 | 342.0 | 5.0 |
| map_end_loop1 | core.music.title | 398.0 (309.1–400.9) | 63.8 | 0.0 | 342.0 | 5.0 |
| hub_adventure_island_l2 | core.music.island | 400.2 (311.3–403.1) | 66.0 | 0.0 | 334.0 | 5.0 |
| puzzle_adventure_island_l2 | core.music.island | 402.2 (313.2–405.2) | 68.0 | 0.0 | 380.0 | 5.0 |
| map_after_adventure_island_l2 | core.music.title | 400.5 (311.2–403.5) | 66.2 | 0.0 | 342.0 | 5.0 |
| hub_robo_factory_l2 | core.music.factory | 404.2 (314.9–407.2) | 69.9 | 0.0 | 336.0 | 5.0 |
| puzzle_robo_factory_l2 | core.music.factory | 405.6 (316.3–408.6) | 71.3 | 0.0 | 388.0 | 5.0 |
| map_after_robo_factory_l2 | core.music.title | 404.3 (314.8–407.2) | 70.0 | 0.0 | 342.0 | 5.0 |
| hub_mystery_forest_l2 | core.music.forest | 408.1 (318.8–410.8) | 73.8 | 0.0 | 334.0 | 5.0 |
| puzzle_mystery_forest_l2 | core.music.forest | 410.0 (320.8–412.8) | 75.8 | 0.0 | 386.0 | 5.0 |
| map_after_mystery_forest_l2 | core.music.title | 408.4 (319.0–411.3) | 74.2 | 0.0 | 342.0 | 5.0 |
| hub_space_adventure_l2 | core.music.space | 411.2 (320.8–413.3) | 76.7 | 0.0 | 334.0 | 5.0 |
| puzzle_space_adventure_l2 | core.music.space | 415.6 (325.0–417.9) | 81.2 | 0.0 | 396.0 | 5.0 |
| map_after_space_adventure_l2 | core.music.title | 411.4 (321.7–413.6) | 76.8 | 0.0 | 342.0 | 5.0 |
| map_end_loop2 | core.music.title | 411.4 (321.7–413.6) | 76.8 | 0.0 | 342.0 | 5.0 |

| 곡 | 경로 | 자원 종류 | 압축 패킷 바이트(메모리에 쥔 것) | 길이 s | Core 범위(세션 내내 캐시) |
|---|---|---|---|---|---|
| core.music.factory | res://assets/audio/music/factory.ogg | AudioStreamOggVorbis | 920913 | 65.14 | True |
| core.music.forest | res://assets/audio/music/forest.ogg | AudioStreamOggVorbis | 1978138 | 82.29 | True |
| core.music.island | res://assets/audio/music/island.ogg | AudioStreamOggVorbis | 351985 | 51.69 | True |
| core.music.space | res://assets/audio/music/space.ogg | AudioStreamOggVorbis | 2197020 | 64.0 | True |
| core.music.title | res://assets/audio/music/title.ogg | AudioStreamOggVorbis | 2063502 | 60.63 | True |

| 곡 바뀜 | 곡 | 횟수 | 0.5 s 안 최대 틀 ms 중앙값 (최소–최대) | 덮개가 덮은 틀이 있었나(횟수) |
|---|---|---|---|---|
| flow(전환 중) | core.music.factory | 8 | 383.4 (373.1–438.7) | 8/8 |
| flow(전환 중) | core.music.forest | 8 | 379.7 (376.3–393.7) | 8/8 |
| flow(전환 중) | core.music.island | 8 | 424.7 (373.2–463.2) | 8/8 |
| flow(전환 중) | core.music.space | 8 | 378.8 (372.8–390.2) | 8/8 |
| flow(전환 중) | core.music.title | 32 | 48.4 (44.9–55.3) | 32/32 |
| switch(월드맵, 흐름 없이) | core.music.factory | 4 | 35.8 (34.0–36.3) | 0/4 |
| switch(월드맵, 흐름 없이) | core.music.forest | 4 | 35.5 (33.8–38.4) | 0/4 |
| switch(월드맵, 흐름 없이) | core.music.island | 4 | 32.4 (32.2–32.6) | 0/4 |
| switch(월드맵, 흐름 없이) | core.music.space | 4 | 37.2 (34.7–41.0) | 0/4 |
| switch(월드맵, 흐름 없이) | core.music.title | 16 | 32.5 (31.3–39.0) | 0/16 |

| 구간 | 실행 | 최대 ms(밖) 중앙값 (최소–최대) | > 33.3(밖) 합 | > 50(밖) 합 | 덮개 안 최대 ms | 덮개 안 > 50 합 |
|---|---|---|---|---|---|---|
| music_switch_island | 4 | 32.4 (32.2–32.6) | 0 | 0 | — | 0 |
| music_back_island | 4 | 32.0 (31.3–39.0) | 1 | 0 | — | 0 |
| music_switch_factory | 4 | 35.8 (34.0–36.3) | 4 | 0 | — | 0 |
| music_back_factory | 4 | 31.5 (31.3–34.3) | 1 | 0 | — | 0 |
| music_switch_forest | 4 | 35.5 (33.8–38.4) | 4 | 0 | — | 0 |
| music_back_forest | 4 | 33.5 (31.8–36.8) | 2 | 0 | — | 0 |
| music_switch_space | 4 | 37.2 (34.7–41.0) | 4 | 0 | — | 0 |
| music_back_space | 4 | 32.6 (32.3–34.2) | 1 | 0 | — | 0 |
| flow_hub_adventure_island_l1 | 4 | 32.4 (31.8–33.7) | 2 | 0 | 463.24 | 8 |
| flow_puzzle_adventure_island_l1 | 4 | 36.1 (35.9–43.9) | 6 | 0 | 326.71 | 4 |
| flow_hub_back_adventure_island_l1 | 4 | 33.9 (32.8–35.3) | 2 | 0 | 421.78 | 8 |
| flow_map_adventure_island_l1 | 4 | 46.7 (44.9–48.5) | 6 | 0 | 27.8 | 0 |
| flow_hub_robo_factory_l1 | 4 | 34.3 (32.5–36.3) | 5 | 0 | 428.64 | 8 |
| flow_puzzle_robo_factory_l1 | 4 | 39.5 (35.7–41.7) | 6 | 0 | 400.55 | 4 |
| flow_hub_back_robo_factory_l1 | 4 | 37.2 (33.1–43.9) | 14 | 0 | 477.56 | 8 |
| flow_map_robo_factory_l1 | 4 | 48.3 (46.6–51.4) | 6 | 1 | 28.48 | 0 |
| flow_hub_mystery_forest_l1 | 4 | 34.8 (32.5–53.1) | 6 | 2 | 393.71 | 8 |
| flow_puzzle_mystery_forest_l1 | 4 | 37.1 (35.1–41.4) | 4 | 0 | 312.54 | 4 |
| flow_hub_back_mystery_forest_l1 | 4 | 34.5 (32.5–35.9) | 3 | 0 | 436.12 | 8 |
| flow_map_mystery_forest_l1 | 4 | 48.4 (48.3–49.1) | 5 | 0 | 27.93 | 0 |
| flow_hub_space_adventure_l1 | 4 | 35.4 (34.1–36.6) | 11 | 0 | 390.24 | 8 |
| flow_puzzle_space_adventure_l1 | 4 | 38.2 (36.0–48.9) | 8 | 0 | 447.98 | 4 |
| flow_hub_back_space_adventure_l1 | 4 | 33.7 (33.3–36.2) | 6 | 0 | 424.13 | 8 |
| flow_map_space_adventure_l1 | 4 | 48.4 (48.2–48.4) | 4 | 0 | 35.93 | 0 |
| flow_hub_adventure_island_l2 | 4 | 40.0 (39.1–47.4) | 5 | 0 | 393.75 | 8 |
| flow_puzzle_adventure_island_l2 | 4 | 36.3 (35.9–54.1) | 6 | 1 | 347.26 | 4 |
| flow_hub_back_adventure_island_l2 | 4 | 33.3 (32.6–42.6) | 3 | 0 | 436.14 | 8 |
| flow_map_adventure_island_l2 | 4 | 48.4 (48.3–51.6) | 6 | 1 | 27.83 | 0 |
| flow_hub_robo_factory_l2 | 4 | 35.1 (33.9–38.1) | 13 | 0 | 438.7 | 8 |
| flow_puzzle_robo_factory_l2 | 4 | 40.4 (38.8–46.0) | 8 | 0 | 412.71 | 4 |
| flow_hub_back_robo_factory_l2 | 4 | 34.3 (32.5–38.2) | 6 | 0 | 397.06 | 8 |
| flow_map_robo_factory_l2 | 4 | 48.4 (48.3–48.7) | 5 | 0 | 27.59 | 0 |
| flow_hub_mystery_forest_l2 | 4 | 35.2 (32.9–35.8) | 4 | 0 | 393.64 | 8 |
| flow_puzzle_mystery_forest_l2 | 4 | 36.0 (35.5–38.2) | 4 | 0 | 309.1 | 4 |
| flow_hub_back_mystery_forest_l2 | 4 | 33.9 (33.0–37.8) | 3 | 0 | 408.13 | 8 |
| flow_map_mystery_forest_l2 | 4 | 48.3 (48.2–55.3) | 4 | 1 | 29.62 | 0 |
| flow_hub_space_adventure_l2 | 4 | 34.3 (32.4–37.2) | 4 | 0 | 387.45 | 8 |
| flow_puzzle_space_adventure_l2 | 4 | 36.4 (35.5–36.6) | 4 | 0 | 395.89 | 4 |
| flow_hub_back_space_adventure_l2 | 4 | 33.2 (33.1–34.2) | 1 | 0 | 394.18 | 8 |
| flow_map_space_adventure_l2 | 4 | 46.5 (44.9–48.3) | 5 | 0 | 28.1 | 0 |

