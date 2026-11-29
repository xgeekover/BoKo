extends Control
## 일시정지 메뉴 `pause`(WF-10) — **P1 최소**: 계속하기 · 설정 · 메인 메뉴. 퍼즐·허브 전용 버튼(다시 실행·처음 자리로·섬으로/월드맵·배움 노트)과
## 어른과 함께 상자는 P3·P4(그 화면이 생길 때 — N-E11). OverlayRoot(ALWAYS)에 뜨므로 트리가 멈춰도 돈다.
## 열고 닫는 것은 UIManager가 GameManager.overlay_changed(PAUSED)를 보고 한다(GM-7). 이 메뉴는 트리를 만지지 않는다(R-18).
## 떠나는 순서(T14, QD-11): ① 자기 오버레이를 닫는다 → ② GameManager 흐름 요청(PUZZLE·RESULT면 close_stage는 GameManager가) →
##   ③ GameManager가 PAUSED를 지우고 Main이 트리를 푼다 → ④ route_requested.

const CARD_WIDTH: float = 720.0

var _services: AppServices = null
var _ui: UIManager = null
var _resume: Button = null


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
	var settings: Button = UiBuild.button("core.ui.menu.settings", &"SecondaryButton", row_size)
	settings.name = "Settings"
	settings.pressed.connect(_on_settings)
	box.add_child(settings)
	var to_main: Button = UiBuild.button("core.ui.pause.to_main", &"SecondaryButton", row_size)
	to_main.name = "ToMain"
	to_main.pressed.connect(_on_to_main)
	box.add_child(to_main)
	add_child(UiBuild.centered(card))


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
