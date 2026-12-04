# Phase 2 수정 라운드 메모 — FX2-1 탐험·카메라·화면 (작업자 메모, 정본 아님)

> 지시: `PHASE2_FIX_ROUND_BRIEF.md`(§1 E-1~E-5 · §2 소유 파일·끝 조건·보고) + `PHASE1_WAVE1_BRIEF.md` §2~§5 + `PHASE1_FIX_ROUND_BRIEF.md` §1(실패 먼저 · 정본 안 고침).
> 입력 `review/P2_REVIEW_A.md`(A-01~A-06) · `PHASE2_PLAN.md` "단계 1 진행 기록"(V-1·V-2·N-D16) · `PHASE2_NOTES_D.md`(N-D10·N-D16).
> 정본(GAME_DESIGN·UI_UX_SPEC·ARCHITECTURE·TEST_PLAN·PERFORMANCE_PLAN·ADR)은 고치지 않았다 — 바꿀 문장은 맨 아래 "정본 변경 요청".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `3c7f7fe`(지시 커밋) — 빨리 감기 불필요 |
| 0. 기준선 CI | 완료 | `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261204T212400Z-3c7f7fe-2juz`, C6 533 testcase) |
| 1. A-01 · A-03 카메라 | 고침 | 실패 4/4 확인 → `CameraController` 고침 → 14/14 통과(새 4 + 기존 10) |
| 3. A-06 경사 한계 46° | 고침 | 실패 3/5 확인(40°·허브 경사 22°는 대조 — 고치기 전에도 통과) → 1차 `slide_on_slope = true`는 계단을 못 오름(기존 `test_stairs_up_and_ramp_down` 실패) → 가파른 면을 따로 보는 방식 → 6/6 + 탐험 suite 40/40 + 창 모드 SCN-01·02 통과 |
| 4. A-04 충돌 < 보이는 모양 | 고침 | 실패 2/2 확인(나무·바위 14곳 · NPC 모양 5/7) → 보이는 메시에서 충돌 계산(`PropCollision`) → 2/2 + 탐험·통합·절차·캐릭터 suite 79/79 |
| 2. A-02 옆걸음 원 그리기 | 고침 | 실패 2/4 확인(W만·손 회전은 고치기 전에도 통과 — 회귀 막기) → 카메라 정렬 범위 + 이동 기준 yaw 고정 → 탐험·카메라 suite 56/56 |

## 지적별 표

