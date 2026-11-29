extends Control
## 토스트(UI_UX_SPEC §2.3-4·WF-14 §2): 위 가운데 640×80, 아이콘 48 + 글 24, 기본 2.5 s(저장 실패 10 s). UIManager가 큐로 하나씩 띄운다.
## 시간이 지나면 스스로 사라진다(tree_exited → UIManager가 다음 토스트). OverlayRoot(ALWAYS)라 일시정지 중에도 돈다.

const WIDTH: float = 640.0
const HEIGHT: float = 80.0
const TOP: float = 104.0

var _key: String = ""
var _args: Dictionary = {}
var _seconds: float = 2.5
var _text: LocText = null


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
	_text = UiBuild.loc_text(_key, _args, &"BodyLabel")
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_text)


func get_key() -> String:
	return _key


func _ready() -> void:
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, UiTokens.PANEL_OPEN_SEC)
	tw.tween_interval(_seconds)
	tw.tween_property(self, "modulate:a", 0.0, UiTokens.PANEL_CLOSE_SEC)
	tw.tween_callback(queue_free)
