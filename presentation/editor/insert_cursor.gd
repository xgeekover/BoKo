class_name InsertCursor
extends Control
## 삽입 커서의 모습(P3-F — UI_UX_SPEC §5.2: 레일 위 깜빡이는 노란 띠 4 px + "여기" 꼬리표). 규칙(어디로 가나)은 CODING_ENGINE §3.3
## ED-CUR1~5 — ProgramModel이 정하고(get_cursor), 이 노드는 받은 자리에 그리기만 한다. 식 칸에 있을 때는 그 칸(Part.cursor_on)이
## 노란 점선으로 깜빡이고 이 노드는 꼬리표만 옆에 둔다. 움직임 줄이기면 깜빡이지 않는다(§7.7 — 색만).

const BAR_H: float = 4.0
const BLINK_SEC: float = 1.0

var reduce_motion: bool = false
var _t: float = 0.0
var _bar_w: float = 0.0
var _tag: Control = null
var _bar_visible: bool = true


func _init() -> void:
	name = "InsertCursor"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag = _make_tag()
	add_child(_tag)


func _make_tag() -> Control:
	var tag := BlockView.Part.new(&"deco", &"tag")
	tag.name = "Tag"
	tag.set_pad(6.0, 2.0, 10.0, 2.0)
	tag.gap = 2.0
	tag.min_size = Vector2(0.0, 32.0)
	var tr := TextureRect.new()
	tr.texture = BlockView.texture(BlockView.ICON_DIR + "here.svg")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(20.0, 20.0)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(tr)
	var l: Label = BlockView.name_label("core.ui.cursor.here", UiTokens.INK, UiTokens.FONT_CAPTION)
	l.theme_type_variation = &"CaptionLabel"                      # 글자색 = 잉크(InkLabel — 색 묶음)
	tag.add_child(l)
	return tag


## 문장 틈에: 레일 위 노란 띠(at = 띠 왼쪽 끝, 부모 좌표) + 꼬리표를 띠 오른쪽 끝에
func show_bar(at: Vector2, width: float) -> void:
	_bar_visible = true
	_bar_w = maxf(48.0, width)
	position = at - Vector2(0.0, BAR_H * 0.5)
	size = Vector2(_bar_w, BAR_H)
	var ts: Vector2 = _tag.get_combined_minimum_size()
	_tag.position = Vector2(_bar_w + 6.0, (BAR_H - ts.y) * 0.5)
	_tag.size = ts
	visible = true
	queue_redraw()


## 식 칸에: 띠 없이 꼬리표만(칸의 오른쪽, 부모 좌표 기준 칸 사각형)
func show_tag_at(slot_rect: Rect2) -> void:
	_bar_visible = false
	position = Vector2(slot_rect.end.x + 6.0, slot_rect.get_center().y)
	size = Vector2(1.0, 1.0)
	var ts: Vector2 = _tag.get_combined_minimum_size()
	_tag.position = Vector2(0.0, -ts.y * 0.5)
	_tag.size = ts
	visible = true
	queue_redraw()


func hide_cursor() -> void:
	visible = false


func is_bar() -> bool:
	return visible and _bar_visible


func _process(delta: float) -> void:
	if not visible:
		return
	if reduce_motion:
		modulate.a = 1.0
		return
	_t = fmod(_t + delta, BLINK_SEC)
	modulate.a = 0.45 + 0.55 * (0.5 + 0.5 * cos(_t / BLINK_SEC * TAU))


func _draw() -> void:
	if _bar_visible:
		var wy: Color = BlockView.pal(self, &"warn_yellow").darkened(0.1)     # (P6-ED CR-AX-4) 색 묶음
		draw_rect(Rect2(0.0, 0.0, _bar_w, BAR_H), wy)
		draw_circle(Vector2(0.0, BAR_H * 0.5), 6.0, wy)
