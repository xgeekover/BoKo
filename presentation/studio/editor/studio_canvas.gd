class_name StudioCanvas
extends Control
## 판을 고치는 자리(STUDIO.md 3.2절 · 3.3절): 3D 판(SubViewport — 바뀔 때만 한 번 그린다) + 그 위 2D 표시(칸 테두리 · 이음선 · 흔들림) + 카드 자리.
## 무엇을 할지는 모른다: 누른 칸을 알리기만 하고(신호), 놓고 지우는 것은 StudioBoardPage → StudioBoard가 한다.
## 자리 셈은 모두 StudioProjection(논리 px)이다. SubViewport 화소 수(render_size)는 그림의 선명도일 뿐 누르는 자리와 무관하다.
## 카드가 열리면 판을 왼쪽으로 필요한 만큼만 밀어 카드가 판을 가리지 않게 한다(ST-3).

## 키보드 초점 테두리(맨 위에 그린다). 마우스로 얻은 숨은 초점에는 그리지 않는다
class Ring:
	extends Control

	func is_drawing() -> bool:
		return get_parent_control().has_focus(true)

	func _draw() -> void:
		if is_drawing():
			draw_style_box(get_parent_control().get_theme_stylebox(&"focus"), Rect2(Vector2.ZERO, size))


signal pressed_at(cell: Vector2i)          # 왼쪽 누름 · Space · Enter
signal dragged_to(cell: Vector2i)          # 누른 채 다른 칸으로(건너뛴 칸도 차례로)
signal released()
signal looked_at(cell: Vector2i)           # 오른쪽 누름 — 고른 도구와 상관없이 놓인 것을 본다
signal erased_at(cell: Vector2i)           # Backspace · Delete
signal missed()                            # 판 밖을 누름

const FRAME_PX: int = 4
const INSET: float = 10.0                  # 둥근 틀(모서리 24) 안에 네모난 3D 그림이 다 들어가는 여백
const PAD: float = 2.0
const CARD_MARGIN: float = 12.0
const SLIDE_SEC: float = 0.2
const RING_RADIUS: int = 8
const LINK_W: float = 5.0
const LINK_DASH: float = 14.0
const FLASH_REDUCED_SEC: float = 0.6
const MIN_CELL: float = 48.0               # UX-R05 편집기 보조 대상
## 그림은 판이 바뀔 때만 그리므로 품질 설정과 상관없이 또렷하게(가장 높은 품질의 픽셀 상한까지)
const PIXEL_CAP: float = 3700000.0

var card: Control = null                   # 자식으로 붙인 카드(place_card) — 없거나 숨었으면 판이 가운데

var _board: StudioBoard = null
var _scene: StudioBoardScene = null
var _viewport: SubViewport = null
var _texture: TextureRect = null
var _frame: Panel = null
var _marks: Control = null
var _ring: Ring = null
var _styling: bool = false
var _batch := CanvasBatch.new()
var _to := StudioProjection.new()          # 가야 할 자리
var _now := StudioProjection.new()         # 지금 그린 자리(밀리는 동안 다르다)
var _slide_from: StudioProjection = null
var _slide: float = 1.0
var _reduce_motion: bool = false
var _cursor := Vector2i.ZERO
var _hovering: bool = false
var _selected: Variant = null              # Vector2i | null
var _linking: bool = false
var _stroke: StudioProjection = null       # 끌기를 시작한 순간의 자리 — 칠하는 동안 벽이 솟아도 같은 칸을 고른다
var _stroke_cell := Vector2i.ZERO
var _flash: Dictionary = {}                # {cell, t} 안 되는 칸
var _flash_tween: Tween = null
var _renders: int = 0


