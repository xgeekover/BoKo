class_name DropResolver
extends RefCounted
## 넉넉한 드롭 판정(UI_UX_SPEC §5.3) — Node 없는 순수 함수(P3-F). *어디가 유효한가*는 domain(ProgramModel.drop_targets — 끌기 시작 때
## 한 번), *그중 어디가 가장 가까운가*는 여기. 끄는 동안 프레임마다 엔진을 부르지 않는다(60 FPS).
## 좌표는 모두 같은 좌표계(부르는 쪽 — BlockEditor 로컬). 후보 = 끌기 시작 때 배치에서 잰 자리(Candidate):
##   gap    = 문장 틈의 가로선(line_y)과 그 목록의 들여쓰기선(indent_x — 그 목록 블록의 왼쪽 x)
##   socket = 식 칸(◇ 조건 칸·둥근 숫자 칩)의 중심(center)
## 규칙(값 = Regular / Compact, §5.3 표 — 모든 수치는 추정, 플레이테스트로 조정):
##   기준점 = 끄는 블록 왼쪽 위 + (24, 32) · 끌기 시작 = 누른 자리에서 8 px 이상(그 전은 탭)
##   문장 틈 = 기준점과 가로선의 세로 거리 ≤ 48 / 44 중 가장 가까운 것
##   가로 허용 = 프로그램 영역 + 영역 밖 96 px
##   중첩 깊이 = 세로 거리 차가 12 px 안인 틈끼리는 기준점 x가 (들여쓰기선 − 16)보다 오른쪽이면 안쪽, 아니면 바깥
##   떨림 방지 = 미리 보기 중인 자리에서 다른 자리로 바뀌려면 새 자리가 12 px 이상 더 가까워야
##   식 칸 = 끄는 블록 중심과 칸 중심의 거리 ≤ 56 / 48 — 식 블록만 보고, 닿는 칸이 있으면 틈보다 먼저
##   자동 스크롤 = 영역 위·아래 64 px 띠에서 초당 400 px
## 후보의 ok(놓을 수 있나)는 고르는 데 쓰지 않는다 — 가장 가까운 자리가 놓을 수 없는 자리면 그 이유를 보여 주는 것이 규칙이다(§5.3
## "놓을 수 없는 자리"). 문장 블록은 식 칸을 보지 않는다(식 칸은 언제나 wrong_context — 가까운 틈을 가리면 안 된다).

const KIND_GAP: StringName = &"gap"
const KIND_SOCKET: StringName = &"socket"

const REF_OFFSET := Vector2(24.0, 32.0)        # 기준점 = 블록 왼쪽 위 + (24, 32)
const DRAG_START_PX: float = 8.0               # 이만큼 움직이면 끌기(그 전 = 탭)
const GAP_REACH_REGULAR: float = 48.0
const GAP_REACH_COMPACT: float = 44.0
const SOCKET_REACH_REGULAR: float = 56.0
const SOCKET_REACH_COMPACT: float = 48.0
const OUTSIDE_X: float = 96.0                  # 가로 허용: 영역 밖 96 px까지
const DEPTH_TIE: float = 12.0                  # 세로 거리 차가 이 안이면 x로 깊이를 고른다
const INNER_BIAS: float = 16.0                 # 들여쓰기선 − 16 px보다 오른쪽이면 안쪽
const HYSTERESIS: float = 12.0                 # 다른 자리로 바뀌려면 12 px 이상 더 가까워야
const SCROLL_BAND: float = 64.0
const SCROLL_SPEED: float = 400.0              # px/s


## 자리 후보 하나
class Candidate:
	extends RefCounted
	var kind: StringName = &"gap"
	var line_y: float = 0.0        # gap: 가로선 y
	var indent_x: float = 0.0      # gap: 그 목록 블록 왼쪽 x(들여쓰기선)
	var center: Vector2 = Vector2.ZERO   # socket: 칸 중심
	var key: int = -1              # 부르는 쪽 색인(예: drop_targets 순서)
	var ok: bool = true

	static func gap(p_line_y: float, p_indent_x: float, p_key: int, p_ok: bool = true) -> Candidate:
		var c := Candidate.new()
		c.kind = &"gap"
		c.line_y = p_line_y
		c.indent_x = p_indent_x
		c.key = p_key
		c.ok = p_ok
		return c

	static func socket(p_center: Vector2, p_key: int, p_ok: bool = true) -> Candidate:
		var c := Candidate.new()
		c.kind = &"socket"
		c.center = p_center
		c.key = p_key
		c.ok = p_ok
		return c


static func reference_point(block_top_left: Vector2) -> Vector2:
	return block_top_left + REF_OFFSET


## 누른 자리에서 8 px 이상 움직였나(끌기 시작) — 그 전에 떼면 탭
static func is_drag(press: Vector2, now: Vector2) -> bool:
	return press.distance_to(now) >= DRAG_START_PX


static func gap_reach(compact: bool) -> float:
	return GAP_REACH_COMPACT if compact else GAP_REACH_REGULAR


static func socket_reach(compact: bool) -> float:
	return SOCKET_REACH_COMPACT if compact else SOCKET_REACH_REGULAR


## 가로 허용 범위: 영역 안 + 양옆 96 px(경계 포함)
static func in_horizontal_reach(ref: Vector2, area: Rect2) -> bool:
	return ref.x >= area.position.x - OUTSIDE_X and ref.x <= area.end.x + OUTSIDE_X


