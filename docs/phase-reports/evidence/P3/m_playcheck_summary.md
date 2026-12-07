# 자동 대리 점검 요약 — 20261207T155034Z-faeb934

커밋 `faeb934`(dirty=True) · 4.7.2.stable.official.ed1daf0bf · 창 1280x720 · 모드 mutation scripts bot

## 실행

| 모드 | 끝남 | 게임 분 | 벽시계 s | 프레임 | 스크린샷 | 다시 누른 키 |
|---|---|---|---|---|---|---|
| bot_s11 | True | 10.1 | 62.4 | 36355 | 19 | 0 |
| mutation | True | 1.31 | 7.3 | 4711 | 22 | 0 |
| scripts | True | 21.44 | 123.1 | 77187 | 99 | 0 |

## fixed-fps 확인

```
{
 "fixed": null,
 "realtime": null,
 "same_trajectory": null
}
```

## 검출기 고장 시험

| 고장 | 기대 검출기 | 울린 검출기 | 결과 |
|---|---|---|---|
| M0_baseline | (없음) | - | 통과 |
| M1_house_shape_off | hv | hv,vm_house | 통과 |
| M2_boko_in_house | hv,pen | ci,cn,hv,pen,teleport | 통과 |
| M2b_straddle_wall | pen | bvis,hv,pen,teleport,vm_house | 통과 |
| M13_boko_mesh_in_wall | bvis | bvis,pen,teleport | 통과 |
| M3_block_movement | stuck | stuck | 통과 |
| M4_camera_in_wall | ci,cn | ci,cn,offscreen | 통과 |
| M5_boko_behind_camera | offscreen | offscreen,teleport | 통과 |
| M6_tree_mesh | vm | bvis,cam_snap,pen,teleport,vm | 통과 |
| M6b_rock_mesh | vm | bvis,cam_snap,pen,teleport,vm | 통과 |
| M6c_npc_mesh | nm | bvis,cam_snap,nm,pen,teleport | 통과 |
| M7_teleport | teleport | cam_snap,teleport | 통과 |
| M8_speed_spike | spike | spike | 통과 |
| M9_occlusion | occlusion,occlusion_vis | cam_snap,occlusion,occlusion_vis | 통과 |
| M10_camera_snap | cam_snap | cam_snap,offscreen | 통과 |
| M14_camera_on_chest | cam_close | cam_close,cam_snap,offscreen | 통과 |
| M11_nan | nan | nan | 통과 |
| M12_beyond_fence | fx | cam_snap,fx,teleport | 통과 |

기준선 오탐(고장 밖에서 울림): {}

믿을 수 있는 검출기: bvis, cam_close, cam_snap, ci, cn, fx, fx_jump, hv, margin, nan, nm, occlusion, occlusion_vis, offscreen, pen, spike, stuck, teleport, vm, vm_house

## 보코 보이는 메시 침투 깊이(기록 전용 — 판정에 쓰지 않음, F-9)

| 모드 | 틱 | 침투 틱(> 0.005 m) | > 0.050 m | > 0.100 m | > 0.163 m | 최대 m | 가장 깊은 곳 | 고장 구간 틱 · 최대 m |
|---|---|---|---|---|---|---|---|---|
| bot_s11 | 36355 | 8898 | 4512 | 2612 | 143 | 0.278 | bot:trees_0_2:rub @26381 [-16.207, 1.054, -16.404] | - |
| mutation | 4711 | 0 | 0 | 0 | 0 | 0.0 | - | 40 · 0.621 |
| scripts | 77187 | 22958 | 6440 | 2301 | 170 | 0.396 | 02-4:Tree8:dir5:walk @52585 [16.432, 0.019, 1.386] | - |

## 행별

| 행 | 결과 | 심각도 제안 | 사유 |
|---|---|---|---|
| 02-1 | 통과 |  |  |
| 02-10 | 통과 |  |  |
| 02-11 | 통과 |  |  |
| 02-12 | 통과 |  |  |
| 02-12a | 통과 |  |  |
| 02-13 | 통과 |  |  |
| 02-2 | 통과 |  |  |
| 02-3 | 통과 |  |  |
| 02-4 | 통과 |  |  |
| 02-5 | 통과 |  |  |
| 02-6 | 통과 |  |  |
| 02-7 | 통과 |  |  |
| 02-8 | 통과 |  |  |
| 02-9 | 통과 |  |  |
| 03-1 | 통과 |  |  |
| 03-2 | 통과 |  |  |
| 03-3 | 통과 |  |  |
| 03-4 | 통과 |  |  |
| 03-5 | 통과 |  |  |
| 03-6 | 대리 지표만(사람 확인 대기) |  | angular-speed proxies recorded |
| 03-7 | 대리 지표만(사람 확인 대기) |  | angular-speed proxies recorded |

