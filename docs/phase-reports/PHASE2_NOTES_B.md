# Phase 2 작업 메모 — P2-B 탐험 이동·충돌·상호작용·카메라·입력 (작업자 메모, 정본 아님)

> P2-B가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·GAME_DESIGN·UI_UX_SPEC·TEST_PLAN·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Bxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". `Q-Bx` = Queen 결정 요청. 공통 규칙 = `PHASE1_WAVE1_BRIEF.md` §2~§5.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c2c48e9`(지시 커밋 — 빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`, GdUnit4 testcase 424(run `20261129T215614Z-c2c48e9-9t3o`) |
| 0. 정본 읽기 | 완료 | PHASE2_PLAN(P2-B 행) · WAVE1_BRIEF §2~§5 · BRIEF §8·D-001~D-050 · ARCHITECTURE §2.3·§2.4(R-3·R-16·R-18·R-19)·§4.3·§4.4·§5.15·§6.2·§7.1·§7.2·§9·§13 · ADR-0026 · ADR-0010 결정 4 · GAME_DESIGN §3.3·§3.6·§4.1 · UI_UX_SPEC §2.3·§7.7 · TEST_PLAN §3.14 SCN·§4.1·§4.2·§7 · PERFORMANCE_PLAN §5.1·§5.4·§5.9 · 기존 `input_manager.gd`(P1-E 최소판) |
| 1. 탐험 코어 | 완료 | PlayerController·InteractionArea·Interactable·NpcView·ExploreObjectView·WorldHubController·CameraController·InputManager 확장·시험 허브. headless 손 시험(`build/scratch/P2-B/drive.gd` — 저장소 밖으로 나가지 않는 git 무시 폴더)으로 걷기·달리기·제자리 회전·점프·경사·계단·벽·좁은 틈·낙하 복귀·NPC 상호작용 확인 |
| 2. 단위 테스트 | 완료 | headless 51개(아래 표 — 리그 한 번 재생 뒤 idle 복귀 1개 추가) |
| 3. SCN-01·02(창 모드) | 완료(1차) | `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_explore_scenarios.gd` → 2/2 PASSED(10.5 s · 34.3 s). 게이트 실행(`--phase 2 --windowed`)은 단계 5 |
| 4. 판별력(변이) 확인 | 완료 | 변이 13개 모두 해당 테스트가 실패(아래 표) |
| 5. 스크린샷 | 완료 | `build/evidence/P2/explore/` 17장 + `index.md`(실제 창 1920×1080) |
| 6. 게이트 실행 | 완료 | 커밋 `d4be894`(깨끗한 트리): `run_ci.sh` PASS(475) · `run_ci.sh --phase 2 --windowed` → SCN-01·SCN-02 실행·통과, 전체 FAIL은 다른 작업자 몫(아래) |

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

## 테스트 — 무엇으로 통과했나 (실물 / 대역)

| ID | 파일 · 함수 | 모드 | 실물 | 대역 |
|---|---|---|---|---|
| **SCN-01** | `tests/ui/test_explore_scenarios.gd` `test_explore_movement_script` | 창(W1) | 실제 창·렌더러·물리, 시험 허브 씬 전체, PlayerController·InteractionArea·NpcView·WorldHubController·CameraController·InputManager·InputMap(실제 키 이벤트 W·Shift·S·Space·E) | FakeRig(플레이어·NPC 리그). 셸(App) 없이 허브 단독 |
| **SCN-02** | 같은 파일 `test_collision_and_fall_recovery` | 창(W1) | 위와 같음(길 따라가기·벽 밀기 = 이동 액션 세기) | FakeRig |
| (ID 없음) | `tests/unit/presentation/explore/test_player_in_test_hub.gd` 8개 | headless | 위 시험 허브·물리(창 모드 시나리오의 매 실행 회귀판 — 리그 교체·일시정지·모달/입력 끔·벽·계단/경사·서쪽 낙하 복귀·게시판 상호작용·한 번 재생 뒤 idle 복귀) | FakeRig |
| (ID 없음) | `…/explore/test_explore_locomotion.gd` 9 · `test_stuck_watchdog.gd` 6 · `test_interaction_pick.gd` 7 | headless | 순수 함수(ExploreLocomotion·StuckWatchdog·InteractionArea.pick) | — |
| (ID 없음) | `tests/unit/presentation/input/test_input_contexts.gd` 11 | headless | InputManager·InputMap·Input 싱글턴·LineEdit 포커스 | — |
| (ID 없음) | `tests/unit/presentation/camera/test_camera_follow.gd` 10 | headless | CameraController·실제 물리 공간 벽(StaticBody3D)·InputManager | — (시간은 `step(1/60)` 직접 구동) |

