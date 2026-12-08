extends Control
## 메인 메뉴 `main_menu`(WF-02 — **P1 최소: 시작·설정·끝내기** · **P4(P4-U 단계 3): 🗺 월드맵 · 이어하기 = 실제 허브/퍼즐**). 배경 3D는 ContentRoot의
## menu_backdrop(SceneManager가 붙인다).
## - 「✦ 시작하기」(저장 없음 → T4 finish_first_run) / 「▶ 이어하기」(저장 있음 → T3 continue_game). 열린 섬이 없으면(no_world) 안내 토스트.
## - 「⚙ 설정」 → T15 set_overlay(SETTINGS) → UIManager가 설정을 push. 「✕ 끝내기」 → 확인 대화 상자 → T16 request_quit.
## - 디버그 빌드만: 「시험 장소」 → T13 open_test_scene(P1 게이트 「기본 씬 전환」 — LK-T01) · 「탐험 시험」 → 같은 T13으로 시험 허브
##   (P2-D — 보코·NPC 리그·소품·효과음이 조립된 explore test_hub, 사용자 수동 점검 MAN-P2-02·03이 쓴다). 릴리스·벤치 빌드에는 없다.
## - (P4) 「🗺 월드맵」 = T5 open_world_map — 저장이 있고(WF-02 "저장이 없으면 숨김") **월드맵 목적지가 있을 때만**(SceneManager.has_destination
##   (WORLD_MAP) — 경로는 P4-G. 목적지 없음 = 숨김, D-061 규칙). 이어하기(T3 continue_game)는 GameManager가 last_location으로 허브·퍼즐·월드맵을 고른다.
## - 보호자 공간(P6 화면 — Queen D-074 Q-P4-4)은 그 화면이 생길 때 보인다(N-E11). 읽기 전용 저장이면 아래에 안내 줄(WF-02).
## - 버튼 = 아이콘 + 글(UI_UX_SPEC §1.5 — assets/ui/icons/ui).
## - 영어 슬로건은 미정(OD-20) — en에서 숨긴다(N-C16). 화면 코드는 흐름·저장을 직접 부르지 않는다(R-19) — GameManager 흐름 요청만.

const TEST_SCENE_PATH: String = "res://presentation/app/debug/test_scene.tscn"
const EXPLORE_TEST_HUB_PATH: String = "res://presentation/explore/test_hub/test_hub.tscn"
const MARGIN_REGULAR: int = 96
const MARGIN_COMPACT: int = 48
const MENU_BUTTON_W_COMPACT: int = 448
const ICON_DIR: String = "res://assets/ui/icons/ui/"

var _services: AppServices = null
var _ui: UIManager = null
var _slogan: Label = null
var _primary: Button = null
var _margin: MarginContainer = null
var _buttons: Array[Button] = []


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin = MarginContainer.new()
	_margin.name = "Margin"
	UiBuild.full_rect(_margin)
	_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_margin(MARGIN_REGULAR)
	add_child(_margin)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_XL)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_margin.add_child(row)
	# --- 왼쪽: 로고 묶음 + 아래 버전·알림
	var left: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	var logo_box := PanelContainer.new()
	logo_box.name = "Logo"
	logo_box.theme_type_variation = &"CardPanel"
	logo_box.size_flags_horizontal = Control.SIZE_FILL
	var logo_col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	logo_box.add_child(logo_col)
	var name_label: Label = UiBuild.wrap_label("core.brand.name", &"DisplayLabel")
	name_label.name = "BrandName"
	logo_col.add_child(name_label)
	var product: Label = UiBuild.wrap_label("core.brand.product_name", &"TitleLabel")
	product.name = "ProductName"
	logo_col.add_child(product)
	left.add_child(logo_box)
	var message: Label = UiBuild.wrap_label("core.brand.message", &"MessageLabel")
	message.name = "Message"
	left.add_child(message)
	_slogan = UiBuild.wrap_label("core.brand.slogan", &"MessageLabel")
	_slogan.name = "Slogan"
	left.add_child(_slogan)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(spacer)
	if services.save != null:
		var notice_key: String = save_state_notice_key(services.save.has_conflict(), services.save.is_save_unavailable(),
				services.save.is_read_only())
		if notice_key != "":
			var ro: Label = UiBuild.wrap_label(notice_key, &"CaptionLabel", 720.0)
			ro.name = "ReadOnlyNotice"
			left.add_child(ro)
	var version: LocText = UiBuild.loc_text("core.ui.menu.version", {"version": CoreInfo.CORE_VERSION})
	version.name = "Version"
	left.add_child(version)
	# --- 오른쪽: 메뉴 버튼(아래 정렬)
	var right: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	right.name = "Menu"
	right.alignment = BoxContainer.ALIGNMENT_END
	right.size_flags_vertical = Control.SIZE_FILL
	row.add_child(right)
	var has_save: bool = services.game.has_save()
	_primary = UiBuild.button("core.ui.menu.continue" if has_save else "core.ui.menu.start", &"PrimaryButton",
			Vector2(UiTokens.MENU_BUTTON_W, UiTokens.MENU_PRIMARY_H))
	_primary.name = "Continue" if has_save else "Start"
	_set_icon(_primary, "continue" if has_save else "play")
	_primary.pressed.connect(_on_primary)
	right.add_child(_primary)
	_buttons.append(_primary)
	var item_size := Vector2(UiTokens.MENU_BUTTON_W, UiTokens.MENU_BUTTON_H)
	if has_save and SceneManager.has_destination(Route.Kind.WORLD_MAP):
		var map_btn: Button = UiBuild.button("core.ui.menu.world_map", &"SecondaryButton", item_size)
		map_btn.name = "WorldMap"
		_set_icon(map_btn, "map")
		map_btn.pressed.connect(_on_world_map)
		right.add_child(map_btn)
		_buttons.append(map_btn)
	if services.platform != null and services.platform.is_debug_build():
		var test_btn: Button = UiBuild.button("core.ui.test_scene.title", &"SecondaryButton", item_size)
		test_btn.name = "TestScene"
		test_btn.pressed.connect(_on_test_scene)
		right.add_child(test_btn)
		_buttons.append(test_btn)
		var hub_btn: Button = UiBuild.button("core.ui.menu.explore_test", &"SecondaryButton", item_size)
		hub_btn.name = "ExploreTest"
		hub_btn.pressed.connect(_on_explore_test)
		right.add_child(hub_btn)
		_buttons.append(hub_btn)
	var settings: Button = UiBuild.button("core.ui.menu.settings", &"SecondaryButton", item_size)
	settings.name = "Settings"
	_set_icon(settings, "gear")
	settings.pressed.connect(_on_settings)
	right.add_child(settings)
	_buttons.append(settings)
	var quit: Button = UiBuild.button("core.ui.menu.quit", &"SecondaryButton", item_size)
	quit.name = "Quit"
	_set_icon(quit, "power")
	quit.pressed.connect(_on_quit)
	right.add_child(quit)
	_buttons.append(quit)


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_primary.grab_focus()   # 첫 포커스 = 이어하기/시작하기(WF-02)


