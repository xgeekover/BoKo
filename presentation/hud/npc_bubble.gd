class_name NpcBubble
extends PanelContainer
## 퍼즐 보드 위 NPC의 말(UI_UX_SPEC §6.14 "NPC 한마디 = 말풍선" · CODING_ENGINE §8.5 `npc_spoke` — P8-M, BUG-0117). [얼굴] [이름 / 말] + 그 NPC를 가리키는 꼬리.
## 얼굴 = 그 NPC의 3D 초상(PortraitView — say에 npc · services를 넘길 때, D-193), 없으면 힌트 카드와 같은 NpcBadge(몸 색) — 색만으로 알리지 않게 이름이 함께. 모양은 대화(크림 바탕 · 꼬리) — 경고 말풍선(노란 테두리 · 그림)과 다르다.
## 누를 것이 아니다(마우스 통과). 언제 뜨고 사라지는지는 BoardOverlay가 정한다.
## 자리 place(): NPC 머리 위가 먼저, 막히면 옆 · 아래, 그래도 막히면 글을 더 좁게 접어 다시, 그다음은 보드의 빈 곳(꼬리 없이) — 보코 · NPC · 다른 표시와 겹치지 않는
##   첫 자리. 그런 자리가 없으면 false(BoardOverlay가 자리가 날 때까지 숨긴다 — 다른 표시를 덮지 않는다).

const FACE_PX: Dictionary = {"regular": 56.0, "compact": 44.0}
const TEXT_W: Array[float] = [440.0, 400.0, 360.0, 320.0, 280.0, 240.0, 200.0]     # 글 너비 상한 — 앞에서부터(넓은 것이 먼저)
const TAIL: float = 14.0                                        # 꼬리 길이
const TAIL_HALF: float = 12.0
const CORNER: float = 30.0                                      # 꼬리가 둥근 모서리에 걸리지 않게
const CLEAR: float = 4.0                                        # 다른 표시와의 틈
const NO_TAIL: int = -1
const UNKNOWN_NAME: String = "core.mechanic.npc.name"

var _badge: HintCard.NpcBadge = null
var _portrait: PortraitView = null                               # 3D 초상(있으면 _badge를 숨긴다)
var _portrait_id: StringName = &""
var _name: LocText = null
var _text: LocText = null
var _head: Vector2 = Vector2.INF                                 # 꼬리가 가리키는 곳(부모 좌표)
var _side: int = SIDE_BOTTOM                                     # 꼬리가 나오는 변
var _rank: int = -1                                              # 지금 자리가 찾는 차례의 몇째인가(작을수록 좋은 자리)


func _init() -> void:
	name = "NpcBubble"
	theme_type_variation = &"BubblePanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_badge = HintCard.NpcBadge.new(float(FACE_PX["regular"]))
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_badge)
	var col: VBoxContainer = UiBuild.vbox(0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	_name = UiBuild.loc_text("", {}, &"CaptionLabel")
	_name.name = "Speaker"
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_name)
	_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_text)
	draw.connect(_draw_tail)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED:
		_head = Vector2.INF                                       # 글 · 글자 크기가 바뀜 — 다음 배치에서 다시 접는다


## 말하는 이(이름 키 · 몸 색 — 이름을 모르면 "친구")와 말. npc · services를 함께 주면 얼굴 = 그 NPC의 3D 초상(대화 상자와 같은 그림)
func say(line_key: String, name_key: String, color: Color, npc: NpcDefinition = null, services: AppServices = null) -> void:
	_badge.set_color(color)
	_show_portrait(npc, services)
	_name.set_key(name_key if not name_key.is_empty() else UNKNOWN_NAME, {})
	_text.set_key(line_key, {})
	_head = Vector2.INF


