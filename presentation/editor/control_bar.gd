class_name ControlBar
extends Control
## 퍼즐 하단 제어 바(UI_UX_SPEC §4.3·§4.4·§4.8·§6.1 상태 표·§6.5 속도 — P3-V). 버튼 = 실행(RunButton — 화면의 주 행동 하나, UX-R01)·
## 한 단계·멈춤·처음 자리로·속도·힌트(ControlBarButton — UX-A02 제어 바 간격 16 판정 대상) + 실행 상태 칩(누를 수 없음)과 그 옆 "살펴볼 것" 칩.
## 상태 표(§6.1)는 순수 함수 model_for(ui_state, …)가 정하고, 화면 루트가 ExecutionController.state_changed로 show_state()를 부른다 —
## 버튼은 누른 즉시 의도 신호만 낸다(연타 안전: 상태가 바뀔 때까지 막지 않고 그대로 넘긴다, 허용 안 된 전이는 컨트롤러가 무시 — §6.1).
## 배치(§4.3·§4.4): 버튼 칸은 정본 너비 이상, 글자가 85 %로도 안 들어가면 그만큼 넓히고(AutoFit — en·xx·큰 글자), 남는 너비는 상태 칩이 갖는다.
##   Compact 버튼 사이 간격은 정본 표의 12가 아니라 16(UX-R06 "퍼즐 하단 제어 바 ≥ 16" — 메모 N-V02). 상태 칩이 칩 최소 너비보다 좁아지면
##   is_layout_ok() = false(시험이 잡는다).
##   (P6-F1 BUG-0073 — UI_UX_SPEC §4.4 Compact · L-4 · Queen D-118 Q-D-2) 마지막 단계 = **줄임표**: 아이콘·여백을 다 줄여도 칩 최소 너비가 남지 않으면
##   (의사 로캘 xx · 큰 글자 — ko·en에서는 생기지 않음) 정본 칸보다 넓힌 몫을 그 비율대로 되돌려 바 전체가 화면 안에 — 단추 글은 85 %에서 줄임표(…)로
##   잘린다(아이콘은 그대로 · 글자 맞춤 실패라 is_layout_ok() = false로 보고). 칸은 정본 칸 아래로 줄이지 않는다(그래도 모자라면 64 px까지 같은 비율).
## 단축키(ADR-0026 · D-055 OD-17): 실행 F5 · 한 단계 F6 · 멈춤 F7 · 처음 자리로 F8 · 힌트 F1 = InputMap 액션 program_*(project.godot).
##   버튼의 Shortcut(InputEventAction)으로 건다 — 비활성 버튼은 단축키도 듣지 않고(상태 표 그대로), 툴팁에 키가 함께 보인다(§6.1).
##   화면이 맨 위가 아닐 때(모달·일시정지 메뉴)는 set_shortcuts_active(false)로 뗀다.

enum UiState { READY, RUNNING, STEP_MODE, STEP_BUSY, ENDING, STOPPED, FAILED, SUCCEEDED, EXPLORED, CLOSED }

signal run_pressed(intent: StringName)       # &"run" | &"continue" | &"restart"
signal step_pressed()
signal stop_pressed(intent: StringName)      # &"stop" | &"skip"(결과 연출 건너뛰기 — ENDING)
signal reset_pressed()
signal speed_changed(multiplier: float)
signal hint_pressed()
signal warnings_pressed()

