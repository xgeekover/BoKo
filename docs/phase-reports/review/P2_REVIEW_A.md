# Phase 2 반박 검토 A — 게임플레이 정확성·계약 (독립 검토자, 2026-12-05)

> 대상 커밋 `d4d8a92`(main). 범위: `presentation/explore/**`·`camera/**`·`input/**`·`characters/**`·`procedural/**`·`audio/**`, 허브 조립(`presentation/app/**` — SceneManager S5 args·CompositionRoot·App bench 프로필).
> 계약: ARCHITECTURE §7.1·§7.4·§9·R-3/R-16/R-18/R-19 · ADR-0010 · ADR-0026 · GAME_DESIGN 탐험·캐릭터 절 · UI_UX_SPEC 카메라·탐험 · TEST_PLAN SCN-01/02·§7 MAN-P2-02/03.
> 제외(알려진 항목): PHASE2_PLAN "단계 1 진행 기록"·PHASE2_NOTES_A~D의 결정·요청(N-D10 바램, 울타리 너머 흰 띠, N-D16 끊김, N-D13, 창 축소, vsync 40 FPS, 부하 통제, P7 메시 캐시, P3/P4 퍼즐 카메라·클릭 이동, 정본 변경 요청).
> 판정: **CONFIRMED** = 재현(명령·출력 첨부)했거나 인용한 줄로 모호하지 않음 · **PLAUSIBLE** = 재현하지 못함. 재현은 스크래치 사본 `build/scratch/p2_review_a/proj/`(git 무시)에서만 했다. 저장소 추적 파일은 이 파일 말고 고치지 않았다.

## 요약

| 심각도 | 수 | 항목 |
|---|---|---|
| CRITICAL | 0 | — |
| MAJOR | 1 | A-01 장애물이 1 m 안이면 스프링 암이 1.0 m로 고정 → 카메라가 집·전망대 상자 속 |
| MINOR | 5 | A-02 옆걸음 자동 정렬 원 그리기 · A-03 당겨진 카메라에서 점프하면 머리가 화면 밖 · A-04 충돌 몸 < 보이는 모양(상자 NPC·바위·소나무) · A-05 낙하 복귀에 "구름 퐁" 없음 · A-06 경사 한계 46° 무효(55°까지 오름, 58° 중간 걸림) |

- **판정**: CONFIRMED 6 · PLAUSIBLE 0. 재현은 모두 스크래치 사본 `build/scratch/p2_review_a/proj/`의 GdUnit 스위트 `tests/rev_a/`(실제 시험 허브·InputManager·InputMap·CameraController·PlayerController — `explore_driver.gd` 그대로, 대역은 FakeRig·자리 표시 캡슐뿐)와 `build/scratch/p2_review_a/run.sh <res://…> [초]`(외부 시간 제한 `tools/ci/to` 포함, headless). 물리·카메라 변환 계산은 창 여부와 무관해 headless 수치로 판정했다. 창 모드 스크린샷은 이 Mac의 화면이 그려지지 않는 상태(`DisplayServer.window_can_draw() == false` — 빈 흰 그림)라 얻지 못했다.
- **게이트 영향**: A-01은 사용자 점검 MAN-P2-03 #2·#4를 **점검표 절차 그대로** 하면 재현된다(집 뒤 벽에서 0.3 m에 서기 → 카메라가 벽 22 cm 안, 집 둘레 걷기 → 약 2.7 s 동안 집 속). SCN-01·SCN-02 자동 시험은 카메라를 벽 가까이 두지 않고 "머리가 화면 안"만 보므로 이것을 잡지 못한다 — 게이트 판정 전에 고치거나 MAN-P2-03 결과에서 예상해 둘 것. A-03은 같은 원인(당겨진 카메라)의 부수 증상이다.
- **알려진 항목과의 관계**: 6건 모두 PHASE2_PLAN 진행 기록·NOTES_A~D·PHASE2_MANUAL_CHECKS에 없다. 울타리 넘기(점프 1.1 m > 울타리 1.0 m)는 MAN-P2-02 #13 "(관찰)"로 이미 올라 있어 따로 적지 않았다.
- **확인했지만 결함을 찾지 못한 것**: 아래 "결함 없음" 절.

