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
##   (P6-PC) 「👪 보호자 공간」(`core.ui.menu.parent`, 설정 아래 · 끝내기 위 — WF-02 순서) = `UIManager.push(&"parent_corner", {})`(UI_UX_SPEC §2.1
##   "P6 새 화면 4" — 2초 꾹 입구는 그 화면 안). 단추는 언제나 만들고, **UIManager에 그 화면이 등록돼 있을 때만** 보인다(bind_ui — 목적지 없음 = 숨김,
##   D-061 규칙. 등록 줄은 I0 몫 — PHASE6_NOTES_PC 변경 요청). 보호자 공간에서 진행을 지우고 돌아오면(화면이 다시 보일 때) 「이어하기」→「시작하기」·
##   🗺 숨김으로 고친다(_refresh_save_state).
## - (0.6.0 — ADR-0031) 오른쪽 위 「<별명> · 친구 바꾸기」: 저장이 하나라도 있으면 보인다 → 「누가 놀까?」(profile_select) push. 처음 켠 집에는 없다.
## - (0.6.0 — ADR-0033) 그 아래 「새 버전이 나왔어!」 카드(UpdateCard): 확인이 끝나 새 버전이 있을 때만 만든다 → 「새 버전」(update) push.
## - 버튼 = 아이콘 + 글(UI_UX_SPEC §1.5 — assets/ui/icons/ui).
## - 영어 슬로건은 미정(OD-20) — en에서 숨긴다(N-C16). 화면 코드는 흐름·저장을 직접 부르지 않는다(R-19) — GameManager 흐름 요청만.

const TEST_SCENE_PATH: String = "res://presentation/app/debug/test_scene.tscn"
const EXPLORE_TEST_HUB_PATH: String = "res://presentation/explore/test_hub/test_hub.tscn"
const MARGIN_REGULAR: int = 96
const MARGIN_COMPACT: int = 48
const MENU_BUTTON_W_COMPACT: int = 448
const LOGO_PX_REGULAR: int = 188           # (D-193) 로고 글자 크기
const LOGO_PX_COMPACT: int = 136
const LOGO_MAX_W_REGULAR: float = 900.0
const LOGO_MAX_W_COMPACT: float = 640.0
const HALO_PX: int = 8                     # 하늘 위 글의 흰 테 두께
## (P6-PC) 👪 단추가 여는 화면(UI_UX_SPEC §2.1 SCREENS — 등록은 I0)
const PARENT_SCREEN_ID: StringName = &"parent_corner"
const PROFILE_SCREEN_ID: StringName = &"profile_select"
const PROFILE_CHIP_MAX_W: float = 544.0
const UPDATE_SCREEN_ID: StringName = &"update"