## Regular / Compact 칸(§4.3·§4.4 — 논리 px — Compact 실행만 UX-R08로 넓힘). 0 = 실행, 1 = 한 단계, 2 = 멈춤, 3 = 처음 자리로, 4 = 속도, 5 = 힌트
const SPEC_WIDTHS: Dictionary = {
	"regular": [256, 192, 192, 272, 160, 208],
	"compact": [200, 136, 136, 168, 120, 148],      # 실행 176 → 200(UX-R08 주 행동 너비 ≥ 200 — 메모 N-V04)
}
const BUTTON_H: Dictionary = {"regular": 88, "compact": 64}
## 주 행동(실행) 높이: UX-R08 ≥ 80 — Compact도 80(바 88 안 위아래 4, 다른 버튼 64는 가운데 — N-V04)
const RUN_H: Dictionary = {"regular": 88, "compact": 80}
const ICON_PX: Dictionary = {"regular": 48, "compact": 40}       # UX-R07: 88 px 버튼 → 48, 64 px → 40
const MARGIN: Dictionary = {"regular": 16, "compact": 12}
const GAP: int = 16                                               # UX-R06 제어 바 ≥ 16(Regular·Compact 모두)
const CHIP_MIN: Dictionary = {"regular": 240, "compact": 160}
## 좁아질 때의 단계(relayout): icon 0 = 모드 기본(ICON_PX), margin 0 = 테마 그대로
const LADDER: Array[Dictionary] = [{"icon": 0, "margin": 0}, {"icon": 32, "margin": 6}, {"icon": 32, "margin": 6}, {"icon": 24, "margin": 6}]
const SPEEDS: Array[float] = [0.5, 1.0, 2.0]
const SPEED_KEYS: Array[String] = ["core.ui.speed.slow", "core.ui.speed.normal", "core.ui.speed.fast"]
const SPEED_ICONS: Array[String] = ["speed_slow", "speed_normal", "speed_fast"]
const RUN_LABELS: Dictionary = {&"run": "core.ui.run", &"continue": "core.ui.continue", &"restart": "core.ui.restart"}
const RUN_ICONS: Dictionary = {&"run": "run", &"continue": "continue", &"restart": "restart"}
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const ACTIONS: Dictionary = {&"Run": &"program_run", &"Step": &"program_step", &"Stop": &"program_stop", &"Reset": &"program_reset",
		&"Hint": &"program_hint"}

var run_button: Button = null
var step_button: Button = null
var stop_button: Button = null
var reset_button: Button = null
var speed_button: Button = null
var hint_button: Button = null
var warnings_button: Button = null
var status_chip: PanelContainer = null

var _mode: String = "regular"
var _status_icon: TextureRect = null
var _status_line1: LocText = null
var _status_line2: LocText = null
var _hint_dots: HintDots = null
var _ui_state: UiState = UiState.READY
var _model: Dictionary = {}
var _model_stale: bool = true           # (P3-J2 — K-Q3) 다음 show_state가 같은 상태여도 _apply_model을 해야 하나(처음 · show_status_key 뒤)
var _detail_args: Dictionary = {}        # 지금 둘째 줄 인수(같은 글이면 다시 배치하지 않음)
var _relayout_pending: bool = false      # _relayout_soon이 걸어 둔 미룬 배치가 있나
var _speed_index: int = 1
var _counter: int = 0
var _warnings: int = 0
var _layout_ok: bool = true
var _level: int = 0
var _squeezed: bool = false
var _reduce_motion: bool = false
var _shortcuts_active: bool = false
var _hint_glow: Tween = null
var _program_empty: bool = false
var _ending_success: bool = false


func _init() -> void:
	name = "ControlBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	run_button = _make_button(&"Run", "core.ui.run", "run", &"RunButton")
	run_button.pressed.connect(_on_run)
	step_button = _make_button(&"Step", "core.ui.step", "step", &"ControlBarButton")
	step_button.pressed.connect(step_pressed.emit)
	stop_button = _make_button(&"Stop", "core.ui.stop", "stop", &"ControlBarButton")
	stop_button.pressed.connect(_on_stop)
	reset_button = _make_button(&"Reset", "core.ui.reset", "reset", &"ControlBarButton")
	reset_button.pressed.connect(reset_pressed.emit)
	speed_button = _make_button(&"Speed", SPEED_KEYS[1], SPEED_ICONS[1], &"ControlBarButton")
	speed_button.pressed.connect(_on_speed)
	hint_button = _make_button(&"Hint", "core.ui.hint", "hint", &"ControlBarButton")
	hint_button.pressed.connect(hint_pressed.emit)
	_hint_dots = HintDots.new()
	_hint_dots.name = "HintDots"
	hint_button.add_child(_hint_dots)
	status_chip = PanelContainer.new()
	status_chip.name = "StatusChip"
	status_chip.theme_type_variation = &"ChipPanel"
	status_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiTokens.GAP_S)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_chip.add_child(row)
	_status_icon = TextureRect.new()
	_status_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_status_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_status_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_status_icon)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lines)
	_status_line1 = UiBuild.loc_text("core.ui.status.ready", {}, &"ChipLabel")
	_status_line1.name = "StatusText"
	_status_line1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_line1.clip_text = true          # 최소 크기가 글자로 늘지 않게 — 맞춤 판정은 AutoFit.fit_label
	lines.add_child(_status_line1)
	_status_line2 = UiBuild.loc_text("", {}, &"CaptionLabel")
	_status_line2.name = "StatusDetail"
	_status_line2.visible = false
	_status_line2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_line2.clip_text = true
	lines.add_child(_status_line2)
	add_child(status_chip)
	warnings_button = UiBuild.button("", &"ChipButton")
	warnings_button.name = "Warnings"
	warnings_button.icon = _icon("warn")
	warnings_button.visible = false
	warnings_button.pressed.connect(warnings_pressed.emit)
	add_child(warnings_button)
	_apply_model()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED:
		if what == NOTIFICATION_TRANSLATION_CHANGED and warnings_button != null:
			_set_button_args(warnings_button, {"n": _warnings})
		if is_inside_tree():
			relayout.call_deferred()


