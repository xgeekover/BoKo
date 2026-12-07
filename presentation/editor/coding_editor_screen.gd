class_name CodingEditorScreen
extends Control
## 퍼즐 화면 `coding_editor`(UI_UX_SPEC §2.1 #4·§4·§6, WF-06, ARCHITECTURE §7.2, D-037 — P3-V 단계 3).
## 화면 계약(UIManager): setup(services, args) — args = {session}(ARCHITECTURE §5.14.3 PUZZLE 행). SceneManager는 퍼즐 3D(PuzzleStage)를
## get_3d_host()(= BoardFrame 안 BoardViewport, own_world_3d) 안에 인스턴스한다(§6.2).
## 배치(§4.2 — D-055 OD-13 "나란히"): 논리 너비 ≥ 1760 그리고 높이 ≥ 900 → Regular, 아니면 Compact. TopBar · BoardFrame(3D) · ProgramArea + Palette
##   (BlockEditor 한 칸 — P3-F) · ControlBar. 수치는 compute_layout()(§4.2 표의 식 그대로) — 화면 크기·UI 배율·글자 크기가 바뀌면 즉시 다시(애니메이션 없음).
##   비가림(REQ-UI-021): BoardFrame ∩ (ProgramArea ∪ Palette ∪ TopBar ∪ ControlBar) = ∅ 이 식에서 구조로 성립한다(UX-A08이 확인).
## 실행 연결(§5.13·§6): 버튼·편집기 의도 → ExecutionController(prepare → run/step/restart …) · 컨트롤러·디버거 신호 → 제어 바 상태 표(§6.1)·
##   블록 강조(세대 대조 — §6.2)·블록 실행 횟수·발자국(§6.3)·한 단계 정보(§6.4)·실패 패널(§6.8)·경고(§6.9)·둘러보기 배너. 컨트롤러는
##   session.get_controller()(P3-G가 bind_presenter로 만든다) 또는 bind_controller()(조립 P3-H)로 받는다 — 없으면 화면만 그린다.
## 단축키 F1·F5~F8(ControlBar — InputMap program_*)는 이 화면이 UI 맨 위일 때만. Esc = 일시정지(handle_back). 움직임 줄이기 = settings
##   accessibility.reduce_motion → 제어 바·오버레이·BoardFrame(SV-2)·카메라 소개(P3-C)가 따른다.

## §4.2 표(논리 px) — m 바깥 여백 · g 영역 사이 · T TopBar · B ControlBar · P Program 너비 식 · L Palette 너비 식
const LAYOUT: Dictionary = {
	"regular": {"m": 16, "g": 16, "T": 88, "B": 112, "p_ratio": 0.30, "p_min": 576, "p_max": 720, "l_ratio": 0.1417, "l_min": 272, "l_max": 320},
	"compact": {"m": 12, "g": 12, "T": 72, "B": 88, "p_ratio": 0.33, "p_min": 424, "p_max": 576, "l_ratio": 0.156, "l_min": 200, "l_max": 272},
}
const BLOCK_EDITOR_SCENE: String = "res://presentation/editor/block_editor.tscn"
const HINT_KEY_FIELD: String = "text_key"

var top_bar: TopBar = null
var board_frame: BoardFrame = null
var editor: BlockEditor = null
var control_bar: ControlBar = null

var _services: AppServices = null
var _session: StageSession = null
var _ui: UIManager = null
var _controller: ExecutionController = null
var _debugger: ExecutionDebugger = null
var _layout: Dictionary = {}
var _background: ColorRect = null
var _reduce_motion: bool = false
var _state: ExecutionController.State = ExecutionController.State.IDLE
var _stepping_busy: bool = false
var _counter: int = 0
var _warnings: Array[FailureExplanation] = []
var _hints: Array[Dictionary] = []
var _hint_level: int = 0
var _top_view: bool = false
var _is_top: bool = true
var _ending_success: bool = false
var _program_empty: bool = true


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_session = args.get("session", null) as StageSession
	_build()
	if board_frame != null and services != null:
		board_frame.bind_services(services)
	_read_settings()
	_load_stage()


func _ready() -> void:
	_build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	apply_layout()
	if _controller == null and _session != null and _session.get_controller() != null:
		bind_controller(_session.get_controller(), _session.get_debugger())
	_refresh_bar()
	_update_shortcuts()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED:
		if is_inside_tree():
			apply_layout()


