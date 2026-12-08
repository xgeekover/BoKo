class_name TutorialDirector
extends Node
## 튜토리얼 진행(Queen D-074 Q-P4-5 · Q-P4-16 — UI_UX_SPEC §5.12 · GAME_DESIGN §8.3·§8.4 · DATA_MODEL §7.12 TutorialStep) — P4-R 단계 3.
## 퍼즐 화면(CodingEditorScreen)이 스테이지의 `tutorial[]`(StageDefinition.tutorial_steps())로 만들고, 화면 사건을 notify()로 넘긴다.
## 단계 = {step_id, text_key, highlight {ui, cells}, advance_on}. advance_on = tap(말풍선 [다음]) · block_added(블록 수가 늘었다) · run_started ·
##   run_finished(실행이 끝났다 — 성공·실패 무관) · stage_succeeded(성공 판정). 마지막 단계가 넘어가면 끝(finished(false)), 건너뛰기 = finished(true).
## 대상(highlight.ui) = 화면이 주는 해석기(resolver: String → Control — CodingEditorScreen.coach_target). 모르는 값·화면에 없는 대상 = 강조 없이 말풍선만
##   (§5.12). highlight.cells = 보드 별빛 고리(cell_marker: Array[Vector2i] → void — BoardOverlay marks).
## **Q-P4-16**: 지금 단계가 run_finished를 기다리는 동안에는 그 실행이 실패로 끝나도 실패 패널을 띄우지 않는다 — suppresses_failure()(화면이 본다).
## 한 번만(GAME_DESIGN §8.3 ①): 끝나거나 건너뛰면 ProgressionService.mark_seen(&"tip", "tutorial:<stage_id>") — 화면은 seen이면 시작하지 않는다.

signal finished(skipped: bool)
signal step_changed(index: int)

const EVENTS: Array[StringName] = [&"tap", &"block_added", &"run_started", &"run_finished", &"stage_succeeded"]
const SEEN_PREFIX: String = "tutorial:"

var _steps: Array[Dictionary] = []
var _index: int = -1
var _overlay: CoachOverlay = null
var _resolver: Callable = Callable()
var _cell_marker: Callable = Callable()
var _active: bool = false


func _init() -> void:
	name = "TutorialDirector"


## 튜토리얼 표지 id(저장 ui_state.seen_tips — DATA_MODEL §12.3)
static func seen_id(stage_id: StringName) -> StringName:
	return StringName(SEEN_PREFIX + String(stage_id))


## 시작(단계가 없으면 아무것도 안 하고 false)
func start(steps: Array[Dictionary], overlay: CoachOverlay, resolver: Callable, cell_marker: Callable = Callable()) -> bool:
	_steps = steps.duplicate(true)
	_overlay = overlay
	_resolver = resolver
	_cell_marker = cell_marker
	if _steps.is_empty() or _overlay == null:
		return false
	if not _overlay.next_pressed.is_connected(_on_next):
		_overlay.next_pressed.connect(_on_next)
	if not _overlay.skip_pressed.is_connected(skip):
		_overlay.skip_pressed.connect(skip)
	_active = true
	_show(0)
	return true


func is_active() -> bool:
	return _active


func current_index() -> int:
	return _index if _active else -1


func current_step() -> Dictionary:
	return _steps[_index] if _active and _index >= 0 and _index < _steps.size() else {}


## 지금 단계가 기다리는 사건(없으면 &"")
func waiting_for() -> StringName:
	return StringName(String(current_step().get("advance_on", "")))


## Q-P4-16: 실행 끝을 기다리는 단계면 그 실행의 실패 패널을 띄우지 않는다
func suppresses_failure() -> bool:
	return _active and waiting_for() == &"run_finished"


## 화면 사건 — 지금 단계가 기다리던 것이면 다음 단계로(그 밖 사건은 무시)
func notify(event: StringName) -> void:
	if not _active or not EVENTS.has(event):
		return
	if waiting_for() == event:
		_show(_index + 1)


func skip() -> void:
	if not _active:
		return
	_end(true)


func _on_next() -> void:
	notify(&"tap")


func _show(i: int) -> void:
	if i >= _steps.size():
		_end(false)
		return
	_index = i
	var st: Dictionary = _steps[i]
	var hl: Variant = st.get("highlight", {})
	var ui: String = ""
	var cells: Array[Vector2i] = []
	if hl is Dictionary:
		var v: Variant = (hl as Dictionary).get("ui", null)
		ui = String(v) if v != null else ""
		var cs: Variant = (hl as Dictionary).get("cells", [])
		if cs is Array:
			for c: Variant in (cs as Array):
				if c is Array and (c as Array).size() == 2:
					cells.append(Vector2i(int((c as Array)[0]), int((c as Array)[1])))
	var target: Control = null
	if not ui.is_empty() and _resolver.is_valid():
		target = _resolver.call(ui) as Control
	if _cell_marker.is_valid():
		_cell_marker.call(cells)
	_overlay.show_step(String(st.get("text_key", "")), target, StringName(String(st.get("advance_on", ""))) == &"tap")
	step_changed.emit(i)


func _end(skipped: bool) -> void:
	_active = false
	_index = -1
	if _overlay != null:
		_overlay.hide_coach()
	if _cell_marker.is_valid():
		_cell_marker.call([] as Array[Vector2i])
	finished.emit(skipped)