# ------------------------------------------------------------------ 상태 표(§6.1) — 순수 함수

## ExecutionController.State → 화면 상태(§6.1 "조건" 열). WAITING_PRESENTATION은 진행 모드(RUNNING/STEPPING)와 같게.
## stepping_busy = 한 단계가 진행 중(STEPPING 또는 한 단계의 WAITING) — 한 단계 버튼만 눌린 모양
static func ui_state_of(state: ExecutionController.State, stepping_busy: bool = false) -> UiState:
	match state:
		ExecutionController.State.IDLE:
			return UiState.READY
		ExecutionController.State.RUNNING:
			return UiState.RUNNING
		ExecutionController.State.STEPPING:
			return UiState.STEP_BUSY
		ExecutionController.State.WAITING_PRESENTATION:
			return UiState.STEP_BUSY if stepping_busy else UiState.RUNNING
		ExecutionController.State.PAUSED:
			return UiState.STEP_MODE
		ExecutionController.State.ENDING:
			return UiState.ENDING
		ExecutionController.State.SUCCEEDED:
			return UiState.SUCCEEDED
		ExecutionController.State.FAILED:
			return UiState.FAILED
		ExecutionController.State.STOPPED:
			return UiState.STOPPED
		ExecutionController.State.EXPLORED:
			return UiState.EXPLORED
	return UiState.CLOSED


## 상태 표 한 행. program_empty = 프로그램에 블록이 없음(실행·한 단계 비활성 — §6.7-6) · ending_success = ENDING이 성공인가(상태 칩 글)
static func model_for(ui_state: UiState, program_empty: bool = false, ending_success: bool = false) -> Dictionary:
	var m: Dictionary = {
		"run_intent": &"run", "run_enabled": true, "run_pressed_look": false,
		"step_enabled": true, "step_pressed_look": false,
		"stop_intent": &"stop", "stop_enabled": false,
		"reset_enabled": true, "hint_enabled": true, "edit_locked": false,
		"status_key": "core.ui.status.ready", "status_icon": "status_ready", "visible": true, "counter": false,
	}
	match ui_state:
		UiState.READY:
			m["reset_enabled"] = false                          # IDLE의 처음 자리로는 화면에서 비활성(§6.1 첫 줄 아래)
		UiState.RUNNING:
			m["run_enabled"] = false
			m["run_pressed_look"] = true
			m["stop_enabled"] = true
			m["edit_locked"] = true
			m["status_key"] = "core.ui.status.running"
			m["status_icon"] = "run"
			m["counter"] = true
		UiState.STEP_MODE, UiState.STEP_BUSY:
			m["run_intent"] = &"continue"
			m["stop_enabled"] = true
			m["edit_locked"] = true
			m["status_key"] = "core.ui.status.stepping"
			m["status_icon"] = "step"
			m["counter"] = true
			if ui_state == UiState.STEP_BUSY:
				m["step_enabled"] = false
				m["step_pressed_look"] = true
		UiState.ENDING:
			m["run_enabled"] = false
			m["step_enabled"] = false
			m["stop_intent"] = &"skip"
			m["stop_enabled"] = true
			m["edit_locked"] = true
			m["status_key"] = "core.ui.status.success" if ending_success else "core.ui.status.failed"
			m["status_icon"] = "banner_star" if ending_success else "status_oops"
		UiState.STOPPED, UiState.FAILED, UiState.SUCCEEDED:
			m["run_intent"] = &"restart"
			m["status_key"] = {UiState.STOPPED: "core.ui.status.stopped", UiState.FAILED: "core.ui.status.failed",
					UiState.SUCCEEDED: "core.ui.status.success"}[ui_state]
			m["status_icon"] = {UiState.STOPPED: "stop", UiState.FAILED: "status_oops", UiState.SUCCEEDED: "banner_star"}[ui_state]
		UiState.EXPLORED:
			m["status_key"] = "core.ui.status.exploring"
			m["status_icon"] = "status_explore"
		UiState.CLOSED:
			m["visible"] = false
	if program_empty and (ui_state == UiState.READY or ui_state == UiState.EXPLORED):
		m["run_enabled"] = false
		m["step_enabled"] = false
		m["status_key"] = "core.ui.status.need_blocks"
	return m