## 발견 항목

### A-01 · MAJOR · CONFIRMED — 장애물이 1 m보다 가까우면 스프링 암이 `MIN_DISTANCE`(1.0 m)로 **고정**돼 카메라가 집·전망대 상자 속으로 들어간다

- **위치**: `presentation/camera/camera_controller.gd:319`(`return clampf(safe - CameraTuning.COLLISION_MARGIN, CameraTuning.MIN_DISTANCE, length)`) · `:275-281`(당긴 값이 곧 `_distance`) · `presentation/camera/camera_tuning.gd:35`(`MIN_DISTANCE: float = 1.0`)
- **계약**: GAME_DESIGN §4.1.3 "스프링 암으로 **지형에 박히지 않음**" · TEST_PLAN §7.2 MAN-P2-03 "벽에 가릴 때 처리(투명화·당김)" · PHASE2_MANUAL_CHECKS MAN-P2-03 #2 "카메라가 땅·벽 속으로 들어가지 않는다", #4 "집 모서리를 돌기".
- **실패 시나리오**: 아이가 집(또는 전망대·좁은 틈 덩어리) 벽 가까이를 따라 걷거나, 벽에 등을 대고 서 있거나, 벽으로 걸어간 뒤 `Q`/`R`(또는 오른쪽 드래그)로 카메라를 돌린다. 구 쓸기는 벽까지 0.1 m 안쪽에서 막히는데(`safe - 0.08`), 그 값이 `MIN_DISTANCE` 1.0으로 **올려 잡혀** 카메라는 피벗에서 1.0 m — 수평 0.82 m 뒤 = 벽면 안쪽 약 0.5 m — 에 놓인다. 가림 처리의 목적(벽 앞으로 당기기)과 반대로 장애물 **안**에 카메라를 넣는다. 단면 BoxMesh는 안에서 보면 컬링되므로 화면은 벽 속에서 "벽이 사라진" 장면이 된다. 아이가 카메라를 돌리는 동안 1초 넘게 이어진다.
- **증거**(스크래치 `build/scratch/p2_review_a/proj/tests/rev_a/test_rev_a_camera.gd` — 실제 시험 허브·InputManager·`camera_orbit_*` 액션·CameraController 그대로, `build/scratch/p2_review_a/run.sh res://tests/rev_a/test_rev_a_camera.gd`):
  ```
  REV cam-house: player (5.686672, 0.0, -3.5) frames camera inside house: 79 /150 worst depth 0.51 m at (6.505803, 1.473576, -3.505741) arm 1.00
  test_orbit_behind_player_with_back_to_house_wall FAILED — camera inside the house box for 79 frames (worst 0.51 m inside …, arm 1.00 m)
  REV cam-deck: player (-8.0, 0.0, -5.686672) frames inside deck: 44 worst 0.03 at (-8.003773, 1.473576, -6.499851)
  test_camera_behind_player_with_back_to_deck_wall FAILED — camera inside the deck box for 44 frames
  Statistics: 2 test cases | 0 errors | 2 failures | 0 orphans
  ```
  (집 = x 6~12·y 0~3·z −6~−1 상자, 전망대 = x −14~−6·y 0~1.5·z −14~−6 상자. 전망대 경우 카메라는 윗면 3 cm 아래·옆면 0.5 m 안 — near 0.1 m라 윗면이 잘려 보인다.)
  **카메라를 돌리지 않아도** 생긴다 — 같은 파일 `test_man_p2_03_4_behind_house`(점검표 MAN-P2-03 #4 "집 뒤(북쪽)로 돌아가서 카메라와 보코 사이에 집이 오게 서기" 그대로)·`test_round_house_corner`(집 네 면을 벽에서 0.15 m 떨어져 걸어서/달려서 한 바퀴, 카메라 입력 없음 — 자동 따라가기·정렬만):
  ```
  REV behind-house gap 0.3: cam (9.0, 1.473576, -5.780848) arm 1.00 inside house 0.22 head on screen true
  REV behind-house gap 0.6: cam (9.0, 1.473576, -6.080848) arm 1.00 inside house 0.00 …
  REV round-house run=false: camera inside house frames 164, worst 0.37 m
  REV round-house run=true: camera inside house frames 87, worst 0.21 m
  ```
  즉 사용자 점검 MAN-P2-03 #4·#2를 하는 그대로 재현된다(벽에 0.3 m 붙어 서면 카메라가 벽 22 cm 안, 집 둘레를 걸으면 약 2.7 s 동안 집 속). 무작위 자유 이동 흉내(A-03 증거와 같은 실행)에서도 12,435프레임 중 120프레임.
- **왜 자동 시험이 못 잡았나**: `test_camera_follow.gd`의 가림 시험은 벽이 피벗에서 수 m 떨어진 경우만 본다(당긴 길이 > 1 m). SCN-02·화면 이탈 감시는 "보코 머리가 화면 안"만 본다 — 카메라가 벽 속에 있어도 보코는 보인다.
- **고칠 방향(참고)**: 쓸기 결과가 `MIN_DISTANCE`보다 짧으면 길이를 올려 잡지 말고 그 길이(최소 near + 반지름)를 쓰거나, 피벗을 위로 올려(높이각을 키워) 다시 쓸기. "아무리 당겨도 1 m"는 장애물이 없는 방향에서만 의미가 있다.

### A-02 · MINOR · CONFIRMED — `D`(또는 `A`)만 누르고 있으면 자동 정렬이 카메라를 계속 돌려 보코가 원을 그리며 걷는다(옆으로 가려던 아이가 엉뚱한 곳에 닿음)

- **위치**: `presentation/camera/camera_controller.gd:243-247`(이동 중 1.5 s 뒤 `behind_yaw = 대상 yaw`로 정렬 — 제외 조건은 차이 > 135°뿐) · `presentation/explore/player_controller.gd:256-257`(이동 방향 = 카메라 yaw 기준) · `camera_tuning.gd:26-30`
- **계약**: GAME_DESIGN §4.1.2 "이동 … **카메라 기준 방향**" + §4.1.3 "캐릭터 뒤로 천천히 자동 정렬(이동 중 1.5 s 지연)" — 두 규칙을 그대로 합치면 옆걸음(입력 방향이 카메라와 90°)에서 되먹임이 생긴다: 카메라가 보코 등 뒤로 돌면 "오른쪽"도 같이 돌고, 보코는 다시 90° 옆을 보므로 정렬이 끝나지 않는다. N-B03은 "카메라 쪽으로 걸어오면(135° 넘게) 정렬 안 함"만 다뤘다.
- **실패 시나리오**: 아이가 울타리·가장자리를 따라 오른쪽으로 가려고 `D`만 누르고 있다. 1.5 s 뒤부터 카메라가 1.0 rad/s로 돌고 이동 방향도 함께 돌아 반지름 약 3 m(걷기)·5.5 m(달리기)의 원을 그린다. 시험 허브 시작 자리에서 `D`만 6 s 누르면 동쪽이 아니라 남쪽으로 꺾여 좁은 틈 서쪽 덩어리 앞에 붙어 멈춘다. 남·서쪽 열린 가장자리 근처에서는 "옆으로 걸었는데 떨어졌다"가 된다. MAN-P2-03 #6("급회전 멀미")·MAN-P2-02 #12("이상한 움직임")에서 사용자가 볼 수 있다.
- **증거**(`build/scratch/p2_review_a/proj/tests/rev_a/test_rev_a_move.gd::test_hold_d_only` — 실제 키 이벤트 `D` 하나만):
  ```
  REV strafe: t=1s pos=(2.8,8.0) camyaw=0° | t=2s pos=(5.8,8.2) camyaw=-22° | t=3s pos=(7.7,9.7) camyaw=-80° | t=4s pos=(7.8,9.7) camyaw=-94° | …
  REV strafe: displacement 7.97 m after 6 s walking (path ≈ 18 m), camera turned -94°
  ```
  (t = 3 s부터 (7.8, 9.7) = 좁은 틈 서쪽 덩어리(z 10~11.5) 북쪽 면에 밀려 서 있음 — 처음 바라던 방향은 +X. 출력의 "path ≈ 18 m"는 시험이 적은 명목값(6 s × 3 m/s)이고 실제로는 3 s 뒤부터 막혀 있었다. t = 2→3 s 동안 카메라 58° ≈ 1.0 rad/s = `ALIGN_MAX_SPEED`)
- **고칠 방향(참고)**: 입력이 "앞쪽"(카메라 기준 앞 ±60° 정도)일 때만 자동 정렬, 또는 옆걸음 중에는 정렬 속도를 크게 줄이기. 정본(§4.1.3)에 "옆걸음 제외"를 적을지 Queen 판단.

### A-03 · MINOR · CONFIRMED — 카메라가 벽 때문에 당겨진 상태(≈1~1.6 m)에서 점프하면 보코 머리가 화면 위로 잘려 나간다

- **위치**: `presentation/camera/camera_controller.gd:255-267`(바라보는 점 = 피벗, 수직 감쇠 `FOLLOW_RATE_Y` 5/s — 거리와 무관) · `:281-286`(당겨진 거리에서도 같은 피벗을 바라봄) · A-01의 `MIN_DISTANCE` 고정과 겹친다.
- **계약**: TEST_PLAN §7.2 MAN-P2-03 "캐릭터가 화면 밖으로 나가지 않음" · PHASE2_MANUAL_CHECKS MAN-P2-03 #2 "점프 턱·전망대 위에서 점프 … 보코가 화면 밖으로 나가지 않는다". 시나리오 감시(`explore_driver.gd` `offscreen_frames` = 머리 점 `발 + 1.2 m`가 화면 밖)와 같은 기준.
- **실패 시나리오**: 집·좁은 틈·전망대 벽 가까이에서(카메라가 벽 앞으로 당겨진 채) 점프한다. 수직 시야 60°라 1 m 거리에서 피벗 높이의 위아래 가시 폭은 ±0.58 m뿐인데, 피벗은 위로 초당 5의 감쇠로 늦게 따라가므로 점프 정점에서 머리(+0.3 m + 점프 높이)가 화면 위 밖으로 나간다. 몸 가운데는 보인다.
- **증거**(`build/scratch/p2_review_a/proj/tests/rev_a/test_rev_a_fuzz.gd::test_free_roam` — 까다로운 자리 31곳으로 가서 무작위 이동·점프·카메라 회전 60회, 12,435 물리 프레임, `--fixed-fps 60`, `EXTRA="--fixed-fps 60" build/scratch/p2_review_a/run.sh res://tests/rev_a/test_rev_a_fuzz.gd 600`):
  ```
  REV fuzz: off frames 136
  REV fuzz: off by arm { "1.00": 99, "1.01": 2, … "1.57": 1, "1.60": 1 }
  REV fuzz: off pos=(5.68,0.73,-1.34) floor=false arm=1.00 zoom=7.0 cam_in=house body_on_screen=true camy=1.71
  REV fuzz: off pos=(-14.29,1.06,-11.42) floor=false arm=1.00 zoom=7.0 cam_in= body_on_screen=true camy=2.00
  REV fuzz: off pos=(9.82,0.98,12.98) floor=false arm=1.57 zoom=7.0 cam_in= body_on_screen=true camy=2.24
  ```
  136프레임 모두 공중(`floor=false`), 모두 당겨진 팔(≤ 1.6 m), 그중 99프레임이 1.00 m 고정값. 같은 실행에서 벽 침투 0·끼임 감시 발동 0(아래 "확인했지만 결함 없음").
- **고칠 방향(참고)**: 당겨진 거리에 비례해 바라보는 점을 대상 머리 쪽으로 올리거나(가까울수록 피벗 수직 감쇠를 빠르게), 가까울 때 높이각을 키워 위에서 내려다보기.

### A-04 · MINOR · CONFIRMED — 충돌 몸이 보이는 모양보다 작다: 보코가 상자 NPC·큰 바위 옆 덩어리·곁 작은 바위·소나무 아랫가지 속으로 들어가 보인다

- **위치**: `presentation/explore/npc_view.gd:10,32-37`(모든 NPC 충돌 = 반지름 0.35 캡슐 고정 — 리그 모양과 무관) · `presentation/explore/test_hub/explore_test_hub.gd:71-75,203-216`(나무 충돌 = 줄기 원기둥 반지름 0.24 고정, 큰 바위 = 0.75 × 배율, "곁 작은 바위" 3개는 충돌 없음) · 메시: `presentation/procedural/npc_parts.gd:57`(box 몸 0.78 × 0.52)·`lowpoly_props.gd:17-19,33,53-55`
- **계약**: GAME_DESIGN §4.1.2 "충돌 — 벽·나무·바위 **통과 불가**" · PHASE2_MANUAL_CHECKS MAN-P2-02 #4 "구석의 나무와 큰 바위를 밀어 보기 — 지나가지 못한다", #12 "NPC에게 `E`(두 NPC 모두)". 사용자는 "보이는 것"으로 통과 여부를 판정한다.
- **실패 시나리오**: 전망대 위 상자 NPC(TestBuilder)에게 다가가면 보코 몸이 NPC 몸·팔에 0.14 m 묻힌다. 큰 바위를 밀면 옆 덩어리(반경 1.14 m)·곁 작은 바위(1.0 m까지, 충돌 없음) 속으로 보코가 0.3~0.4 m 들어간다. 소나무 아랫가지(보코 키 높이 안 반경 0.7~0.8 m × 배치 배율 1.05~1.25)는 줄기 충돌 0.24 m라 보코가 가지 속까지 들어간다. 점검하는 사람에게는 "바위·나무를 조금 뚫고 들어간다"로 보인다. 데이터 정의만 있는 거북 NPC(`npc_turtle`, P4)는 보이는 반경 0.74 m로 0.39 m가 묻힌다.
- **증거**(스크래치 `build/scratch/p2_review_a/proj/tests/rev_a/measure.gd` — 실제 생성기 메시의 꼭짓점을 노드 변환까지 적용해 원점 기준 최대 수평 거리, `tools/ci/g --headless --path . --script res://tests/rev_a/measure.gd`):
  ```
  REV npc box visible radius 0.49 m (NpcView capsule 0.35, player can be at 0.65 from centre → overlap 0.14)
  REV npc turtle visible radius 0.74 m (… overlap 0.39)
  REV rock_large v0 visible radius 1.14 (collider 0.75)
  REV rock_large v1 x0.9 visible radius 1.02 (collider 0.675)
  REV rock_small v1 radius 0.31 at 0.70 from big-rock centre → reaches 1.01, no collider
  REV tree_pine v1 visible radius below 1.2 m: 0.81 (collider 0.24)
  REV tree_round v0 visible radius below 1.2 m: 0.60 (collider 0.24)
  ```
- **고칠 방향(참고)**: NPC 충돌 반지름을 리그 모양에서(예: `NpcParts.dims` 또는 리그 AABB) 받거나 모양별 표로, 바위·나무 충돌은 보이는 메시의 아래쪽 반경(배율 포함)에 맞추기. 곁 작은 바위는 충돌을 주거나 큰 바위 충돌 원 안으로 옮기기.

### A-05 · MINOR · CONFIRMED — 섬 밖 낙하 복귀에 "구름 퐁"이 없다: 보코가 1 s 뒤 복귀 지점에 말없이 순간 이동한다

- **위치**: `presentation/explore/player_controller.gd:371-394`(`_begin_fall`: 이동 혼합 0·카메라 고정만 / `_process_recovery`: 1 s 뒤 `place_at` + `fell_and_recovered` — 리그 `fail {kind: fall}`·구름 효과·소리 호출 없음) · `world_hub_controller.gd:366-367`(신호를 그대로 넘길 뿐)
- **계약**: GAME_DESIGN §4.1.2 낙하 행 "섬 밖으로 떨어지면 1.0 s 뒤 **구름 퐁**으로 마지막 안전 지점에 돌아옴"(REQ-CHAR-013) · §10 소리 표 "`core.sfx.fall` + `cloud_puff` — 떨어짐 → 구름 퐁". 리그에는 이미 `fail {kind: fall}`(팔 휘젓기 → 가라앉기 → 구름 퐁, P2-A N-A05)이 있는데 탐험 쪽이 부르지 않는다. PHASE2_NOTES_B·D에 이 차이를 적은 줄이 없다(알려진 항목 아님).
- **실패 시나리오**: 아이가 가장자리에서 떨어지면 카메라가 멈춘 채 보코가 구름 바다 쪽으로 사라지고 1초 뒤 아무 연출 없이 섬 위에 나타난다. "벌점 없는 즐거운 실패"(구름이 받아 줌)라는 설계 의도가 화면에 없다. 사용자 점검 MAN-P2-02 #6·#7은 "1초쯤 뒤 섬 위로 돌아온다"만 묻기 때문에 통과하지만 정본 묘사와 다르다.
- **증거**: 위 줄 인용 — `_begin_fall()`은 `_recovering = true · _recover_left = 1.0 · _turn_left = 0 · _jump_buffer = 0 · _interaction.clear() · _push_locomotion(0.0) · _camera.hold(true)`뿐이고 `_process_recovery()`는 `place_at(target, _spawn - target) · recoveries += 1 · fell_and_recovered.emit()`뿐이다(`_rig.play_state` 호출은 `jump`·`turn`·`interact` 세 곳만 — `grep -n play_state presentation/explore/player_controller.gd` → 299·342·411행). `core/data/assets/asset_keys.json`에도 `core.sfx.fall`·`core.sfx.cloud_puff` 키가 없다.
- **고칠 방향(참고)**: 복귀 순간(또는 낙하 시작) `rig.play_state(&"fail", {"kind": &"fall"})`·`fail` 뒤 복귀, 효과음 키 추가 — 또는 P2 범위가 아니면 정본 반영 단계에서 "P2는 순간 복귀만"을 적는다.

### A-06 · MINOR · CONFIRMED — 경사 한계 46°가 지켜지지 않는다: 다리 광선(`SeparationRayShape3D`, `slide_on_slope = false`) 때문에 55°까지 끝까지 걸어 오르고, 58°에서는 비탈 중간에 걸려 끼임 감시가 두 번 발동한다

- **위치**: `presentation/explore/player_controller.gd:62`(`floor_max_angle = 46°`) · `:77-85`(다리 광선 — `slide_on_slope = false`라 닿은 면이 무엇이든 법선을 광선 방향 = 위로 돌려준다 → 비탈도 "바닥") · `player_tuning.gd:32`(`FLOOR_MAX_ANGLE_DEG = 46.0 # 이보다 가파르면 벽(미끄러져 내려옴)`)
- **계약**: ARCHITECTURE §5.15 PlayerController — 수치의 한 곳 = `PlayerTuning`(그 표가 46°를 "벽"의 경계로 적었다) · PHASE2_NOTES_B N-B03 "경사 한계 46°" · GAME_DESIGN §4.1.2 충돌 행 "벽·나무·바위 통과 불가". 캡슐 밑이 발보다 0.3 m 높아서, 비탈이 약 60°보다 완만하면 캡슐은 비탈에 닿지 않고 광선만 닿는다 — 그래서 46°는 실제로 아무것도 막지 않는다.
- **실패 시나리오**: P2 시험 허브에는 46~60° 면이 없어 지금은 드러나지 않지만, P4 모듈 허브(바위 언덕·절벽 면·`LowPolyTerrain.hill` 충돌)에서 50° 남짓한 바위 비탈을 "벽"으로 둔 곳은 아이가 그냥 걸어 올라 놀이 구역 밖으로 나간다. 58° 전후 면에서는 보코가 비탈 중간에 서 버려(바닥 판정 true) 계속 밀면 끼임 감시가 들어 올림 → 복귀 지점 순간 이동을 낸다.
- **증거**(스크래치 `build/scratch/p2_review_a/proj/tests/rev_a/test_rev_a_slope.gd` — 시험 허브에 시험 허브 경사와 같은 방식(회전한 상자)으로 높이 3 m 비탈 5개를 더하고 걸어서 오르기 4 s, `EXTRA="--fixed-fps 60" build/scratch/p2_review_a/run.sh res://tests/rev_a/test_rev_a_slope.gd`):
  ```
  REV slope 40°: max climb y 2.98 m (top 3.0), on-floor frames on slope 66, …
  REV slope 50°: max climb y 2.97 m (top 3.0), on-floor frames on slope 54, …
  REV slope 55°: max climb y 2.96 m (top 3.0), on-floor frames on slope 49, …
  REV slope 58°: max climb y 1.40 m (top 3.0), on-floor frames on slope 15, rest y 1.63, floor true, trips 2
  REV slope 65°: max climb y 0.02 m (top 3.0), on-floor frames on slope 0, …
  ```
  (`trips`는 같은 감시 객체의 누계 — 58° 판에서 2회 발동)
- **고칠 방향(참고)**: 다리 광선이 닿은 면의 실제 법선을 따로 쏘아(`PhysicsRayQuery` 또는 `get_floor_normal` 대신 아래 광선) `floor_max_angle`보다 가파르면 광선을 끄고 미끄러지게, 또는 `slide_on_slope = true` + 계단 처리를 다른 방식으로. 최소한 PlayerTuning 주석·N-B03 문구를 실제 동작(≈ 60°)으로 고치고 P4 모듈 작가 안내(MODULE_SYSTEM 허브 충돌 규칙)에 "벽은 수직 면으로"를 적기.


## 확인했지만 결함을 찾지 못한 것 (재현 시도 포함)

- **일시정지·재개·설정·장면 전환(셸 실물)** — `tests/rev_a/test_rev_a_shell.gd`(ShellFixture = main.tscn + App.boot + SceneManager + UIManager + 셸 InputManager·AudioManager): 허브에서 걷는 중 Esc → 트리 정지·`pause` 모달·문맥 UI_MODAL, 20프레임 동안 위치 그대로, 일시정지 중 휠은 InputManager가 받지 않음(쌓이지 않음), Esc → 재개·EXPLORE·다시 걸음 / 일시정지 → 설정 → 뒤로 → 계속 / 일시정지 → 「메인 메뉴」 → 허브 다시 열기 2회: 매번 트리 정지 해제, 문맥 스택 비움, 셸 `InputManager.action_triggered` 연결 증가 0(허브 안에서 +1 = PlayerController, 나가면 0), `events.settings_changed` 연결 증가 0, 노드 수 메뉴 기준 +0, 고아 노드 0, 처리되지 않은 오류 로그 0.
- **§7.1 process_mode**: ContentRoot `PAUSABLE`(main.tscn), WorldHubController `_init`에서 `PAUSABLE`, Player·CameraRig·Npcs·ExploreSfx·리그는 상속 — 리그 트윈(`create_tween()` = 노드에 묶임, `TWEEN_PAUSE_BOUND`)도 함께 멈춤. PlayerController `_on_action`은 `can_process()`를 봐서 일시정지 중 jump·interact를 버린다.
- **§9 CharacterRig 경계**: 소비 코드(`presentation/explore/**`·`app/**`)에 구체 리그 이름 0(`grep ProceduralRig|ProceduralBokoRig|ProceduralNpcRig` — 주석 2줄만, procedural 폴더), 루트 위치·방향 불변(안쪽 `Model`·`Body`만 트윈), 한 번 재생이 끊겨도 `state_finished`(다음 프레임) — PlayerController는 받으면 혼합 값을 다시 보내고 `set_locomotion`은 한 번 재생을 끊지 않는다 → 점프·제자리 회전·상호작용 뒤 반복 상태로 돌아옴(조합: 회전 중 점프, 공중 상호작용 — 코드 경로 확인, 실제 리그 경로는 `tests/integration/explore/test_hub_assembly.gd`가 이미 덮음).
- **자유 이동 흉내**(`tests/rev_a/test_rev_a_fuzz.gd` — 집 모서리·좁은 틈·계단 옆·경사 옆·점프 턱·전망대 모서리·나무·큰 바위·NPC·게시판·울타리 구석·열린 가장자리 31곳 × 60회, 각 자리에서 무작위 8방향·달리기·점프 20 %·카메라 회전, 12,435 물리 프레임): 벽·전망대·점프 턱·틈 덩어리 **침투 0**, 끼임 감시 발동 0, 의도치 않은 높이 튐 없음(최고 2.67 m = 전망대 위 점프), 낙하 5회 모두 정상 복귀. (드라이버의 "1 s 이동 < 5 cm" 기록 48건은 직선 길찾기가 벽을 미는 구간이라 결함 아님.)
- **가장자리 걸침**(캡슐 둥근 밑이 섬 모서리에 걸려 반쯤 묻힌 채 서는가 — `test_rev_a_move.gd::test_edge_*`): 키보드 속도(3·5.5 m/s)와 떨어지자마자 손 떼기·반대로 누르기 모두 걸리지 않고 떨어져 1회 복귀. 재현 안 됨.
- **SCN-01·SCN-02가 주장하는 것**: 대본(걷기 3 s 7.5~9.1 m·달리기·제자리 회전 >170°·점프 >1 m·NPC 상호작용 신호·벽 5 s 밀기 통과 0·울타리 모서리·남/서 낙하 1.0 s 뒤 정해진 복귀 지점·경사/계단/틈 경로 끼임 감시·화면 이탈 감시)은 각 항목을 실제 값으로 단언하고, NOTES_B의 변이 13개가 판별력을 보였다. 자동 시험이 덮지 않는 빈틈은 A-01(카메라와 벽 거리)·A-06(경사 한계)이다.
- **ADR-0026**: 맨 위 문맥만 받음(EXPLORE 밖이면 이동 0·jump/interact 거부·회전/휠 누적 비움), 전환 잠금, 텍스트 포커스 UI_MODAL, Esc = `ui_back` 한 번(PRESS_ORDER), F3 = 디버그·벤치 프로필에서만(`App._attach_debug_overlay`가 `debug_reactions = true`), 게임패드 미지원과 충돌 없음.
- **허브 조립(`presentation/app/**`)**: SceneManager S5가 `setup(services, args)`를 add_child **전에** 부르고 args에 셸 input·audio(·perf_sampler)를 얹음(Q-B1) — 허브가 자기 InputManager를 만들지 않음. CompositionRoot: `asset_keys.json` 없음·읽기 실패·해석 실패 = boot_errors 3종, 같은 표를 ResourceManager·ModuleValidator에. `build_profile`(bench·debug·release)은 PlatformPort로만 묻는다(R-16 지킴).
- **계층 규칙**: 범위 안 `.gd`에 `get_tree().paused =`·`change_scene`·`"/root"`·`OS.*`(허용 `OS.is_debug_build` 제외)·흐름/저장 쓰기 호출 없음(R-3/R-16/R-18/R-19). WorldHubController는 일시정지를 `GameManager.set_overlay`로 요청만 한다.
- **효과음**: ExploreSfx는 허브(PAUSABLE) 자식이라 일시정지 중 새 소리 없음, 순간 이동(`place_at`)·복귀에서 발소리·착지 소리 없음, 착지 소리는 공중 ≥ 0.12 s·아래 속도 ≥ 2 m/s만.