func setup(services: AppServices) -> void:
	name = "Canvas"
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_frame = StudioLook.overlay_panel("Frame")
	add_child(_frame)
	_viewport = SubViewport.new()
	_viewport.name = "BoardViewport"
	_viewport.own_world_3d = true
	_viewport.handle_input_locally = false
	_viewport.gui_disable_input = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_scene = StudioBoardScene.new()
	_scene.setup(services)
	_viewport.add_child(_scene)
	_texture = TextureRect.new()
	_texture.name = "BoardTexture"
	_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_texture.stretch_mode = TextureRect.STRETCH_SCALE
	_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_texture)
	_marks = Control.new()
	_marks.name = "Marks"
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.clip_contents = true
	UiBuild.full_rect(_marks)
	_marks.draw.connect(_draw_marks)
	add_child(_marks)
	_ring = Ring.new()
	_ring.name = "FocusRing"
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiBuild.full_rect(_ring)
	add_child(_ring)
	resized.connect(_on_resized)
	for s: Signal in [focus_entered, focus_exited]:
		s.connect(_marks.queue_redraw)
		s.connect(_ring.queue_redraw)


func _ready() -> void:
	_texture.texture = _viewport.get_texture()
	get_viewport().size_changed.connect(_on_resized)
	_style()
	_on_resized()


func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_on_resized):
		get_viewport().size_changed.disconnect(_on_resized)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_THEME_CHANGED:
			if _ring != null and not _styling:
				_style()
		NOTIFICATION_MOUSE_EXIT:
			_hovering = false
			_marks.queue_redraw()
		NOTIFICATION_VISIBILITY_CHANGED:
			if not is_visible_in_tree():
				_end_stroke()


# ------------------------------------------------------------------------------------------------ 판

## 판이 바뀐 뒤(또는 처음) — 3D를 다시 만들고 한 번 그린다. stage = 그 판의 스테이지 사전(StudioDoc.stage_dict)
func show_board(board: StudioBoard, stage: Dictionary) -> void:
	_board = board
	_scene.show_stage(stage)
	_cursor = _cursor.clamp(Vector2i.ZERO, board.get_size() - Vector2i.ONE)
	var resized_board: bool = _to.board_size != board.get_size() and _to.tops.size() > 0
	_to.read_tops(board)
	_now.tops = _to.tops
	_now.board_size = _to.board_size
	if _slide_from != null:
		_slide_from.board_size = _to.board_size
	_retarget(not resized_board)
	request_render()


## 카드가 열리거나 닫히거나 크기가 바뀜 → 판을 필요한 만큼 밀고 카드를 판 옆에 둔다
func refresh_card() -> void:
	_retarget(true)
	_place_card()


func has_card() -> bool:
	return card != null and card.visible


func set_selection(cell: Variant, linking: bool) -> void:
	_selected = cell
	_linking = linking
	_marks.queue_redraw()


func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	if on:
		settle()


func get_cursor() -> Vector2i:
	return _cursor


func set_cursor(cell: Vector2i) -> void:
	if _board == null:
		return
	_cursor = cell.clamp(Vector2i.ZERO, _board.get_size() - Vector2i.ONE)
	_marks.queue_redraw()


## 안 되는 칸이 살짝 흔들린다(300 ms). 움직임 줄이기면 그 자리에서 테두리만 잠깐 진해진다
func shake_cell(cell: Vector2i) -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_flash = {"cell": cell, "t": 0.0}
	if not is_inside_tree():
		return
	_flash_tween = create_tween()
	_flash_tween.tween_method(_on_flash, 0.0, 1.0, FLASH_REDUCED_SEC if _reduce_motion else UiTokens.SHAKE_SEC)
	_flash_tween.tween_callback(_clear_flash)


## 흔들리는 칸과 지금 밀린 거리(시험 · 진단). 흔들리지 않으면 {}
func get_flash() -> Dictionary:
	return {"cell": _flash["cell"], "offset": _flash_offset()} if not _flash.is_empty() else {}


## 판이 미끄러지는 중이면 바로 끝 자리로(시험 · 움직임 줄이기)
func settle() -> void:
	_slide = 1.0
	_slide_from = null
	_now = _to.copy()
	_aim()


## 지금 그린 자리 셈(시험 · 진단 — 사본)
func get_projection() -> StudioProjection:
	return _now.copy()


func get_scene() -> StudioBoardScene:
	return _scene


func get_board_viewport() -> SubViewport:
	return _viewport


