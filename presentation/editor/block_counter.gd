class_name BlockCounter
extends Container
## 블록 수 칩(P3-F — UI_UX_SPEC §5.8, REQ-BLOCK-041). 숫자는 ProgramModel.count_blocks(registry) 하나에서만 온다(별점·검증과 같은 함수 —
## CODING_ENGINE §3.8). 표시: `블록 {used}/{max}`(core.ui.block_count) + 칩 아래 칸 막대(max 칸, 많으면 20칸까지).
## max_blocks가 없으면 🧩 아이콘 + "블록 {used}"(core.editor.counter.plain — 아이콘·글자 병기 REQ-UI-810, R-β B19). 상태(D-026 · D-035 — 빨강 없음):
##   normal  = 흰 칩 · near(≥ 80 %) = 색 변화 없이 막대만 채움 · reached(= max) = 주황 테두리 + 자물쇠 ·
##   over(> max — 초안 복원 등) = 주황 채움 + "!"
## 누를 수 없다(정보 칩) — 툴팁은 "숫자는 블록으로 안 세"(K-15).

const NEAR_RATIO: float = 0.8
const MAX_CELLS: int = 20
const BAR_H: float = 6.0

var used: int = 0
var max_blocks: Variant = null
var reduce_motion: bool = false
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
	_count.visible = true
	_plain.visible = false
	_icon.visible = not has_max
	if has_max:
		_count.set_key("core.ui.block_count", {"used": used, "max": int(p_max)})
	else:
		_count.set_key("core.editor.counter.plain", {"used": used})
	var st: StringName = state()
	_lock.visible = st == &"reached"
	_bang.visible = st == &"over"
	update_minimum_size()
	queue_sort()
	queue_redraw()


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
	var w: float = 24.0
	var h: float = 0.0
	for c: Control in _kids():
		var s: Vector2 = c.get_combined_minimum_size()
		w += s.x + 6.0
		h = maxf(h, s.y)
	return Vector2(w, maxf(56.0, h + 8.0 + BAR_H + 4.0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var x: float = 12.0
		var inner: float = size.y - BAR_H - 6.0
		for c: Control in _kids():
			var s: Vector2 = c.get_combined_minimum_size()
			fit_child_in_rect(c, Rect2(x, (inner - s.y) * 0.5, s.x, s.y))
			x += s.x + 6.0


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var st: StringName = state()
	var bg: Color = UiTokens.OOPS_ORANGE if st == &"over" else UiTokens.PAPER
	var edge: Color = UiTokens.OOPS_ORANGE if st == &"reached" or st == &"over" else UiTokens.BORDER_SOFT
	draw_style_box(BlockView.box(bg, edge, 14.0, 0.0, 3.0 if st == &"reached" else 2.0), r)
	if max_blocks == null or int(max_blocks) <= 0:
		return
	var mx: int = int(max_blocks)
	var cells: int = mini(mx, MAX_CELLS)
	var bar := Rect2(12.0, size.y - BAR_H - 6.0, size.x - 24.0, BAR_H)
	var cw: float = (bar.size.x - float(cells - 1) * 2.0) / float(cells)
	var filled: int = int(round(float(mini(used, mx)) / float(mx) * float(cells)))
	for i: int in range(cells):
		var c := Rect2(bar.position.x + float(i) * (cw + 2.0), bar.position.y, cw, BAR_H)
		draw_rect(c, UiTokens.INK_SOFT if i < filled else UiTokens.DISABLED_BG)