## 퍼즐 3D를 품는 SubViewport(BoardFrame의 BoardViewport)
func get_3d_host() -> SubViewport:
	_build()
	return board_frame.get_board_viewport()


# ------------------------------------------------------------------ 배치(§4.2~§4.5)

## 논리 화면 크기 → 영역 사각형(§4.2 식): {mode, top_bar, board, program, palette, editor, control_bar}
static func compute_layout(view: Vector2) -> Dictionary:
	var regular: bool = view.x >= UiTokens.PUZZLE_REGULAR_MIN.x and view.y >= UiTokens.PUZZLE_REGULAR_MIN.y
	var mode: String = "regular" if regular else "compact"
	var t: Dictionary = LAYOUT[mode]
	var w: float = view.x
	var h: float = view.y
	var m: float = float(t["m"])
	var g: float = float(t["g"])
	var top: float = float(t["T"])
	var bar: float = float(t["B"])
	var p: float = clampf(roundf(float(t["p_ratio"]) * w), float(t["p_min"]), float(t["p_max"]))
	var l: float = clampf(roundf(float(t["l_ratio"]) * w), float(t["l_min"]), float(t["l_max"]))
	var v: float = maxf(0.0, w - 2.0 * m - 2.0 * g - p - l)      # 크기 0(트리에 붙기 전 첫 크기 알림)에서도 음수 사각형을 만들지 않는다
	var hh: float = maxf(0.0, h - top - bar - 2.0 * m)
	var board := Rect2(m, top + m, v, hh)
	var program := Rect2(m + v + g, top + m, p, hh)
	var palette := Rect2(m + v + g + p + g, top + m, l, hh)
	return {
		"mode": mode, "view": Rect2(Vector2.ZERO, view),
		"top_bar": Rect2(0.0, 0.0, w, top), "control_bar": Rect2(0.0, maxf(0.0, h - bar), w, bar),
		"board": board, "program": program, "palette": palette, "editor": program.merge(palette),
	}


## 지금 배치(시험·진단 — compute_layout(size)의 값)
func get_layout() -> Dictionary:
	return _layout.duplicate()


func get_layout_mode() -> String:
	return String(_layout.get("mode", "regular"))


func apply_layout() -> void:
	_build()
	_layout = compute_layout(size)
	var mode: String = _layout["mode"]
	_background.position = Vector2.ZERO
	_background.size = size
	top_bar.position = Vector2.ZERO
	top_bar.apply_layout(mode, size.x)
	var bar_rect: Rect2 = _layout["control_bar"]
	control_bar.position = bar_rect.position
	control_bar.apply_layout(mode, size.x)
	var board: Rect2 = _layout["board"]
	board_frame.position = board.position
	board_frame.size = board.size
	var ed: Rect2 = _layout["editor"]
	editor.position = ed.position
	editor.size = ed.size
	if editor.has_method(&"apply_layout"):
		# 편집기 안 두 열(§4.2 P·L) — 편집기 좌표로(P3-F가 이 이름을 구현하면 그대로 쓴다 — 메모 N-V 계약 제안)
		var prog: Rect2 = _layout["program"]
		var pal: Rect2 = _layout["palette"]
		editor.call(&"apply_layout", mode, Rect2(prog.position - ed.position, prog.size), Rect2(pal.position - ed.position, pal.size))
	board_frame.get_overlay().set_layout_mode(mode)


## 배치가 칸 안에 다 들어갔는가(제어 바·상단 바 글자 맞춤 · 오버레이 표시) — 문제 줄(빈 = 통과, UX-A03·A08 시험)
func layout_problems() -> PackedStringArray:
	var out := PackedStringArray()
	if not top_bar.is_layout_ok():
		out.append("TopBar: text or chips do not fit (%s)" % get_layout_mode())
	if not control_bar.is_layout_ok():
		out.append("ControlBar: a label does not fit or the status chip is too narrow (%s)" % get_layout_mode())
	out.append_array(board_frame.get_overlay().layout_problems())
	return out


# ------------------------------------------------------------------ 연결(실행 엔진 — §5.13·§6)

