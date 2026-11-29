extends Control
## 로딩·전환 `loading`(WF-14 §1 · UX-R15). SceneManager가 OverlayRoot 맨 위에 하나 두고 S1에서 덮고 S7에서 걷는다.
## **P1**: 구름 와이프·타일 넘김 대신 하늘색 페이드(움직임 줄이기 모양 — N-E10). 1 s 넘으면 "불러오는 중", 5 s 넘으면 "조금만 기다려 줘…".
## 덮는 동안 아래 입력을 막는다(MOUSE_FILTER_STOP). 시간은 OverlayRoot(ALWAYS)라 일시정지 중에도 흐른다.
signal covered()
signal uncovered()

const SHOW_TEXT_AFTER_SEC: float = 1.0
const WAIT_TEXT_AFTER_SEC: float = 5.0

var _fill: ColorRect = null
var _text: Label = null
var _tween: Tween = null
var _covered: bool = false
var _elapsed: float = 0.0
var _active: bool = false


func _init() -> void:
	name = "LoadingOverlay"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill = ColorRect.new()
	_fill.color = UiTokens.SKY_BOTTOM
	UiBuild.full_rect(_fill)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fill)
	_text = UiBuild.label("core.ui.loading", &"BodyLabel")
	_text.name = "Text"
	_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_text.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_text.grow_vertical = Control.GROW_DIRECTION_BOTH
	_text.visible = false
	add_child(_text)
	modulate.a = 0.0
	visible = false


## duration 0 = 바로 덮음. 덮이면 covered.
func cover(duration: float) -> void:
	_kill()
	visible = true
	_active = true
	_elapsed = 0.0
	_text.visible = false
	_text.text = "core.ui.loading"
	mouse_filter = Control.MOUSE_FILTER_STOP
	if duration <= 0.0:
		modulate.a = 1.0
		_on_covered()
		return
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, duration * (1.0 - modulate.a))
	_tween.tween_callback(_on_covered)


func uncover(duration: float) -> void:
	_kill()
	_active = false
	_text.visible = false
	if duration <= 0.0:
		_on_uncovered()
		return
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, duration * modulate.a)
	_tween.tween_callback(_on_uncovered)


func is_covered() -> bool:
	return _covered


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= SHOW_TEXT_AFTER_SEC and not _text.visible:
		_text.visible = true
	if _elapsed >= WAIT_TEXT_AFTER_SEC and _text.text != "core.ui.loading.wait":
		_text.text = "core.ui.loading.wait"


func _on_covered() -> void:
	_covered = true
	covered.emit()


func _on_uncovered() -> void:
	_covered = false
	modulate.a = 0.0
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	uncovered.emit()


func _kill() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