func _show_portrait(npc: NpcDefinition, services: AppServices) -> void:
	var id: StringName = npc.npc_id if npc != null and services != null else &""
	if id != _portrait_id:
		_portrait_id = id
		if _portrait != null:
			_portrait.queue_free()
			_portrait.get_parent().remove_child(_portrait)
			_portrait = null
		if id != &"":
			_portrait = PortraitView.create(services, npc, float(FACE_PX["regular"]))
			_portrait.name = "Portrait"
			_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_portrait.set_reduce_motion(services.settings != null and services.settings.is_loaded()
					and bool(services.settings.get_settings().get_value("accessibility", "reduce_motion")))
			_badge.add_sibling(_portrait)
	_badge.visible = _portrait == null
	if _portrait != null:
		_portrait.nudge()


func line_key() -> String:
	return _text.get_key() if visible else ""


func speaker_key() -> String:
	return _name.get_key() if visible else ""


## bounds(부모 좌표) 안에서 head(NPC 머리 위)를 가리키는 자리를 잡는다. npc = NPC 몸, blocked = 덮으면 안 되는 사각형들. 자리가 없으면 false
func place(bounds: Rect2, head: Vector2, npc: Rect2, blocked: Array[Rect2], mode: String) -> bool:
	var face: float = float(FACE_PX[mode])
	_badge.custom_minimum_size = Vector2(face, face)
	if _portrait != null:
		_portrait.custom_minimum_size = Vector2(face, face)
	var avoid: Array[Rect2] = [npc]
	for b: Rect2 in blocked:
		avoid.append(b.grow(CLEAR))
	var keep: int = _rank if head.is_equal_approx(_head) else -1       # 지금 자리의 순위 — 더 나은 자리가 없으면 그대로(보코가 걸을 때마다 튀지 않게)
	_head = head
	var rank: int = 0
	var last: Vector2 = Vector2.ZERO
	var base: int = AutoFit.base_size(_text)
	for near: bool in [true, false]:                               # 곁(꼬리로 가리킨다) → 보드의 빈 곳 어디든(꼬리 없이 — 큰 실패 패널이 NPC까지 덮은 작은 화면)
		for px: int in [base, AutoFit.min_size(base)]:             # 글자는 줄이지 않는 것이 먼저, 안 되면 단추와 같은 규칙으로 85 %(22 px 이상)
			if px == base:
				_text.remove_theme_font_size_override(&"font_size")
			else:
				_text.add_theme_font_size_override(&"font_size", px)
			for text_w: float in TEXT_W:
				rank += 1
				_fit(minf(text_w, bounds.size.x - _chrome(face)))
				if rank == keep and _free(Rect2(position, size), bounds, avoid):
					return true
				if size.is_equal_approx(last):
					continue
				last = size
				for spot: Array in (_spots(bounds, npc) if near else _loose_spots(bounds, avoid)):
					if _free(Rect2(spot[0] as Vector2, size), bounds, avoid):
						position = spot[0] as Vector2
						_side = spot[1] as int
						_rank = rank
						queue_redraw()
						return true
	_rank = -1
	return false


## 놓아 볼 자리 차례 [왼쪽 위, 꼬리 변]: 위(가운데 → 옆으로 밀면서) → 오른쪽 · 왼쪽 → 아래
func _spots(bounds: Rect2, npc: Rect2) -> Array:
	var out: Array = []
	var reach: float = maxf(0.0, size.x * 0.5 - CORNER)
	for y_side: Array in [[_head.y - TAIL - size.y, SIDE_BOTTOM], [npc.end.y + TAIL, SIDE_TOP]]:
		for k: float in [0.0, 0.5, -0.5, 1.0, -1.0]:
			var x: float = clampf(_head.x - size.x * 0.5 + reach * k, bounds.position.x, maxf(bounds.position.x, bounds.end.x - size.x))
			if _head.x >= x + CORNER and _head.x <= x + size.x - CORNER:
				out.append([Vector2(x, y_side[0]), y_side[1]])
	var at_y: float = npc.position.y + npc.size.y * 0.35
	var side_reach: float = maxf(0.0, size.y * 0.5 - CORNER)
	var sides: Array = []
	for k2: float in [0.0, -1.0, 1.0]:
		var y2: float = clampf(at_y - size.y * 0.5 + side_reach * k2, bounds.position.y, maxf(bounds.position.y, bounds.end.y - size.y))
		if at_y >= y2 + CORNER - 1.0 and at_y <= y2 + size.y - CORNER + 1.0:
			sides.append([Vector2(npc.end.x + TAIL, y2), SIDE_LEFT])
			sides.append([Vector2(npc.position.x - TAIL - size.x, y2), SIDE_RIGHT])
	var above: int = out.size()
	for i: int in range(out.size()):
		if int(out[i][1]) == SIDE_TOP:
			above = i
			break
	return out.slice(0, above) + sides + out.slice(above)


