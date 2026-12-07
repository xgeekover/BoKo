class_name FailurePanel
extends PanelContainer
## 종료 실패 패널(UI_UX_SPEC §6.8 · WF-08 §2 — P3-V). 자료 = ExecutionDebugger.explain() → FailureExplanation **그대로**(원인을 다시
## 계산하지 않는다): 머리말 cheer_key(32 px) · message_key/args · 💭 tip_key(정답 아님) + 버튼 [💡 힌트 보기](suggest.hint_level > 0) ·
## [▶| 한 단계씩](suggest.try_step) · [✓ 고쳐 볼게](늘 — 칩으로 접기). 같은 실패(같은 code·같은 칸) 2회 = 보코 생각 한 줄
## core.ui.fail.repeat로 짧아지고 힌트·한 단계 버튼 강조, 3회 = 💭 아래 힌트 1단계 문장 한 줄 미리 보기(자동으로 열지 않는다 — REQ-PROG-018).
## 색은 테두리(oops.orange)뿐, 바탕은 밝게(빨강 0 — UX-R22). 버튼 줄은 넘치면 다음 줄로(HFlow — en·xx·큰 글자에서도 BoardFrame 밖으로 안 나감).
## 높이가 모자라면(작은 BoardFrame · 큰 글자 · 긴 문장 — Queen D-059 ②) 머리말과 버튼 줄은 늘 보이고 가운데 문장 몸통만 세로로 넘긴다
## (ScrollContainer — 키보드 포커스로 닿음, 새 실패마다 맨 위로). 오버레이는 content_height()로 다 보일 높이를 묻고 줄 수 있는 만큼 준다.

signal content_resized()

signal hint_requested()
signal try_step_requested()
signal folded()

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const FACE_PX: Dictionary = {"regular": 96, "compact": 72}

var hint_button: Button = null
var step_button: Button = null
var fold_button: Button = null

var _face: TextureRect = null
var _cheer: LocText = null
var _message: LocText = null
var _tip_row: HBoxContainer = null
var _tip: LocText = null
var _repeat: LocText = null
var _preview: LocText = null
var _explanation: FailureExplanation = null
var _col: VBoxContainer = null
var _scroll: ScrollContainer = null
var _body: VBoxContainer = null
var _buttons: HFlowContainer = null
var _repeat_count: int = 1


func _init() -> void:
	name = "FailurePanel"
	theme_type_variation = &"FailurePanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var row := HBoxContainer.new()
	row.name = "Row"
	row.add_theme_constant_override("separation", UiTokens.GAP_M)
	add_child(row)
	_face = TextureRect.new()
	_face.name = "Face"
	_face.texture = load(ICON_DIR + "face.svg") as Texture2D
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(_face)
	_col = VBoxContainer.new()
	_col.name = "Column"
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", UiTokens.GAP_S + 4)     # 넘김 몸통 ↔ 버튼 줄 ≥ 12(UX-R06)
	row.add_child(_col)
	var col: VBoxContainer = _col
	_cheer = _wrap(UiBuild.loc_text("", {}, &"HeadingLabel"), "Cheer")
	col.add_child(_cheer)
	_scroll = ScrollContainer.new()
	_scroll.name = "Body"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	col.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "BodyColumn"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 4)
	_body.minimum_size_changed.connect(content_resized.emit)
	_scroll.add_child(_body)
	col = _body
	_message = _wrap(UiBuild.loc_text("", {}, &"BodyLabel"), "Message")
	col.add_child(_message)
	_repeat = _wrap(UiBuild.loc_text("core.ui.fail.repeat", {}, &"BodyLabel"), "Repeat")
	_repeat.visible = false
	col.add_child(_repeat)
	_tip_row = HBoxContainer.new()
	_tip_row.add_theme_constant_override("separation", UiTokens.GAP_S)
	col.add_child(_tip_row)
	var tip_icon := TextureRect.new()
	tip_icon.texture = load(ICON_DIR + "tip.svg") as Texture2D
	tip_icon.custom_minimum_size = Vector2(32, 32)
	tip_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tip_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tip_icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_tip_row.add_child(tip_icon)
	_tip = _wrap(UiBuild.loc_text("", {}, &"BodyLabel"), "Tip")
	_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tip_row.add_child(_tip)
	_preview = _wrap(UiBuild.loc_text("", {}, &"CaptionLabel"), "HintPreview")
	_preview.visible = false
	col.add_child(_preview)
	var buttons := HFlowContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("h_separation", UiTokens.GAP_S + 4)
	buttons.add_theme_constant_override("v_separation", UiTokens.GAP_S + 4)
	buttons.alignment = FlowContainer.ALIGNMENT_END
	_buttons = buttons
	_col.add_child(buttons)
	hint_button = _button("HintButton", "core.ui.fail.show_hint", "hint")
	hint_button.pressed.connect(hint_requested.emit)
	buttons.add_child(hint_button)
	step_button = _button("StepButton", "core.ui.fail.try_step", "step")
	step_button.pressed.connect(try_step_requested.emit)
	buttons.add_child(step_button)
	fold_button = _button("FoldButton", "core.ui.fail.fold", "fold")
	fold_button.pressed.connect(folded.emit)
	buttons.add_child(fold_button)