## Esc = 끝내기 대화 상자(WF-02)
func handle_back() -> bool:
	_on_quit()
	return true


func _on_primary() -> void:
	var game: GameManager = _services.game
	var r: Result = game.continue_game() if game.has_save() else game.finish_first_run()
	if not r.ok and r.has_error_code(&"no_world"):
		_services.events.toast_requested.emit("core.ui.notice.no_world", {})


func _on_test_scene() -> void:
	_services.game.open_test_scene(TEST_SCENE_PATH)


func _on_explore_test() -> void:
	_services.game.open_test_scene(EXPLORE_TEST_HUB_PATH)


func _on_settings() -> void:
	_services.game.set_overlay(GameState.Overlay.SETTINGS, true)


## 🗺 월드맵(T5 — WF-02 `route_requested(WORLD_MAP)`)
func _on_world_map() -> void:
	_services.game.open_world_map()


static func _set_icon(b: Button, icon: String) -> void:
	var path: String = ICON_DIR + icon + ".svg"
	if ResourceLoader.exists(path):
		b.icon = load(path) as Texture2D


func _on_quit() -> void:
	if _ui == null:
		return
	var dialog: Control = _ui.open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	if dialog != null:
		dialog.connect(&"confirmed", _on_quit_confirmed)


func _on_quit_confirmed() -> void:
	_services.game.request_quit()




## Compact(1280×720 논리 등): 바깥 여백 48, 메뉴 묶음 폭 448·버튼 높이 80/64(WF-02 Compact). 왼쪽 글은 줄바꿈으로 줄어든다.
func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var regular: bool = mode == UIManager.LayoutMode.REGULAR
	_set_margin(MARGIN_REGULAR if regular else MARGIN_COMPACT)
	for b: Button in _buttons:
		var primary: bool = b == _primary
		var h: int = (UiTokens.MENU_PRIMARY_H if primary else UiTokens.MENU_BUTTON_H) if regular else (UiTokens.MENU_BUTTON_H if primary else UiTokens.TARGET_MIN)
		b.custom_minimum_size = Vector2(UiTokens.MENU_BUTTON_W if regular else MENU_BUTTON_W_COMPACT, h)


func _set_margin(m: int) -> void:
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, m)


## 메인 메뉴 저장 상태 안내 키 — 원인별(Phase 1 수정 F-20). 충돌(SM-8 — 진행은 충돌 사본에 보관) · 열 수 없음(C-2 — 이번 실행은
## 저장 안 함) · 새 버전 저장(M-5 읽기 전용). `is_read_only()`는 충돌에서도 참이므로 충돌을 먼저 본다. 해당 없음 = "".
static func save_state_notice_key(conflict: bool, unavailable: bool, read_only: bool) -> String:
	if conflict:
		return "core.parent.save_conflict"
	if unavailable:
		return "core.ui.notice.save_unavailable"
	if read_only:
		return "core.ui.notice.read_only"
	return ""