## 컨트롤러·디버거 연결(session이 이미 가졌으면 _ready에서 저절로 — 조립 P3-H는 bind_presenter 뒤 이것을 부른다)
func bind_controller(controller: ExecutionController, debugger: ExecutionDebugger) -> void:
	_unbind_controller()
	_controller = controller
	_debugger = debugger
	if _controller != null:
		_controller.state_changed.connect(_on_state_changed)
		_controller.node_entered.connect(_on_node_entered)
		_controller.run_started.connect(_on_run_started)
		_controller.run_concluded.connect(_on_run_concluded)
		_controller.run_finished.connect(_on_run_finished)
		_controller.exploration_goals_reached.connect(_on_exploration_goals)
		_controller.set_speed(control_bar.get_speed())
		_state = _controller.get_state()
	if _debugger != null:
		_debugger.trace_appended.connect(_on_trace_appended)
		_debugger.step_info_changed.connect(show_step_info)
	_refresh_bar()


func get_controller() -> ExecutionController:
	return _controller


## 한 단계 정보(§6.4): 상태 칩 2줄(진행 · 방금 일어난 일 또는 다음 박자 예고) + 보드 몫(보코 상태 칩·박자 칩)
func show_step_info(info: StepInfo) -> void:
	if info == null:
		return
	board_frame.get_overlay().show_step_info(info)
	var detail: String = ""
	var args: Dictionary = {}
	if not info.next_tick_cloud.is_empty():
		var appear: bool = false
		var vanish: bool = false
		for id: Variant in info.next_tick_cloud.keys():
			if bool(info.next_tick_cloud[id]):
				appear = true
			else:
				vanish = true
		detail = "core.ui.rhythm.next_vanish" if vanish and not appear else ("core.ui.rhythm.next_appear" if appear and not vanish else "")
	if detail.is_empty() and not info.last_events.is_empty():
		var ev: SimulationEvent = _headline_event(info.last_events)
		if ev != null:
			detail = "core.ui.event." + String(ev.type)
	if detail.is_empty() and info.iteration_total > 0:
		detail = "core.ui.step.iteration"
		args = {"n": info.iteration, "total": info.iteration_total}
	elif detail.is_empty() and not info.call_stack.is_empty():
		detail = "core.ui.step.in_function"
	if _state == ExecutionController.State.PAUSED or _state == ExecutionController.State.STEPPING:
		control_bar.set_detail(detail, args)


# ------------------------------------------------------------------ 내부: 조립

func _build() -> void:
	if top_bar != null:
		return
	name = "CodingEditorScreen"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background = ColorRect.new()
	_background.name = "Background"
	_background.color = UiTokens.SKY_BOTTOM
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)
	board_frame = BoardFrame.new()
	add_child(board_frame)
	editor = _make_editor()
	editor.name = "BlockEditor"
	add_child(editor)
	top_bar = TopBar.new()
	add_child(top_bar)
	control_bar = ControlBar.new()
	add_child(control_bar)
	# 의도 신호
	top_bar.pause_pressed.connect(_on_pause)
	top_bar.mission_pressed.connect(_open_target.bind(&"mission_panel"))
	top_bar.guide_pressed.connect(_open_target.bind(&"learning_guide"))
	control_bar.run_pressed.connect(_on_run_intent)
	control_bar.step_pressed.connect(_on_step)
	control_bar.stop_pressed.connect(_on_stop_intent)
	control_bar.reset_pressed.connect(_on_reset)
	control_bar.speed_changed.connect(_on_speed)
	control_bar.hint_pressed.connect(_on_hint)
	control_bar.warnings_pressed.connect(_on_warnings)
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.hint_requested.connect(_on_hint)
	overlay.hint_more_requested.connect(_on_hint)
	overlay.try_step_requested.connect(_on_step)
	overlay.camera_top_toggled.connect(_on_camera_top)
	overlay.camera_rotate_requested.connect(_on_camera_rotate)
	overlay.set_projector(_project_cell)
	editor.run_requested.connect(_on_run_intent.bind(&"run"))
	editor.step_requested.connect(_on_step)
	editor.stop_requested.connect(_on_stop_intent.bind(&"stop"))
	editor.reset_requested.connect(_on_reset)
	editor.restart_requested.connect(_on_run_intent.bind(&"restart"))
	editor.instant_requested.connect(_on_instant)
	editor.program_changed.connect(_on_program_changed)
	top_bar.set_targets_available(false, false)