## 3D 그림이 놓인 사각형(캔버스 안 논리 px)
func view_rect() -> Rect2:
	return Rect2(Vector2(INSET, INSET), (size - Vector2(INSET, INSET) * 2.0).max(Vector2.ONE))


## 지금까지 3D를 그리라고 한 횟수(시험 — 가만히 있으면 늘지 않는다)
func get_render_count() -> int:
	return _renders


func request_render() -> void:
	_renders += 1
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_marks.queue_redraw()


func _process(delta: float) -> void:
	if _slide_from == null:
		return
	_slide = minf(1.0, _slide + delta / SLIDE_SEC)
	if _slide >= 1.0:
		settle()
		return
	var t: float = 1.0 - pow(1.0 - _slide, 3.0)
	_now.px = lerpf(_slide_from.px, _to.px, t)
	_now.origin = _slide_from.origin.lerp(_to.origin, t)
	_aim()


## 판의 자리를 다시 정한다: 카드 없이 들어가는 가장 큰 칸 · 가운데. 카드가 열려 있으면 카드 왼쪽 끝을 넘지 않게 왼쪽으로(모자라면 칸을 줄인다)
func _retarget(animated: bool) -> void:
	if _board == null or size.x < 64.0 or size.y < 64.0:
		return
	var room := view_rect().grow(-PAD)
	var sz: Vector2i = _board.get_size()
	var px: float = StudioProjection.fit_px(room.size, sz)
	var right: float = room.end.x
	if has_card():
		right = size.x - CARD_MARGIN * 2.0 - card.size.x
		px = minf(px, maxf(MIN_CELL / StudioProjection.SIN, StudioProjection.fit_px(Vector2(right - room.position.x, room.size.y), sz)))
	px = ceilf(px) if px < MIN_CELL / StudioProjection.SIN + 0.5 else floorf(px)
	var extent: Vector2 = StudioProjection.extent(sz, px)
	var at: Vector2 = room.get_center() - extent * 0.5
	at.x = clampf(at.x, room.position.x, maxf(room.position.x, right - extent.x))
	var before: StudioProjection = _now.copy()
	_to.place(at.round(), sz, px)
	if is_equal_approx(before.px, _to.px) and before.origin.is_equal_approx(_to.origin):
		settle()
		return
	if not animated or _reduce_motion or before.tops.is_empty() or not is_visible_in_tree():
		settle()
		return
	_slide_from = before
	_slide = 0.0


func _aim() -> void:
	_scene.aim(_now, view_rect())
	request_render()


## 카드 = 판 옆(오른쪽 끝), 세로는 고른 칸 높이에 맞춤. 판이 커서 카드가 판 끝을 조금 덮어야 하면(큰 글자 · 긴 말) 고른 칸 · 이은 것 · 이을 수 있는 것을
## 가장 적게 덮는 높이로 옮긴다
func _place_card() -> void:
	if not has_card():
		return
	var lowest: float = maxf(CARD_MARGIN, size.y - CARD_MARGIN - card.size.y)
	var y: float = (size.y - card.size.y) * 0.5
	if _selected != null:
		y = _to.center_of(_selected as Vector2i).y - card.size.y * 0.5
	var best := Vector2(size.x - CARD_MARGIN - card.size.x, clampf(y, CARD_MARGIN, lowest)).round()
	var best_hits: int = _covered(best)
	for other: float in [CARD_MARGIN, lowest]:
		var at := Vector2(best.x, other).round()
		if best_hits > 0 and _covered(at) < best_hits:
			best = at
			best_hits = _covered(at)
	card.position = best


## 카드를 at에 두면 가려지는 중요한 칸 수
func _covered(at: Vector2) -> int:
	if _selected == null:
		return 0
	var cells: Array[Vector2i] = [_selected as Vector2i]
	cells.append_array(_board.links_of(_selected))
	if _linking:
		cells.append_array(_board.entity_cells().filter(_board.can_link_to))
	var r := Rect2(at, card.size)
	return cells.filter(func(c: Vector2i) -> bool: return r.intersects(_to.top_rect(c))).size()