## 패널 내용. repeat = 같은 실패가 몇 번째인가(1·2·3+), hint_preview_key = 힌트 1단계 문장 키(3회부터 한 줄 — 없으면 빈 문자열)
func show_explanation(e: FailureExplanation, repeat: int = 1, hint_preview_key: String = "") -> void:
	_explanation = e
	_repeat_count = maxi(1, repeat)
	_cheer.set_key(e.cheer_key if not e.cheer_key.is_empty() else "core.ui.status.failed", {})
	_message.set_key(e.message_key, e.message_args)
	_tip.set_key(e.tip_key, e.message_args)
	var again: bool = _repeat_count >= 2
	_message.visible = not again and not e.message_key.is_empty()
	_tip_row.visible = not again and not e.tip_key.is_empty()
	_repeat.visible = again
	_preview.visible = _repeat_count >= 3 and not hint_preview_key.is_empty()
	_preview.set_key(hint_preview_key, {})
	hint_button.visible = int(e.suggest.get("hint_level", 0)) > 0 or again
	step_button.visible = bool(e.suggest.get("try_step", false)) or again
	for b: Button in [hint_button, step_button]:
		b.theme_type_variation = &"SelectedButton" if again else &"SecondaryButton"
	_scroll.scroll_vertical = 0                    # 새 실패마다 맨 위부터
	_scroll.focus_mode = Control.FOCUS_NONE        # 넘칠 때만 키보드로 닿게(content_fits)


## 다 보일 때의 높이(넘기지 않고) — width = 패널 너비. 안쪽 문장 줄바꿈은 지금 몸통 너비 기준(오버레이가 한 번 더 맞춘다)
func content_height() -> float:
	var box: StyleBox = get_theme_stylebox(&"panel")
	var frame: float = (box.get_margin(SIDE_TOP) + box.get_margin(SIDE_BOTTOM)) if box != null else 0.0
	var sep: float = float(_col.get_theme_constant(&"separation"))
	var inner: float = _cheer.get_combined_minimum_size().y + sep + _body.get_combined_minimum_size().y + sep + _buttons.get_combined_minimum_size().y
	return frame + maxf(inner, _face.custom_minimum_size.y)


## 머리말 + 버튼 줄(넘기지 않는 부분)이 들어가는 최소 높이 — 이보다 작으면 넘침(오버레이 layout_problems)
func fixed_height() -> float:
	return get_combined_minimum_size().y


## 몸통을 넘길 때도 남기는 높이 = 문장 한 줄(아이가 "무엇이 일어났나" 첫 줄은 넘기지 않고 본다 — P3-J N-J)
func min_body_height() -> float:
	var l: Label = _message if _message.visible else _repeat
	return float(l.get_line_height()) + 4.0


## 키보드 정지점(화면 루트 Tab 사슬 — B1): 넘친 몸통(넘칠 때만 초점을 받음 — R-β R18) → 힌트 → 한 단계씩 → 고쳐 볼게
func focus_order() -> Array[Control]:
	return [_scroll, hint_button, step_button, fold_button]


## 넘기는 몸통(시험·진단)
func body_scroll() -> ScrollContainer:
	return _scroll


## 몸통이 다 보이는가(아니면 세로로 넘긴다 — 그때만 키보드 포커스를 받는다)
func set_body_fits(fits: bool) -> void:
	_scroll.focus_mode = Control.FOCUS_NONE if fits else Control.FOCUS_ALL


func is_body_scrolling() -> bool:
	return _scroll.focus_mode != Control.FOCUS_NONE


func get_explanation() -> FailureExplanation:
	return _explanation


func get_repeat_count() -> int:
	return _repeat_count


## 같은 실패 2회째의 짧은 한 줄(core.ui.fail.repeat)이 보이는가
func is_repeat_line_shown() -> bool:
	return _repeat.visible


## 3회째의 힌트 1단계 미리 보기가 보이는가
func is_hint_preview_shown() -> bool:
	return _preview.visible


func set_layout_mode(mode: String) -> void:
	var px: float = float(FACE_PX["compact" if mode == "compact" else "regular"])
	_face.custom_minimum_size = Vector2(px, px)


func _wrap(l: LocText, node_name: String) -> LocText:
	l.name = node_name
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _button(node_name: String, key: String, icon_name: String) -> Button:
	var b: Button = UiBuild.button(key, &"SecondaryButton")
	b.name = node_name
	b.icon = load(ICON_DIR + icon_name + ".svg") as Texture2D
	b.add_theme_constant_override("icon_max_width", 40)
	return b