# ------------------------------------------------------------------ 공개 API

## (P3-J2 — K-Q3) 같은 상태·같은 인수면 버튼·글·배치를 다시 하지 않는다 — 실행 중에는 명령마다 RUNNING ↔ 표현 대기가 바뀌어 화면이 같은
## "실행 중" 상태로 거듭 부른다(전에는 부를 때마다 제어 바 전체 다시 배치 ≈ 0.6 ms, M4)
func show_state(ui_state: UiState, program_empty: bool = false, ending_success: bool = false) -> void:
	var same: bool = not _model_stale and ui_state == _ui_state and program_empty == _program_empty and ending_success == _ending_success
	_ui_state = ui_state
	_program_empty = program_empty
	_ending_success = ending_success
	if ui_state == UiState.READY or ui_state == UiState.RUNNING:
		set_detail("")
	if same:
		return
	_apply_model()


func get_ui_state() -> UiState:
	return _ui_state


## 지금 상태 표 행(시험·진단)
func get_model() -> Dictionary:
	return _model.duplicate()


## 상태 칩 "n번째"(= commands_executed — §6.3 명령 수)
func set_counter(n: int) -> void:
	_counter = maxi(0, n)
	var before: String = _status_line1.text
	_render_status()
	if _status_line1.text != before:
		_relayout_soon()                       # 글 폭이 바뀌었다 — 칩 글 맞춤을 다시(같은 상태 show_state가 배치를 건너뛰므로 — P3-J2)


## 다음 프레임 전에 한 번 다시 배치(여러 번 불러도 한 번 — 실행 중 명령마다 "n번째"가 바뀐다. tick 안에서 부르므로 미룬다)
func _relayout_soon() -> void:
	if _relayout_pending or not is_inside_tree():
		return
	_relayout_pending = true
	_relayout_now.call_deferred()


func _relayout_now() -> void:
	_relayout_pending = false
	if is_inside_tree():
		relayout()


## 상태 칩 "n번째"의 지금 n(시험·진단)
func get_counter() -> int:
	return _counter


## 상태 칩 첫 줄의 지금 키(시험·진단)
func get_status_key() -> String:
	return _status_line1.get_key()


## 상태 칩 둘째 줄(한 단계 정보 §6.4 "방금 일어난 일" · 다음 박자 예고 §6.15). 빈 키 = 숨김
func set_detail(key: String, args: Dictionary = {}) -> void:
	if key == _status_line2.get_key() and args == _detail_args and _status_line2.visible == (not key.is_empty()):
		return                                   # 같은 글 — 다시 배치하지 않음(P3-J2 — 반영 때마다 불린다)
	_detail_args = args.duplicate(true)
	_status_line2.set_key(key, args)
	_status_line2.visible = not key.is_empty()
	if is_inside_tree():
		relayout.call_deferred()


## 상태 칩 글을 잠깐 바꾼다(검증 실패 "아직 준비가 덜 됐어" — §6.1 검증 실패 행). 다음 show_state가 원래대로
func show_status_key(key: String, icon_name: String = "warn") -> void:
	_model_stale = true                          # 다음 show_state는 같은 상태여도 원래 글로 되돌린다
	_status_line1.set_key(key, {})
	_status_icon.texture = _icon(icon_name)


## 끝난 실행의 비종료 경고 수(§6.9 "⚠ 살펴볼 것 n" — 0이면 숨김)
func set_warning_count(n: int) -> void:
	_warnings = maxi(0, n)
	warnings_button.visible = _warnings > 0
	_set_button_args(warnings_button, {"n": _warnings})
	relayout()


func get_warning_count() -> int:
	return _warnings


