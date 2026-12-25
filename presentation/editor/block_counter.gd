class_name BlockCounter
extends Container
## 블록 수 칩(P3-F — UI_UX_SPEC §5.8, REQ-BLOCK-041). 숫자는 ProgramModel.count_blocks(registry) 하나에서만 온다(별점·검증과 같은 함수 —
## CODING_ENGINE §3.8). 표시: `블록 {used}/{max}`(core.ui.block_count) + 칩 아래 칸 막대(max 칸, 많으면 20칸까지).
## max_blocks가 없으면 🧩 아이콘 + "블록 {used}"(core.editor.counter.plain — 아이콘·글자 병기 REQ-UI-810, R-β B19). 상태(D-026 · D-035 — 빨강 없음):
##   normal  = 흰 칩 · near(≥ 80 %) = 색 변화 없이 막대만 채움 · reached(= max) = 주황 테두리 + 자물쇠 ·
##   over(> max — 초안 복원 등) = 주황 채움 + "!"
## 누를 수 없다(정보 칩) — 툴팁은 "숫자는 블록으로 안 세"(K-15).
## (P4-R — Queen D-079 D-Q1) **폭 상한**: 머리줄이 칩에 줄 수 있는 폭(set_max_width — ProgramAreaView가 영역 안쪽 폭 − 기록하기·↶·↷·간격으로 잰다)보다
##   글자 꼴("블록 7/12")이 넓으면 🧩 + 숫자 꼴("7/12" — 말 없음, 언어와 상관없는 폭 · 그래도 넘으면 🧩 없이 숫자만)로 바꾼다(UI_UX_SPEC §5.8
##   칩 그림 `🧩 7 / 12`). 번역 문장이 길어져도
##   (의사 로케일 xx 1.4배) 칩이 머리줄을 넓혀 ↶·↷를 영역 밖으로 밀지 않는다. 상한이 없거나(≤ 0) 글자 꼴이 들어가면 지금까지와 같다.

const NEAR_RATIO: float = 0.8
const MAX_CELLS: int = 20
const BAR_H: float = 6.0

var used: int = 0
var max_blocks: Variant = null
var reduce_motion: bool = false
var max_width: float = -1.0       # 머리줄이 줄 수 있는 폭(≤ 0 = 상한 없음) — 넘으면 숫자 꼴(D-Q1)
var _numbers_only: bool = false   # 지금 🧩 + 숫자 꼴인가
var _count: LocText = null
var _plain: Label = null
var _icon: Control = null
var _lock: Control = null
var _bang: Label = null
var _shake_tween: Tween = null


func _init() -> void:
	name = "BlockCounter"
	mouse_filter = Control.MOUSE_FILTER_PASS
	focus_mode = Control.FOCUS_NONE
	tooltip_text = "core.editor.counter.tip"
	_icon = BlockView.icon_stone(BlockView.ICON_DIR + "blocks.svg", 24.0)
	_icon.visible = false             # 한도가 있으면 머리줄 폭(Compact 424)을 아끼려고 글자("블록 n/m") + 칸 막대만 — 메모 N-F. 한도 없음 = 🧩 + 글자
	add_child(_icon)
	_count = LocText.new()
	_count.theme_type_variation = &"MessageLabel"
	_count.add_theme_font_size_override(&"font_size", UiTokens.FONT_BODY)
	_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.minimum_size_changed.connect(_refresh_form)    # 언어·글자 크기가 바뀌면 글자 꼴 폭이 바뀐다 → 꼴 다시 고르기
	add_child(_count)
	_plain = BlockView.plain_label("0", UiTokens.INK, UiTokens.FONT_BODY)
	add_child(_plain)
	_lock = BlockView.icon_stone(BlockView.ICON_DIR + "lock.svg", 20.0)
	add_child(_lock)
	_bang = BlockView.plain_label("!", UiTokens.INK, UiTokens.FONT_BUTTON)
	add_child(_bang)
	set_counts(0, null)


func set_counts(p_used: int, p_max: Variant) -> void:
	used = p_used
	max_blocks = p_max
	var has_max: bool = p_max != null
	if has_max:
		_count.set_key("core.ui.block_count", {"used": used, "max": int(p_max)})
		_plain.text = "%d/%d" % [used, int(p_max)]
	else:
		_count.set_key("core.editor.counter.plain", {"used": used})
		_plain.text = "%d" % used
	var st: StringName = state()
	_lock.visible = st == &"reached"
	_bang.visible = st == &"over"
	_refresh_form()
	queue_redraw()


## (D-Q1) 머리줄이 이 칩에 줄 수 있는 폭. ≤ 0 = 상한 없음
func set_max_width(width: float) -> void:
	if is_equal_approx(width, max_width):
		return
	max_width = width
	_refresh_form()


## 지금 🧩 + 숫자 꼴인가(시험·진단)
func is_numbers_only() -> bool:
	return _numbers_only