## 후보까지 거리 — gap = 기준점의 세로 거리, socket = 끄는 블록 중심과 칸 중심의 거리
static func distance(c: Candidate, ref: Vector2, block_center: Vector2) -> float:
	if c.kind == KIND_SOCKET:
		return block_center.distance_to(c.center)
	return absf(ref.y - c.line_y)


## 후보가 닿는 거리 안인가(보이는 영역 안의 자리만 — 스크롤로 가려진 자리는 자동 스크롤로 데려온다)
static func in_reach(c: Candidate, ref: Vector2, block_center: Vector2, area: Rect2, compact: bool) -> bool:
	if c.kind == KIND_SOCKET:
		if c.center.y < area.position.y or c.center.y > area.end.y:
			return false
		return distance(c, ref, block_center) <= socket_reach(compact)
	if c.line_y < area.position.y or c.line_y > area.end.y:
		return false
	return distance(c, ref, block_center) <= gap_reach(compact)


## 고른 후보의 key(없으면 -1). current_key = 지금 미리 보기 중인 후보의 key(떨림 방지), 없으면 -1.
## expression_source = 끄는 블록이 식 블록(감지·비교·논리·숫자·계산)인가 — 식 칸은 식 블록만 본다.
static func resolve(candidates: Array[Candidate], ref: Vector2, block_center: Vector2, area: Rect2, compact: bool,
		expression_source: bool, current_key: int = -1) -> int:
	if not in_horizontal_reach(ref, area):
		return -1
	var current: Candidate = null
	for c: Candidate in candidates:
		if c.key == current_key and current_key >= 0:
			current = c
			break
	if current != null and (current.kind == KIND_SOCKET and not expression_source):
		current = null
	if current != null and not in_reach(current, ref, block_center, area, compact):
		current = null
	# ① 식 칸(식 블록만): 닿는 칸 중 가장 가까운 것이 틈보다 먼저
	if expression_source:
		var best_socket: Candidate = null
		var best_sd: float = INF
		for c: Candidate in candidates:
			if c.kind != KIND_SOCKET or not in_reach(c, ref, block_center, area, compact):
				continue
			var d: float = distance(c, ref, block_center)
			if d < best_sd:
				best_sd = d
				best_socket = c
		if best_socket != null:
			if current != null and current != best_socket and current.kind == KIND_SOCKET \
					and best_sd + HYSTERESIS > distance(current, ref, block_center):
				return current.key
			return best_socket.key
	# ② 문장 틈: 가장 가까운 거리 → 12 px 안의 묶음에서 x로 깊이
	var best_d: float = INF
	for c: Candidate in candidates:
		if c.kind != KIND_GAP or not in_reach(c, ref, block_center, area, compact):
			continue
		best_d = minf(best_d, distance(c, ref, block_center))
	if best_d == INF:
		return -1
	var tie: Array[Candidate] = []
	for c: Candidate in candidates:
		if c.kind == KIND_GAP and in_reach(c, ref, block_center, area, compact) \
				and distance(c, ref, block_center) <= best_d + DEPTH_TIE:
			tie.append(c)
	var chosen: Candidate = _pick_depth(tie, ref, block_center)
	if current != null and current != chosen:
		if current.kind == KIND_GAP and tie.has(current) and not is_equal_approx(current.indent_x, chosen.indent_x):
			return chosen.key                      # 같은 줄 묶음의 다른 깊이 — 깊이는 x가 정한다(떨림 방지 대상 아님)
		if distance(chosen, ref, block_center) + HYSTERESIS > distance(current, ref, block_center):
			return current.key
	return chosen.key


## 같은 줄 묶음에서: 기준점 x가 (들여쓰기선 − 16)보다 오른쪽인 것 중 가장 깊은 것, 없으면 가장 바깥. 같은 깊이면 더 가까운 것.
static func _pick_depth(tie: Array[Candidate], ref: Vector2, block_center: Vector2) -> Candidate:
	var inner: Candidate = null
	var outer: Candidate = null
	for c: Candidate in tie:
		if ref.x > c.indent_x - INNER_BIAS:
			if inner == null or c.indent_x > inner.indent_x or (is_equal_approx(c.indent_x, inner.indent_x)
					and distance(c, ref, block_center) < distance(inner, ref, block_center)):
				inner = c
		if outer == null or c.indent_x < outer.indent_x or (is_equal_approx(c.indent_x, outer.indent_x)
				and distance(c, ref, block_center) < distance(outer, ref, block_center)):
			outer = c
	return inner if inner != null else outer


## 자동 스크롤 속도(px/s, 위 = 음수): 영역 안(경계 포함) 위 띠 [위, 위 + 64) · 아래 띠 (아래 − 64, 아래]. 띠 밖·영역 밖 = 0
static func auto_scroll(pointer: Vector2, area: Rect2) -> float:
	if pointer.x < area.position.x or pointer.x > area.end.x or pointer.y < area.position.y or pointer.y > area.end.y:
		return 0.0
	if pointer.y < area.position.y + SCROLL_BAND:
		return -SCROLL_SPEED
	if pointer.y > area.end.y - SCROLL_BAND:
		return SCROLL_SPEED
	return 0.0