## 속도(0.5~3.0 — 토글은 가장 가까운 프리셋으로 보인다, §6.5). 신호를 내지 않는다
func set_speed(multiplier: float) -> void:
	var best: int = 0
	for i: int in range(SPEEDS.size()):
		if absf(SPEEDS[i] - multiplier) < absf(SPEEDS[best] - multiplier):
			best = i
	_speed_index = best
	speed_button.text = SPEED_KEYS[best]
	speed_button.icon = _icon(SPEED_ICONS[best])
	if is_inside_tree():
		relayout()


func get_speed() -> float:
	return SPEEDS[_speed_index]


## 힌트 단계 점(●○○ — 본 단계 = 꽉 찬 점, 모양으로 구분). max 0 = 점 없음
func set_hint_dots(seen: int, max_level: int) -> void:
	_hint_dots.seen = seen
	_hint_dots.max_level = max_level
	_hint_dots.queue_redraw()


## 힌트 버튼 강조(같은 실패 2회 — §6.8): 맥박 + 밝게. 움직임 줄이기면 밝기만
func glow_hint(on: bool) -> void:
	if _hint_glow != null and _hint_glow.is_valid():
		_hint_glow.kill()
	_hint_glow = null
	hint_button.scale = Vector2.ONE
	hint_button.modulate = Color(1.15, 1.15, 1.0, 1.0) if on else Color.WHITE
	hint_button.set_meta(&"glow", on)
	if on:
		_hint_glow = UiMotion.pulse(hint_button, _reduce_motion)


## 실행 버튼 흔들림(검증 실패 — §6.7-1, 300 ms). 움직임 줄이기면 깜빡 2회
func shake_run() -> void:
	UiMotion.shake(run_button, _reduce_motion)


## 멈춤 버튼 1회 맥박(잠금 중 편집 시도 — §6.6)
func pulse_stop() -> void:
	var tw: Tween = UiMotion.pulse(stop_button, _reduce_motion, 1)
	if tw == null:
		UiMotion.blink(stop_button, 1)


func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on


## 단축키 켜기/끄기(화면이 맨 위일 때만 — 모달·일시정지 메뉴 아래에서는 끈다)
func set_shortcuts_active(active: bool) -> void:
	_shortcuts_active = active
	for b: Button in [run_button, step_button, stop_button, reset_button, hint_button]:
		var action: StringName = ACTIONS.get(b.name, &"")
		if active and action != &"" and InputMap.has_action(action):
			var ev := InputEventAction.new()
			ev.action = action
			ev.pressed = true
			var sc := Shortcut.new()
			sc.events = [ev]
			b.shortcut = sc
		else:
			b.shortcut = null


## 키보드 정지점 순서(화면 루트 Tab 사슬 — §5.11 · R-β B1): 실행 → 한 단계 → 멈춤 → 처음 자리로 → 속도 → 힌트 → 살펴볼 것
func focus_order() -> Array[Control]:
	return [run_button, step_button, stop_button, reset_button, speed_button, hint_button, warnings_button]


## 힌트 단추가 빛나는가(§6.8 같은 실패 n회 — 시험·진단)
func is_hint_glowing() -> bool:
	return bool(hint_button.get_meta(&"glow", false))


func are_shortcuts_active() -> bool:
	return _shortcuts_active


## 배치: 논리 너비 width, 모드 "regular" | "compact"
func apply_layout(mode: String, width: float) -> void:
	_mode = "compact" if mode == "compact" else "regular"
	size = Vector2(width, float(_bar_height()))
	relayout()


func get_bar_height() -> int:
	return _bar_height()


## 마지막 배치에서 상태 칩이 최소 너비를 지켰고 모든 버튼 글자가 맞았는가(UX-A03 — 시험)
func is_layout_ok() -> bool:
	return _layout_ok


## 마지막 배치가 쓴 좁아짐 단계(0 = 정본 — 시험·진단)
func get_compress_level() -> int:
	return _level


## (P6-F1 BUG-0073) 마지막 배치가 줄임표 단계(넓힌 칸을 되돌림)를 썼는가(시험·진단)
func is_squeezed() -> bool:
	return _squeezed


