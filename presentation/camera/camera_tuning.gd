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
## 정렬은 대상이 카메라 앞쪽 ±이 각도 안으로 갈 때만(A-02 — 옆걸음 `D`·`A`(90°)·뒤로 걷기에서는 하지 않는다: 이동이 카메라 기준이라
## 옆으로 가는 동안 정렬하면 카메라가 돌고 "오른쪽"도 같이 돌아 원을 그렸다. 예전 값 135°는 카메라 쪽으로 걸어올 때만 뺐다 — N-B03)
const ALIGN_FORWARD_DEG: float = 60.0
const MANUAL_SETTLE_SEC: float = 0.3     # 수동 회전(Q/R·드래그)을 놓은 뒤 감쇠로 더 도는 시간 — 그동안은 "손으로 돌리는 중"

# --- 가림(스프링 암 — 당기기) ---
const COLLISION_RADIUS: float = 0.25     # m — 구 쓸기 반지름(가까운 면에 카메라가 박히지 않게, NEAR보다 넉넉히)
const COLLISION_MARGIN: float = 0.08     # m
## m — 기본 높이각으로 이만큼도 확보되지 않으면(벽에 등을 댐) 높이각을 올려(벽 위로 넘겨) 다시 쓸어 본다. **길이를 이 값으로 올려 잡지
## 않는다**(Phase 2 수정 A-01 — 예전 `clampf(…, MIN_DISTANCE, …)`가 카메라를 벽 안에 넣었다. Queen D-051 E-1: 카메라는 어떤 경우에도
## 충돌 지형 안에 들어가지 않는다). 쓸기가 막힌 길이는 그대로 쓴다 — 0.25 m 구가 지나간 자리라 카메라 둘레 0.25 m는 늘 비어 있다.
const MIN_DISTANCE: float = 1.0
const RETURN_RATE: float = 2.5           # 1/s — 가림이 풀린 뒤 원래 거리로 천천히(당길 때는 즉시)
## 벽에 등을 대 기본 높이각(35°) 팔이 MIN_DISTANCE보다 짧을 때 차례로 시험하는 높이각(°) — 처음으로 MIN_DISTANCE를 확보하는 값을 쓴다
## (5° 간격 — 벽이 다가오면 높이각이 조금씩 오른다. 모두 안 되면 마지막 값 — 89°는 머리 바로 위에서 내려다보기, 천장이 없으면 늘 열려 있다)
const OCCLUDED_PITCH_STEPS_DEG: Array[float] = [40.0, 45.0, 50.0, 55.0, 60.0, 65.0, 70.0, 75.0, 80.0, 85.0, 89.0]
const PITCH_RAISE_RATE: float = 8.0      # 1/s — 높이각을 올릴 때(가림 — 빨리)
const PITCH_RETURN_RATE: float = 2.5     # 1/s — 가림이 풀려 원래 높이각으로(천천히)
const PITCH_RELEASE_MARGIN: float = 0.5  # m — 올린 높이각은 기본 높이각 팔이 MIN_DISTANCE + 이만큼 확보돼야 내린다(경계에서 깜빡임 없음)

# --- 화면 안 지키기(A-03): 대상 머리 점이 화면 위·아래 가장자리 밖이면 카메라를 그만큼 기울인다(위치는 그대로 — 벽 밖 보장 유지) ---
const HEAD_HEIGHT: float = 1.2           # m — 대상 발밑 위 머리 점(보코 키 1.2 m — PlayerTuning.BODY_HEIGHT, 화면 이탈 감시와 같은 점)
const VIEW_EDGE_MARGIN_DEG: float = 4.0  # 머리 점을 위·아래 가장자리에서 이만큼 안쪽에 둔다(수직 시야 60°의 반 30° − 4°)

# --- 대화 투샷·컷신 ---
const TWO_SHOT_SIDE: float = 3.2         # m — 두 사람 가운데에서 옆으로
const TWO_SHOT_HEIGHT: float = 1.6       # m
const DEFAULT_BLEND_SEC: float = 0.4
