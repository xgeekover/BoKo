class_name EditorSfx
extends Node
## 편집기 효과음(P4-R 단계 3 · **P6-SN** — GAME_DESIGN §10.2 · UI_UX_SPEC §6.14 표 "소리 키"): BlockEditor.sfx_cue(종류)·제어 바 의도 신호·
## 실행 상태만 보고 셸 AudioManager를 부른다 — 소리 파일·버스·풀·음량 표는 AudioManager 몫, 이 노드는 "언제"만(ExploreSfx와 같은 꼴).
## AudioManager가 없으면(시험·F6) 소리 없이 기록만.
## 종류 → 키(GAME_DESIGN §10.2 이름):
##   편집기 sfx_cue — pick 블록 집기 · snap 블록 끼움(탭 추가 포함) · reject 놓을 수 없음·한도 · delete 블록 빼기 · param 숫자 칩 바꾸기 · undo 되돌리기·다시하기.
##   (P6) 제어 바(ControlBar — 버튼·단축키 F5~F8·F1이 같은 신호) — run_pressed 실행·이어서·다시 → run_start · step_pressed → step ·
##   stop_pressed(stop) → stop(결과 연출 건너뛰기 skip은 소리 없음) · reset_pressed → reset · hint_pressed → hint_open.
##   제어 바는 bind_controls(bar)로 받고, bind(editor) 때 부모(퍼즐 화면)가 `control_bar`를 가졌으면 그것을 잇는다(화면 파일은 고치지 않는다).
## (P6) 실행 중 소리 결(GAME_DESIGN §10.3 · N-S-14): 부모의 get_controller()(ExecutionController — 화면이 호스트의 퍼즐 무대를 받을 때마다 바뀔 수 있다)를
##   프레임마다 한 번 확인해 그 state_changed를 잇고, 실행 중(RUNNING·STEPPING·PAUSED·WAITING_PRESENTATION·ENDING)이면
##   AudioManager.set_run_intensity(true), 그 밖(IDLE·멈춤·실패·성공 뒤·둘러보기 끝)이면 false. 바뀔 때만 부른다.
## 모든 소리는 시각 반응과 함께 나온다(소리를 꺼도 화면만으로 알 수 있다 — REQ-UI-806): 블록 움직임·제어 바 상태 칩·힌트 카드.

const KEYS: Dictionary = {
	&"pick": &"core.sfx.block_pick",
	&"snap": &"core.sfx.block_snap",
	&"reject": &"core.sfx.block_reject",
	&"delete": &"core.sfx.block_delete",
	&"param": &"core.sfx.param_change",
	&"undo": &"core.sfx.rewind",
	# (P6) 제어 바
	&"run": &"core.sfx.run_start",
	&"step": &"core.sfx.step",
	&"stop": &"core.sfx.stop",
	&"reset": &"core.sfx.reset",
	&"hint": &"core.sfx.hint_open",
}
const LOG_MAX: int = 64
## 실행 중으로 보는 컨트롤러 상태(음악 필터 풀림)
const RUNNING_STATES: Array[ExecutionController.State] = [ExecutionController.State.RUNNING, ExecutionController.State.STEPPING,
		ExecutionController.State.PAUSED, ExecutionController.State.WAITING_PRESENTATION, ExecutionController.State.ENDING]

var _editor: BlockEditor = null
var _audio: AudioManager = null
var _bar: ControlBar = null
var _controller: ExecutionController = null
var _running: int = -1            # -1 = 아직 알리지 않음 · 0 편집 중 · 1 실행 중
var _log: Array[StringName] = []


func _init() -> void:
	name = "EditorSfx"


func bind(editor: BlockEditor) -> void:
	_editor = editor
	if editor != null and not editor.sfx_cue.is_connected(_on_cue):
		editor.sfx_cue.connect(_on_cue)
	var parent: Node = get_parent()
	if parent != null:
		var bar := parent.get(&"control_bar") as ControlBar
		if bar != null:
			bind_controls(bar)


## 제어 바 의도 신호 → 실행·한 단계·멈춤·처음 자리로·힌트 소리(두 번 불러도 한 번만 잇는다)
func bind_controls(bar: ControlBar) -> void:
	if bar == null or bar == _bar:
		return
	_unbind_controls()
	_bar = bar
	bar.run_pressed.connect(_on_run_pressed)
	bar.step_pressed.connect(_on_step_pressed)
	bar.stop_pressed.connect(_on_stop_pressed)
	bar.reset_pressed.connect(_on_reset_pressed)
	bar.hint_pressed.connect(_on_hint_pressed)


func set_audio(audio: AudioManager) -> void:
	_audio = audio
	_running = -1
	_sync_controller()
	if _controller != null:
		_on_state_changed(_controller.get_state())   # 새 AudioManager에 지금 소리 결을 한 번 알린다


## 실행 상태를 직접 잇는다(시험·조립 — 보통은 부모의 get_controller()를 프레임마다 확인해 저절로)
func watch_controller(controller: ExecutionController) -> void:
	if controller == _controller:
		return
	if _controller != null and _controller.state_changed.is_connected(_on_state_changed):
		_controller.state_changed.disconnect(_on_state_changed)
	_controller = controller
	if controller != null:
		controller.state_changed.connect(_on_state_changed)
		_on_state_changed(controller.get_state())


## 낸(또는 낼) 소리 키 기록(시험·진단 — 최근 64개)
func get_log() -> Array[StringName]:
	return _log.duplicate()


## 마지막으로 AudioManager에 알린 소리 결(-1 아직 없음 · 0 편집 중 · 1 실행 중) — 시험·진단
func get_run_flag() -> int:
	return _running


func _process(_delta: float) -> void:
	_sync_controller()


func _sync_controller() -> void:
	var parent: Node = get_parent()
	if parent == null or not parent.has_method(&"get_controller"):
		return
	var c := parent.call(&"get_controller") as ExecutionController
	if c != _controller:
		watch_controller(c)


func _on_state_changed(state: ExecutionController.State) -> void:
	var running: int = 1 if RUNNING_STATES.has(state) else 0
	if running == _running:
		return
	_running = running
	if _audio != null:
		_audio.set_run_intensity(running == 1)


func _on_cue(kind: StringName) -> void:
	var key: StringName = KEYS.get(kind, &"")
	if key == &"":
		return
	_log.append(key)
	if _log.size() > LOG_MAX:
		_log.remove_at(0)
	if _audio != null:
		_audio.play_sfx(key)


func _on_run_pressed(_intent: StringName) -> void:
	_on_cue(&"run")


func _on_step_pressed() -> void:
	_on_cue(&"step")


func _on_stop_pressed(intent: StringName) -> void:
	if intent != &"skip":
		_on_cue(&"stop")


func _on_reset_pressed() -> void:
	_on_cue(&"reset")


func _on_hint_pressed() -> void:
	_on_cue(&"hint")


func _unbind_controls() -> void:
	if _bar == null or not is_instance_valid(_bar):
		_bar = null
		return
	for pair: Array in [[_bar.run_pressed, _on_run_pressed], [_bar.step_pressed, _on_step_pressed], [_bar.stop_pressed, _on_stop_pressed],
			[_bar.reset_pressed, _on_reset_pressed], [_bar.hint_pressed, _on_hint_pressed]]:
		var sig: Signal = pair[0]
		if sig.is_connected(pair[1] as Callable):
			sig.disconnect(pair[1] as Callable)
	_bar = null
