# 회귀 비교 ab_window (p6_regression.py — M4-DEV 참고(기준 기기 아님) · 같은 기기 상대 비교, 나빠짐 > 10 % = **표시**)

| 열쇠 | 전 중앙값 (n) | 후 중앙값 (n) | 차 % | 나빠짐 > 10 % |
|---|---|---|---|---|
| BENCH-00 · empty · real_use · 1280x720 · low · 0.75 · draw_calls_med | 0.0 (3) | 0.0 (3) | — |  |
| BENCH-00 · empty · real_use · 1280x720 · low · 0.75 · fps_avg | 51.46 (3) | 51.34 (3) | -0.2 |  |
| BENCH-00 · empty · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 24.99 (3) | 24.99 (3) | +0.0 |  |
| BENCH-00 · empty · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 26.99 (3) | 27.22 (3) | +0.9 |  |
| BENCH-01 · bench_puzzle:A:run · real_use · 1280x720 · low · 0.75 · draw_calls_med | 501.0 (3) | 558.0 (3) | +11.4 | **예** |
| BENCH-01 · bench_puzzle:A:run · real_use · 1280x720 · low · 0.75 · fps_avg | 50.19 (3) | 39.23 (3) | -21.8 | **예** |
| BENCH-01 · bench_puzzle:A:run · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 24.99 (3) | 25.59 (3) | +2.4 |  |
| BENCH-01 · bench_puzzle:A:run · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 29.29 (3) | 33.34 (3) | +13.8 | **예** |
| BENCH-02 · bench_hub · headroom · 1280x720 · low · 1.0 · draw_calls_med | 84.0 (3) | 87.0 (3) | +3.6 |  |
| BENCH-02 · bench_hub · headroom · 1280x720 · low · 1.0 · fps_avg | 863.85 (3) | 860.42 (3) | -0.4 |  |
| BENCH-02 · bench_hub · headroom · 1280x720 · low · 1.0 · frame_ms_p50 | 0.97 (3) | 0.97 (3) | +0.0 |  |
| BENCH-02 · bench_hub · headroom · 1280x720 · low · 1.0 · frame_ms_p95 | 3.12 (3) | 3.14 (3) | +0.6 |  |
| BENCH-02 · bench_hub · real_use · 1280x720 · low · 0.75 · draw_calls_med | 72.0 (3) | 74.0 (3) | +2.8 |  |
| BENCH-02 · bench_hub · real_use · 1280x720 · low · 0.75 · fps_avg | 53.69 (3) | 53.55 (3) | -0.3 |  |
| BENCH-02 · bench_hub · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 24.8 (3) | 24.81 (3) | +0.0 |  |
| BENCH-02 · bench_hub · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 25.62 (3) | 25.55 (3) | -0.3 |  |
| BENCH-03 · bench_worldmap · real_use · 1280x720 · low · 0.75 · draw_calls_med | 67.0 (3) | 73.0 (3) | +9.0 |  |
| BENCH-03 · bench_worldmap · real_use · 1280x720 · low · 0.75 · fps_avg | 46.43 (3) | 48.86 (3) | +5.2 |  |
| BENCH-03 · bench_worldmap · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.0 (3) | 25.0 (3) | +0.0 |  |
| BENCH-03 · bench_worldmap · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 28.52 (3) | 28.5 (3) | -0.1 |  |
| BENCH-03 · bench_worldmap · real_use · 1280x720 · low · 0.75 · map_enter_ms | 616.6 (3) | 603.0 (3) | -2.2 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · first · adventure_island.s01 · ms | 961.0 (3) | 961.0 (3) | +0.0 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · adventure_island · stage_exit_ms · return · adventure_island.s01 · ms | 1044.0 (3) | 1058.1 (3) | +1.4 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · adventure_island · world_enter_ms · first · ms | 927.8 (3) | 927.9 (3) | +0.0 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · boot_ms | 507.5 (3) | 527.0 (3) | +3.8 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · draw_calls_med | 66.0 (3) | 76.0 (3) | +15.2 | **예** |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · fps_avg | 40.36 (3) | 40.02 (3) | -0.8 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.06 (3) | 25.1 (3) | +0.2 |  |
| BENCH-05 · bench_transition · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 26.44 (3) | 27.82 (3) | +5.2 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · map_enter_ms · from_hub · ms | 597.95 (2) | 590.45 (2) | -1.3 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · first · adventure_island.s11 · ms | 956.5 (2) | 964.9 (2) | +0.9 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · hub · adventure_island.s01 · ms | 932.35 (2) | 962.8 (2) | +3.3 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · next · adventure_island.s02 · ms | 947.5 (2) | 954.9 (2) | +0.8 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · stage_exit_ms · return · adventure_island.s02 · ms | 960.65 (2) | 989.6 (2) | +3.0 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · stage_exit_ms · return · adventure_island.s11 · ms | 1027.95 (2) | 1026.95 (2) | -0.1 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · adventure_island · world_enter_ms · first · ms | 902.8 (2) | 918.8 (2) | +1.8 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · boot_ms | 497.25 (2) | 542.15 (2) | +9.0 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · draw_calls_med | 99.0 (2) | 120.0 (2) | +21.2 | **예** |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · fps_avg | 475.94 (2) | 257.68 (2) | -45.9 | **예** |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · frame_ms_p50 | 1.78 (2) | 3.45 (2) | +93.8 | **예** |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · frame_ms_p95 | 4.21 (2) | 5.96 (2) | +41.6 | **예** |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · robo_factory · rss_after_cross_mib | 380.3 (2) | 399.15 (2) | +5.0 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · headroom · 1280x720 · low · 0.75 · robo_factory · world_enter_ms · cross · ms | 849.05 (2) | 847.75 (2) | -0.2 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · map_enter_ms · from_hub · ms | 630.65 (2) | 637.55 (2) | +1.1 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · first · adventure_island.s11 · ms | 942.45 (2) | 961.8 (2) | +2.1 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · hub · adventure_island.s01 · ms | 1001.75 (2) | 985.85 (2) | -1.6 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · stage_enter_ms · next · adventure_island.s02 · ms | 988.7 (2) | 994.55 (2) | +0.6 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · stage_exit_ms · return · adventure_island.s02 · ms | 996.65 (2) | 998.0 (2) | +0.1 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · stage_exit_ms · return · adventure_island.s11 · ms | 1056.0 (2) | 1035.6 (2) | -1.9 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · adventure_island · world_enter_ms · first · ms | 900.7 (2) | 897.45 (2) | -0.4 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · boot_ms | 513.4 (2) | 547.15 (2) | +6.6 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · draw_calls_med | 99.0 (2) | 120.0 (2) | +21.2 | **예** |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · fps_avg | 39.27 (2) | 36.63 (2) | -6.7 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.1 (2) | 27.53 (2) | +9.7 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 30.17 (2) | 31.15 (2) | +3.2 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · robo_factory · rss_after_cross_mib | 380.9 (2) | 398.7 (2) | +4.7 |  |
| BENCH-05 · bench_worlds:adventure_island>robo_factory · real_use · 1280x720 · low · 0.75 · robo_factory · world_enter_ms · cross · ms | 885.9 (2) | 876.05 (2) | -1.1 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · boot_ms | 501.3 (2) | 546.5 (2) | +9.0 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · draw_calls_med | 72.0 (2) | 86.0 (2) | +19.4 | **예** |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · fps_avg | 40.1 (2) | 39.29 (2) | -2.0 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.07 (2) | 25.12 (2) | +0.2 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 26.99 (2) | 29.27 (2) | +8.4 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · map_enter_ms · from_hub · ms | 619.65 (2) | 646.5 (2) | +4.3 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · stage_enter_ms · first · mystery_forest.s05 · ms | 1018.6 (2) | 1028.1 (2) | +0.9 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · stage_enter_ms · hub · mystery_forest.s07 · ms | 986.5 (2) | 1011.1 (2) | +2.5 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · stage_enter_ms · next · mystery_forest.s08 · ms | 996.4 (2) | 1011.2 (2) | +1.5 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · stage_exit_ms · return · mystery_forest.s05 · ms | 1089.15 (2) | 1083.25 (2) | -0.5 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · stage_exit_ms · return · mystery_forest.s08 · ms | 1005.0 (2) | 1011.05 (2) | +0.6 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · mystery_forest · world_enter_ms · first · ms | 895.25 (2) | 916.4 (2) | +2.4 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · space_adventure · rss_after_cross_mib | 380.6 (2) | 401.9 (2) | +5.6 |  |
| BENCH-05 · bench_worlds:mystery_forest>space_adventure · real_use · 1280x720 · low · 0.75 · space_adventure · world_enter_ms · cross · ms | 875.7 (2) | 891.85 (2) | +1.8 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · boot_ms | 497.0 (2) | 536.55 (2) | +8.0 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · draw_calls_med | 86.0 (2) | 97.0 (2) | +12.8 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · fps_avg | 491.02 (2) | 340.31 (2) | -30.7 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · frame_ms_p50 | 1.73 (2) | 2.51 (2) | +45.1 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · frame_ms_p95 | 4.05 (2) | 5.12 (2) | +26.4 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · mystery_forest · rss_after_cross_mib | 375.4 (2) | 394.95 (2) | +5.2 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · mystery_forest · world_enter_ms · cross · ms | 856.5 (2) | 828.3 (2) | -3.3 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · map_enter_ms · from_hub · ms | 598.0 (2) | 595.6 (2) | -0.4 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · stage_enter_ms · first · robo_factory.s10 · ms | 1048.25 (2) | 1041.0 (2) | -0.7 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · stage_enter_ms · hub · robo_factory.s09 · ms | 1044.7 (2) | 1051.7 (2) | +0.7 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · stage_exit_ms · return · robo_factory.s09 · ms | 1051.6 (2) | 1026.4 (2) | -2.4 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · stage_exit_ms · return · robo_factory.s10 · ms | 1066.05 (2) | 1053.85 (2) | -1.1 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · headroom · 1280x720 · low · 0.75 · robo_factory · world_enter_ms · first · ms | 926.1 (2) | 931.5 (2) | +0.6 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · boot_ms | 508.95 (2) | 554.05 (2) | +8.9 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · draw_calls_med | 86.0 (2) | 97.0 (2) | +12.8 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · fps_avg | 39.9 (2) | 38.28 (2) | -4.1 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.05 (2) | 25.4 (2) | +1.4 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 26.85 (2) | 31.02 (2) | +15.5 | **예** |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · mystery_forest · rss_after_cross_mib | 375.9 (2) | 395.55 (2) | +5.2 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · mystery_forest · world_enter_ms · cross · ms | 898.4 (2) | 881.35 (2) | -1.9 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · map_enter_ms · from_hub · ms | 649.65 (2) | 640.05 (2) | -1.5 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · stage_enter_ms · first · robo_factory.s10 · ms | 1031.4 (2) | 1036.35 (2) | +0.5 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · stage_enter_ms · hub · robo_factory.s09 · ms | 1083.85 (2) | 1054.45 (2) | -2.7 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · stage_exit_ms · return · robo_factory.s09 · ms | 1081.2 (2) | 1083.55 (2) | +0.2 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · stage_exit_ms · return · robo_factory.s10 · ms | 1090.95 (2) | 1074.15 (2) | -1.5 |  |
| BENCH-05 · bench_worlds:robo_factory>mystery_forest · real_use · 1280x720 · low · 0.75 · robo_factory · world_enter_ms · first · ms | 894.5 (2) | 895.85 (2) | +0.2 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · adventure_island · rss_after_cross_mib | 375.5 (2) | 395.35 (2) | +5.3 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · adventure_island · world_enter_ms · cross · ms | 869.85 (2) | 880.15 (2) | +1.2 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · boot_ms | 518.6 (2) | 563.25 (2) | +8.6 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · draw_calls_med | 69.0 (2) | 81.0 (2) | +17.4 | **예** |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · fps_avg | 38.49 (2) | 39.6 (2) | +2.9 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · frame_ms_p50 | 25.13 (2) | 25.12 (2) | -0.0 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · frame_ms_p95 | 30.26 (2) | 28.65 (2) | -5.3 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · map_enter_ms · from_hub · ms | 632.05 (2) | 639.8 (2) | +1.2 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · stage_enter_ms · first · space_adventure.s05 · ms | 957.45 (2) | 953.2 (2) | -0.4 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · stage_enter_ms · hub · space_adventure.s01 · ms | 1019.55 (2) | 1021.0 (2) | +0.1 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · stage_enter_ms · next · space_adventure.s02 · ms | 973.9 (2) | 994.25 (2) | +2.1 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · stage_exit_ms · return · space_adventure.s02 · ms | 1063.8 (2) | 1073.6 (2) | +0.9 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · stage_exit_ms · return · space_adventure.s05 · ms | 1017.0 (2) | 1025.2 (2) | +0.8 |  |
| BENCH-05 · bench_worlds:space_adventure>adventure_island · real_use · 1280x720 · low · 0.75 · space_adventure · world_enter_ms · first · ms | 894.7 (2) | 902.75 (2) | +0.9 |  |
| BENCH-09 · bench_puzzle:A:edit · headroom · 1280x720 · low · 0.75 · draw_calls_med | 477.0 (3) | 269.0 (3) | -43.6 |  |
| BENCH-09 · bench_puzzle:A:edit · headroom · 1280x720 · low · 0.75 · fps_avg | 436.52 (3) | 205.28 (3) | -53.0 | **예** |
| BENCH-09 · bench_puzzle:A:edit · headroom · 1280x720 · low · 0.75 · frame_ms_p50 | 1.98 (3) | 4.51 (3) | +127.8 | **예** |
| BENCH-09 · bench_puzzle:A:edit · headroom · 1280x720 · low · 0.75 · frame_ms_p95 | 4.52 (3) | 7.12 (3) | +57.5 | **예** |
| BENCH-09 · bench_puzzle:A:run · headroom · 1280x720 · low · 0.75 · draw_calls_med | 501.0 (3) | 558.0 (3) | +11.4 | **예** |
| BENCH-09 · bench_puzzle:A:run · headroom · 1280x720 · low · 0.75 · fps_avg | 351.66 (3) | 171.83 (3) | -51.1 | **예** |
| BENCH-09 · bench_puzzle:A:run · headroom · 1280x720 · low · 0.75 · frame_ms_p50 | 2.44 (3) | 5.3 (3) | +117.2 | **예** |
| BENCH-09 · bench_puzzle:A:run · headroom · 1280x720 · low · 0.75 · frame_ms_p95 | 4.96 (3) | 8.72 (3) | +75.8 | **예** |

- 비교한 칸 119 · 둘 다 값 있음 118 · **나빠짐 > 10 % 24**