## 블록 편집기(P3-F): 씬이 있으면 씬, 없으면 스크립트 노드
func _make_editor() -> BlockEditor:
	if ResourceLoader.exists(BLOCK_EDITOR_SCENE):
		var packed: PackedScene = load(BLOCK_EDITOR_SCENE) as PackedScene
		var node: BlockEditor = packed.instantiate() as BlockEditor if packed != null else null
		if node != null:
			return node
	return BlockEditor.new()


func _load_stage() -> void:
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.reset_failure_streak()
	if _session == null or _session.stage == null:
		top_bar.set_stage("", "", [] as Array[Dictionary])
		_update_program_empty()
		return
	var st: StageDefinition = _session.stage
	var d: Dictionary = st.to_dict()
	var goals: Array[Dictionary] = []
	var goal_list: Variant = (st.goals as Dictionary).get("list", [])
	if goal_list is Array:
		for g: Variant in goal_list:
			if g is Dictionary:
				goals.append({"type": String((g as Dictionary).get("type", "")), "current": 0,
						"required": _goal_required(g as Dictionary, d)})
	top_bar.set_stage(st.title_key, st.briefing_key, goals)
	_hints.clear()
	var hs: Variant = d.get("hints", [])
	if hs is Array:
		for hint: Variant in hs:
			if hint is Dictionary:
				_hints.append(hint as Dictionary)
	_hints.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("level", 0)) < int(b.get("level", 0)))
	_hint_level = _session.get_hint_level()
	control_bar.set_hint_dots(_hint_level, _hints.size())
	overlay.set_hint_preview_key(String(_hints[0].get(HINT_KEY_FIELD, "")) if not _hints.is_empty() else "")
	var has_cloud: bool = false
	var ents: Variant = d.get("entities", [])
	if ents is Array:
		for e: Variant in ents:
			if e is Dictionary and String((e as Dictionary).get("type", "")) == "timed_platform":
				has_cloud = true
	var tick: int = 0
	if _session.get_world() != null:
		var snap: BoardSnapshot = _session.get_world().snapshot()
		if snap != null:
			tick = snap.tick
			if snap.actor.has("cell"):
				overlay.set_actor_cell(snap.actor["cell"] as Vector2i)
	overlay.set_rhythm(has_cloud, tick)
	var palette: PaletteSpec = _session.get_palette()
	var limits: ExecutionLimits = _session.get_limits()
	if palette != null and limits != null and _services != null:
		editor.bind(_session.get_program(), _services.blocks, palette, limits)
	_update_program_empty()


## 목표 칩의 "필요한 수"(DATA_MODEL §7.5): 개수 목표는 파라미터·보드 오브젝트 수, 나머지는 1
static func _goal_required(goal: Dictionary, stage: Dictionary) -> int:
	match String(goal.get("type", "")):
		"collect_count":
			return maxi(1, int(goal.get("count", 1)))
		"resource_at_least":
			return maxi(1, int(goal.get("amount", 1)))
		"collect_all", "activate_all":
			var want: String = String(goal.get("entity_type", ""))
			var n: int = 0
			var ents: Variant = stage.get("entities", [])
			if ents is Array:
				for e: Variant in ents:
					if e is Dictionary and String((e as Dictionary).get("type", "")) == want:
						n += 1
			return maxi(1, n)
	return 1


func _read_settings() -> void:
	if _services == null or _services.settings == null:
		return
	var s: SettingsData = _services.settings.get_settings()
	_reduce_motion = bool(s.get_value("accessibility", "reduce_motion"))
	control_bar.set_reduce_motion(_reduce_motion)
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.set_reduce_motion(_reduce_motion)
	overlay.set_camera_rotate_allowed(bool(s.get_value("gameplay", "allow_camera_rotate")))
	var speed: float = float(s.get_value("gameplay", "execution_speed"))
	control_bar.set_speed(speed)
	overlay.set_speed(control_bar.get_speed())


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" or section == &"gameplay":
		_read_settings()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	if not ui.screen_changed.is_connected(_on_ui_top_changed):
		ui.screen_changed.connect(_on_ui_top_changed)
	if not ui.theme_changed.is_connected(_on_theme_changed):
		ui.theme_changed.connect(_on_theme_changed)
	top_bar.set_targets_available(ui.has_screen(&"mission_panel"), ui.has_screen(&"learning_guide"))


