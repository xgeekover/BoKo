class_name CameraTuning
extends RefCounted
## 탐험 카메라 수치의 한 곳(ARCHITECTURE §5.15 CameraController — "코드는 한 곳의 상수 표"). 값의 정본 = GAME_DESIGN §4.1.3
## (거리 7 m · 높이각 35° · 이동 중 1.5 s 지연 자동 정렬 · 휠 줌 5~10 m · 스프링 암으로 지형에 박히지 않음)과 UI_UX_SPEC §7.7
## (카메라 셰이크 없음 · 움직임 줄이기면 컷). 정본에 없는 값(감쇠율·속도 한계)은 이 표가 처음 정한 값 — PHASE2_NOTES_B.

const FOLLOW_DISTANCE: float = 7.0       # m — 기본 거리(줌 시작값)
const ZOOM_MIN: float = 5.0
const ZOOM_MAX: float = 10.0
const ZOOM_STEP: float = 0.5             # 휠 한 칸
const PITCH_DEG: float = 35.0            # 내려다보는 각
const PIVOT_HEIGHT: float = 0.9          # m — 대상 발밑 위로 바라보는 점(보코 키 1.2 m의 가슴·머리 사이)
const FOV_DEG: float = 60.0
const NEAR: float = 0.1

# --- 따라가기 감쇠(급이동 없음 — 멀미 방지) ---
## 수평 따라가기 감쇠(예전 FOLLOW_RATE_XZ 10/s — 달리기 뒤처짐 약 0.55 m)는 뺐다(수정 라운드 2 F-1·F-3 — camera_controller "스프링 암"):
## 카메라 자리·바라보는 점이 수평으로 대상과 같이 간다. 회전(yaw)·높이각 감쇠와 수직 감쇠는 그대로
const FOLLOW_RATE_Y: float = 5.0         # 1/s — 점프로 화면이 출렁이지 않게 수직은 느리게
const MAX_LAG: float = 2.5               # m — 수직으로 이보다 뒤처지면 그만큼만 끌려 온다
const AIR_DROP_LIMIT: float = 1.0        # m — 대상이 공중에 있는 동안 바라보는 점이 마지막 바닥보다 이만큼 넘게 내려가지 않는다(가장자리 낙하·뛰어내리기)

# --- 회전(수동 Q/R·오른쪽 드래그, 자동 정렬) ---
const ORBIT_SPEED: float = 1.8           # rad/s — 키를 끝까지 누를 때(약 103°/s)
const ORBIT_DAMP: float = 10.0           # 1/s — 회전 속도가 부드럽게 붙고 멎는다
const MAX_YAW_SPEED: float = 2.5         # rad/s — 어떤 경우에도 넘지 않는 회전 속도(급회전 없음)
const ALIGN_DELAY_SEC: float = 1.5       # 이동이 이만큼 이어지고 수동 회전이 이만큼 없으면 뒤로 정렬 시작
const ALIGN_RATE: float = 1.2            # 1/s 지수 감쇠
const ALIGN_MAX_SPEED: float = 1.0       # rad/s
const ALIGN_MIN_SPEED: float = 0.5       # m/s — 대상이 이보다 빠를 때만 "이동 중"
## 정렬은 대상이 카메라 앞쪽 ±이 각도 안으로 갈 때만(A-02 — 옆걸음 `D`·`A`(90°)·뒤로 걷기에서는 하지 않는다: 이동이 카메라 기준이라
## 옆으로 가는 동안 정렬하면 카메라가 돌고 "오른쪽"도 같이 돌아 원을 그렸다. 예전 값 135°는 카메라 쪽으로 걸어올 때만 뺐다 — N-B03)
const ALIGN_FORWARD_DEG: float = 60.0
const MANUAL_SETTLE_SEC: float = 0.3     # 수동 회전(Q/R·드래그)을 놓은 뒤 감쇠로 더 도는 시간 — 그동안은 "손으로 돌리는 중"