func relayout() -> void:
	var h: float = float(BUTTON_H[_mode])
	var m: float = float(MARGIN[_mode])
	var y: float = (float(_bar_height()) - h) * 0.5
	var buttons: Array[Button] = [run_button, step_button, stop_button, reset_button, speed_button, hint_button]
	# 좁아질 때의 단계(N-V02): 0 = 정본(아이콘 R 48 / C 40, 안쪽 여백 12, 칸 = 그 버튼이 보일 수 있는 가장 긴 글) → 1 = 아이콘 32·여백 6 →
	#   2 = 지금 글 기준 칸 → 3 = 아이콘 24. 상태 칩이 최소 너비를 지키는 첫 단계를 쓴다(글자는 늘 85 % 이상 — 줄이지 못하면 칩이 좁아져 is_layout_ok = false)
	var widths: Array[float] = []
	var warn_w: float = 0.0
	var chip_w: float = 0.0
	for level: int in range(LADDER.size()):
		_apply_level(level)
		widths = _widths(level >= 2)
		warn_w = 0.0
		if warnings_button.visible:
			warn_w = maxf(float(UiTokens.TARGET_MIN), ceilf(AutoFit.min_width(warnings_button)))
		var fixed: float = 0.0
		for w: float in widths:
			fixed += w
		var gaps: float = float(GAP) * 6.0 + (float(GAP) + warn_w if warn_w > 0.0 else 0.0)
		chip_w = size.x - 2.0 * m - fixed - gaps
		_level = level
		if chip_w >= _chip_need():
			break
	_layout_ok = chip_w >= _chip_need()
	_squeezed = chip_w < float(CHIP_MIN[_mode])
	if _squeezed:                                                  # (BUG-0073) 줄임표 단계 — 머리 주석
		widths = _squeeze(widths, float(CHIP_MIN[_mode]) - chip_w)
	chip_w = maxf(chip_w, float(CHIP_MIN[_mode]))
	var x: float = m
	for i: int in range(5):
		var bh: float = float(RUN_H[_mode]) if i == 0 else h
		_place(buttons[i], x, (float(_bar_height()) - bh) * 0.5, widths[i], bh)
		x += widths[i] + float(GAP)
	var chip_h: float = float(RUN_H[_mode])                      # 칩 = 실행 버튼 높이(한 단계 모드 두 줄 — §6.4)
	status_chip.position = Vector2(x, (float(_bar_height()) - chip_h) * 0.5)
	status_chip.size = Vector2(chip_w, chip_h)
	var icon_px: float = float(_icon_px())
	_status_icon.custom_minimum_size = Vector2(icon_px - 8.0, icon_px - 8.0)
	x += chip_w + float(GAP)
	if warn_w > 0.0:
		_place(warnings_button, x, y, warn_w, h)
		x += warn_w + float(GAP)
	_place(hint_button, x, y, widths[5], h)
	_hint_dots.position = Vector2(widths[5] - 10.0 - HintDots.width_for(_hint_dots.max_level), 4.0)   # 오른쪽 위 모서리(글 위 — 겹치지 않게)
	for b: Button in buttons:
		if not AutoFit.fit_button(b):
			_layout_ok = false
	if warnings_button.visible and not AutoFit.fit_button(warnings_button):
		_layout_ok = false
	var text_w: float = chip_w - _chip_chrome()
	var text_h: float = chip_h - 8.0                              # ChipPanel 위아래 안쪽 여백 4 + 4
	var ok1: bool = AutoFit.fit_label(_status_line1, text_w)
	var ok2: bool = not _status_line2.visible or AutoFit.fit_label(_status_line2, text_w)
	var both: float = AutoFit.label_height(_status_line1, 1) + (AutoFit.label_height(_status_line2, 1) if _status_line2.visible else 0.0)
	if not ok1 or not ok2 or both > text_h + 0.5:
		_layout_ok = false


# ------------------------------------------------------------------ 내부

func _bar_height() -> int:
	return 112 if _mode == "regular" else 88


## 상태 칩에서 글이 아닌 몫(안쪽 여백 16 + 16, 아이콘, 간격 8)
func _chip_chrome() -> float:
	return 2.0 * float(UiTokens.GAP_M) + float(_icon_px()) - 8.0 + float(UiTokens.GAP_S)


## 상태 칩이 지금 글(두 줄 중 긴 것)을 85 %로 넣는 데 필요한 너비 — 칩 최소 너비보다 작으면 그 최소
func _chip_need() -> float:
	var need: float = AutoFit.text_width(_status_line1, AutoFit.shown_text(_status_line1), AutoFit.min_size(AutoFit.base_size(_status_line1)))
	if _status_line2.visible:
		need = maxf(need, AutoFit.text_width(_status_line2, AutoFit.shown_text(_status_line2), AutoFit.min_size(AutoFit.base_size(_status_line2))))
	return maxf(float(CHIP_MIN[_mode]), ceilf(need) + _chip_chrome())