## 글자 꼴의 폭(시험·진단 — 상한과 비교하는 값): 여백 + (한도 없음이면 🧩) + 글 + 자물쇠·"!"
func text_form_width() -> float:
	var w: float = 24.0
	if max_blocks == null:
		w += _icon.get_combined_minimum_size().x + 6.0
	w += _count.get_combined_minimum_size().x + 6.0
	for c: Control in [_lock, _bang]:
		if c.visible:
			w += c.get_combined_minimum_size().x + 6.0
	return w


## 꼴 고르기: 상한 안이면 글자 꼴(한도 있음 = 글 + 칸 막대 · 없음 = 🧩 + 글), 넘으면 🧩 + 숫자, 그래도 넘으면 숫자만(자물쇠·"!"·칸 막대·
## 툴팁은 그대로 — 상태는 색만이 아니라 모양으로 남는다)
func _refresh_form() -> void:
	_numbers_only = max_width > 0.0 and text_form_width() > max_width
	_count.visible = not _numbers_only
	_plain.visible = _numbers_only
	_icon.visible = _numbers_only or max_blocks == null
	if _numbers_only and _min_width() > max_width:
		_icon.visible = false
	update_minimum_size()
	queue_sort()


## normal · near · reached · over
func state() -> StringName:
	if max_blocks == null:
		return &"normal"
	var mx: int = int(max_blocks)
	if used > mx:
		return &"over"
	if used == mx:
		return &"reached"
	if mx > 0 and float(used) >= float(mx) * NEAR_RATIO:
		return &"near"
	return &"normal"


## 한도에 닿았는데 더 넣으려 할 때(§5.8 — 칩이 흔들림, 움직임 줄이기면 테두리 깜빡 2회 — §7.7)
func shake() -> void:
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	_shake_tween = create_tween()
	if reduce_motion:
		_shake_tween.tween_property(self, "modulate:a", 0.4, 0.075)
		_shake_tween.tween_property(self, "modulate:a", 1.0, 0.075)
		_shake_tween.tween_property(self, "modulate:a", 0.4, 0.075)
		_shake_tween.tween_property(self, "modulate:a", 1.0, 0.075)
		return
	var x0: float = position.x
	for i: int in range(3):
		_shake_tween.tween_property(self, "position:x", x0 + 6.0, 0.05)
		_shake_tween.tween_property(self, "position:x", x0 - 6.0, 0.05)
	_shake_tween.tween_property(self, "position:x", x0, 0.0)


func _kids() -> Array[Control]:
	var out: Array[Control] = []
	for c: Control in [_icon, _count, _plain, _lock, _bang]:
		if c.visible:
			out.append(c)
	return out


func _get_minimum_size() -> Vector2:
	var h: float = 0.0
	for c: Control in _kids():
		h = maxf(h, c.get_combined_minimum_size().y)
	return Vector2(_min_width(), maxf(56.0, h + 8.0 + BAR_H + 4.0))


## 지금 보이는 조각으로 잰 폭(_get_minimum_size와 같은 셈)
func _min_width() -> float:
	var w: float = 24.0
	for c: Control in _kids():
		w += c.get_combined_minimum_size().x + 6.0
	return w


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var x: float = 12.0
		var inner: float = size.y - (BAR_H + 6.0 if max_blocks != null else 0.0)      # 칸 막대가 없으면 글이 칩 한가운데
		for c: Control in _kids():
			var s: Vector2 = c.get_combined_minimum_size()
			fit_child_in_rect(c, Rect2(x, (inner - s.y) * 0.5, s.x, s.y))
			x += s.x + 6.0


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var st: StringName = state()
	var hc: bool = BlockView.is_high_contrast(self)              # (P6-ED CR-AX-4) 색 묶음 — 고대비 = 주황 선은 #B34700 · 테두리 3 px
	var oops: Color = BlockView.pal(self, &"oops_orange")
	var bg: Color = oops if st == &"over" else BlockView.pal(self, &"paper")
	var edge: Color = BlockView.pal(self, &"oops_line") if st == &"reached" or st == &"over" else BlockView.pal(self, &"border")
	draw_style_box(BlockView.box(bg, edge, 14.0, 0.0, 3.0 if st == &"reached" or hc else 2.0), r)
	if max_blocks == null or int(max_blocks) <= 0:
		return
	var mx: int = int(max_blocks)
	var cells: int = mini(mx, MAX_CELLS)
	var bar := Rect2(12.0, size.y - BAR_H - 6.0, size.x - 24.0, BAR_H)
	var cw: float = (bar.size.x - float(cells - 1) * 2.0) / float(cells)
	var filled: int = int(round(float(mini(used, mx)) / float(mx) * float(cells)))
	for i: int in range(cells):
		var c := Rect2(bar.position.x + float(i) * (cw + 2.0), bar.position.y, cw, BAR_H)
		draw_rect(c, BlockView.pal(self, &"ink_soft") if i < filled else BlockView.pal(self, &"disabled_bg"))
