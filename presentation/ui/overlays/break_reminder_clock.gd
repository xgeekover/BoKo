class_name BreakReminderClock
extends Node
## 쉬어 가기 시계(UI_UX_SPEC 2.1절 "P6 새 화면 4" `break_reminder` 행 · SAFE-803 · OD-17 → BRIEF D-110) — P6-PC. 카드(`break_reminder.tscn`)를 **언제** 띄울지만 정한다.
## - 재는 시간 = 마지막 카드가 닫힌 뒤(없으면 시계가 붙은 뒤 — 실행 시작) **메인 메뉴 밖**(Flow ∉ {BOOT, MAIN_MENU}) ∧ **창이 앞** ∧ **일시정지 아님**
##   (Overlay PAUSED 아님) ∧ 카드가 떠 있지 않은 동안. 시각 = ClockPort.now_msec(단조 — 시험은 FakeClock). 플레이 시간 시계(PlayTimeClock, P6-PR)와 같은 뜻의 시간이다.
##   잴 때마다(매 프레임 · 흐름/덮개가 바뀔 때 · 창 알림) 앞 구간을 **그 구간이 시작될 때의 상태**로 판정해 더한다(바뀌는 순간 poll — 상태 신호에 잇는다).
## - 간격 = 설정 `parental.break_reminder_min`(0·20·30·45 — DATA_MODEL 12.4절) × 60 s. 0 = 끔(재지도 띄우지도 않음). 간격이 바뀌면 0부터 다시.
## - 간격에 닿으면(due) 띄울 수 있을 때 **곧바로 한 번**: 미룸 = ① 퍼즐 실행 중(실행·한 단계·빠른 실행 — 결과가 나오기 전 = ExecutionController.is_editing_locked:
##   RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED(한 단계 사이)·ENDING) ② 다른 모달이 떠 있음(UIManager 스택에 MODALS 화면 — 보상·대화·컷신·일시정지 등 ·
##   (P6-F1 BUG-0076) 스택 밖 겹창 — 새 블록 카드·코치 말풍선·허브가 직접 그린 대화·컷신: UIManager.is_overlay_open)
##   ③ 장면 전환 중 ④ 성공 결과 흐름(Flow RESULT — 보상 모달이 열리기 직전의 지연까지, 보상과 같은 차례로 본다) ⑤ 재는 조건이 아님(메인 메뉴·창 뒤·
##   일시정지 — 메뉴로 나간 뒤엔 다시 놀 때 띄운다). 미루는 동안 시간은 계속 쌓이지만 카드는 한 장뿐.
## - 카드를 여는 길(opener) = `func(minutes: int) -> Node`. 기본 = `ui.open_modal(&"break_reminder", {"minutes": m})` — 등록(I0 — PHASE6_NOTES_PC 변경 요청)
##   전에는 UIManager.has_screen이 false라 열지 않는다(경고 줄 없이 조용히). 시험은 opener를 넣어 카드 씬을 직접 띄운다.
##   열린 카드가 트리를 떠나면(「계속하기」·Esc) 0부터 다시 잰다. 열기에 실패하면(null) 그 회차를 건너뛰고 0부터(매 프레임 다시 시도하며 경고를 쌓지 않게).
## - 조립: 셸(App._attach_shell — P6-I0)이 한 줄 `BreakReminderClock.attach(ui, services)`(UIManager 아래 자식 — 일시정지 중에도 돈다, process ALWAYS).
##   "세는 때"는 플레이 시간 시계와 같은 함수(PlayTimeClock.counts)를 부른다 — 두 시계가 메뉴 · 일시정지 · 창 떠남을 같은 규칙으로 뺀다.
signal card_opened(minutes: int)
signal card_closed()

const ID: StringName = &"break_reminder"
const SETTINGS_SECTION: StringName = &"parental"
const SETTINGS_KEY: String = "break_reminder_min"
const MINUTE_MS: int = 60000

var _ui: UIManager = null
var _services: AppServices = null
var _opener: Callable = Callable()
var _elapsed_ms: int = 0
var _last_ms: int = -1
var _counting: bool = false
var _focused: bool = true
var _card: Node = null
var _opened: int = 0
var _interval_min: int = 0


## 셸 조립 한 줄: 시계를 만들어 ui 아래 붙인다(돌려준 노드 = 진단·시험)
static func attach(ui: UIManager, services: AppServices, opener: Callable = Callable()) -> BreakReminderClock:
	var c := BreakReminderClock.new()
	c.name = "BreakReminderClock"
	c.setup(ui, services, opener)
	ui.add_child(c)
	return c


func setup(ui: UIManager, services: AppServices, opener: Callable = Callable()) -> void:
	_ui = ui
	_services = services
	_opener = opener
	process_mode = Node.PROCESS_MODE_ALWAYS
	_interval_min = _read_interval()


func _ready() -> void:
	if _services == null:
		return
	if _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	if _services.game != null:
		_services.game.state_changed.connect(_on_flow_changed)
		_services.game.overlay_changed.connect(_on_overlay_changed)
	poll()


func _exit_tree() -> void:
	if _services == null:
		return
	if _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
	if _services.game != null:
		if _services.game.state_changed.is_connected(_on_flow_changed):
			_services.game.state_changed.disconnect(_on_flow_changed)
		if _services.game.overlay_changed.is_connected(_on_overlay_changed):
			_services.game.overlay_changed.disconnect(_on_overlay_changed)


