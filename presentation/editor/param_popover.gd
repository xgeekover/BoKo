class_name ParamPopover
extends Control
## 숫자 칩 말풍선(P3-F — UI_UX_SPEC §5.5: 큰 −/＋, 숫자 키패드 없음). 320×144 안팎: [−] 값 [＋](72×72, 숫자 48 px) + 범위 막대(누를 수 없음).
## 범위 폭이 20을 넘으면 [−10] [＋10](64×64)이 더 생긴다. 값은 누를 때마다 **바로** 바뀐다(확인 없음) — value_changed를 받은 BlockEditor가
## ProgramModel.set_param(merge_key 같게 — 연 동안의 변경 = 되돌리기 1칸, CE ED-U2). 범위 끝이면 그 단추가 꺼지고 숫자가 살짝 튄다(80 ms).
## 꾹 누르기 = 400 ms 뒤부터 150 ms마다 1. 휠·←→·−/＋ 키 ±1. 바깥을 누르거나 Esc·Enter로 닫힌다. 열린 블록을 가리지 않게 칩 위(자리가
## 없으면 아래)에 뜬다.
## (Core 0.2.1 — CD-2 기존 결함 · UI_UX_SPEC §5.2 삽입 커서 · §5.11) 칩을 고르면 그 입력 자리가 탭 삽입 대상(BlockEditor가 커서를 옮긴다) — 그래서
##   ① 안내 한 줄(hint_key — 그 자리에 넣을 수 있는 값 블록이 팔레트에 있을 때만) ② 넘겨 지나가는 사각형(pass_rect — 팔레트): 거기 누름은 말풍선을
##   닫기만 하고 아래 타일로 간다(타일 누름 한 번 = 그 자리에 넣기) ③ Tab·Shift+Tab = 같은 문장의 다음·앞 칩(chip_step — 키보드로 칩을 옮겨 다님).
## (Core 0.2.2 — D-103 ③ · RB-02) 닫힌 까닭(last_close_reason)을 남긴다 — BlockEditor가 칩 삽입 대상의 수명을 정한다(지나가는 사각형 = 대상 그대로 ·
##   Esc·Enter·바깥 누름 = 칩을 열기 전 자리로). Shift+Tab(chip_step −1) = 팔레트로(대상 그대로 — 키보드 길) · Delete·Backspace = 그 칩이 붙은 알약
##   빼기(remove_requested).
## (P6-ED — PHASE5_NOTES_I2 6절 R-1 · R-3, Phase 6 미룸) **R-1** 패널이 지나가는 사각형(팔레트)과 겹치면 그 반대쪽으로 비켜 뜬다 — 프로그램 영역 안이 좁으면
##   편집기 왼쪽 밖(보드 위, room_left까지)으로 나간다(Compact 넓은 범위 패널 504 > 프로그램 영역 424). 그래서 말풍선이 열린 채 팔레트 끝 타일도 보이고 누를 수
##   있다(편집기가 room_left ≥ 0을 넘길 때 — 기본 −1은 예전 자리, 대본 도구 시험 test_auto_p4_01이 그 꼴을 쓴다). 또 말풍선이 열린 동안 지나가는 사각형 위 **휠** = 팔레트 누름과 같다(말풍선만 닫고 그 휠은 팔레트를 넘긴다 — 칩 대상 그대로). **R-3** 첫 열림
##   패널 높이: 안내 줄(자동 줄바꿈 라벨)의 최소 높이는 라벨의 지금 폭으로 계산되는데, 한 번도 배치되지 않은 라벨은 폭이 0이라 글자마다 한 줄 → 패널이
##   화면보다 컸다(W4 s08·s09 첫 칩 504×1217). 재기 전에 라벨 폭을 패널 안쪽 폭으로 맞춘다.

signal value_changed(value: int)
signal closed()
## (0.2.1 — CD-2) Tab(+1)·Shift+Tab(−1) — 같은 문장의 다음·앞 칩으로(BlockEditor가 그 칩을 연다)
signal chip_step(dir: int)
## (0.2.2 — RB-02) Delete·Backspace — 이 칩이 붙은 알약(식 블록)을 빼 달라(BlockEditor가 정한다 — 문장의 칩이면 아무 일 없음)
signal remove_requested()

## (0.2.2 — D-103 ③) 닫힌 까닭: &"pass" 지나가는 사각형(팔레트) 누름 · &"key" Esc·Enter·Space · &"outside" 바깥 누름 · &"" 코드가 닫음
const CLOSE_PASS: StringName = &"pass"
const CLOSE_KEY: StringName = &"key"
const CLOSE_OUTSIDE: StringName = &"outside"

