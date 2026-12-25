class_name PlayerTuning
extends RefCounted
## 탐험 이동·상호작용·낙하 복귀 수치의 **한 곳**(ARCHITECTURE §5.15 PlayerController — "코드 상수 표 = player_tuning.gd 한 곳").
## 값의 정본 = GAME_DESIGN §4.1.2(추정 — Phase 2 플레이 감으로 조정). 정본에 없는 값(가속·중력·끼임 감시 등)은 이 표가 처음 정한 값이고
## PHASE2_NOTES_B에 적었다. 충돌 층 번호도 여기(project.godot에 이름 붙인 층이 없다 — 메모 요청).

# --- 이동 (GAME_DESIGN §4.1.2) ---
const WALK_SPEED: float = 3.0            # m/s
const RUN_SPEED: float = 5.5             # m/s (Shift `run` 누르는 동안)
const MIN_INPUT_STRENGTH: float = 0.15   # 이 아래 입력 세기는 0(데드존 뒤 남은 떨림)
const RUN_MIN_STRENGTH: float = 0.5      # 달리기 키를 눌러도 입력 세기가 이보다 작으면 걷기
const GROUND_ACCEL: float = 24.0         # m/s² — 걷기 속도까지 약 0.13 s
const GROUND_DECEL: float = 32.0         # m/s² — 손을 떼면 약 0.1 s 안에 멈춤(미끄러짐 없음)
const AIR_ACCEL: float = 10.0            # 공중 조작(점프 중 방향 조금 바꾸기)
const TURN_RATE: float = 12.0            # rad/s 지수 감쇠율 — 이동 방향으로 몸 돌리기
const TURN_IN_PLACE_MIN_DEG: float = 100.0   # 멈춰 있을 때 이보다 크게 방향을 바꾸면 제자리 회전(rig `turn`) 먼저
const TURN_IN_PLACE_SEC: float = 0.25        # 제자리 회전 길이(GAME_DESIGN §3.3 turn 0.30 s보다 짧게 — 조작 지연 줄이기)
const STOP_SPEED: float = 0.05           # 이보다 느리면 "멈춤"(제자리 회전 판단·idle)
const MOVE_RELATCH_DEG: float = 5.0      # 이동 입력 방향이 이보다 크게 바뀌면 이동 기준 카메라 yaw를 다시 잡는다(A-02 — PlayerController._input_view_yaw)

# --- 점프 (GAME_DESIGN §4.1.2: 최고 1.1 m, 코요테 0.12 s, 입력 버퍼 0.10 s) ---
const GRAVITY: float = 20.0              # m/s² — 아이용 가벼운 점프(체공 약 0.66 s). Godot 기본 9.8보다 크게: 둥실 뜨는 느낌 줄이기
const JUMP_HEIGHT: float = 1.1           # m (높이 1 m 턱까지 오름)
const COYOTE_SEC: float = 0.12
const JUMP_BUFFER_SEC: float = 0.10
const MAX_FALL_SPEED: float = 30.0       # m/s

# --- 충돌 몸 (캡슐) · 지형 ---
const BODY_RADIUS: float = 0.3           # m — 좁은 틈 0.8 m 통과
const BODY_HEIGHT: float = 1.2           # m — 보코 키(UI_UX_SPEC §4.7 "보코 키 1.2 m")
const STEP_HEIGHT: float = 0.3           # m — 계단 자동으로 오름(GAME_DESIGN §4.1.2) = 몸통 캡슐을 띄우는 높이 = 다리 광선 길이
const LEG_RAY_OVERLAP: float = 0.05      # m — 다리 광선이 캡슐 아래 끝보다 이만큼 위(캡슐 안)에서 시작한다(틈 없이)
const FLOOR_MAX_ANGLE_DEG: float = 46.0  # 이보다 가파르면 벽(미끄러져 내려옴) — 다리 광선이 받치는 면도 PlayerController가 따로 본다(A-06)
const STEEP_SLIDE_SPEED: float = 4.0     # m/s — 46°보다 가파른 면 위에서 내리막 쪽 수평 속도(정본에 없는 값 — 수정 라운드 A-06)
const STEEP_SLIDE_ACCEL: float = 20.0    # m/s² — 그 속도까지(중력과 같은 값 — 약 0.2 s)
const FLOOR_SNAP: float = 0.35           # m — 계단 내려갈 때 붙어 있기(STEP_HEIGHT 이상)
const SAFE_MARGIN: float = 0.02

# --- 상호작용 (GAME_DESIGN §4.1.2: 거리 ≤ 1.6 m · 정면 ±60°) ---
const INTERACT_DISTANCE: float = 1.6     # m, 수평 거리(몸 중심 ↔ 대상 중심)
const INTERACT_HALF_ANGLE_DEG: float = 60.0
const INTERACT_MAX_HEIGHT_DIFF: float = 1.5
const INTERACT_KEEP_BONUS: float = 0.25  # 지금 고른 대상을 유지하는 여유(m) — 두 대상 사이에서 깜빡임 방지

# --- 낙하 복귀 (GAME_DESIGN §4.1.2 · REQ-CHAR-013: 1.0 s 뒤 마지막 안전 지점, 벌점 없음) ---
const FALL_BELOW_SPAWN: float = 4.0      # 허브가 fall_limit를 주지 않으면: 시작 지점보다 이만큼 아래 = 섬 밖
const FALL_RECOVER_DELAY_SEC: float = 1.0
const SAFE_POINT_MIN_FLOOR_SEC: float = 0.25   # 이만큼 바닥에 서 있어야 "안전 지점"으로 기억
const CLOUD_POP_SEC: float = 1.0         # 복귀 순간 "구름 퐁" 연출(발밑 구름 + 리그 fail {kind: fall}) 동안 조작을 받지 않는 시간(정본에 없는 값 — 수정 라운드 A-05)

# --- 끼임 방지 (GAME_DESIGN §4.1.2 "충돌" 행의 보충 — 정본에 수치 없음) ---
const STUCK_SEC: float = 0.6             # 이 시간 동안 아래 조건이면 끼임으로 본다
const STUCK_EPS: float = 0.01            # m — 이 시간 동안 움직인 거리 상한
const STUCK_NUDGE_UP: float = 0.05       # m — 빠져나오기 1단계: 살짝 들어 올림

# --- 충돌 층(비트 번호 1부터) ---
const LAYER_WORLD: int = 1               # 지형·벽·울타리·소품 몸
const LAYER_PLAYER: int = 2
const LAYER_NPC: int = 3                 # NPC 몸(지나갈 수 없음)
const LAYER_INTERACT: int = 4            # 상호작용 대상 Area3D
## 보이지 않는 경계(울타리 위 막 — 수정 라운드 2 F-5, 정본 GAME_DESIGN §4.1.2 v0.4.1 "울타리는 넘을 수 없는 경계"). 보코만 막는다 —
## 카메라 팔 쓸기·시선 검사(LAYER_WORLD)는 보지 않는다(보이지 않는 막 때문에 카메라가 울타리 앞에서 당겨지지 않게). project.godot 층 이름
## "Boundary"(Queen Q-FX3-3)
const LAYER_BOUNDARY: int = 5
## 카메라만 막는 것(그래픽 점검 0.5.0): 부딪히지는 않지만 카메라가 그 뒤로 가면 보코를 가리는 큰 소품 — 바람개비 날개가 도는 원판(HubProps.CAMERA_GUARDS)
const LAYER_CAMERA: int = 6


static func bit(layer: int) -> int:
	return 1 << (layer - 1)


static func jump_velocity() -> float:
	return sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