# --- 가림(스프링 암 — 당기기) ---
const COLLISION_RADIUS: float = 0.25     # m — 구 쓸기 반지름(가까운 면에 카메라가 박히지 않게, NEAR보다 넉넉히)
const COLLISION_MARGIN: float = 0.08     # m
## m — 정본 GAME_DESIGN §4.1.3 v0.4.1 ②: 카메라 ↔ 보코 **가슴**(발밑 + CHEST_HEIGHT) 거리는 어떤 경우에도 이 값 이상. 짧아져야 하면
## 당기지 않고 높이각을 올린다. **팔 길이를 이 값으로 올려 잡지 않는다**(Phase 2 수정 A-01 — 예전 `clampf(…, MIN_DISTANCE, …)`가 카메라를
## 벽 안에 넣었다. Queen D-051 E-1 — 최우선: 카메라는 어떤 경우에도 충돌 지형 안에 들어가지 않는다). 쓸기가 막힌 길이는 그대로 쓴다 —
## 0.25 m 구가 지나간 자리라 카메라 둘레 0.25 m는 늘 비어 있다. 수정 라운드 2(F-1): 예전에는 쓸기 시작점(뒤처진 바라보는 점 쪽)에서 잰
## **팔 길이**만 봤다 — 시작점이 가슴에서 떨어져 있거나(달리기 뒤처짐·점프) 89°에서도 막히면(처마 밑 점프) 가슴과 0.19~0.9 m까지 붙었다.
const MIN_DISTANCE: float = 1.0
const CHEST_HEIGHT: float = 0.6          # m — ② 거리를 재는 가슴 점(발밑 위 — 정본 ① 몸 세 점 가운데 가운데, 자동 점검과 같은 점)
const DISTANCE_SAFETY: float = 0.08      # m — ②를 MIN_DISTANCE + 이만큼으로 지킨다(같은 틱 안 계산이지만 소수 오차·관찰 시점 여유)
## m — 가슴까지 닿을 수 있는 거리가 이보다 짧아질 것 같으면(앞날 보기 포함) 높이각을 **미리** 감쇠로 올린다(F-1·F-3 — 1.0 m에 닿은 뒤에
## 올리면 한 틱에 수십 ° 튀었다(D-CAM-3). 2.0 m에서 시작하면 달리기 5.5 m/s로도 1.0 m까지 0.18 s 이상 — 올림 속도 상한 안에서 끝난다)
const COMFORT_DISTANCE: float = 2.0
const RETURN_RATE: float = 2.5           # 1/s — 가림이 풀린 뒤 원래 거리로 천천히(당길 때는 즉시)
## 기본 높이각(35°)으로 COMFORT_DISTANCE가 안 될 때 차례로 시험하는 높이각(°) — 처음으로 확보하는 값을 바란다(앞날 보기 쓸기 모두에서).
## 모두 안 되면 가장 멀리 닿는 값. 89°는 머리 바로 위에서 내려다보기(천장이 없으면 늘 열려 있다)
## 89° 너머(머리 위를 넘어 조금 앞쪽에서 내려다보기)는 처마·지붕 밑처럼 바로 위가 막혀 89°로도 안 될 때만 — 화면 위 = 대상 앞쪽 그대로라
## 이동 방향(카메라 yaw 기준)은 바뀌지 않는다
const OCCLUDED_PITCH_STEPS_DEG: Array[float] = [40.0, 45.0, 50.0, 55.0, 60.0, 65.0, 70.0, 75.0, 80.0, 85.0, 89.0, 95.0, 100.0, 110.0, 120.0]
const PITCH_MAX_DEG: float = 120.0
const UP_FROM_FACING_DEG: float = 60.0   # 이 높이각 위에서는 화면 위 방향을 대상 앞쪽으로 잡는다(90° 너머에서도 화면이 뒤집히지 않게)
const PITCH_RAISE_RATE: float = 8.0      # 1/s — 높이각을 올릴 때(감쇠)
const PITCH_RAISE_MIN_SPEED: float = 0.5 # rad/s — 올림 감쇠가 목표 근처에서 끝없이 늘어지지 않게(약 29°/s 아래로는 느려지지 않음)
## rad/s — 높이각 올림 속도 상한(정본 ④ 한 틱 ≤ 6° — 240°/s = 한 틱 4°, 회전 상한 2.5 rad/s(한 틱 2.4°)와 겹쳐도 6° 안).
## 이 상한으로 따라가지 못해 ②(가슴 ≥ 1.0 m)가 깨질 때만 그 틱에 필요한 만큼 바로 올린다(우선순위 ② > ④)
const PITCH_RAISE_MAX_SPEED: float = deg_to_rad(240.0)
## s — 팔이 모서리를 스쳐 갑자기 막혀도 카메라 자리가 비어 있고 가슴과 ② 거리면 지난 거리를 이만큼까지 지킨다(그동안 높이각이 속도 상한으로
## 오른다 — 한 틱에 수십 ° 튀지 않게, F-3). 정본 ③ "카메라 → 보코 시선이 모두 막힌 연속 ≤ 0.5 s"보다 짧게
const PERSIST_MAX_SEC: float = 0.3
const PERSIST_CLEARANCE: float = 0.15    # m — 그 자리 카메라 둘레가 비어 있어야(near 0.1 m 평면 모서리 약 0.12 m)
const PITCH_RETURN_RATE: float = 2.5     # 1/s — 가림이 풀려 원래 높이각으로(천천히)
const PITCH_RELEASE_MARGIN: float = 0.5  # m — 올린 높이각은 낮은 높이각에서 COMFORT_DISTANCE + 이만큼 닿아야 내린다(경계에서 깜빡임 없음)
## s — 앞날 보기: 카메라가 도는 중이면 지금 회전 속도로 이만큼 뒤의 yaw, 대상이 움직이면 지금 속도로 이만큼 뒤의 자리에서도 쓸어 본다
## (모서리를 돌거나 좁은 틈 안에서 카메라가 돌 때 팔이 한 틱에 짧아지는 것을 미리 — F-3)
const LOOKAHEAD_SEC: float = 0.3
const LOOKAHEAD_MAX_YAW_DEG: float = 30.0
## m — 지금 자리에서 카메라 앞·뒤·옆으로 이만큼 옮긴 자리에서도 쓸어 본다(멈췄다 걷기 시작하는 첫 틱들 — 가속 24 m/s²로 0.17 s에 약 0.33 m.
## 팔이 모서리를 스치는 자리는 몇 cm 움직임에 막힘/열림이 바뀐다 — 그 자리 근처에서는 미리 올려 둔다)
const LOOKAHEAD_SIDE_M: float = 0.45