## 지금 단계의 아이콘 크기
func _icon_px() -> int:
	var lv: Dictionary = LADDER[_level]
	return int(ICON_PX[_mode]) if int(lv["icon"]) == 0 else int(lv["icon"])


## 단계 적용: 아이콘 최대 너비 + (1단계부터) 좌우 안쪽 여백을 줄인 스타일 덮어쓰기
func _apply_level(level: int) -> void:
	_level = level
	var lv: Dictionary = LADDER[level]
	var all: Array[Button] = [run_button, step_button, stop_button, reset_button, speed_button, hint_button, warnings_button]
	for b: Button in all:
		b.add_theme_constant_override("icon_max_width", _icon_px() - (8 if b == warnings_button else 0))
		for st: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
			if int(lv["margin"]) == 0:
				b.remove_theme_stylebox_override(st)
				continue
			b.remove_theme_stylebox_override(st)
			var box: StyleBox = b.get_theme_stylebox(st)
			if box == null:
				continue
			var tight: StyleBox = box.duplicate() as StyleBox
			tight.content_margin_left = float(lv["margin"])
			tight.content_margin_right = float(lv["margin"])
			b.add_theme_stylebox_override(st, tight)


## 버튼 칸 너비: 정본 칸 이상, 85 % 글자가 들어가는 너비 이상. current_only = 지금 글만(아니면 그 버튼의 모든 글 중 가장 긴 것)
func _widths(current_only: bool) -> Array[float]:
	var spec: Array = SPEC_WIDTHS[_mode]
	var buttons: Array[Button] = [run_button, step_button, stop_button, reset_button, speed_button, hint_button]
	var out: Array[float] = []
	for i: int in range(buttons.size()):
		var need: float = ceilf(AutoFit.min_width(buttons[i])) if current_only else _widest(buttons[i])
		out.append(maxf(float(spec[i]), need))
	return out


## (P6-F1 BUG-0073) 버튼 칸 합을 deficit만큼 줄인다: 정본 칸보다 넓힌 몫(칸 − 정본)에 비례해 되돌리고(정본 칸 아래로는 안 감), 그래도 모자라면
## 모든 칸을 같은 비율로(UiTokens.TARGET_MIN 아래로는 안 감). 내림 — 합이 늘 목표 이하
func _squeeze(widths: Array[float], deficit: float) -> Array[float]:
	var spec: Array = SPEC_WIDTHS[_mode]
	var extra: float = 0.0
	for i: int in range(widths.size()):
		extra += maxf(0.0, widths[i] - float(spec[i]))
	var take: float = minf(deficit, extra)
	var out: Array[float] = []
	var total: float = 0.0
	for i: int in range(widths.size()):
		var over: float = maxf(0.0, widths[i] - float(spec[i]))
		var w: float = floorf(widths[i] - (over * take / extra if extra > 0.0 else 0.0))
		out.append(w)
		total += w
	var left: float = deficit - take
	if left > 0.0 and total > 0.0:
		var k: float = maxf(0.0, (total - left) / total)
		for j: int in range(out.size()):
			out[j] = maxf(float(UiTokens.TARGET_MIN), floorf(out[j] * k))
	return out


func _place(b: Control, x: float, y: float, w: float, h: float) -> void:
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	if b.has_meta(UiMotion.META_HOME):
		b.set_meta(UiMotion.META_HOME, b.position)


## 그 버튼이 보일 수 있는 모든 글(실행 = 실행·계속·다시 실행, 멈춤 = 멈춤·건너뛰기, 속도 = 3단) 중 85 %로 넣는 데 가장 넓은 칸
func _widest(b: Button) -> float:
	var keys: Array[String] = []
	if b == run_button:
		keys.assign(RUN_LABELS.values())
	elif b == stop_button:
		keys = ["core.ui.stop", "core.ui.skip"]
	elif b == speed_button:
		keys = SPEED_KEYS.duplicate()
	else:
		return ceilf(AutoFit.min_width(b))
	var keep: String = b.text
	var w: float = 0.0
	for k: String in keys:
		b.text = k
		w = maxf(w, AutoFit.min_width(b))
	b.text = keep
	return ceilf(w)


