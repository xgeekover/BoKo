class_name HintCard
extends PanelContainer
## 힌트 카드(UI_UX_SPEC §6.10 · WF-08 §1 — P3-V): BoardFrame 안 왼쪽 위(코딩 영역을 가리지 않음), R 520 × 최대 240 / C 400 × 최대 200.
## 안내 캐릭터 얼굴 + "힌트 {n} / {max}" + 단계 점 ●●○(모양으로 구분) + 문장(≤ 50자, 스테이지 hint.<n>) + [더 큰 힌트 ▶](앞 단계를 본 뒤 다음 단계 —
## 마지막 단계에서 사라짐, REQ-PROG-903) + [✕ 닫기](아이콘만 허용 §1.5 — 툴팁·레이블 키). 별·보상 문구 없음(§6.10 셋째 줄).

signal more_requested()
signal closed()

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const WIDTH: Dictionary = {"regular": 520, "compact": 400}

var more_button: Button = null
var close_button: Button = null

var _face: TextureRect = null
var _title: LocText = null
var _text: LocText = null
var _dots: Control = null
var _level: int = 0
var _max: int = 0
var _mode: String = "regular"


func _init() -> void:
	name = "HintCard"
	theme_type_variation = &"HintPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", UiTokens.GAP_S)
	add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", UiTokens.GAP_S + 4)
	col.add_child(head)
	_face = TextureRect.new()
	_face.texture = load(ICON_DIR + "guide_face.svg") as Texture2D
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_face.custom_minimum_size = Vector2(64, 64)
	head.add_child(_face)
	_title = UiBuild.loc_text("core.ui.hint.title", {"n": 1, "max": 1}, &"HeadingLabel")
	_title.name = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(_title)
	close_button = UiBuild.button("", &"IconButton")
	close_button.name = "Close"
	close_button.icon = load(ICON_DIR + "close.svg") as Texture2D
	close_button.tooltip_text = "core.ui.close"
	close_button.add_theme_constant_override("icon_max_width", 40)
	close_button.pressed.connect(closed.emit)
	head.add_child(close_button)
	_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_text)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", UiTokens.GAP_S)
	col.add_child(foot)
	_dots = Control.new()
	_dots.name = "Dots"
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.custom_minimum_size = Vector2(64, 24)
	_dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dots.draw.connect(_draw_dots)
	foot.add_child(_dots)
	more_button = UiBuild.button("core.ui.hint.more", &"SecondaryButton")
	more_button.name = "More"
	more_button.icon = load(ICON_DIR + "more.svg") as Texture2D
	more_button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	more_button.add_theme_constant_override("icon_max_width", 40)
	more_button.pressed.connect(more_requested.emit)
	foot.add_child(more_button)


## 키보드 정지점(화면 루트 Tab 사슬 — B1): 더 큰 힌트 → 닫기
func focus_order() -> Array[Control]:
	return [more_button, close_button]


## 힌트 단계 level(1~max)의 문장 키를 보인다
func show_hint(level: int, max_level: int, text_key: String) -> void:
	_level = level
	_max = max_level
	_title.set_key("core.ui.hint.title", {"n": level, "max": max_level})
	_text.set_key(text_key, {})
	more_button.visible = level < max_level
	_dots.queue_redraw()


func get_level() -> int:
	return _level


func set_layout_mode(mode: String) -> void:
	_mode = "compact" if mode == "compact" else "regular"
	var px: float = 72.0 if _mode == "regular" else 56.0
	_face.custom_minimum_size = Vector2(px, px)


func card_width() -> float:
	return float(WIDTH[_mode])


func _draw_dots() -> void:
	for i: int in range(_max):
		var c := Vector2(10.0 + 22.0 * float(i), _dots.size.y * 0.5)
		if i < _level:
			_dots.draw_circle(c, 7.0, UiTokens.INK)
		else:
			_dots.draw_arc(c, 6.0, 0.0, TAU, 20, UiTokens.INK, 2.0, true)