# --- 화면 안 지키기(A-03 → 수정 라운드 2 F-2: 정본 ① **몸 전체** — 발 0.1·가슴 0.6·머리 1.2 m가 화면 안, 여백 화면 높이 2 %):
# 세 점 가운데 하나라도 가장자리 여백 안이면 카메라를 그만큼 위·아래(·옆)로 기울인다(위치는 그대로 — 벽 밖 보장 유지) ---
const BODY_POINT_HEIGHTS: Array[float] = [0.1, 0.6, 1.2]
const HEAD_HEIGHT: float = 1.2           # m — 대상 발밑 위 머리 점(보코 키 1.2 m — PlayerTuning.BODY_HEIGHT, 화면 이탈 감시와 같은 점)
## 화면 높이에 대한 여백 비율 — 정본 2 % + 여유(관찰 틱의 반올림·투영 오차)
const VIEW_EDGE_MARGIN: float = 0.035
## 방향 거름(정본 ④ — camera_controller._limit_turn): 한 틱 방향 변화 상한(°, 정본 6°보다 여유)과 그 거름이 지켜야 하는 몸 여백(정본 ① 2 % + 여유)
const MAX_TURN_DEG: float = 5.5
const VIEW_HARD_MARGIN: float = 0.022

# --- 대화 투샷·컷신 ---
## (그래픽 점검 0.5.0) 두 사람을 대화 상자 위에 담는다 — 거리 · 기울기는 화면마다 찾는다(camera_controller._shot_xform)
const TWO_SHOT_NEAR: float = 3.6         # m — 두 사람 가운데에서 이보다 가까이 가지 않는다
const TWO_SHOT_FAR: float = 9.0
const TWO_SHOT_BAND: Vector2 = Vector2(0.13, 1.0)       # 상자를 모를 때: 위쪽 막대(HUD) 아래 전부
const TWO_SHOT_MIN_BAND: float = 0.25    # 띠가 이보다 얇아도 이만큼은 있다고 본다(두 사람이 점이 되지 않게)
const TWO_SHOT_PAD: float = 0.025        # 띠 안 위아래 여백(화면 높이 비율)
const TWO_SHOT_ASIDE: Array[float] = [0.9, 2.0]         # m — 두 사람 바깥 옆으로 이만큼도 앞이 비어 있으면 더 좋은 자리
const TWO_SHOT_BODY: float = 0.5         # m — 몸 반너비(좌우)
## 옆에서 보코 쪽으로 돌린 각(°) — 차례로 시험해 가리지 않는 첫 방향. 24 = 친구 얼굴이 반쯤 보인다
const TWO_SHOT_TURNS_DEG: Array[float] = [24.0, 10.0, 40.0, 0.0, 58.0]
const TWO_SHOT_LIFTS_DEG: Array[float] = [12.0, 30.0]
const DEFAULT_BLEND_SEC: float = 0.4

