extends GdUnitTestSuite
## 첫 실행 `first_run`(WF-01 §2 · OD-21) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**: 언어 카드 즉시 전환 · 별명 저장(ProgressionService
## .set_nickname — ≤ 12자) · 건너뛰기(기본 강조, 별명 없음) · 끝 = GameManager.finish_first_run(T4 → 첫 월드 허브) · 열린 섬이 없으면 안내 후 닫힘.
## **실물**: 실제 W1 모듈 + 제품 화면·UIManager·GameManager·ProgressionService·SettingsService·LocalizationManager(실제 Core 카탈로그).
## **대역**: TestServices 기본(test_menu_p4.gd Rig — FakePlatform 로케일 ko).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")

var _rig: Dictionary = {}


func after_test() -> void:
	Rig.close_rig(_rig)
	_rig = {}


func _open(with: Array = ["w1"]) -> FirstRunScreen:
	_rig = Rig.open_rig(self, with)
	var s: AppServices = _rig["services"]
	Rig.to_main_menu(s)
	var ui: UIManager = _rig["ui"]
	ui.replace(&"main_menu", {})
	return ui.push(&"first_run", {}) as FirstRunScreen


func test_language_card_switches_immediately() -> void:
	var screen: FirstRunScreen = _open()
	var s: AppServices = _rig["services"]
	assert_int(screen.get_step()).is_equal(1)
	assert_str(s.localization.get_locale()).is_equal("ko")
	screen.press_locale("en")
	assert_str(s.localization.get_locale()).is_equal("en")
	assert_str(String(s.settings.get_settings().locale)).is_equal("en")       # 저장(settings.json)
	var en_card: Button = screen.find_child("Locale_en", true, false) as Button
	assert_str(String(en_card.theme_type_variation)).is_equal("SelectedButton")
	screen.press_locale("ko")


func test_nickname_is_saved_through_progression_then_first_world_opens() -> void:
	var screen: FirstRunScreen = _open()
	var s: AppServices = _rig["services"]
	screen.press_next()
	assert_int(screen.get_step()).is_equal(2)
	assert_int(screen.get_field().max_length).is_equal(SaveData.NICKNAME_MAX_LENGTH)   # ≤ 12자(D-011)
	screen.set_nickname_text("  별빛탐험가  ")
	screen.press_use()
	assert_str(s.save.get_data().nickname).is_equal("별빛탐험가")               # 앞뒤 공백 정리(set_nickname)
	var r: Route = s.game.get_pending_route()                                  # T4 → 첫 월드 허브
	assert_object(r).is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.world_id)).is_equal("adventure_island")


func test_skip_is_the_default_and_keeps_no_nickname() -> void:
	var screen: FirstRunScreen = _open()
	var s: AppServices = _rig["services"]
	screen.press_next()
	var skip: Button = screen.find_child("Skip", true, false) as Button
	assert_str(String(skip.theme_type_variation)).is_equal("PrimaryButton")    # 건너뛰기 = 주 행동(Q-14)
	screen.set_nickname_text("코코")
	screen.press_skip()
	assert_str(s.save.get_data().nickname).is_equal("")
	assert_int(s.game.get_pending_route().kind).is_equal(Route.Kind.HUB)


func test_empty_nickname_counts_as_skip_and_suggestion_fills_the_field() -> void:
	var screen: FirstRunScreen = _open()
	var s: AppServices = _rig["services"]
	screen.press_next()
	screen.press_suggestion(1)
	assert_str(screen.get_nickname_text()).is_equal(tr("core.ui.first_run.nick_suggest.2"))
	screen.set_nickname_text("   ")
	screen.press_use()
	assert_str(s.save.get_data().nickname).is_equal("")
	assert_int(s.game.get_pending_route().kind).is_equal(Route.Kind.HUB)


func test_back_returns_to_language_then_closes() -> void:
	var screen: FirstRunScreen = _open()
	var ui: UIManager = _rig["ui"]
	screen.press_next()
	assert_bool(ui.back()).is_true()
	assert_int(screen.get_step()).is_equal(1)
	assert_bool(ui.back()).is_true()                                           # ①에서는 닫힘 → 메인 메뉴
	assert_str(String(ui.top_screen_id())).is_equal("main_menu")


func test_no_world_shows_notice_and_closes() -> void:
	var screen: FirstRunScreen = _open([])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	screen.press_next()
	screen.press_skip()
	assert_object(s.game.get_pending_route()).is_null()
	assert_array(Array(ui.get_toast_keys())).contains(["core.ui.notice.no_world"])
	assert_str(String(ui.top_screen_id())).is_equal("main_menu")
