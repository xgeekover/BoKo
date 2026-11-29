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
const FOLLOW_RATE_XZ: float = 10.0       # 1/s 지수 감쇠 — 달리기 5.5 m/s에서 뒤처짐 약 0.55 m
const FOLLOW_RATE_Y: float = 5.0         # 1/s — 점프로 화면이 출렁이지 않게 수직은 느리게
const MAX_LAG: float = 2.5               # m — 이보다 뒤처지면 그만큼만 끌려 온다(화면 이탈 방지 한계)
const AIR_DROP_LIMIT: float = 1.0        # m — 대상이 공중에 있는 동안 바라보는 점이 마지막 바닥보다 이만큼 넘게 내려가지 않는다(가장자리 낙하·뛰어내리기)

# --- 회전(수동 Q/R·오른쪽 드래그, 자동 정렬) ---
const ORBIT_SPEED: float = 1.8           # rad/s — 키를 끝까지 누를 때(약 103°/s)
const ORBIT_DAMP: float = 10.0           # 1/s — 회전 속도가 부드럽게 붙고 멎는다
const MAX_YAW_SPEED: float = 2.5         # rad/s — 어떤 경우에도 넘지 않는 회전 속도(급회전 없음)
const ALIGN_DELAY_SEC: float = 1.5       # 이동이 이만큼 이어지고 수동 회전이 이만큼 없으면 뒤로 정렬 시작
const ALIGN_RATE: float = 1.2            # 1/s 지수 감쇠
const ALIGN_MAX_SPEED: float = 1.0       # rad/s
const ALIGN_MIN_SPEED: float = 0.5       # m/s — 대상이 이보다 빠를 때만 "이동 중"
const ALIGN_SKIP_DEG: float = 135.0      # 카메라 쪽으로 걸어오면(차이 > 이 값) 정렬하지 않는다(카메라가 180° 휘돌지 않게)

# --- 가림(스프링 암 — 당기기) ---
const COLLISION_RADIUS: float = 0.25     # m — 구 쓸기 반지름(가까운 면에 카메라가 박히지 않게, NEAR보다 넉넉히)
const COLLISION_MARGIN: float = 0.08     # m
const MIN_DISTANCE: float = 1.0          # m — 아무리 당겨도 이보다 가까이 오지 않는다
const RETURN_RATE: float = 2.5           # 1/s — 가림이 풀린 뒤 원래 거리로 천천히(당길 때는 즉시)

# --- 대화 투샷·컷신 ---
const TWO_SHOT_SIDE: float = 3.2         # m — 두 사람 가운데에서 옆으로
const TWO_SHOT_HEIGHT: float = 1.6       # m
const DEFAULT_BLEND_SEC: float = 0.4