보조: `tests/unit/presentation/explore/explore_driver.gd`(class_name 없음 — 허브 띄우기·입력 흉내·끼임/화면 이탈 감시, 두 suite가 preload).

## 판별력 확인 — 변이를 하나씩 넣고 해당 테스트 실행(되돌림 = `git checkout -- <파일>`)

실행기: `build/scratch/P2-B/mutate.py`(git 무시 폴더). M1~M12 = 커밋 `fc9f54d` 코드 기준, M13 = 그 뒤 리그 되돌리기(N-B10) 코드 기준. 창 모드 = `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_explore_scenarios.gd`, headless = `tools/ci/run_tests.sh --add <suite>`.

| # | 변이 | 실행한 테스트 | 결과(첫 실패) |
|---|---|---|---|
| M1 | 복귀 지점 무시(늘 시작 지점으로) | SCN-02 · 허브 회귀 | 둘 다 실패 — 복귀 위치가 남쪽 복귀 지점에서 7.5 m(창) / 서쪽 지점에서 17.4 m(headless) |
| M2 | 다리 광선 끔(계단 오르기 없음 — 캡슐을 발밑까지) | SCN-02 · 허브 회귀 | 둘 다 실패 — `did not reach stairs_up (at (-3.20, 0.01, -9.99))` / 계단 시험 |
| M3 | 집 벽 충돌 없음(벽 통과) | SCN-02 · 허브 회귀 | 둘 다 실패 — 최대 x 19.54(창) / 12.16(headless), 한계 5.73 |
| M4 | 낙하 복귀 지연 0 s | SCN-02 | 실패 — 지연 0.00 s(기대 0.9~1.3) |
| M5 | 리그에 이동 혼합 값 안 보냄 | SCN-01 · 허브 회귀 | 둘 다 실패 — 걷는 중 리그 상태 idle(기대 walk) / `set_locomotion` 0회 |
| M6 | 제자리 회전 없음 | SCN-01 | 실패 — rig `turn` 0회(기대 1). (첫 시도는 변이가 `hspeed`를 안 쓰게 만들어 경고=오류로 스크립트 로드 실패 — 변이를 고쳐 다시 실행) |
| M7 | 상호작용 신호(`interacted`) 안 냄 | SCN-01 | 실패 — `interacted` 빈 배열(기대 [test_guide]) |
| M8 | 벽 밀기를 끼임으로 봄(막힘 무시) | SCN-02 · 허브 회귀 | 둘 다 실패 — 끼임 처리로 순간 이동해 최대 x 18.11 / `trips` 1(기대 0) |
| M9 | 문맥 무시하고 이동 벡터 | 입력 문맥 단위 | 실패 6/11 — 빈 스택에서 (0, −1) |
| M10 | 카메라 가림 무시(당기지 않음) | 카메라 단위 | 실패 2/10 — 가림 판정 false |
| M11 | 상호작용 정면 ±60° 무시 | 고르기 단위 · 허브 회귀 | 둘 다 실패 — 등 뒤 대상 'b' / 등 돌려도 test_board 선택 |
| M12 | 카메라 회전 감쇠·속도 상한 없음 | 카메라 단위 | 실패 2/10 — 한 프레임 회전 0.09 rad(상한 0.0417) |
| M13 | 한 번 재생 상태 뒤 혼합 값 다시 안 보냄 | 허브 회귀 | 실패 — 점프 착지 뒤 리그 상태 jump(기대 idle) |

## 정본과 다르게 한 곳 · 보충 (N-B)