func _process(_delta: float) -> void:
	poll()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		set_focused(false)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		set_focused(true)


## 창이 앞인가(App 창 알림 — 시험이 직접 부를 수도 있다). 바뀌기 전 구간을 먼저 더한다
func set_focused(value: bool) -> void:
	if value == _focused:
		return
	poll()
	_focused = value
	_counting = _is_counting_state()


## 지금까지 잰 시간을 더하고(앞 구간은 그때의 상태로) 간격에 닿았으면 띄울 수 있을 때 띄운다
func poll() -> void:
	if _services == null or _services.clock == null:
		return
	var now: int = _services.clock.now_msec()
	if _counting and _last_ms >= 0:
		_elapsed_ms += maxi(0, now - _last_ms)
	_last_ms = now
	_counting = _is_counting_state()
	if _card_showing() or _interval_min <= 0:
		return
	if _elapsed_ms >= _interval_min * MINUTE_MS and _can_show():
		_open_card()


## 카드를 여는 길을 바꾼다(`func(minutes: int) -> Node` — 빈 Callable = 기본 UIManager 경로). 시험·셸 조립용
func set_opener(opener: Callable) -> void:
	_opener = opener


## 쌓인 시간(ms — 시험·진단)
func elapsed_msec() -> int:
	return _elapsed_ms


## 지금 간격(분, 0 = 끔)
func interval_minutes() -> int:
	return _interval_min


## 이 시계가 연 카드 수(시험·진단)
func opened_count() -> int:
	return _opened


func is_card_showing() -> bool:
	return _card_showing()


## 지금 떠 있는 카드(없으면 null)
func get_card() -> Node:
	return _card if _card_showing() else null


## (0.6.0 — ADR-0031) 놀이 친구가 바뀜 — 새로 앉은 아이의 시간은 0부터(App이 ProfileService.switched에 잇는다)
func on_profile_switched(_profile: StringName) -> void:
	restart()


## 0부터 다시(간격 바뀜·카드 닫힘)
func restart() -> void:
	_elapsed_ms = 0
	_last_ms = _services.clock.now_msec() if _services != null and _services.clock != null else -1


## 세는 때 = 플레이 시간 시계와 같은 규칙 한 곳(PlayTimeClock.counts — P6-I0) ∧ 카드가 떠 있지 않음
func _is_counting_state() -> bool:
	if _card_showing() or _services == null or _services.game == null:
		return false
	return PlayTimeClock.counts(_services.game.get_state(), _services.game.has_overlay(GameState.Overlay.PAUSED), _focused)


func _can_show() -> bool:
	if not _is_counting_state() or _services.game.is_transitioning():
		return false
	if _services.game.get_state() == GameState.Flow.RESULT:
		return false   # 성공 결과 흐름 = 보상 모달 차례(열리기 전 지연 포함) — 모달과 같이 미룬다
	if _modal_open() or _puzzle_running():
		return false
	return true


## 다른 겹창이 떠 있나 — UIManager 스택의 모달(MODALS 화면) **또는 스택 밖 겹창**(P6-F1 BUG-0076: 퍼즐 화면 자식인 새 블록 카드·코치 말풍선 ·
## 허브가 직접 그린 대화·컷신 — 화면이 `has_blocking_overlay()`로 알린다, UIManager.is_overlay_open). 전에는 스택만 봐서 새 블록 카드 위에 카드가 떴다(R-β RB-02)
func _modal_open() -> bool:
	return _ui != null and _ui.is_overlay_open()


## 퍼즐 실행이 결과 전인가(실행·한 단계·빠른 실행 — 편집이 잠긴 상태 전부)
func _puzzle_running() -> bool:
	if _services.stage_manager == null:
		return false
	var session: StageSession = _services.stage_manager.get_session()
	if session == null or session.is_closed():
		return false
	var ctrl: ExecutionController = session.get_controller()
	return ctrl != null and ctrl.is_editing_locked()


func _card_showing() -> bool:
	return _card != null and is_instance_valid(_card)


func _open_card() -> void:
	var minutes: int = _interval_min
	var node: Node = null
	if _opener.is_valid():
		node = _opener.call(minutes) as Node
	elif _ui != null and _ui.has_screen(ID):
		node = _ui.open_modal(ID, {"minutes": minutes})
	if node == null:
		restart()   # 열 길이 없음 — 이 회차는 건너뛴다(매 프레임 다시 열지 않게)
		return
	_card = node
	_opened += 1
	_counting = false
	node.tree_exited.connect(_on_card_gone, CONNECT_ONE_SHOT)
	card_opened.emit(minutes)


func _on_card_gone() -> void:
	_card = null
	restart()
	_counting = _is_counting_state()
	card_closed.emit()


func _on_flow_changed(_previous: GameState.Flow, _current: GameState.Flow) -> void:
	poll()


func _on_overlay_changed(_overlay: GameState.Overlay, _active: bool) -> void:
	poll()


func _on_settings_changed(section: StringName) -> void:
	if section != SETTINGS_SECTION:
		return
	var m: int = _read_interval()
	if m == _interval_min:
		return
	poll()
	_interval_min = m
	restart()


func _read_interval() -> int:
	if _services == null or _services.settings == null:
		return 0
	return maxi(0, int(_services.settings.get_settings().get_value(String(SETTINGS_SECTION), SETTINGS_KEY)))