# --- 퍼즐 보드(P3-C — UI_UX_SPEC §4.7 · GAME_DESIGN §4.2.2: 보드 남쪽에서 북쪽을 보는 고정 3/4 시점, N = 화면 위, 45° 대각 금지) ---
## 프리셋 = presets.json board_camera 값 → [yaw°, pitch°, fov°(세로)]. yaw = 남쪽(+Z)에서 동쪽으로 돈 각 — 카메라는 보드 남남동에서 북북서를 본다
const BOARD_PRESETS: Dictionary = {
	&"iso_default": [15.0, 55.0, 35.0],
	&"iso_low": [15.0, 40.0, 35.0],
	&"wide": [15.0, 60.0, 35.0],
	&"top_down": [0.0, 80.0, 30.0],
}
const BOARD_DEFAULT_PRESET: StringName = &"iso_default"
const BOARD_MARGIN_CELLS: float = 1.0     # 보드 둘레 여백 1칸(GAME_DESIGN)
const BOARD_MIN_MARGIN: float = 0.06      # 화면 가장자리 최소 여백(화면 너비·높이 비율, UI_UX_SPEC §4.7)
const BOARD_ACTOR_HEIGHT: float = 1.2     # 보코 키(m) — 맞춤 상자 높이에 더한다
const BOARD_DIST_MIN: float = 1.0
const BOARD_DIST_MAX: float = 200.0
const BOARD_FIT_STEPS: int = 40           # 거리 이분 탐색 횟수
const BOARD_CENTRE_STEPS: int = 12        # 거리마다 투영 상자 가운데 맞추기 되풀이 상한(P3-G — 원근 보정)
const BOARD_CENTRE_EPS: float = 0.0005    # 투영 범위 가운데 어긋남 허용(정규 좌표 — 화면 높이의 0.025 %)
const BOARD_INTRO_SEC: float = 1.2        # 스테이지 시작 소개: 보코 가까이 → 보드 전체(GAME_DESIGN §4.2.2)
const BOARD_INTRO_NEAR: float = 3.0       # m — 소개 시작 거리(보코 가슴에서)