func teardown() -> void:
	_unbind_controller()
	if _ui != null:
		if _ui.screen_changed.is_connected(_on_ui_top_changed):
			_ui.screen_changed.disconnect(_on_ui_top_changed)
		if _ui.theme_changed.is_connected(_on_theme_changed):
			_ui.theme_changed.disconnect(_on_theme_changed)
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)


## Esc(UI_UX_SPEC §2.3): 힌트 카드가 열려 있으면 닫고, 아니면 일시정지 메뉴
func handle_back() -> bool:
	var overlay: BoardOverlay = board_frame.get_overlay()
	if overlay.hint_card.visible:
		overlay.hide_hint()
		return true
	_on_pause()
	return true


func _unbind_controller() -> void:
	if _controller != null:
		for pair: Array in [[_controller.state_changed, _on_state_changed], [_controller.node_entered, _on_node_entered],
				[_controller.run_started, _on_run_started], [_controller.run_concluded, _on_run_concluded],
				[_controller.run_finished, _on_run_finished], [_controller.exploration_goals_reached, _on_exploration_goals]]:
			var sig: Signal = pair[0]
			if sig.is_connected(pair[1] as Callable):
				sig.disconnect(pair[1] as Callable)
	if _debugger != null:
		if _debugger.trace_appended.is_connected(_on_trace_appended):
			_debugger.trace_appended.disconnect(_on_trace_appended)
		if _debugger.step_info_changed.is_connected(show_step_info):
			_debugger.step_info_changed.disconnect(show_step_info)
	_controller = null
	_debugger = null


# ------------------------------------------------------------------ 내부: 의도 → 컨트롤러

## prepare(검증·보드 처음으로). 오류가 있으면 검증 표시(§6.7)하고 false
func _prepare() -> bool:
	if _controller == null or _session == null:
		return false
	var issues: Array[ValidationIssue] = _controller.prepare(_session.get_program(), _session.get_world(), _session.get_limits(),
			_session.get_palette(), _session.get_run_options())
	if ProgramValidator.has_errors(issues):
		_show_validation(issues)
		return false
	return true


func _on_run_intent(intent: StringName) -> void:
	if _controller == null:
		return
	if intent == &"continue":
		_controller.run()
		return
	if not _prepare():
		return
	if intent == &"restart":
		_controller.restart()
	else:
		_controller.run()


func _on_step() -> void:
	if _controller == null:
		return
	match _controller.get_state():
		ExecutionController.State.RUNNING, ExecutionController.State.PAUSED, ExecutionController.State.WAITING_PRESENTATION:
			_controller.step()
		_:
			if _prepare():
				_controller.step()


func _on_stop_intent(_intent: StringName) -> void:
	if _controller != null:
		_controller.stop()                   # ENDING이면 컨트롤러가 연출 건너뛰기(EC-END2 — §6.1 결과 연출 행)


func _on_reset() -> void:
	if _controller != null:
		_controller.reset()
	board_frame.get_overlay().clear()


func _on_instant(program: ProgramModel) -> void:
	if _controller == null or program == null:
		return
	var issues: Array[ValidationIssue] = _controller.instant_run(program)
	if ProgramValidator.has_errors(issues):
		_show_validation(issues)


func _on_speed(multiplier: float) -> void:
	if _controller != null:
		_controller.set_speed(multiplier)
	board_frame.get_overlay().set_speed(multiplier)
	if _services != null and _services.settings != null:
		_services.settings.set_value(&"gameplay", &"execution_speed", multiplier)


func _on_pause() -> void:
	if _services != null and _services.game != null:
		_services.game.set_overlay(GameState.Overlay.PAUSED, true)


func _open_target(screen_id: StringName) -> void:
	if _ui == null or not _ui.has_screen(screen_id):
		return
	_ui.open_modal(screen_id, {"session": _session})     # 실행 일시정지 중계는 PuzzleStage가 맡는다(P3-G — 두 곳에서 하지 않음)