func _make_button(node_name: StringName, key: String, icon_name: String, variation: StringName) -> Button:
	var b: Button = UiBuild.button(key, variation)
	b.name = node_name
	b.icon = _icon(icon_name)
	b.tooltip_text = key
	b.shortcut_in_tooltip = true
	b.shortcut_feedback = true
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.clip_text = true                       # 최소 크기가 글자로 늘지 않게(배치가 칸을 정한다 — 넘침은 AutoFit이 판정)
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # (BUG-0073) 줄임표 단계에서 잘린 글 끝 = …(맞는 글에는 아무 일 없음)
	add_child(b)
	return b


func _icon(icon_name: String) -> Texture2D:
	return load(ICON_DIR + icon_name + ".svg") as Texture2D


func _apply_model() -> void:
	_model_stale = false
	_model = model_for(_ui_state, _program_empty, _ending_success)
	visible = bool(_model["visible"])
	var intent: StringName = _model["run_intent"]
	run_button.text = RUN_LABELS[intent]
	run_button.tooltip_text = RUN_LABELS[intent]
	run_button.icon = _icon(RUN_ICONS[intent])
	run_button.disabled = not bool(_model["run_enabled"])
	run_button.set_pressed_no_signal(false)
	run_button.toggle_mode = bool(_model["run_pressed_look"])
	run_button.set_pressed_no_signal(bool(_model["run_pressed_look"]))
	if _program_empty and not bool(_model["run_enabled"]):
		run_button.tooltip_text = "core.ui.status.need_blocks"
	step_button.disabled = not bool(_model["step_enabled"])
	step_button.toggle_mode = bool(_model["step_pressed_look"])
	step_button.set_pressed_no_signal(bool(_model["step_pressed_look"]))
	var stop_intent: StringName = _model["stop_intent"]
	stop_button.text = "core.ui.skip" if stop_intent == &"skip" else "core.ui.stop"
	stop_button.tooltip_text = stop_button.text
	stop_button.icon = _icon("skip" if stop_intent == &"skip" else "stop")
	stop_button.disabled = not bool(_model["stop_enabled"])
	reset_button.disabled = not bool(_model["reset_enabled"])
	hint_button.disabled = not bool(_model["hint_enabled"])
	_render_status()
	if is_inside_tree():
		relayout()


func _render_status() -> void:
	if _model.is_empty():
		return
	var key: String = _model["status_key"]
	_status_line1.set_key(key, {"n": _counter} if bool(_model["counter"]) else {})
	_status_icon.texture = _icon(String(_model["status_icon"]))


## "살펴볼 것" 칩: ⚠ 아이콘 + 개수(좁은 Compact·en·xx에서도 칩이 들어가게 — 메모 N-V03), 전체 문장 "살펴볼 것 n"은 툴팁.
## 인수가 있는 글이라 자동 번역을 끄고 tr(key).format(args)(LocText와 같은 규칙 — §9.2-2)
func _set_button_args(b: Button, args: Dictionary) -> void:
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.text = str(int(args.get("n", 0)))
	b.tooltip_text = tr("core.ui.status.warnings").format(args)


func _on_run() -> void:
	run_pressed.emit(_model.get("run_intent", &"run"))


func _on_stop() -> void:
	stop_pressed.emit(_model.get("stop_intent", &"stop"))


func _on_speed() -> void:
	_speed_index = (_speed_index + 1) % SPEEDS.size()
	set_speed(SPEEDS[_speed_index])
	speed_changed.emit(SPEEDS[_speed_index])


## 힌트 버튼 안 단계 점 ●●○(본 단계 = 꽉 찬 원, 아직 = 빈 원 — 색이 아니라 모양으로 구분, REQ-UI-801)
class HintDots:
	extends Control
	const R: float = 4.5
	const STEP: float = 12.0
	var seen: int = 0
	var max_level: int = 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(STEP * 3.0, 2.0 * R + 2.0)

	static func width_for(n: int) -> float:
		return STEP * float(maxi(n, 0))

	func _draw() -> void:
		var ink: Color = BlockView.pal(self, &"ink")                # (P6-ED CR-AX-4) 색 묶음
		for i: int in range(max_level):
			var c := Vector2(R + 1.0 + STEP * float(i), R + 1.0)
			if i < seen:
				draw_circle(c, R, ink)
			else:
				draw_arc(c, R - 1.0, 0.0, TAU, 20, ink, 2.0, true)