var _services: AppServices = null
var _ui: UIManager = null
var _slogan: Label = null
var _logo: BrandLogo = null
var _ribbon: BrandRibbon = null
var _notice: Label = null          # 저장 상태 안내 줄(있을 때만 — 왼쪽 아래)
var _primary: Button = null
var _margin: MarginContainer = null
var _buttons: Array[Button] = []
var _parent: Button = null
var _profile: Button = null        # 「<별명> · 친구 바꾸기」
var _update: UpdateCard = null      # 「새 버전이 나왔어!」(있을 때만)
var _return_focus: Button = null   # 보호자 공간에서 돌아올 때 포커스를 돌려줄 단추
var _stage_box: Control = null     # (P8-G) 슬로건 아래 빈 칸 = 배경 섬 · 보코 자리
var _backdrop: MenuBackdrop = null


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
	# (D-193) 로고 = 덧그린 글자(BrandLogo — 글은 그대로 Label) + 제품 이름 리본. 흰 카드 없음
	var logo_col: VBoxContainer = UiBuild.vbox(-UiTokens.GAP_S)
	logo_col.name = "Logo"
	logo_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_col.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_logo = BrandLogo.new()
	_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo_col.add_child(_logo)
	_ribbon = BrandRibbon.new()
	_ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo_col.add_child(_ribbon)
	left.add_child(logo_col)
	var words: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S / 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(words)
	var message: Label = UiBuild.wrap_label("core.brand.message", &"MessageLabel")
	message.name = "Message"
	words.add_child(message)
	_slogan = UiBuild.wrap_label("core.brand.slogan", &"MessageLabel")
	_slogan.name = "Slogan"
	words.add_child(_slogan)
	for l: Label in [message, _slogan]:                          # 구름이 뒤로 지나가도 또렷하게 — 흰 테
		l.add_theme_constant_override(&"outline_size", HALO_PX)
		l.add_theme_color_override(&"font_outline_color", Color(UiTokens.PAPER, 0.75))
	_stage_box = Control.new()
	_stage_box.name = "Stage"
	_stage_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(_stage_box)
	for c: Control in [_stage_box, left, row]:
		c.item_rect_changed.connect(_place_stage)
	if services.save != null:
		var notice_key: String = save_state_notice_key(services.save.has_conflict(), services.save.is_save_unavailable(),
				services.save.is_read_only())
		if notice_key != "":
			var ro: Label = UiBuild.wrap_label(notice_key, &"CaptionLabel", 720.0)
			ro.name = "ReadOnlyNotice"
			_notice = ro
			left.add_child(ro)
	# 버전 = 오른쪽 아래 여백(부팅 화면과 같은 자리) — 섬 자리를 줄이지 않는다
	var version: LocText = UiBuild.loc_text("core.ui.menu.version", {"version": CoreInfo.CORE_VERSION})
	version.name = "Version"
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version.offset_right = -float(UiTokens.GAP_L)
	version.offset_bottom = -float(UiTokens.GAP_S)
	add_child(version)
	_profile = Button.new()
	_profile.name = "Profile"
	_profile.theme_type_variation = &"ChipButton"
	_profile.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED     # 별명은 번역하지 않는다(글은 _name_profile이 만든다)
	_profile.focus_mode = Control.FOCUS_ALL
	_profile.custom_minimum_size = Vector2(UiTokens.TARGET_MIN, UiTokens.TARGET_MIN)
	_profile.visible = false                                             # 화면이 등록돼 있고 저장이 있을 때만(bind_ui)
	_profile.pressed.connect(_on_profile)
	add_child(_profile)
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
	_parent = UiBuild.button("core.ui.menu.parent", &"SecondaryButton", item_size)
	_parent.name = "Parent"
	_set_icon(_parent, "face")
	_parent.visible = false   # 화면이 등록돼 있을 때만(bind_ui)
	_parent.pressed.connect(_on_parent)
	right.add_child(_parent)
	_buttons.append(_parent)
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
	if _parent != null:
		_parent.visible = ui.has_screen(PARENT_SCREEN_ID)
	_name_profile()
	if _services.updates != null:
		_services.updates.changed.connect(_refresh_update)
		_refresh_update()


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_primary.grab_focus()   # 첫 포커스 = 이어하기/시작하기(WF-02)
	visibility_changed.connect(_on_visibility_changed)
	_attach_backdrop.call_deferred()


## (P8-G — BUG-0104) 배경 3D(SceneManager가 이 화면 다음에 ContentRoot에 붙인다)를 찾아 섬 · 보코를 빈 칸(_stage_box)에 맞춘다. 없으면 그대로
func _attach_backdrop() -> void:
	if is_inside_tree():
		_backdrop = get_tree().get_first_node_in_group(MenuBackdrop.GROUP) as MenuBackdrop
		_place_stage()


func _place_stage() -> void:
	if _backdrop != null and is_instance_valid(_backdrop) and is_inside_tree():
		var free: Rect2 = _stage_box.get_global_rect()
		if _notice == null:
			free.size.y += maxf(0.0, size.y - float(UiTokens.GAP_S) - free.end.y)   # 아래 여백까지(안내 줄이 없으면 왼쪽 아래에는 글이 없다)
		_backdrop.set_stage_rect(free)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _profile != null:
		_name_profile()


## 오른쪽 위 단추의 글과 보이기 — 지금 친구의 별명(없으면 "친구 n")
func _name_profile() -> void:
	var p: ProfileService = _services.profiles if _services != null else null
	_profile.visible = p != null and _ui != null and _ui.has_screen(PROFILE_SCREEN_ID) and p.count() > 0
	if not _profile.visible:
		return
	var card: ProfileCard = p.card_of(p.current())
	var who: String = card.nickname if card.nickname != "" else tr("core.ui.profile.unnamed").format({"n": card.number()})
	_profile.text = tr("core.ui.menu.profile").format({"name": who})


