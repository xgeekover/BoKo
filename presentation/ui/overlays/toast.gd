extends Control
## 토스트(UI_UX_SPEC §2.3-4·WF-14 §2): 글만큼 넓은 작은 알약(≤ 640, 높이 ≥ 64), 아이콘 48 + 글 24, 기본 2.5 s(저장 실패 10 s). UIManager가 큐로 하나씩 띄운다.
## (그림 다듬기 — D-193) 자리 = 지금 화면의 제목 · 탭 · 단추를 덮지 않는 곳(CalmPlace — 대개 아래 가운데). 화면 · 창 크기 · 언어가 바뀌면 다시 고른다.
## 시간이 지나면 스스로 사라진다(tree_exited → UIManager가 다음 토스트). OverlayRoot(ALWAYS)라 일시정지 중에도 돈다.
## (P4-U — WF-11 §1·§9.2-5) set_action(key, callable): 글 오른쪽에 누를 것 하나(「↶ 되돌리기」 — 64 높이, 아이콘 + 글). 누르면 callable을
##   한 번 부르고 바로 닫는다. 버튼이 없으면 토스트 전체가 입력을 지나 보낸다(전처럼).
## (P6-CS — WF-14 §2 "아이콘 48 + 글 24" · 업적 알림 🏅 + 이름) setup의 key_arg_names = 값이 번역 키인 인수(업적 이름 — 언어를 바꾸면 이름도 새 언어로,
##   LocText와 같은 규칙) · set_icon(path) = 글 왼쪽 아이콘 48(없는 파일이면 아무것도 하지 않음).

const WIDTH_MAX: float = 640.0
const HEIGHT_MIN: float = 64.0
const RISE_PX: float = 14.0          # 나타날 때 이만큼 아래에서 올라온다(움직임 줄이기 = 제자리)
const ACTION_SIZE := Vector2(200.0, 64.0)
const ICON_PX: float = 48.0

var _key: String = ""
var _args: Dictionary = {}
var _seconds: float = 2.5
var _text: LocText = null
var _row: HBoxContainer = null
var _icon: TextureRect = null
var _action: Callable = Callable()
var _action_button: Button = null
var _done: bool = false
var _panel: PanelContainer = null
var _avoid: Callable = Callable()     # func() -> Control: 덮으면 안 되는 지금 맨 위 화면
var _still: bool = false              # 움직임 줄이기


func setup(key: String, args: Dictionary, seconds: float, key_arg_names: PackedStringArray = PackedStringArray()) -> void:
	_key = key
	_args = args
	_seconds = seconds
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"ToastPanel"
	UiBuild.full_rect(_panel)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_row = UiBuild.hbox(UiTokens.GAP_M)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_row)
	_text = UiBuild.loc_text(_key, _args, &"BodyLabel")
	if not key_arg_names.is_empty():
		_text.set_key(_key, _args, key_arg_names)
	_text.name = "Text"
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_row.add_child(_text)


## 누를 것 하나(되돌리기 등) — setup 뒤, 트리에 붙기 전에(UIManager.show_action_toast)
func set_action(action_key: String, action: Callable) -> void:
	_action = action
	_action_button = UiBuild.button(action_key, &"SecondaryButton", ACTION_SIZE)
	_action_button.name = "Action"
	_action_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiBuild.set_icon(_action_button, "undo", 40)
	_action_button.pressed.connect(_on_action)
	_row.add_child(_action_button)


## 글 왼쪽 아이콘 48(업적 배지 등 — setup 뒤, 트리에 붙기 전에). 없는 파일·빈 경로면 false
func set_icon(path: String) -> bool:
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	_icon = TextureRect.new()
	_icon.name = "Icon"
	_icon.texture = load(path) as Texture2D
	_icon.custom_minimum_size = Vector2(ICON_PX, ICON_PX)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_icon)
	_row.move_child(_icon, 0)
	return true


## 덮으면 안 되는 화면을 알려 줄 함수 · 움직임 줄이기 — 트리에 붙기 전에(UIManager)
func set_place(avoid: Callable, still: bool) -> void:
	_avoid = avoid
	_still = still


## 글만큼의 크기로 맞추고 덮지 않는 자리로 간다(긴 글은 640에서 줄바꿈)
func place() -> void:
	if not is_inside_tree():
		return
	var view: Vector2 = get_parent_control().size if get_parent_control() != null else get_viewport_rect().size
	var room: float = minf(WIDTH_MAX, view.x - 2.0 * CalmPlace.EDGE)
	# (BUG-0151) 줄바꿈을 껐다 켜며 라벨에게 묻지 않는다 — 라벨의 최소 크기는 한 박자 늦게 바뀌어, 긴 글의 상자가 49 px로 셈되거나 높이가 한 줄로 남았다
	_text.update_minimum_size()
	var others: float = _panel.get_combined_minimum_size().x - _text.get_combined_minimum_size().x      # 여백 · 아이콘 · 단추
	var want: float = _line_width() + others
	var folds: bool = want > room
	var mode: TextServer.AutowrapMode = TextServer.AUTOWRAP_WORD_SMART if folds else TextServer.AUTOWRAP_OFF
	if _text.autowrap_mode != mode:
		_text.autowrap_mode = mode
	if folds:
		want = room
		_text.size.x = room - others                     # 줄바꿈 높이는 글 폭을 정한 뒤에 나온다(다음 틀에 한 번 더 — _place_soon)
	_text.update_minimum_size()
	size = Vector2(want, HEIGHT_MIN)
	size.y = maxf(HEIGHT_MIN, _panel.get_combined_minimum_size().y)
	var root: Control = _avoid.call() as Control if _avoid.is_valid() else null
	var spots := PackedVector2Array()
	if root != null and root.has_method(&"get_toast_spots"):          # 화면이 정한 빈 곳(월드맵 = 카드 위 하늘)
		spots = root.call(&"get_toast_spots", size) as PackedVector2Array
	position = CalmPlace.pick(view, size, CalmPlace.obstacles(root, view), spots)


## 글을 한 줄로 썼을 때의 폭(글꼴에 바로 묻는다)
func _line_width() -> float:
	var px: int = _text.get_theme_font_size(&"font_size")
	return ceilf(_text.get_theme_font(&"font").get_string_size(_text.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + 1.0


func get_icon() -> TextureRect:
	return _icon


func get_key() -> String:
	return _key


func get_text_label() -> LocText:
	return _text


func get_action_button() -> Button:
	return _action_button


func _ready() -> void:
	place()
	_place_soon.call_deferred()
	if get_parent_control() != null:
		get_parent_control().resized.connect(_place_soon)      # 창 크기 · UI 배율
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, UiTokens.PANEL_OPEN_SEC)
	if not _still:
		offset_transform_enabled = true
		offset_transform_visual_only = true
		offset_transform_position = Vector2(0.0, RISE_PX)
		tw.parallel().tween_property(self, ^"offset_transform_position", Vector2.ZERO, UiTokens.PANEL_OPEN_SEC) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_interval(_seconds)
	tw.tween_property(self, "modulate:a", 0.0, UiTokens.PANEL_CLOSE_SEC)
	tw.tween_callback(queue_free)


## 새 화면이 아직 자리를 잡기 전일 수 있다 — 한 틀 뒤 다시 고른다
func _place_soon() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_inside_tree():
		place()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED) and is_node_ready():
		_place_soon.call_deferred()


func _on_action() -> void:
	if _done:
		return
	_done = true
	if _action.is_valid():
		_action.call()
	queue_free()