const HOLD_DELAY: float = 0.4
const HOLD_REPEAT: float = 0.15
const WIDE_RANGE: int = 20
const PANEL_H: float = 144.0
const HINT_W: float = 256.0          # 안내 한 줄 폭(−·값·＋ 줄과 같은 폭 — 넓은 범위면 그 줄 폭)
const PASS_GAP: float = 8.0          # (P6-ED — R-1) 지나가는 사각형과 패널 사이

var node_id: String = ""
var param: StringName = &""
var last_close_reason: StringName = &""
var min_value: int = 0
var max_value: int = 0
var value: int = 0
var reduce_motion: bool = false
var _catcher: Control = null
var _hint: Label = null
var _pass_rect: Rect2 = Rect2()       # (0.2.1 — CD-2) 이 노드 좌표 — 여기 누름은 말풍선만 닫고 아래(팔레트 타일)로 간다
var _panel: PanelContainer = null
var _row: HBoxContainer = null
var _value_label: Label = null
var _minus: BlockView.Part = null
var _plus: BlockView.Part = null
var _minus10: BlockView.Part = null
var _plus10: BlockView.Part = null
var _bar: Control = null
var _held_step: int = 0
var _hold_t: float = 0.0
var _hold_started: bool = false


func _init() -> void:
	name = "ParamPopover"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_PASS
	focus_mode = Control.FOCUS_ALL
	_catcher = Control.new()
	_catcher.name = "Catcher"
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.theme_type_variation = &"ModalPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", UiTokens.GAP_S)
	_panel.add_child(col)
	var row := HBoxContainer.new()
	_row = row
	row.add_theme_constant_override(&"separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)
	_minus10 = _step_button("-10", -10, 64.0)
	_minus = _step_button("", -1, 72.0, "minus.svg")
	_value_label = BlockView.plain_label("0", UiTokens.INK, 48)
	_value_label.custom_minimum_size = Vector2(88.0, 72.0)
	_plus = _step_button("", 1, 72.0, "plus.svg")
	_plus10 = _step_button("+10", 10, 64.0)
	for c: Control in [_minus10, _minus, _value_label, _plus, _plus10]:
		row.add_child(c)
	_bar = RangeBar.new()
	_bar.custom_minimum_size = Vector2(0.0, 28.0)
	col.add_child(_bar)
	_hint = BlockView.name_label("", UiTokens.INK_SOFT, UiTokens.FONT_CAPTION)
	_hint.name = "Hint"
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.visible = false
	col.add_child(_hint)


func _step_button(t: String, delta: int, side_px: float, icon: String = "") -> BlockView.Part:
	var b := BlockView.Part.new(&"tool", &"tool")
	b.name = "Step" + str(delta)
	b.use_tokens(&"paper", &"disabled_bg")
	b.min_size = Vector2(side_px, side_px)
	b.set_pad(8.0, 4.0, 8.0, 10.0)
	b.payload = delta
	b.handler = _on_step_input
	if icon.is_empty():
		b.add_child(BlockView.plain_label(t, UiTokens.INK, UiTokens.FONT_BUTTON))
	else:
		var tr := TextureRect.new()
		tr.texture = BlockView.texture(BlockView.ICON_DIR + icon)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(40.0, 40.0)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
	return b


## anchor = 칩 사각형(이 노드 부모 좌표). area = 띄울 수 있는 사각형(같은 좌표). (0.2.1 — CD-2) p_hint_key = 안내 한 줄 키(""= 없음) ·
## p_pass = 바깥 누름이 지나가는 사각형(같은 좌표 — 팔레트, 빈 사각형 = 없음) · (P6-ED — R-1) room_left ≥ 0 = 패널이 지나가는 사각형을 비켜 뜬다
## (area 왼쪽 밖으로 room_left까지 나갈 수 있음 — 편집기는 늘 준다). room_left < 0(기본) = 비켜 뜨지 않음(예전 자리 — 사각형 위에 떠도 그 자리는 패널 몫)
func open(anchor: Rect2, area: Rect2, p_node_id: String, p_param: StringName, p_value: int, p_min: int, p_max: int,
		p_hint_key: String = "", p_pass: Rect2 = Rect2(), room_left: float = -1.0) -> void:
	node_id = p_node_id
	param = p_param
	min_value = p_min
	max_value = p_max
	value = clampi(p_value, p_min, p_max)
	var wide: bool = (p_max - p_min) > WIDE_RANGE
	_minus10.visible = wide
	_plus10.visible = wide
	position = area.position
	size = area.size
	_catcher.position = Vector2.ZERO
	_catcher.size = area.size
	_pass_rect = Rect2(p_pass.position - area.position, p_pass.size) if p_pass.has_area() else Rect2()
	_hint.text = p_hint_key
	_hint.visible = not p_hint_key.is_empty()
	_hint.custom_minimum_size = Vector2(HINT_W, 0.0)
	if _hint.visible:
		_hint.custom_minimum_size.y = _hint_height()
		# (P6-ED — R-3) 자동 줄바꿈 라벨의 최소 높이 = 지금 폭 기준 — 재기 전에 패널 안쪽 폭(줄 · 안내 중 넓은 쪽)으로 맞춘다(첫 열림은 폭 0)
		_hint.size = Vector2(maxf(HINT_W, _row.get_combined_minimum_size().x), _hint.size.y)
		_hint.update_minimum_size()                   # 라벨·패널의 최소 크기 기억을 지운다(크기만 바뀌면 다시 재지 않는다)
	var ps: Vector2 = _panel.get_combined_minimum_size()
	ps.y = maxf(ps.y, PANEL_H)
	var local_anchor := Rect2(anchor.position - area.position, anchor.size)
	var x: float = clampf(local_anchor.get_center().x - ps.x * 0.5, 0.0, maxf(0.0, area.size.x - ps.x))
	var y: float = local_anchor.position.y - ps.y - 8.0
	if y < 0.0:
		y = local_anchor.end.y + 8.0
	y = clampf(y, 0.0, maxf(0.0, area.size.y - ps.y))
	x = _clear_of_pass(x, ps, local_anchor, room_left)
	_panel.position = Vector2(x, y)
	_panel.size = ps
	visible = true
	last_close_reason = &""
	_refresh()
	grab_focus()


## (P6-ED — R-1) 패널 x를 지나가는 사각형(팔레트)과 겹치지 않게 — 사각형이 칩 오른쪽이면 그 왼쪽 끝 − 간격까지 왼쪽으로(area 왼쪽 밖 room_left까지),
## 왼쪽이면 오른쪽 끝 + 간격부터. 자리가 모자라면 할 수 있는 만큼(겹침이 줄어든다)
func _clear_of_pass(x: float, ps: Vector2, local_anchor: Rect2, room_left: float) -> float:
	if not _pass_rect.has_area() or room_left < 0.0:
		return x
	var lo: float = _pass_rect.position.x
	var hi: float = _pass_rect.end.x
	if x + ps.x <= lo or x >= hi:
		return x
	if local_anchor.get_center().x <= lo:
		return maxf(-room_left, minf(x, lo - PASS_GAP - ps.x))
	return maxf(x, hi + PASS_GAP)


func close() -> void:
	if not visible:
		return
	visible = false
	_held_step = 0
	closed.emit()


## (0.2.2 — D-103 ③) 까닭을 남기고 닫는다(closed 받는 쪽이 last_close_reason을 읽는다)
func close_with(reason: StringName) -> void:
	if not visible:
		return
	last_close_reason = reason
	close()


func is_open() -> bool:
	return visible


## 안내 한 줄 키(보이지 않으면 "" — 그려지는 값, 시험)
func hint_key() -> String:
	return _hint.text if _hint.visible else ""


## 안내 라벨(시험·화면 규칙 검사)
func hint_label() -> Label:
	return _hint


## 바깥 누름이 지나가는 사각형(이 노드 좌표 — 시험)
func pass_rect() -> Rect2:
	return _pass_rect


## 안내 줄 높이 = 지금 글(지금 언어)을 HINT_W 폭에서 줄바꿈한 줄 수 × 줄 높이(배치를 기다리지 않음 — 패널 크기를 바로 정한다)
func _hint_height() -> float:
	var shown: String = AutoFit.shown_text(_hint)
	var fs: int = _hint.get_theme_font_size(&"font_size")
	var lines: int = AutoFit.wrapped_lines(_hint, shown, fs, HINT_W)
	return AutoFit.label_height(_hint, maxi(1, lines))


## 패널 사각형(이 노드 좌표) — 시험·코치 마크
func panel_rect() -> Rect2:
	return Rect2(_panel.position, _panel.size)


## 값을 delta만큼(범위 안으로). 바뀌면 value_changed. 끝에 닿아 못 바뀌면 숫자가 튄다
func step(delta: int) -> void:
	var nv: int = clampi(value + delta, min_value, max_value)
	if nv == value:
		_bump()
		return
	value = nv
	_refresh()
	value_changed.emit(value)


func step_button(delta: int) -> Control:
	match delta:
		-10:
			return _minus10
		-1:
			return _minus
		1:
			return _plus
		10:
			return _plus10
	return null


func _refresh() -> void:
	_value_label.text = str(value)
	_minus.dim = value <= min_value
	_plus.dim = value >= max_value
	_minus10.dim = value <= min_value
	_plus10.dim = value >= max_value
	for b: BlockView.Part in [_minus, _plus, _minus10, _plus10]:
		b.queue_redraw()
	var rb: RangeBar = _bar as RangeBar
	rb.lo = min_value
	rb.hi = max_value
	rb.at = value
	rb.queue_redraw()


func _bump() -> void:
	if reduce_motion:
		return
	var t: Tween = create_tween()
	t.tween_property(_value_label, "scale", Vector2(1.12, 1.12), 0.04)
	t.tween_property(_value_label, "scale", Vector2.ONE, 0.04)


func _on_step_input(part: Control, event: InputEvent) -> void:
	var b: BlockView.Part = part as BlockView.Part
	var delta: int = int(b.payload)
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			grab_focus.call_deferred()          # 단추가 아니라 말풍선이 키(←→·Esc)를 받게
			step(delta)
			_held_step = delta
			_hold_t = 0.0
			_hold_started = false
			b.pressed_look = true
		else:
			_held_step = 0
			b.pressed_look = false
		b.queue_redraw()
		part.accept_event()


func _process(delta: float) -> void:
	if not visible or _held_step == 0:
		return
	_hold_t += delta
	var wait: float = HOLD_REPEAT if _hold_started else HOLD_DELAY
	if _hold_t >= wait:
		_hold_t = 0.0
		_hold_started = true
		step(_held_step)


func _on_catcher_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_catcher.accept_event()
		close_with(CLOSE_OUTSIDE)


## (0.2.1 — CD-2) 지나가는 사각형(팔레트) 안 누름 = 말풍선만 닫는다 — 받지 않으니(GUI보다 먼저 — 받개도 함께 숨음) 그 누름은 아래 타일로 간다.
## (P6-ED — R-1) 휠도 같다: 말풍선만 닫고(칩 대상 그대로) 그 휠은 팔레트를 넘긴다(전에는 받개가 받아 닫기 — 칩 대상도 끝, 팔레트는 그대로)
func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventMouseButton) or not (event as InputEventMouseButton).pressed:
		return
	if not _pass_rect.has_area() or not [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN].has(
			(event as InputEventMouseButton).button_index):
		return
	var at: Vector2 = (make_input_local(event) as InputEventMouseButton).position
	if _pass_rect.has_point(at) and not panel_rect().has_point(at):    # 말풍선 자신(팔레트 위에 떠도)은 그대로 받는다
		close_with(CLOSE_PASS)                                          # (0.2.2 — D-103 ③) 팔레트로 옮겨 감 = 닫기가 아니다(칩 대상 그대로)


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and (event as InputEventKey).pressed:
		var k := event as InputEventKey
		match k.keycode:
			KEY_LEFT, KEY_MINUS, KEY_KP_SUBTRACT, KEY_DOWN:
				step(-1)
			KEY_RIGHT, KEY_PLUS, KEY_EQUAL, KEY_KP_ADD, KEY_UP:
				step(1)
			KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				close_with(CLOSE_KEY)
			KEY_TAB:
				chip_step.emit(-1 if k.shift_pressed else 1)   # Tab = 같은 문장의 다음 칩 · (0.2.2 — D-103 ③) Shift+Tab = 팔레트로(칩 대상 그대로)
			KEY_DELETE, KEY_BACKSPACE:
				remove_requested.emit()                          # (0.2.2 — RB-02) 이 칩이 붙은 알약 빼기
			_:
				return
		accept_event()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			step(1)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			step(-1)
			accept_event()


