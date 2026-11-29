# Phase 2 작업 메모 — P2-B 탐험 이동·충돌·상호작용·카메라·입력 (작업자 메모, 정본 아님)

> P2-B가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·GAME_DESIGN·UI_UX_SPEC·TEST_PLAN·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Bxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". `Q-Bx` = Queen 결정 요청. 공통 규칙 = `PHASE1_WAVE1_BRIEF.md` §2~§5.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c2c48e9`(지시 커밋 — 빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`, GdUnit4 testcase 424(run `20261129T215614Z-c2c48e9-9t3o`) |
| 0. 정본 읽기 | 완료 | PHASE2_PLAN(P2-B 행) · WAVE1_BRIEF §2~§5 · BRIEF §8·D-001~D-050 · ARCHITECTURE §2.3·§2.4(R-3·R-16·R-18·R-19)·§4.3·§4.4·§5.15·§6.2·§7.1·§7.2·§9·§13 · ADR-0026 · ADR-0010 결정 4 · GAME_DESIGN §3.3·§3.6·§4.1 · UI_UX_SPEC §2.3·§7.7 · TEST_PLAN §3.14 SCN·§4.1·§4.2·§7 · PERFORMANCE_PLAN §5.1·§5.4·§5.9 · 기존 `input_manager.gd`(P1-E 최소판) |
| 1. 탐험 코어 | 진행 중 | PlayerController·InteractionArea·Interactable·NpcView·ExploreObjectView·WorldHubController·CameraController·InputManager 확장·시험 허브. headless 손 시험(`build/scratch/P2-B/drive.gd` — 저장소 밖으로 나가지 않는 git 무시 폴더)으로 걷기·달리기·제자리 회전·점프·경사·계단·벽·좁은 틈·낙하 복귀·NPC 상호작용 확인 |
| 2. 단위 테스트 | 완료 | headless 50개(아래 표). `tools/ci/run_ci.sh` → PASS, testcase 474(run `20261129T223404Z-032ceaa-m5dx`, 커밋 전 작업 트리) |
| 3. SCN-01·02(창 모드) | 완료(1차) | `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_explore_scenarios.gd` → 2/2 PASSED(10.5 s · 34.3 s). 게이트 실행(`--phase 2 --windowed`)은 단계 5 |
| 4. 판별력(변이) 확인 | 대기 | |
| 5. 스크린샷 | 대기 | |

## 만든 것

| 경로 | 클래스 | 내용 |
|---|---|---|
| `presentation/explore/player_tuning.gd` | `PlayerTuning` | 이동·점프·몸·상호작용·낙하·끼임·충돌 층 수치 **한 곳**(ARCHITECTURE §5.15). 정본 값 = GAME_DESIGN §4.1.2, 그 밖 값은 N-B03 |
| `presentation/explore/explore_locomotion.gd` | `ExploreLocomotion` | 순수 이동 계산(카메라 기준 방향·목표 속도·리그 혼합 값·가감속·yaw·제자리 회전 판단·중력) |
| `presentation/explore/stuck_watchdog.gd` | `StuckWatchdog` | 끼임 판정(순수). 벽 밀기 ≠ 끼임 |
| `presentation/explore/player_controller.gd` · `player.tscn` | `PlayerController` | §5.15 계약 + 보충(N-B01) |
| `presentation/explore/interactable.gd` · `interaction_area.gd` | `Interactable` · `InteractionArea` | 상호작용 대상 영역 · 가까운 대상 1개 고르기(`pick` 순수 함수) |
| `presentation/explore/npc_view.gd` | `NpcView` | NPC 몸·상호작용·말풍선 자리·리그 주입·돌아보기 |
| `presentation/explore/explore_object_view.gd` | `ExploreObjectView` | 상호작용 물체(게시판 등) 자리 표시 |
| `presentation/explore/world_hub_controller.gd` · `world_hub.tscn` | `WorldHubController` | 허브 진입·생성/복귀 지점·NPC 배치·입력 문맥·카메라 따라가기 |
| `presentation/explore/test_hub/{explore_test_hub.gd,test_hub_content.tscn,test_hub.tscn}` | `ExploreTestHub` | 시험용 허브 지형(프리미티브 충돌) — `modules/`에는 아무것도 넣지 않았다 |
| `presentation/camera/{camera_tuning.gd,camera_controller.gd}` | `CameraTuning` · `CameraController` | 3인칭 따라가기·가림 당기기·감쇠·한계 |
| `presentation/input/input_manager.gd` | `InputManager`(확장) | ADR-0026 EXPLORE 질의·눌림 액션·텍스트 포커스 UI_MODAL·드래그/휠 |
| `tests/support/fake_rig.gd` | `FakeRig` | CharacterRig 기록 대역 |

## 정본과 다르게 한 곳 · 보충 (N-B)