## 💡 힌트(§6.10): 다음 단계 열기(세션이 단계를 기록 — hints_used_max_level). 더 없으면 지금 단계를 다시 보인다
func _on_hint() -> void:
	if _hints.is_empty():
		return
	var level: int = _hint_level
	if _session != null:
		var r: Result = _session.request_hint()
		if r.ok:
			level = _session.get_hint_level()
	if level <= 0:
		return
	_hint_level = level
	var hint: Dictionary = _hints[clampi(level, 1, _hints.size()) - 1]
	var cells: Array[Vector2i] = []
	var hc: Variant = hint.get("highlight_cells", [])
	if hc is Array:
		for c: Variant in hc:
			if c is Array and (c as Array).size() == 2:
				cells.append(Vector2i(int((c as Array)[0]), int((c as Array)[1])))
	board_frame.get_overlay().show_hint(level, _hints.size(), String(hint.get(HINT_KEY_FIELD, "")), cells)
	control_bar.set_hint_dots(level, _hints.size())
	control_bar.glow_hint(false)


## "⚠ 살펴볼 것 n"(§6.9): 묶은 경고를 보드 위 말풍선으로 차례로 다시 보인다(첫 경고부터)
func _on_warnings() -> void:
	if _warnings.is_empty():
		return
	board_frame.get_overlay().show_warning(_warnings[0])
	_warnings.push_back(_warnings.pop_front())


func _on_camera_top(on: bool) -> void:
	_top_view = on
	var stage: PuzzleStage = _puzzle_stage()
	if stage == null:
		return
	var cam: CameraController = stage.get_camera_rig()
	var preset: StringName = &"top_down" if on else _stage_preset()
	cam.frame_board(preset, stage.get_presenter().get_board_view().get_board_size())
	board_frame.request_redraw()


func _on_camera_rotate(quarter_turns: int) -> void:
	var stage: PuzzleStage = _puzzle_stage()
	if stage != null:
		stage.get_camera_rig().rotate_board(quarter_turns)
		board_frame.request_redraw()


func _stage_preset() -> StringName:
	if _session != null and _session.stage != null:
		var pres: Variant = _session.stage.to_dict().get("presentation", null)
		if pres is Dictionary and (pres as Dictionary).has("camera_preset"):
			return StringName(String((pres as Dictionary)["camera_preset"]))
	return CameraTuning.BOARD_DEFAULT_PRESET


func _on_program_changed() -> void:
	_update_program_empty()
	board_frame.get_overlay().fold_failure()         # 아이가 고치기 시작하면 실패 패널은 칩으로(§6.8)
	_refresh_bar()


func _update_program_empty() -> void:
	var empty: bool = true
	if _session != null and _session.get_program() != null and _services != null and _services.blocks != null:
		empty = _session.get_program().count_blocks(_services.blocks) == 0
	_program_empty = empty


# ------------------------------------------------------------------ 내부: 컨트롤러·디버거 신호 → 화면

func _on_state_changed(state: ExecutionController.State) -> void:
	if state == ExecutionController.State.STEPPING:
		_stepping_busy = true
	elif state == ExecutionController.State.RUNNING or state == ExecutionController.State.PAUSED:
		_stepping_busy = false
	_state = state
	if editor != null:
		editor.set_locked(_controller != null and _controller.is_editing_locked())
	_refresh_bar()


func _refresh_bar() -> void:
	var ui_state: ControlBar.UiState = ControlBar.ui_state_of(_state, _stepping_busy)
	control_bar.show_state(ui_state, _program_empty, _ending_success)
	control_bar.set_counter(_counter)
	var running: bool = [ExecutionController.State.RUNNING, ExecutionController.State.STEPPING,
			ExecutionController.State.WAITING_PRESENTATION, ExecutionController.State.ENDING].has(_state)
	board_frame.set_render_state(&"suspended" if not _is_top else (&"running" if running else &"editing"))


## 현재 실행 중인 블록 강조(§6.2): 지금 세대가 아니면 버린다(CE §9.1 — 세대 대조는 화면 루트)
func _on_node_entered(node_id: String, generation: int) -> void:
	if _controller == null or generation != _controller.get_generation():
		return
	editor.highlight(node_id)


func _on_run_started(_generation: int, _started_by: StringName) -> void:
	_counter = 0
	_warnings.clear()
	_ending_success = false
	control_bar.set_warning_count(0)
	board_frame.get_overlay().clear()


func _on_trace_appended(entry: TraceEntry) -> void:
	if entry == null:
		return
	if entry.kind == &"command":
		_counter += 1
		control_bar.set_counter(_counter)
		if entry.outcome == &"blocked" and _debugger != null:
			var info: StepInfo = _debugger.get_step_info()
			if info != null and info.last_warning != null:
				var e: FailureExplanation = _debugger.explain(info.last_warning)
				_warnings.append(e)
				board_frame.get_overlay().show_warning(e)
	if _debugger != null:
		board_frame.get_overlay().show_path(_debugger.get_path_cells())
		editor.show_run_counts(_debugger.get_block_run_counts())


