extends Control
## 토스트(UI_UX_SPEC §2.3-4·WF-14 §2): 위 가운데 640×80, 아이콘 48 + 글 24, 기본 2.5 s(저장 실패 10 s). UIManager가 큐로 하나씩 띄운다.
## 시간이 지나면 스스로 사라진다(tree_exited → UIManager가 다음 토스트). OverlayRoot(ALWAYS)라 일시정지 중에도 돈다.
## (P4-U — WF-11 §1·§9.2-5) set_action(key, callable): 글 오른쪽에 누를 것 하나(「↶ 되돌리기」 — 64 높이, 아이콘 + 글). 누르면 callable을
##   한 번 부르고 바로 닫는다. 버튼이 없으면 토스트 전체가 입력을 지나 보낸다(전처럼).

const WIDTH: float = 640.0
const HEIGHT: float = 80.0
const TOP: float = 104.0
const ACTION_SIZE := Vector2(200.0, 64.0)
const UNDO_ICON: String = "res://assets/ui/icons/ui/undo.svg"

var _key: String = ""
var _args: Dictionary = {}
var _seconds: float = 2.5
var _text: LocText = null
var _row: HBoxContainer = null
var _action: Callable = Callable()
var _action_button: Button = null
var _done: bool = false


func setup(key: String, args: Dictionary, seconds: float) -> void:
	_key = key
	_args = args
	_seconds = seconds
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	offset_left = -WIDTH / 2.0
	offset_right = WIDTH / 2.0
	offset_top = TOP
	offset_bottom = TOP + HEIGHT
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ToastPanel"
	UiBuild.full_rect(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_row = UiBuild.hbox(UiTokens.GAP_M)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_row)
	_text = UiBuild.loc_text(_key, _args, &"BodyLabel")
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_row.add_child(_text)


## 누를 것 하나(되돌리기 등) — setup 뒤, 트리에 붙기 전에(UIManager.show_action_toast)
func set_action(action_key: String, action: Callable) -> void:
	_action = action
	_action_button = UiBuild.button(action_key, &"SecondaryButton", ACTION_SIZE)
	_action_button.name = "Action"
	_action_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var icon: Texture2D = load(UNDO_ICON) as Texture2D if ResourceLoader.exists(UNDO_ICON) else null
	if icon != null:
		_action_button.icon = icon
		_action_button.expand_icon = false
	_action_button.pressed.connect(_on_action)
	_row.add_child(_action_button)


func get_key() -> String:
	return _key


func get_action_button() -> Button:
	return _action_button


func _ready() -> void:
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, UiTokens.PANEL_OPEN_SEC)
	tw.tween_interval(_seconds)
	tw.tween_property(self, "modulate:a", 0.0, UiTokens.PANEL_CLOSE_SEC)
	tw.tween_callback(queue_free)


func _on_action() -> void:
	if _done:
		return
	_done = true
	if _action.is_valid():
		_action.call()
	queue_free()