## 범위 막대(누를 수 없음 — 범위를 보여 주기만): min ─── ● ─── max
class RangeBar:
	extends Control
	var lo: int = 0
	var hi: int = 1
	var at: int = 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var font: Font = get_theme_font(&"font", &"Label")
		var fs: int = UiTokens.FONT_CAPTION
		var lo_s: String = str(lo)
		var hi_s: String = str(hi)
		var lw: float = font.get_string_size(lo_s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x if font != null else 24.0
		var hw: float = font.get_string_size(hi_s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x if font != null else 24.0
		var y: float = size.y * 0.5
		var x0: float = lw + 10.0
		var x1: float = size.x - hw - 10.0
		var soft_c: Color = BlockView.pal(self, &"ink_soft")       # (P6-ED CR-AX-4) 색 묶음
		if font != null:
			draw_string(font, Vector2(0.0, y + fs * 0.35), lo_s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, soft_c)
			draw_string(font, Vector2(size.x - hw, y + fs * 0.35), hi_s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, soft_c)
		draw_line(Vector2(x0, y), Vector2(x1, y), BlockView.pal(self, &"disabled_bg"), 6.0, true)
		var t: float = 0.0 if hi == lo else float(at - lo) / float(hi - lo)
		draw_circle(Vector2(lerpf(x0, x1, t), y), 9.0, BlockView.pal(self, &"brand_blue"))