## 새 버전 카드를 만들거나 치운다. 초점이 카드에 있었으면 주 단추로 돌려준다
func _refresh_update() -> void:
	var wanted: bool = _ui != null and _ui.has_screen(UPDATE_SCREEN_ID) and _services.updates.should_show_card()
	if wanted == (_update != null):
		return
	if not wanted:
		var owner_now: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
		var had: bool = owner_now != null and _update.is_ancestor_of(owner_now)
		_update.queue_free()
		_update = null
		if had:
			_primary.grab_focus()
		return
	_update = UpdateCard.create(_services)
	_update.update_pressed.connect(_on_update)
	add_child(_update)
	_place_update()


func _place_update() -> void:
	if _update == null:
		return
	_update.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_update.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_update.offset_right = _profile.offset_right
	_update.offset_top = _profile.offset_top + float(UiTokens.TARGET_MIN + UiTokens.GAP_S)


func _on_update() -> void:
	if _ui != null:
		_return_focus = _primary
		_ui.push(UPDATE_SCREEN_ID, {})


func _on_profile() -> void:
	if _ui != null:
		_return_focus = _profile
		_ui.push(PROFILE_SCREEN_ID, {})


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


## 👪 보호자 공간(WF-02 · UI_UX_SPEC §2.1 — push, args {})
func _on_parent() -> void:
	if _ui == null:
		return
	_return_focus = _parent
	_ui.push(PARENT_SCREEN_ID, {})


## 위에 덮인 화면(보호자 공간 등)이 닫혀 다시 보일 때 — 저장 상태가 바뀌었으면 단추를 고친다
func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		return
	_refresh_save_state()
	_name_profile()
	_place_stage()                                # 첫 실행 화면이 섬을 제 칸으로 옮겨 두었을 수 있다
	if _backdrop != null and is_instance_valid(_backdrop):
		_backdrop.get_boko().refresh_outfit()   # 보호자 공간에서 진행을 지웠으면 기본 모습으로
	var back_to: Button = _return_focus
	_return_focus = null
	if back_to != null and get_viewport() != null and get_viewport().gui_get_focus_owner() == null:
		(back_to if back_to.is_visible_in_tree() else _primary).grab_focus()   # 보호자 공간에서 돌아옴 — 키보드 사용자가 포커스를 잃지 않게


## 진행이 지워졌으면(저장 없음) 「이어하기」→「시작하기」, 🗺 월드맵 숨김(WF-02 "저장이 없으면 숨김"). 포커스가 숨은 단추에 있었으면 주 단추로
func _refresh_save_state() -> void:
	if _services == null or _services.game == null or _primary == null:
		return
	var has_save: bool = _services.game.has_save()
	if not has_save and _primary.name == "Continue":
		_primary.name = "Start"
		_primary.text = "core.ui.menu.start"
		_set_icon(_primary, "play")
	var map_btn: Button = find_child("WorldMap", true, false) as Button
	if map_btn != null:
		var had_focus: bool = map_btn.has_focus()
		map_btn.visible = has_save
		if had_focus and not has_save:
			_primary.grab_focus()


## 🗺 월드맵(T5 — WF-02 `route_requested(WORLD_MAP)`)
func _on_world_map() -> void:
	_services.game.open_world_map()


static func _set_icon(b: Button, icon: String) -> void:
	UiBuild.set_icon(b, icon, 48)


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
	_profile.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_profile.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_profile.offset_right = -float(MARGIN_REGULAR if regular else MARGIN_COMPACT)
	_profile.offset_top = float(UiTokens.GAP_XL if regular else UiTokens.GAP_M)
	_place_update()
	_margin.add_theme_constant_override(&"margin_top", MARGIN_REGULAR - UiTokens.GAP_XL if regular else UiTokens.GAP_M)
	_margin.add_theme_constant_override(&"margin_bottom", MARGIN_REGULAR if regular else MARGIN_COMPACT)
	_logo.letter_px = LOGO_PX_REGULAR if regular else LOGO_PX_COMPACT
	_logo.max_width = LOGO_MAX_W_REGULAR if regular else LOGO_MAX_W_COMPACT
	_ribbon.max_width = _logo.max_width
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