## 다른 표시들의 바로 아래 · 위(NPC에 가까운 가로 자리 → 왼쪽 끝 → 오른쪽 끝), 꼬리 없음
func _loose_spots(bounds: Rect2, avoid: Array[Rect2]) -> Array:
	var out: Array = []
	var right: float = maxf(bounds.position.x, bounds.end.x - size.x)
	for a: Rect2 in avoid:
		for y: float in [a.end.y + CLEAR, a.position.y - CLEAR - size.y]:
			for x: float in [clampf(_head.x - size.x * 0.5, bounds.position.x, right), bounds.position.x, right]:
				out.append([Vector2(x, y), NO_TAIL])
	return out


static func _free(r: Rect2, bounds: Rect2, avoid: Array[Rect2]) -> bool:
	if not bounds.grow(0.5).encloses(r):
		return false
	for a: Rect2 in avoid:
		if a.intersects(r):
			return false
	return true


func _chrome(face: float) -> float:
	var box: StyleBox = get_theme_stylebox(&"panel")
	return (box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0) + face + float(UiTokens.GAP_S)


## 글을 너비 text_w 안에 — 줄은 낱말 사이에서만 바꾼다
func _fit(text_w: float) -> void:
	var px: int = _text.get_theme_font_size(&"font_size")
	var line: String = tr(_text.get_key())
	_text.text = AutoFit.break_at_spaces(_text, line, text_w, px)
	var w: float = 0.0
	for row: String in _text.text.split("\n"):
		w = maxf(w, ceilf(AutoFit.text_width(_text, row, px)) + 2.0)
	w = floorf(minf(w, text_w))
	_text.custom_minimum_size = Vector2(w, 0.0)
	_text.size = Vector2(w, _text.size.y)
	_text.update_minimum_size()
	size = Vector2.ZERO
	size = get_combined_minimum_size()


## 꼬리: 상자 테두리와 같은 두께 · 색의 두 변 + 바탕색 속(상자 테두리의 그 자리를 덮는다)
func _draw_tail() -> void:
	var box := get_theme_stylebox(&"panel") as StyleBoxFlat
	if box == null or _head == Vector2.INF or _side == NO_TAIL:
		return
	var tip_x: float = clampf(_head.x - position.x, CORNER, maxf(CORNER, size.x - CORNER))
	var mid_y: float = size.y * 0.5
	var base: Vector2 = Vector2.ZERO
	var out: Vector2 = Vector2.ZERO
	var edge: float = float(box.border_width_top)
	match _side:
		SIDE_BOTTOM:
			base = Vector2(tip_x, size.y)
			out = Vector2.DOWN
			edge = float(box.border_width_bottom)
		SIDE_TOP:
			base = Vector2(tip_x, 0.0)
			out = Vector2.UP
		SIDE_LEFT:
			base = Vector2(0.0, mid_y)
			out = Vector2.LEFT
		_:
			base = Vector2(size.x, mid_y)
			out = Vector2.RIGHT
	var along := Vector2(out.y, out.x).abs() * TAIL_HALF
	var root: Vector2 = base - out * edge
	var tip: Vector2 = base + out * (TAIL - 4.0)
	draw_colored_polygon(PackedVector2Array([root - along, tip, root + along]), box.bg_color)
	var w: float = maxf(2.0, float(box.border_width_top))
	draw_line(base - along - out * (edge * 0.5), tip, box.border_color, w, true)
	draw_line(base + along - out * (edge * 0.5), tip, box.border_color, w, true)