func _on_resized() -> void:
	if not is_inside_tree():
		return
	var view: Rect2 = view_rect()
	_texture.position = view.position
	_texture.size = view.size
	var scale_: Vector2 = get_viewport().get_final_transform().get_scale()
	_viewport.size = BoardFrame.capped_size(view.size * scale_, PIXEL_CAP)
	_retarget(false)
	_place_card()


# ------------------------------------------------------------------------------------------------ 입력

func _gui_input(event: InputEvent) -> void:
	if _board == null:
		return
	if event is InputEventMouseMotion:
		_on_motion(event as InputEventMouseMotion)
	elif event is InputEventMouseButton:
		_on_button(event as InputEventMouseButton)
	elif event is InputEventKey and event.is_pressed():
		if not has_focus(true):
			grab_focus()                                 # 마우스로 얻은 초점은 숨어 있다 — 키보드를 쓰기 시작하면 테두리를 보인다
			_ring.queue_redraw()
		_on_key(event as InputEventKey)


func _on_motion(m: InputEventMouseMotion) -> void:
	if _stroke != null and (m.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		_end_stroke()                                    # 창 밖에서 놓았다
	var cell: Variant = (_stroke if _stroke != null else _now).pick(m.position)
	var over: bool = cell != null
	if over != _hovering or (over and cell != _cursor):
		_hovering = over
		if over:
			_cursor = cell
		_marks.queue_redraw()
	if _stroke == null or not over or cell == _stroke_cell:
		return
	for c: Vector2i in cells_between(_stroke_cell, cell):
		dragged_to.emit(c)
	_stroke_cell = cell


func _on_button(b: InputEventMouseButton) -> void:
	if b.button_index != MOUSE_BUTTON_LEFT and b.button_index != MOUSE_BUTTON_RIGHT:
		return
	accept_event()
	if not b.pressed:
		if b.button_index == MOUSE_BUTTON_LEFT:
			_end_stroke()
		return
	grab_focus(true)
	_ring.queue_redraw()
	var cell: Variant = _now.pick(b.position)
	if cell == null:
		missed.emit()
		return
	_cursor = cell
	_marks.queue_redraw()
	if b.button_index == MOUSE_BUTTON_RIGHT:
		looked_at.emit(_cursor)
		return
	_stroke = _now.copy()
	_stroke_cell = _cursor
	pressed_at.emit(_cursor)


func _on_key(k: InputEventKey) -> void:
	var step := Vector2i.ZERO
	for pair: Array in [[&"ui_left", Vector2i.LEFT], [&"ui_right", Vector2i.RIGHT], [&"ui_up", Vector2i.UP], [&"ui_down", Vector2i.DOWN]]:
		if k.is_action_pressed(pair[0] as StringName, true, true):
			step = pair[1]
	if step != Vector2i.ZERO:
		accept_event()                                   # 판 끝에서도 삼킨다 — 캔버스를 떠나는 것은 Tab
		set_cursor(_cursor + step)
	elif k.is_action_pressed(&"ui_accept", false, true) or k.is_action_pressed(&"ui_select", false, true):
		accept_event()
		pressed_at.emit(_cursor)
		released.emit()
	elif k.is_action_pressed(&"edit_delete", false, true):
		accept_event()                                   # Backspace가 '뒤로'로 새지 않게
		erased_at.emit(_cursor)


func _end_stroke() -> void:
	if _stroke == null:
		return
	_stroke = null
	released.emit()


## 두 칸 사이를 잇는 칸들(시작 칸은 빼고 끝 칸까지) — 빨리 끌어도 건너뛴 칸이 없게
static func cells_between(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n: int = maxi(absi(to.x - from.x), absi(to.y - from.y))
	for i: int in range(1, n + 1):
		var c := Vector2i(Vector2(from).lerp(Vector2(to), float(i) / float(n)).round())
		if out.is_empty() or out.back() != c:
			out.append(c)
	return out


# ------------------------------------------------------------------------------------------------ 2D 표시

func _style() -> void:
	var sky: Color = _scene.sky_color()
	var hc: bool = BlockView.is_high_contrast(self)
	var edge: Color = StudioLook.color(self, &"ink") if hc else sky.darkened(0.22)
	_frame.add_theme_stylebox_override("panel", StudioLook.box(sky, edge, FRAME_PX, UiTokens.RADIUS_L))
	var px: int = get_theme_constant(&"focus_px", UiTokens.PALETTE_TYPE) if has_theme_constant(&"focus_px", UiTokens.PALETTE_TYPE) else 3
	var ring: StyleBoxFlat = ThemeFactory.focus_ring_box(StudioLook.color(self, &"ink"), px, false)
	ring.set_corner_radius_all(UiTokens.RADIUS_L)
	_styling = true
	add_theme_stylebox_override("focus", ring)
	_styling = false
	_ring.queue_redraw()
	_marks.queue_redraw()


func _draw_marks() -> void:
	if _board == null:
		return
	_draw_heights()
	_draw_ghosts()
	_draw_flash()
	_draw_link_targets()
	_draw_start()
	_draw_links()
	_batch.draw_into(_marks)
	if _selected != null:
		_draw_ring(_selected as Vector2i, &"brand_blue", true)
	if (_hovering or has_focus()) and _cursor != _selected:
		_draw_ring(_cursor, &"brand_blue" if _selected == null else &"ink", false)


## 칸 테두리: 흰 밑테두리 위에 색 테두리(물 · 풀 · 바위 어디서나 보이게)
func _draw_ring(cell: Vector2i, token: StringName, filled: bool) -> void:
	var r: Rect2 = _now.top_rect(cell)
	var c: Color = StudioLook.color(self, token)
	_marks.draw_style_box(StudioLook.box(Color(c, 0.1 if filled else 0.0), StudioLook.color(self, &"paper"), 6, RING_RADIUS + 1), r.grow(1.0))
	_marks.draw_style_box(StudioLook.box(Color(c, 0.0), c, 4, RING_RADIUS), r)


## 높인 땅: 윗면 왼쪽 위에 단 수만큼 ⌃ — 같은 풀색이라 옆면만으로는 1단과 2단이 잘 갈리지 않는다
func _draw_heights() -> void:
	var w: float = _now.px * 0.075
	for y: int in range(_board.get_size().y):
		for x: int in range(_board.get_size().x):
			var c := Vector2i(x, y)
			for k: int in range(_board.height_at(c)):
				var at: Vector2 = _now.top_rect(c).position + Vector2(_now.px * 0.17, _now.px * 0.15 + float(k) * w * 1.3)
				for pass_: Array in [[7.0, &"paper"], [3.0, &"ink"]]:
					for side: float in [-1.0, 1.0]:
						_batch.line(at + Vector2(0.0, -w * 0.5), at + Vector2(side * w * 1.1, w * 0.5), StudioLook.color(self, pass_[1] as StringName), pass_[0])


## 처음에 접혀 있는 다리: 점선 테두리(색이 아니라 모양으로도 알게)
func _draw_ghosts() -> void:
	for c: Vector2i in _board.entity_cells():
		var e: Dictionary = _board.entity_at(c)
		if String(e["type"]) == "bridge" and String(e["state"]) == "retracted":
			_dashed_rect(_now.top_rect(c).grow(-5.0), StudioLook.color(self, &"paper"), 6.0)
			_dashed_rect(_now.top_rect(c).grow(-5.0), StudioLook.color(self, &"ink"), 2.5)


## 잇는 중: 누를 수 있는 것(다리 · 문 · 컨베이어 …)에 별빛 테두리
func _draw_link_targets() -> void:
	if not _linking:
		return
	for c: Vector2i in _board.entity_cells():
		if c != _selected and _board.can_link_to(c):
			var r: Rect2 = _now.top_rect(c)
			_marks.draw_style_box(StudioLook.box(Color(1, 1, 1, 0), StudioLook.color(self, &"ink"), 6, RING_RADIUS), r)
			_marks.draw_style_box(StudioLook.box(Color(1, 1, 1, 0), StudioLook.color(self, &"glow_star"), 4, RING_RADIUS - 1), r.grow(-1.0))


## 출발 방향: 보코가 바라보는 쪽 칸 가장자리의 세모
func _draw_start() -> void:
	var c: Vector2i = _board.get_start()
	var dir := Vector2(Dir.delta(Dir.from_code(_board.get_facing())))
	var cell: Vector2 = _now.cell_px()
	var tip: Vector2 = _now.center_of(c) + dir * cell * 0.5
	var side: Vector2 = Vector2(-dir.y, dir.x)
	var len_: float = cell.y * 0.26
	for grow_: Array in [[4.0, &"paper"], [0.0, &"ink"]]:
		var g: float = grow_[0]
		_batch.triangle(tip + dir * (len_ * 0.35 + g), tip - dir * (len_ * 0.65 + g * 0.6) + side * (len_ * 0.75 + g * 1.4),
				tip - dir * (len_ * 0.65 + g * 0.6) - side * (len_ * 0.75 + g * 1.4), StudioLook.color(self, grow_[1] as StringName))


## 이음: 스위치 → 받는 것, 흰 밑줄 위 잉크 점선 + 화살촉(퍼즐 화면의 연결 표시와 같은 모양 — UI_UX_SPEC §6.17). 잇는 중이면 그 스위치 것만 진하게
func _draw_links() -> void:
	var gap: float = _now.px * 0.24
	for from: Vector2i in _board.entity_cells():
		var a: Vector2 = _now.center_of(from)
		var strong: float = 0.35 if _linking and from != _selected else 1.0
		for to: Vector2i in _board.links_of(from):
			var e: Vector2 = _now.center_of(to)
			var dir: Vector2 = (e - a).normalized()
			var s0: Vector2 = a + dir * gap
			var s1: Vector2 = e - dir * gap
			var run: float = s0.distance_to(s1)
			var paper := Color(StudioLook.color(self, &"paper"), strong)
			var ink := Color(StudioLook.color(self, &"ink"), strong)
			var t: float = 0.0
			while t < run - 6.0:
				var t1: float = minf(run, t + LINK_DASH)
				_batch.line(s0 + dir * t, s0 + dir * t1, paper, LINK_W + 4.0)
				_batch.line(s0 + dir * t, s0 + dir * t1, ink, LINK_W)
				t += LINK_DASH * 1.7
			var side: Vector2 = Vector2(-dir.y, dir.x)
			_batch.triangle(s1 + dir * 9.0, s1 - dir * 16.0 + side * 14.0, s1 - dir * 16.0 - side * 14.0, paper)
			_batch.triangle(s1 + dir * 4.0, s1 - dir * 13.0 + side * 9.5, s1 - dir * 13.0 - side * 9.5, ink)


## 안 되는 칸: 그 칸의 그림이 좌우로 흔들리고(움직임 줄이기면 제자리) 주황 테두리
func _draw_flash() -> void:
	if _flash.is_empty():
		return
	var r: Rect2 = _now.top_rect(_flash["cell"])
	var off := Vector2(_flash_offset(), 0.0)
	var view: Rect2 = view_rect()
	var k: Vector2 = Vector2(_viewport.size) / view.size
	if not is_zero_approx(off.x) and view.encloses(r):
		_marks.draw_texture_rect_region(_viewport.get_texture(), Rect2(r.position + off, r.size), Rect2((r.position - view.position) * k, r.size * k))
	_marks.draw_style_box(StudioLook.box(Color(1, 1, 1, 0), StudioLook.color(self, &"oops_line"), 5, RING_RADIUS), Rect2(r.position + off, r.size))


func _flash_offset() -> float:
	return 0.0 if _reduce_motion or _flash.is_empty() else sin(float(_flash["t"]) * TAU * float(UiTokens.SHAKE_TIMES)) * UiTokens.SHAKE_PX


func _on_flash(t: float) -> void:
	_flash["t"] = t
	_marks.queue_redraw()


func _clear_flash() -> void:
	_flash = {}
	_marks.queue_redraw()


func _dashed_rect(r: Rect2, c: Color, width: float) -> void:
	var pts: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i: int in range(4):
		for k: int in range(0, 7, 2):
			_batch.line(pts[i].lerp(pts[i + 1], float(k) / 7.0), pts[i].lerp(pts[i + 1], float(k + 1) / 7.0), c, width)