| 지적 | 회귀 테스트(파일:함수) | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| A-01 | `tests/unit/presentation/camera/test_camera_walls_in_hub.gd`: `test_standing_behind_the_house_keeps_the_camera_out_of_the_wall`(MAN-P2-03 #4 집 뒤 0.3·0.6·1.0 m) · `test_walking_round_the_house_walls_keeps_the_camera_out_of_the_house`(벽 0.15 m 따라 걷기·달리기) · `test_orbiting_with_back_to_a_wall_keeps_the_camera_out_of_it`(문·전망대 벽에 등 대고 R 4 s → Q 4 s, 실제 Q/R 키 이벤트). 판정 = 매 물리 프레임 카메라 점이 LAYER_WORLD 모양 안이 아니고 반지름 0.15 m 구(near 평면 여유)가 아무 모양과도 겹치지 않음 | `camera in or touching collision terrain in 80 frames, first: ["behind_house_gap_0.3 cam=(9.0, 1.473576, -5.780848) inside=true arm=1.00 …"]` · `… in 409 frames, first: ["round_house_run_false cam=(11.58655, 1.473576, -0.859733) inside=false arm=1.00 …"]` · `… in 584 frames, first: ["door_snap cam=(6.499152, 1.473576, -3.5) inside=true arm=1.00 player=(5.68, 0.0, -3.5)"]`(실행 `4 test cases \| 0 errors \| 5 failures`) | 통과(`4 test cases \| 0 errors \| 0 failures`, 기존 `test_camera_follow.gd` 10/10) | `presentation/camera/camera_controller.gd` · `camera_tuning.gd` |
| A-03 | 같은 파일 `test_jumping_with_a_pulled_in_camera_keeps_the_head_on_screen`(문·집 뒤·전망대 벽·좁은 틈에서 점프 2회씩 — 실제 Space 키, 드라이버 화면 이탈 감시 + 매 프레임 머리 점 확인) | `head off screen in 118 frames, first: ["jump_(5.68, 0.0, -3.5)_0 @(5.68, 0.23209, -3.5)", …]` + `camera in or touching collision terrain in 202 frames` | 통과 | 같은 파일 |

| A-02 | `tests/unit/presentation/explore/test_explore_camera_input.gd`: `test_holding_d_only_walks_straight_sideways`(실제 `D` 키 4 s) · `test_holding_a_diagonal_walks_straight_and_camera_settles_behind`(`W`+`A` 5 s) · 대조 `test_holding_w_keeps_camera_and_heading` · `test_manual_orbit_while_walking_still_steers_with_the_camera`(W 누른 채 Q) / `tests/unit/presentation/camera/test_camera_follow.gd`: 새 `test_sideways_walking_target_does_not_turn_the_camera` + 기존 `test_auto_align_waits_then_turns_behind_moving_target`의 대상 방향 −90° → −50°(옆걸음은 이제 정렬하지 않는다 — 시험 뜻 "1.5 s 뒤 등 뒤로 정렬"은 그대로) | `D held 4 s: moved (6.755323, -0.352684, 5.201015), heading drift 108°, camera turned 137°`(남쪽으로 꺾여 섬 밖으로 떨어짐) · `W+A held 5 s: moved (-8.642086, 0.0, 1.083439), heading drift 144°, camera 72° off the walk direction`(실행 `4 test cases \| 0 errors \| 7 failures`) | 통과(`4 test cases \| 0 errors \| 0 failures`, 카메라 suite 15/15, 탐험 suite 34/34) | `presentation/camera/camera_controller.gd` · `camera_tuning.gd` · `presentation/explore/player_controller.gd` · `player_tuning.gd` |
| A-06 | `tests/unit/presentation/explore/test_player_slopes.gd`: `test_50_degree_slope_cannot_be_climbed` · `test_55_degree_slope_cannot_be_climbed` · `test_58_degree_slope_cannot_be_climbed`(남쪽 빈 땅에 높이 2 m 비탈 — 허브 경사와 같은 회전 상자, 4 s 밀기: 오른 높이 < 0.45 m · 손 떼고 1.5 s 뒤 아래 땅 · 끼임 감시 0) · `test_standing_on_a_55_degree_slope_slides_down`(비탈 가운데에 놓고 Space — 점프 0·미끄러져 아래로·끼임 0) · 대조 `test_40_degree_slope_is_climbed` · `test_standing_on_the_hub_ramp_does_not_slide`(22° 경사 가운데 2 s 이동 < 2 cm) | `slope 50°: { "max_y": 1.96059095859528, "floor_on_slope": 37, … }` · `slope 55°: { "max_y": 1.96081638336182, … }` · `slope 58°: { "max_y": 1.97233581542969, "floor_on_slope": 78, … }`(끝까지 오름 — 실행 `5 test cases \| 0 errors \| 3 failures`) | 통과(`6 test cases \| 0 errors \| 0 failures` — `FX1 slope 50°/55°/58°: max_y 0.00 … trips 0` · `55° placed mid-slope: start y 0.98 -> rest y 0.00` · `40°: max_y 1.97`) | `presentation/explore/player_controller.gd` · `player_tuning.gd` |
| A-04 | `tests/unit/presentation/explore/test_visible_collision.gd`: `test_trees_and_rocks_in_the_hub_cannot_be_entered`(허브 나무 10·큰 바위 2·곁 작은 바위 6 — `ExploreTestHub.solid_placements()`와 같은 생성기 메시) · `test_npc_collision_covers_the_visible_rig_for_every_shape`(NpcView + 절차 NPC 리그 7모양). 판정 = 보코 몸이 닿는 높이(0.05~1.2 m, NPC는 몸 높이 1.3 m)의 보이는 꼭짓점을 안쪽으로 3 cm 당긴 점이 모두 충돌 모양 안(물리 점 질의) | `visible parts without collision: ["tree_pine v1 at (-15.5, -18.0): 58/82 vertices outside collision, visible radius 0.97", …, "rock_large v0 at (16.0, 9.6): 56/134 vertices outside collision, visible radius 1.14", "rock_small v0 at (16.7, 9.6): 15/36 …"]`(14곳) · `NPC visible parts without collision: ["probe_basic: 22/816 …0.39", "probe_box: 362/750 …0.49", "probe_cone: 60/780 …0.44", "probe_sphere: 78/930 …0.41", "probe_turtle: 752/1062 …0.74"]`(실행 `2 test cases \| 0 errors \| 2 failures` — 검토 측정값 1.14·0.49·0.74·0.97과 같다) | 통과(`2 test cases \| 0 errors \| 0 failures`) | 새 `presentation/procedural/prop_collision.gd` · `presentation/explore/test_hub/explore_test_hub.gd` · `presentation/explore/npc_view.gd` |

## 정본과 다르게 한 곳 · 해석 (N-FX1-xx)

- **N-FX1-01 (A-01 — E-1 "당김"을 고른 방식)** — 카메라를 벽 안에 두던 원인은 `_cast_arm`의 `clampf(safe − 0.08, MIN_DISTANCE, length)`(막힌 길이를 1.0 m로 **올려** 잡음). 고친 규칙: ① 막힌 길이는 올려 잡지 않는다(0 아래로만 자름) — 0.25 m 구가 지나간 자리라 카메라 둘레 0.25 m는 늘 비어 있다(near 0.1 m 평면 모서리 약 0.12 m) ② 쓸기 시작점 = 대상 가슴(몸 캡슐 안)에서 뒤처진 바라보는 점까지 구를 쓸어 닿는 곳(달리며 모서리를 돌 때 감쇠로 뒤처진 바라보는 점이 벽 모서리 안쪽을 가로지르던 경우 — 그대로 두면 쓸기가 벽 안에서 시작한다) ③ 기본 높이각(35°) 팔이 `MIN_DISTANCE`(1.0 m)보다 짧으면(벽에 등을 댐) 높이각을 40°~89°(5° 간격)에서 1.0 m를 확보하는 첫 값으로 올려 **벽 위로 넘겨** 내려다본다 — 지금 높이각 팔이 1.0 m보다 짧을 때는 바로(중간 높이각에서 카메라가 몸에 붙지 않게), 아니면 감쇠(올림 8/s · 내림 2.5/s), 내릴 때는 기본 팔이 1.5 m 확보될 때만(깜빡임 없음)·내리는 높이각이 다시 막히면 멈춤. 89° = 머리 바로 위(천장이 없으면 늘 열림, 위 방향 = 대상 앞쪽). "반투명 처리"는 고르지 않았다 — 카메라 자리가 벽 **안**이면(집 상자 두께 5 m) 벽을 투명하게 해도 카메라가 충돌 지형 안이라 E-1 위반.
- **N-FX1-02 (A-03 — 머리 점 화면 안 지키기)** — 바라보는 점(감쇠 피벗)을 정한 뒤 머리 점(발 + 1.2 m — 화면 이탈 감시와 같은 점)이 수직 시야 ±(30° − 4°) 밖이면 그만큼 카메라를 위·아래로 **기울인다**(자리는 그대로 — 벽 밖 보장 유지). 떨어지는 동안(hold)은 하지 않는다. 수직 감쇠율(5/s)은 그대로(점프 때 화면이 출렁이지 않게 — 원래 의도).

- **N-FX1-03 (A-02 — 옆걸음·비스듬히 누를 때 원을 그리지 않게, 두 가지)** — ① 자동 정렬은 대상이 카메라 앞쪽 **±60°** 안으로 갈 때만(`CameraTuning.ALIGN_FORWARD_DEG` — 예전 `ALIGN_SKIP_DEG` 135°는 카메라 쪽으로 걸어올 때만 뺐다, N-B03). `D`·`A`(90°)·뒤로 걷기는 정렬하지 않는다 — 보코는 곧게 옆으로 가고 카메라는 자리만 따라간다. ② `PlayerController`는 **같은 이동 입력을 누르는 동안** 이동 기준 카메라 yaw를 고정한다(입력을 새로 누르거나 방향이 5° 넘게 바뀌면, 또는 카메라를 손(Q/R·드래그)으로 돌리는 중·놓은 뒤 0.3 s 감쇠 동안이면 지금 카메라 yaw로 다시 잡는다). ①만으로는 `W`+`A`(45°)가 여전히 반지름 약 3 m 원을 그린다(카메라가 돌면 "비스듬히"도 같이 돈다) — ②로 보코는 누른 방향으로 곧게 가고 카메라는 1.5 s 뒤 그 등 뒤로 돌아 **멈춘다**. 손을 떼고 `W`를 누르면 지금 카메라 앞(= 걷던 방향)으로 간다. 정본 GAME_DESIGN §4.1.2 "카메라 기준 방향"·§4.1.3 "이동 중 1.5 s 지연 자동 정렬"의 해석 — 정본 변경 요청 1.
- **N-FX1-04 (A-06 — 46°를 지키는 방법)** — 다리 광선(`SeparationRayShape3D`, `slide_on_slope = false`)은 닿은 면이 무엇이든 위로 받쳐 몸을 "바닥"에 세운다 → 60°보다 완만한 면은 캡슐이 닿지 않아 `floor_max_angle`이 아무것도 막지 않았다. 1차로 `slide_on_slope = true`(광선이 실제 면 법선을 돌려줌)를 시험했더니 비탈은 막혔지만 **계단을 못 올랐다**(광선 끝이 단 모서리에 닿아 옆 법선 — 기존 `test_stairs_up_and_ramp_down` 실패). 그래서 광선은 그대로 두고 `PlayerController`가 매 물리 프레임 **발밑(다리 광선 자리)과 이동 방향 앞 발끝(몸 반지름 앞)**을 아래로 쏘아(다리 광선과 같은 구간, LAYER_WORLD) 면 법선이 46°보다 가파르면(`n.y < cos 46°`, 거의 수직 면 `n.y ≤ 0.05`는 벽이 맡으니 뺌): ① 목표 속도에서 오르막 쪽 성분을 뺀다(가파른 비탈 앞에서 멈춘다 — 벽처럼) ② 발밑이 가파르면 내리막 쪽으로 미끄러진다(`STEEP_SLIDE_ACCEL` 20 m/s²로 `STEEP_SLIDE_SPEED` 4 m/s까지 — 땅 감속을 받지 않음, 정본에 없는 값) ③ 그 동안은 "걸을 수 있는 바닥"이 아니다 — 코요테·점프·제자리 회전·안전 지점 기억 없음 ④ 끼임 감시는 입력 반대쪽 가파른 면을 벽으로 본다(벽 밀기와 같음 — 끼임 아님). 계단 윗면·허브 경사(22°)·평지는 그대로.
- **N-FX1-05 (A-04 — 충돌 모양을 보이는 메시에서)** — 새 `PropCollision`(절차 폴더 — 수치만, 노드는 놓는 쪽이): ① `hull_points` = 메시 꼭짓점(중복 제거)을 `ConvexPolygonShape3D.points`로(엔진이 볼록 껍질) — **바위**(큰 바위 2 + 곁 작은 바위 6 — 곁 작은 바위는 전에 충돌이 없었다) ② `footprint_radius` = 세로축에서 보이는 면까지 가장 먼 수평 거리(꼭짓점 + 삼각형 변을 높이에서 자른 점) — **나무**: 땅~2.3 m(보코 키 1.2 + 점프 1.1 — 점프해도 머리가 잎 속으로 들어가지 않게) 세로 원기둥, 줄기 0.24 m보다 작지 않게(소나무 아랫가지 0.74~0.97 m, 둥근 나무 잎 아랫면 0.6 m) ③ **NPC**: `NpcView`가 리그의 보이는 MeshInstance3D(쉬는 자세 — 숨긴 효과·발밑 원형 그림자 그룹 제외)에서 몸 높이 안 가장 먼 수평 거리로 충돌 **원기둥**(캡슐 → 원기둥: 돌아볼 때 모서리로 보코를 밀지 않게) 반지름을 정한다 — 구체 리그 클래스를 모른다(§9). 보이는 메시가 없는 리그(시험 FakeRig)·리그 없음 = 자리 표시 몸 0.35 m. 상자 NPC는 좁은 면(앞뒤 0.26 m)에서 원기둥(0.49 m)까지 약 0.23 m 보이지 않는 여유가 생긴다(돌아보는 몸이라 원기둥을 골랐다 — 보이는 것 속으로 들어가는 것보다 낫다). ④ 덤(A-01과 함께): 집 지붕·굴뚝(보이기만 하던 것)에 볼록 껍질 충돌 — 보코는 닿지 못하는 높이(처마 3.0 m), 카메라 구 쓸기가 처마 속에 들어가지 않게.

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 3c7f7fe) | run `20261204T212400Z-3c7f7fe-2juz` · `CI_VERDICT RESULT: PASS failed_checks=0` · 533 testcase |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/camera/test_camera_walls_in_hub.gd`(고치기 전) | `4 test cases \| 0 errors \| 5 failures` |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/camera`(고친 뒤) | `14 test cases \| 0 errors \| 0 failures` |
| `… --add res://tests/unit/presentation/explore/test_explore_camera_input.gd`(A-02 고치기 전) | `4 test cases \| 0 errors \| 7 failures` |
| `… --add res://tests/unit/presentation/camera/test_camera_follow.gd --add res://tests/unit/presentation/explore`(A-02 고친 뒤) | `45 test cases \| 0 errors \| 0 failures` |
| `… --add res://tests/unit/presentation/explore/test_player_slopes.gd`(A-06 고치기 전) | `5 test cases \| 0 errors \| 3 failures` |
| 같은 suite + 탐험·카메라·통합(1차 `slide_on_slope = true`) | 비탈 5/5 통과, 그러나 `test_stairs_up_and_ramp_down FAILED`(`Expecting to be greater than: 1.400000 but was 0.018991` — 계단 못 오름) → 버림 |
| `… --add res://tests/unit/presentation/explore`(가파른 면 따로 보기) | `40 test cases \| 0 errors \| 0 failures`(비탈 6/6) |
| `… --add res://tests/unit/presentation/explore/test_visible_collision.gd`(A-04 고치기 전 — `solid_placements()`만 꺼낸 상태) | `2 test cases \| 0 errors \| 2 failures` |
| `… --add res://tests/unit/presentation/explore --add res://tests/integration/explore --add res://tests/unit/presentation/procedural --add res://tests/unit/presentation/characters`(A-04 고친 뒤) | `79 test cases \| 0 errors \| 0 failures` |
| `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_explore_scenarios.gd`(A-01·02·03·06 뒤) | SCN-01 PASSED 10.5 s · SCN-02 PASSED 34.3 s — `2 test cases \| 0 errors \| 0 failures` |

## 정본 변경 요청 (수정 라운드 뒤 문서 작업자가 한꺼번에)

1. **GAME_DESIGN §4.1.3 카메라 첫 줄**(A-02): 전 "캐릭터 뒤로 천천히 자동 정렬(이동 중 1.5 s 지연)" → 후 "캐릭터 뒤로 천천히 자동 정렬(이동 중 1.5 s 지연 — 캐릭터가 카메라 앞쪽 ±60° 안으로 갈 때만. 옆걸음·뒤로 걷기는 정렬하지 않는다). 같은 이동 키를 누르고 있는 동안에는 자동 정렬로 카메라가 돌아도 이동 방향은 누른 순간의 카메라 기준을 유지한다(옆·비스듬히 누를 때 원을 그리지 않게)".