## 결과 확정(ENDING 진입 — §6.1 결과 연출): 종료 실패면 실패 패널·고리, 성공이면 배너. 경고 수는 "살펴볼 것" 칩(§6.9)
func _on_run_concluded(report: RunReport) -> void:
	if report == null:
		return
	_ending_success = report.ended_by == &"goals_met" or (report.ended_by == &"finished" and report.failure == null)
	var overlay: BoardOverlay = board_frame.get_overlay()
	if report.exploration:
		return
	if report.failure != null and report.failure.terminal and _debugger != null:
		overlay.show_failure(_debugger.explain(report.failure))
		var offer: int = 2
		if _services != null and _services.settings != null:
			offer = int(_services.settings.get_settings().get_value("gameplay", "offer_hints_after_failures"))
		control_bar.glow_hint(not _hints.is_empty() and offer > 0 and overlay.get_failure_repeat() >= offer)
	elif _ending_success:
		overlay.show_banner("core.ui.success.header")
	_refresh_bar()


func _on_run_finished(report: RunReport) -> void:
	if report == null:
		return
	control_bar.set_warning_count(report.warnings.size() if not report.exploration else 0)


func _on_exploration_goals(generation: int) -> void:
	if _controller != null and generation == _controller.get_generation():
		board_frame.get_overlay().show_banner("core.ui.banner.explore")


## 검증 실패(§6.7): 실행 버튼 흔들림 + 상태 칩 "아직 준비가 덜 됐어"(core.validate.cheer) + 편집기의 첫 오류 말풍선(P3-F가 show_validation을 구현하면)
func _show_validation(issues: Array[ValidationIssue]) -> void:
	control_bar.shake_run()
	control_bar.show_status_key("core.validate.cheer")
	if editor.has_method(&"show_validation"):
		editor.call(&"show_validation", issues)


func _headline_event(events: Array[SimulationEvent]) -> SimulationEvent:
	# 아이에게 가장 뜻있는 일 하나(움직임·돌기보다 줍기·쓰기·막힘 — 뒤에서부터)
	var plain: Array[StringName] = [&"actor_moved", &"actor_turned", &"goal_progress", &"resource_changed"]
	for i: int in range(events.size() - 1, -1, -1):
		if not plain.has(events[i].type):
			return events[i]
	return events[events.size() - 1] if not events.is_empty() else null


# ------------------------------------------------------------------ 내부: UI 스택·테마·투영

func _on_ui_top_changed(_top_id: StringName) -> void:
	_is_top = _ui == null or _ui.get_top_screen() == self
	_update_shortcuts()
	_refresh_bar()


func _update_shortcuts() -> void:
	control_bar.set_shortcuts_active(_is_top and is_visible_in_tree())


func _on_theme_changed(_theme: Theme) -> void:
	if is_inside_tree():
		apply_layout.call_deferred()


func _puzzle_stage() -> PuzzleStage:
	var host: SubViewport = board_frame.get_board_viewport()
	for c: Node in host.get_children():
		if c is PuzzleStage:
			return c as PuzzleStage
	return null


## 칸 → BoardOverlay 로컬 좌표(보드 카메라 unproject → SubViewport 픽셀 → BoardFrame 비율 — ARCHITECTURE §7.2). 못 구하면 null
func _project_cell(cell: Vector2i) -> Variant:
	var stage: PuzzleStage = _puzzle_stage()
	if stage == null or not stage.is_inside_tree():
		return null
	var cam: Camera3D = stage.get_camera_rig().get_camera()
	var view: BoardView = stage.get_presenter().get_board_view()
	if cam == null or view == null or not cam.is_inside_tree():
		return null
	var world: Vector3 = view.to_global(view.cell_top(cell))
	if cam.is_position_behind(world):
		return null
	var px: Vector2 = cam.unproject_position(world)
	var vp: Vector2 = Vector2(board_frame.get_board_viewport().size)
	if vp.x <= 0.0 or vp.y <= 0.0:
		return null
	return px / vp * board_frame.get_overlay().size