- **N-B01 (계약 더하기 — PlayerController)**: §5.15 시그니처는 그대로 두고 더했다 — `set_rig(rig)`(지시문 "set_rig로 주입" — `setup()`의 rig 인수와 같은 길) · `set_input`·`set_camera` · `set_spawn`·`set_recovery_points`·`set_fall_limit`(허브가 복귀 지점을 준다) · 읽기 `is_recovering`·`get_last_safe_position`·`recovery_target`·`get_focus_target_id`·`get_interaction_area`·`get_horizontal_speed`·`get_facing`·`is_turning_in_place`·`get_watchdog` · 신호 `unstuck(recovered_to_point)`(진단). 계약 신호 3개(`interacted`·`focus_target_changed`·`fell_and_recovered`)는 그대로.
- **N-B02 (해석 — "마지막 안전 지점" vs "정해진 복귀 지점")**: GAME_DESIGN §4.1.2 "마지막 안전 지점" · §5.15 "마지막 안전 지점" · TEST_PLAN SCN-02 "정해진 복귀 지점"을 함께 만족하도록: 바닥에 0.25 s 이상 서 있던 마지막 위치를 기억하고, 떨어지면 **허브가 정한 복귀 지점(RecoveryPoints/*) 가운데 그 위치에 가장 가까운 곳**으로(복귀 지점이 없으면 생성 지점). 가장자리 바로 앞에 다시 서서 또 떨어지는 일이 없다. "1.0 s 뒤" = 섬 밖 높이(FallLimit, 기본 생성 지점 − 4 m) 아래로 내려간 때부터 1.0 s.
- **N-B03 (정본에 없는 수치 — 이 메모가 처음 정함, 플레이 감으로 조정 대상)**: 중력 20 m/s²(점프 1.1 m → 초속 6.6 m/s, 체공 약 0.66 s) · 지상 가속 24 / 감속 32 / 공중 10 m/s² · 몸 돌리기 감쇠 12/s · 제자리 회전 = 멈춘 채 100° 넘게 바꿀 때 0.25 s · 경사 한계 46° · 바닥 붙기 0.35 m · 끼임 = 0.6 s 동안 1 cm 미만 · 카메라: 피벗 높이 0.9 m, 따라가기 감쇠 수평 10/s·수직 5/s, 뒤처짐 한계 2.5 m, 수동 회전 1.8 rad/s, 회전 속도 상한 2.5 rad/s, 자동 정렬 1.0 rad/s 상한·카메라 쪽으로 걸어오면(135° 넘게) 정렬 안 함, 가림 구 반지름 0.25 m·최소 거리 1.0 m·복귀 감쇠 2.5/s, 시야각 60°.
- **N-B04 (계단 방식)**: 몸통 캡슐을 0.3 m 띄우고 발밑까지 `SeparationRayShape3D`(다리 광선, `slide_on_slope = false`)가 받친다. 처음 짠 `test_move` 들어 올리기 방식은 캡슐 둥근 밑이 단 모서리에 걸려(접촉 법선이 가팔라) 실패했다(손 시험 기록 — 첫 단 앞 x = −3.19에서 멈춤). 광선 방식에서 `slide_on_slope = true`이면 단 옆면 법선으로 밀려 멈췄다(같은 기록). 지금 방식: 5단 계단을 걸어서 1.5 m 전망대까지, 22° 경사 오르기, 벽 밀기 끼임 판정 0.
- **N-B05 (InputManager 더하기 — ADR-0026 범위 안)**: `is_explore_active()` · `get_camera_zoom()`(휠 — §5.15에 없는 질의) · `accepts(action)` · `process_event(event)`(`_unhandled_input` 본체 — 시험이 직접 부른다) · `debug_reactions`(F3 반응 여부 — 기본 `OS.is_debug_build()`). 눌림 액션은 문맥별: `ui_back`·`pause` = 모든 문맥, `jump`·`interact` = EXPLORE만, `debug_overlay` = 디버그 빌드만. 텍스트 입력 포커스 → UI_MODAL(결정 8). 빈 스택의 `top_context()`가 UI_MODAL을 돌려주는 P1 동작은 그대로(메뉴 문맥은 `has_context() == false`로 구별).
- **N-B06 (CameraController 더하기)**: `get_view_yaw()`(탐험 이동의 카메라 기준) · `hold(enabled)`·`snap(align_behind)`(낙하 중 위치 고정·복귀 때 즉시 — 지도를 가로지르는 휘돌기 없음) · `is_target_on_screen(point)` · `get_distance`·`get_zoom`·`is_occluded`·`get_mode`. 가림 처리 = **당기기**(구 쓸기 — 가리면 즉시, 풀리면 천천히). `frame_board`·`rotate_board`는 P3 스텁(모드만 바꿈 — UX-A10 퍼즐 카메라는 만들지 않음).
- **N-B07 (허브 args)**: SceneManager S5는 `setup(services, args)`만 부르고 AppServices에 InputManager가 없다 → 허브는 `args["input"]`(셸의 InputManager)을 받는다. 없으면 허브 전용 InputManager를 자식으로 만든다(F6·시험). → **Q-B1**.

## Queen 결정 요청 (Q-B)

- **Q-B1 (P2-D 연결 — SceneManager가 허브에 InputManager 넘기기)**: 허브(·퍼즐)를 여는 경로에서 `args["input"] = <셸 InputManager>`를 넣어 주거나(SceneManager S5 — `presentation/app/` 소유), §4.3 규칙에 "탐험 씬은 InputManager를 args로 받는다"를 더할지. 안 넣으면 허브가 자기 InputManager를 만들어 셸 문맥 스택(모달 UI_MODAL 차단)과 따로 논다.
- **Q-B2 (project.godot 층 이름)**: 충돌 층 1 = 세계 · 2 = 플레이어 · 3 = NPC · 4 = 상호작용(`PlayerTuning.LAYER_*`). `project.godot [layer_names] 3d_physics/layer_1..4` 이름 붙이기 요청(편집기 표시용 — 동작 무관).

## 실제로 돌린 명령과 결과

- `tools/ci/run_ci.sh`(기준선) → `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 424.
- 물리 엔진: `project.godot`에 `physics/3d/physics_engine` 없음 → `DEFAULT`(설정 힌트 "DEFAULT,Jolt Physics,GodotPhysics3D,Dummy"). 손 시험은 이 기본값으로.