- **N-B01 (계약 더하기 — PlayerController)**: §5.15 시그니처는 그대로 두고 더했다 — `set_rig(rig)`(지시문 "set_rig로 주입" — `setup()`의 rig 인수와 같은 길) · `set_input`·`set_camera` · `set_spawn`·`set_recovery_points`·`set_fall_limit`(허브가 복귀 지점을 준다) · 읽기 `is_recovering`·`get_last_safe_position`·`recovery_target`·`get_focus_target_id`·`get_interaction_area`·`get_horizontal_speed`·`get_facing`·`is_turning_in_place`·`get_watchdog` · 신호 `unstuck(recovered_to_point)`(진단). 계약 신호 3개(`interacted`·`focus_target_changed`·`fell_and_recovered`)는 그대로.
- **N-B02 (해석 — "마지막 안전 지점" vs "정해진 복귀 지점")**: GAME_DESIGN §4.1.2 "마지막 안전 지점" · §5.15 "마지막 안전 지점" · TEST_PLAN SCN-02 "정해진 복귀 지점"을 함께 만족하도록: 바닥에 0.25 s 이상 서 있던 마지막 위치를 기억하고, 떨어지면 **허브가 정한 복귀 지점(RecoveryPoints/*) 가운데 그 위치에 가장 가까운 곳**으로(복귀 지점이 없으면 생성 지점). 가장자리 바로 앞에 다시 서서 또 떨어지는 일이 없다. "1.0 s 뒤" = 섬 밖 높이(FallLimit, 기본 생성 지점 − 4 m) 아래로 내려간 때부터 1.0 s.
- **N-B03 (정본에 없는 수치 — 이 메모가 처음 정함, 플레이 감으로 조정 대상)**: 중력 20 m/s²(점프 1.1 m → 초속 6.6 m/s, 체공 약 0.66 s) · 지상 가속 24 / 감속 32 / 공중 10 m/s² · 몸 돌리기 감쇠 12/s · 제자리 회전 = 멈춘 채 100° 넘게 바꿀 때 0.25 s · 경사 한계 46° · 바닥 붙기 0.35 m · 끼임 = 0.6 s 동안 1 cm 미만 · 카메라: 피벗 높이 0.9 m, 따라가기 감쇠 수평 10/s·수직 5/s, 뒤처짐 한계 2.5 m, 수동 회전 1.8 rad/s, 회전 속도 상한 2.5 rad/s, 자동 정렬 1.0 rad/s 상한·카메라 쪽으로 걸어오면(135° 넘게) 정렬 안 함, 가림 구 반지름 0.25 m·최소 거리 1.0 m·복귀 감쇠 2.5/s, 시야각 60°.
- **N-B04 (계단 방식)**: 몸통 캡슐을 0.3 m 띄우고 발밑까지 `SeparationRayShape3D`(다리 광선, `slide_on_slope = false`)가 받친다. 처음 짠 `test_move` 들어 올리기 방식은 캡슐 둥근 밑이 단 모서리에 걸려(접촉 법선이 가팔라) 실패했다(손 시험 기록 — 첫 단 앞 x = −3.19에서 멈춤). 광선 방식에서 `slide_on_slope = true`이면 단 옆면 법선으로 밀려 멈췄다(같은 기록). 지금 방식: 5단 계단을 걸어서 1.5 m 전망대까지, 22° 경사 오르기, 벽 밀기 끼임 판정 0.
- **N-B05 (InputManager 더하기 — ADR-0026 범위 안)**: `is_explore_active()` · `get_camera_zoom()`(휠 — §5.15에 없는 질의) · `accepts(action)` · `process_event(event)`(`_unhandled_input` 본체 — 시험이 직접 부른다) · `debug_reactions`(F3 반응 여부 — 기본 `OS.is_debug_build()`). 눌림 액션은 문맥별: `ui_back`·`pause` = 모든 문맥, `jump`·`interact` = EXPLORE만, `debug_overlay` = 디버그 빌드만. 텍스트 입력 포커스 → UI_MODAL(결정 8). 빈 스택의 `top_context()`가 UI_MODAL을 돌려주는 P1 동작은 그대로(메뉴 문맥은 `has_context() == false`로 구별).
- **N-B06 (CameraController 더하기)**: `get_view_yaw()`(탐험 이동의 카메라 기준) · `hold(enabled)`·`snap(align_behind)`(낙하 중 위치 고정·복귀 때 즉시 — 지도를 가로지르는 휘돌기 없음) · `is_target_on_screen(point)` · `get_distance`·`get_zoom`·`is_occluded`·`get_mode`. 가림 처리 = **당기기**(구 쓸기 — 가리면 즉시, 풀리면 천천히). `frame_board`·`rotate_board`는 P3 스텁(모드만 바꿈 — UX-A10 퍼즐 카메라는 만들지 않음).
- **N-B07 (허브 args)**: SceneManager S5는 `setup(services, args)`만 부르고 AppServices에 InputManager가 없다 → 허브는 `args["input"]`(셸의 InputManager)을 받는다. 없으면 허브 전용 InputManager를 자식으로 만든다(F6·시험). → **Q-B1**.

- **N-B08 (시험 허브 = Core 시험 콘텐츠, 스크립트 있음)**: 지형은 `ExploreTestHub`가 상수 표로 만든다(모듈 entry_scene과 달리 스크립트가 있다 — `modules/` 밖 Core 시험용이라 D-030 대상 아님). 마커 이름(`PlayerSpawn`·`RecoveryPoints/*`·`NpcAnchors/*`·`FallLimit`)은 WorldHubController가 읽는 규약이고 `PlayerSpawn`은 DATA_MODEL `hub.player_spawn` 예시와 같다. `RecoveryPoints`·`FallLimit`·`NpcAnchors` 묶음은 정본에 없는 이름 → P4 world.json(`npcs[].hub_anchor`)이 오면 NPC 자리는 그쪽을 따른다(지금은 마커 이름 → npc_id = snake_case). 시험 허브 수치: 섬 40 × 40 m(남·서 가장자리 열림 + 흙빛 띠, 아래 구름 바다) · 울타리 북 5 + 동 5칸(1.0 m) · 집 6 × 3 × 5 m · 전망대 1.5 m + 경사 22° + 계단 0.25 m × 5 · 점프 턱 1.0 m · 좁은 틈 0.8 m · NPC `test_guide`·`test_builder` · 게시판 `test_board` · 복귀 지점 남·서·남서. 사용자 점검(MAN-P2-02 #1 "벽·울타리 10곳")용 이름 = `ExploreTestHub.wall_names()`.
- **N-B09 (카메라 공중 하한)**: 대상(CharacterBody3D)이 공중이면 바라보는 점이 마지막 바닥보다 1 m 넘게 내려가지 않는다(`AIR_DROP_LIMIT`) — 가장자리에서 떨어질 때 낙하 판정(바닥 − 4 m) 전까지 카메라가 섬 아래로 끌려 내려가던 것을 SCN-02가 잡았다(첫 실행 카메라 최저 y = −0.58 m → 고친 뒤 > 0).
- **N-B10 (리그 상태 되돌리기)**: 한 번 재생 상태(jump·turn·interact)가 끝나면(`state_finished`) 다음 프레임에 지금 이동 혼합 값을 다시 보낸다 — 제자리 점프처럼 혼합 값이 그대로면 `set_locomotion`이 다시 불리지 않아 리그가 한 번 재생 상태에 머물 수 있다(계약 §9.1은 끝난 뒤 동작을 정하지 않음 — P2-A 리그와 맞출 것: Q-B3).

## 못 한 것 · 다음 작업자에게

- **대상 클릭으로 상호작용**(GAME_DESIGN §4.1.2 "E · Enter 또는 대상 클릭")·**땅 클릭 이동**(제안 Q-GD-07): 만들지 않았다 — 마우스 고르기는 HUD(P4 `explore_hud`)와 함께. 키(E·Enter) 상호작용만.
- **NPC 화면 밖 처리 중지**(PERFORMANCE_PLAN OFF-2 `VisibleOnScreenEnabler3D`): NpcView에 넣지 않았다 — P2-D 성능 측정 뒤 필요하면.
- **보코·NPC 리그 연결**(RigFactory → `WorldHubController.setup(args.player_rig / npc_rigs)` 또는 `set_player_rig`·`set_npc_rig`)·소품·효과음(발소리·점프·착지 — PlayerController에 소리 훅 없음, `jumps`·`fell_and_recovered`·`interacted` 신호로 붙일 수 있음)·디버그 메뉴에서 허브 열기 = P2-D.
- **퍼즐 카메라**(`frame_board`·`rotate_board`, UX-A10) = P3(스텁).
- 사용자 점검(MAN-P2-02·03)용 실행 방법·점검표 = P2-D. 시험 허브에서 볼 곳: 울타리 북 5·동 5 + 집 4면(벽 밀기) · 남·서 열린 가장자리(낙하 → 남·서·남서 복귀 지점) · 전망대 경사(남쪽)·계단(동쪽) · 좁은 틈(동남쪽, 0.8 m) · 점프 턱(1.0 m) · 집 뒤로 돌기(카메라 당김) · Q/R·오른쪽 드래그 회전·휠 줌.

## Queen 결정 요청 (Q-B)

- **Q-B1 (P2-D 연결 — SceneManager가 허브에 InputManager 넘기기)**: 허브(·퍼즐)를 여는 경로에서 `args["input"] = <셸 InputManager>`를 넣어 주거나(SceneManager S5 — `presentation/app/` 소유), §4.3 규칙에 "탐험 씬은 InputManager를 args로 받는다"를 더할지. 안 넣으면 허브가 자기 InputManager를 만들어 셸 문맥 스택(모달 UI_MODAL 차단)과 따로 논다.
- **Q-B2 (project.godot 층 이름)**: 충돌 층 1 = 세계 · 2 = 플레이어 · 3 = NPC · 4 = 상호작용(`PlayerTuning.LAYER_*`). `project.godot [layer_names] 3d_physics/layer_1..4` 이름 붙이기 요청(편집기 표시용 — 동작 무관).
- **Q-B3 (CharacterRig 한 번 재생 상태가 끝난 뒤)**: §9.1에 "한 번 재생 상태가 끝나면 리그는 마지막 `set_locomotion` 값의 반복 상태로 돌아간다"를 적을지. PlayerController·NpcView는 `state_finished`를 받으면 혼합 값을 다시 보내므로 어느 쪽이든 동작한다(N-B10).
- **Q-B4 (character_rig.gd.uid)**: 단계 0 커밋 `c2c48e9`에 `presentation/characters/character_rig.gd.uid`가 없어 `--import`가 매번 새 uid로 만든다. P2-B는 커밋하지 않았다(P2-A 소유 폴더). 게이트 실행 전에는 지워서 깨끗한 트리로 돌렸다. P2-A 또는 Queen이 하나만 커밋 요청.
- **Q-B5 (상호작용 거리 정본 불일치)**: GAME_DESIGN §4.1.2 "거리 ≤ 1.6 m · 정면 ±60°" vs WF-04 §1 "상호작용 가능 거리(≤ 2.5 m)에서만 뜨는 월드 말풍선". 구현은 GAME_DESIGN 수치(1.6 m — `PlayerTuning.INTERACT_DISTANCE` 한 곳). WF-04를 1.6 m로 맞추거나 말풍선 표시 거리를 따로 둘지 정본 정리 요청.

- **Q-B6 (FakeRig 이름 — 병합 주의)**: `tests/support/fake_rig.gd` `FakeRig`(CharacterRig 기록 대역)는 이 지시의 소유 파일이다. P2-A가 리그 교체 시험용으로 같은 이름의 대역을 따로 만들면 병합 때 R-10(class_name 중복). 하나로 합칠 것(이 대역은 `calls`·`state_history`·`played()`·`last_params()`·`locomotion_state()`·소켓 4개·`auto_finish`).

## 증거 스크린샷 (실제 창 1920×1080 · Compatibility · M4 · 리그 없음 = 자리 표시 캡슐)

`build/evidence/P2/explore/`(git 무시 — Queen 확인용): `01_spawn` · `02_walk`(3.00 m/s) · `03_run`(5.50 m/s) · `04_turn_in_place`(제자리) · `05_jump_apex`(1.0 m 턱 위로, 발 높이 1.17 m) · `06_on_ledge` · `07_stairs`(0.76 m 지점) · `08_deck_top`(1.51 m) · `09_ramp` · `10_wall_push`(x 5.68 — 벽면 6.0 − 반지름 0.3) · `11_camera_pulled_in`(집에 가려 2.05 m로 당김) · `12_narrow_gap` · `13_edge` · `14_falling`(카메라 고정·바라봄) · `15_recovered`(남쪽 복귀 지점, 낙하 한계 아래로 간 뒤 0.98 s) · `16_npc_focus`(머리 위 표시, NPC는 서쪽을 봄) · `17_npc_interacted`(E 뒤 NPC가 플레이어 쪽으로 돌아봄) + `index.md`(장면별 위치·속도·바닥·카메라 거리). 만든 스크립트 `build/scratch/P2-B/evidence.gd`(`tools/ci/g --windowed --resolution 1920x1080 --path . --script res://build/scratch/P2-B/evidence.gd`).

## 실제로 돌린 명령과 결과

- `tools/ci/run_ci.sh`(기준선) → `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 424.
- 물리 엔진: `project.godot`에 `physics/3d/physics_engine` 없음 → `DEFAULT`(설정 힌트 "DEFAULT,Jolt Physics,GodotPhysics3D,Dummy"). 손 시험은 이 기본값으로.
- 손 시험(headless): `tools/ci/g --headless --path . --script res://build/scratch/P2-B/drive.gd` — 걷기 3 s 8.84 m · 달리기 3 s 16.39 m · 제자리 회전 위치 변화 0 · 점프 최고 1.17 m · 남쪽 낙하 → (0, 0, 15.5) · 계단 → 1.51 m · 경사 → 1.52 m · 벽 최대 x 5.697 · 좁은 틈 통과 · NPC 상호작용 신호.
- 단위·회귀(headless): `tools/ci/run_tests.sh --add res://tests/unit/presentation` → 51/51 PASSED, 고아 0.
- 창 모드(작업 중): `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_explore_scenarios.gd` → 2/2 PASSED(SCN-01 10.5 s · SCN-02 34.3 s). 처음 실행에서 SCN-02가 카메라 최저 y −0.58 m를 잡아 N-B09로 고침.
- **`tools/ci/run_ci.sh`**(커밋 `d4be894`, 깨끗한 트리) → `CI_VERDICT RESULT: PASS failed_checks=0`, GdUnit4 testcase **475**(기준선 424 + 51), V6 xml=475·static=475, V11 orphans 0, L1 계층 검사 PASS, G1 pass — run `20261129T225353Z-d4be894-2yjy`.
- **`tools/ci/run_ci.sh --phase 2 --windowed`**(같은 커밋, C0 `dirty=False`) → `CI_VERDICT RESULT: FAIL failed_checks=5`, run `20261129T225548Z-d4be894-zrk3`, `verdict.json` SHA-256 `5e409d2293b8e1374b63666df809e7d9bc38a6dccc6093f6f70beaf34f357e03`.
  - **P2-B 몫**: SCN-01·SCN-02는 `missing_in_source`·`failed`·`not_executed` 어디에도 없음(`required` 127 · 소스에 있음 120 · 실행·통과 119). **W1 pass**(창 모드 testcase 6 = P1 4 + SCN 2, V 규칙 모두 통과 — SCN-01 10.5 s · SCN-02 34.3 s). R2 pass(중복·오타·자리 0), G1 pass(commit d4be894, dirty False, phase 2).
  - 실패 5건은 모두 다른 작업자 몫: R1 missing 7 = PB-T01·T02·T03·T04·T06·T08·T09(P2-A·P2-C) · T1 = `scene_perf_check`·`asset_check` 없음(P2-C, D-041 도입 Phase P2) · R3 failed 1 = **PS-T11** `test_test_directories_exist`(`tests/performance`에 suite 0 — P2 부터 ≥ 1, PB-T01 등이 들어오면 풀림) · 그 때문에 V2(C6 종료 100)·V5(failure 1).
- 이 worktree는 `presentation/characters/character_rig.gd.uid`(가져오기가 만드는 파일, Q-B4)를 커밋하지 않았다 — 게이트 실행 전에 지우고 돌렸고, 실행 뒤 다시 생긴 파일은 추적하지 않는 채로 둔다.
