extends Control
## 일시정지 메뉴 `pause`(WF-10) — 계속하기 · **(퍼즐 — P3-G 단계 3) 「⟳ 다시 실행」「↺ 처음 자리로」 한 줄** · 설정 · 메인 메뉴.
## 그 밖 퍼즐·허브 전용 버튼(섬으로/월드맵·배움 노트·시작 지점으로)과 어른과 함께 상자는 P4(그 화면이 생길 때 — N-E11).
## OverlayRoot(ALWAYS)에 뜨므로 트리가 멈춰도 돈다.
## 퍼즐 두 버튼(Flow = PUZZLE·RESULT이고 열린 세션에 컨트롤러가 있을 때만 — WF-10 "(퍼즐)"): 키는 P3-V 카탈로그(puzzle.json)의
##   `core.ui.restart`·`core.ui.reset`(QD-8 — 한 뜻 한 키, Queen 지시: ui.json에 따로 두지 않는다).
##   · 다시 실행 = 메뉴를 닫고(트리 재개) session.prepare() → 검증 오류가 없으면 controller.restart()(CE §6.3·§6.9 메뉴 행, started_by = restart).
##     실행 중·멈춤·끝 어느 상태든 같다. 편집 원본이 비었으면 비활성. 검증 오류면 실행하지 않는다(문제는 세션 prepared 신호로 화면이 보인다)
##   · 처음 자리로 = controller.reset() 후 메뉴 닫기(블록 그대로, 실행 안 함)
##   메뉴는 실행 제어만 부른다(R-19 — 흐름·저장 쓰기 없음). 트리는 만지지 않는다(R-18).
## 열고 닫는 것은 UIManager가 GameManager.overlay_changed(PAUSED)를 보고 한다(GM-7). 이 메뉴는 트리를 만지지 않는다(R-18).
## 떠나는 순서(T14, QD-11): ① 자기 오버레이를 닫는다 → ② GameManager 흐름 요청(PUZZLE·RESULT면 close_stage는 GameManager가) →
##   ③ GameManager가 PAUSED를 지우고 Main이 트리를 푼다 → ④ route_requested.

const CARD_WIDTH: float = 720.0

var _services: AppServices = null
var _ui: UIManager = null
var _resume: Button = null
var _restart: Button = null
var _reset: Button = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	card.add_child(box)
	var title: Label = UiBuild.label("core.ui.pause.title", &"TitleLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_resume = UiBuild.button("core.ui.pause.resume", &"PrimaryButton", Vector2(UiTokens.PAUSE_BUTTON_W, UiTokens.PAUSE_PRIMARY_H))
	_resume.name = "Resume"
	_resume.pressed.connect(_on_resume)
	box.add_child(_resume)
	var row_size := Vector2(UiTokens.PAUSE_BUTTON_W, UiTokens.MENU_BUTTON_H)
	if _puzzle_controller() != null:
		box.add_child(_build_run_row())
	var settings: Button = UiBuild.button("core.ui.menu.settings", &"SecondaryButton", row_size)
	settings.name = "Settings"
	settings.pressed.connect(_on_settings)
	box.add_child(settings)
	var to_main: Button = UiBuild.button("core.ui.pause.to_main", &"SecondaryButton", row_size)
	to_main.name = "ToMain"
	to_main.pressed.connect(_on_to_main)
	box.add_child(to_main)
	add_child(UiBuild.centered(card))


## 「⟳ 다시 실행」「↺ 처음 자리로」 한 줄 — 각 (560 − 16) / 2 = 272 × 80, 간격 16(WF-10)
func _build_run_row() -> HBoxContainer:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "RunRow"
	var half := Vector2(float(UiTokens.PAUSE_BUTTON_W - UiTokens.GAP_M) * 0.5, UiTokens.MENU_BUTTON_H)
	_restart = UiBuild.button("core.ui.restart", &"SecondaryButton", half)
	_restart.name = "Restart"
	_restart.pressed.connect(_on_restart)
	var program: ProgramModel = _puzzle_session().get_program()
	_restart.disabled = program == null or program.node_count() == 0
	row.add_child(_restart)
	_reset = UiBuild.button("core.ui.reset", &"SecondaryButton", half)
	_reset.name = "Reset"
	_reset.pressed.connect(_on_reset)
	row.add_child(_reset)
	return row


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_resume.grab_focus()


## Esc = 계속하기(토글 — WF-10)
func handle_back() -> bool:
	_on_resume()
	return true


func _on_resume() -> void:
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)


## 다시 실행(WF-10): 메뉴를 닫고(트리 재개 — T14) → prepare → 오류 없으면 restart()
func _on_restart() -> void:
	var controller: ExecutionController = _puzzle_controller()
	var session: StageSession = _puzzle_session()
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)
	if controller == null or session == null:
		return
	var issues: Array[ValidationIssue] = session.prepare()
	if ProgramValidator.has_errors(issues):
		return
	controller.restart()


## 처음 자리로(WF-10): reset() 후 메뉴 닫기
func _on_reset() -> void:
	var controller: ExecutionController = _puzzle_controller()
	if controller != null:
		controller.reset()
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)


## 퍼즐(PUZZLE·RESULT)에서 열린 세션 — 그 밖 null
func _puzzle_session() -> StageSession:
	if _services == null or _services.game == null or _services.stage_manager == null:
		return null
	var flow: GameState.Flow = _services.game.get_state()
	if flow != GameState.Flow.PUZZLE and flow != GameState.Flow.RESULT:
		return null
	var session: StageSession = _services.stage_manager.get_session()
	return session if session != null and not session.is_closed() else null


func _puzzle_controller() -> ExecutionController:
	var session: StageSession = _puzzle_session()
	return session.get_controller() if session != null else null


func _on_settings() -> void:
	_services.game.set_overlay(GameState.Overlay.SETTINGS, true)


func _on_to_main() -> void:
	if _ui != null:
		_ui.close_modal(&"pause")   # T14 ①
	var game: GameManager = _services.game
	var r: Result
	match game.get_state():
		GameState.Flow.PUZZLE, GameState.Flow.RESULT:
			r = game.leave_stage(Route.Kind.MAIN_MENU)
		_:
			r = game.back_to_main_menu()
	# 거부되면(전환 중 등) 일시정지가 그대로이므로 메뉴를 다시 연다 — 닫힌 메뉴 뒤 멈춘 화면에 갇히지 않게
	if not r.ok and game.has_overlay(GameState.Overlay.PAUSED) and _ui != null:
		_ui.open_modal(&"pause", {})
