class_name CalmPlace
extends RefCounted
## (그림 다듬기 — D-193) 알림(토스트)이 제목 · 탭 · 단추를 덮지 않는 자리 고르기. 전에는 늘 위 가운데(104)라 첫 화면의 제목 · 설정의 제목 · 보코 상태의 탭을 덮었다.
## 후보 = 아래 끝 → 제어 바 위 → 위 막대 아래, 저마다 가운데 → 왼쪽 → 오른쪽 → 사이. 지금 맨 위 화면에서 덮으면 안 되는 것(누를 것 · 제목 · 글)을 겹친 넓이만큼 세어
## 가장 적게 덮는 자리를 고른다(같으면 앞 후보 — 대개 아래 가운데). 화면이 자리를 정해 주면(get_toast_spots — 월드맵의 하늘) 그 가운데서만 고르고, 후보가 모두 단추 · 제목을
## 덮으면(모달 위의 저장 실패 알림) 화면을 촘촘히 훑어 덮지 않는 틈을 찾는다. 순수 계산 + 나무 한 번 훑기(토스트가 뜰 때 · 화면이 바뀔 때만).

const EDGE: float = 24.0
const ABOVE_BAR: float = 112.0          # 퍼즐 제어 바(§4.2 B — Regular 112 · Compact 88) 위
const BELOW_BAR: float = 96.0           # 위 막대(§4.2 T 88) 아래
const HUGE: float = 0.35                # 화면의 이만큼보다 큰 바탕은 세지 않는다(판 · 배경)
const W_PRESS: float = 4.0
const W_TITLE: float = 4.0
const W_TEXT: float = 1.5
const W_LIST: float = 1.0               # 넘겨 보는 목록 안의 것 — 넘기면 나오고 알림은 누름을 막지 않는다. 화면이 목록으로 가득하면 탭 · 제목 대신 여기에
const W_ORDER: float = 0.01             # 뒤 후보일수록 조금 불리
const CROWDED: float = 1.0              # 가장 나은 후보가 이만큼 덮으면 촘촘히 훑는다
const SCAN: float = 16.0                # 훑는 간격


## 덮으면 안 되는 것 [{rect, weight}] — root 아래 보이는 것만(잘린 부분은 뺀다)
static func obstacles(root: Node, view: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if root == null:
		return out
	for n: Node in root.find_children("*", "Control", true, false):
		var c: Control = n as Control
		if not c.is_visible_in_tree():
			continue
		var w: float = _weight(c)
		if w <= 0.0:
			continue
		if in_list(c, root):
			w = minf(w, W_LIST)
		var r: Rect2 = shown_rect(c)
		if r.get_area() <= 1.0 or r.get_area() > view.x * view.y * HUGE:
			continue
		out.append({"rect": r, "weight": w})
	return out


static func pick(view: Vector2, sz: Vector2, blocked: Array[Dictionary], spots: PackedVector2Array = PackedVector2Array()) -> Vector2:
	var tries: PackedVector2Array = spots
	if tries.is_empty():
		for y: float in [view.y - EDGE - sz.y, view.y - ABOVE_BAR - EDGE - sz.y, BELOW_BAR]:
			for k: float in [0.5, 0.0, 1.0, 0.25, 0.75]:
				tries.append(Vector2(lerpf(EDGE, view.x - EDGE - sz.x, k), y).round())
	var best := Vector2((view.x - sz.x) * 0.5, view.y - EDGE - sz.y)
	var best_cost: float = INF
	for k: int in range(tries.size()):
		var c: float = cost(Rect2(tries[k], sz), blocked) + W_ORDER * float(k)
		if c < best_cost:
			best_cost = c
			best = tries[k]
	if best_cost < CROWDED or not spots.is_empty():
		return best
	var y2: float = view.y - EDGE - sz.y
	while y2 >= EDGE:
		for k: float in [0.5, 0.0, 1.0, 0.25, 0.75]:
			var at := Vector2(lerpf(EDGE, view.x - EDGE - sz.x, k), y2).round()
			var c: float = cost(Rect2(at, sz), blocked)
			if c < best_cost - 0.05:
				best_cost = c
				best = at
		y2 -= SCAN
	return best


## 그 자리가 덮는 값(겹친 것마다 무게 × (0.25 + 덮은 비율))
static func cost(mine: Rect2, blocked: Array[Dictionary]) -> float:
	var sum: float = 0.0
	for o: Dictionary in blocked:
		var hit: Rect2 = mine.intersection(o["rect"] as Rect2)
		if hit.has_area():
			sum += float(o["weight"]) * (0.25 + hit.get_area() / mine.get_area())
	return sum


## 넘기는 영역(ScrollContainer) 안에 있는가
static func in_list(c: Control, root: Node) -> bool:
	var p: Node = c.get_parent()
	while p != null and p != root:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


static func _weight(c: Control) -> float:
	if c is BaseButton or c is Slider or c is LineEdit:
		return W_PRESS
	var l: Label = c as Label
	if l != null:
		if l.text.is_empty():
			return 0.0
		return W_TITLE if l.get_theme_font_size(&"font_size") >= UiTokens.FONT_H3 else W_TEXT
	return W_TEXT if c.focus_mode != Control.FOCUS_NONE and not c is ScrollContainer else 0.0


static func shown_rect(c: Control) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var p: Node = c.get_parent()
	while p is Control:
		if (p as Control).clip_contents:
			r = r.intersection((p as Control).get_global_rect())
		p = p.get_parent()
	return r
