extends GdUnitTestSuite
## 첫 실행 `first_run`(WF-01 §2 · OD-21) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**: 언어 카드 즉시 전환 · 별명 저장(ProgressionService
## .set_nickname — ≤ 12자) · 건너뛰기(기본 강조, 별명 없음) · 끝 = GameManager.finish_first_run(T4 → 첫 월드 허브) · 열린 섬이 없으면 안내 후 닫힘.
## **실물**: 실제 W1 모듈 + 제품 화면·UIManager·GameManager·ProgressionService·SettingsService·LocalizationManager(실제 Core 카탈로그).
## **대역**: TestServices 기본(test_menu_p4.gd Rig — FakePlatform 로케일 ko).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## 글이 아닌 것(칸 테두리 · 커서)의 하한 — 큰 글자 · 포커스 링과 같은 3:1
const MARK_MIN: float = UiCheck.CONTRAST_LARGE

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


## @test-id BUG-0115
## 별명 칸(아이가 처음 글을 쓰는 자리 — 게임의 하나뿐인 LineEdit)이 읽힌다: 실제 화면의 실제 테마에서 보통 · 고대비마다 칸 바탕(반투명이면 카드 색과 섞은 색) 위
## 글 · 자리 글 · 끈 글 · 고른 글의 대비 ≥ UX-R11(보통 4.5 · 고대비 7.0 — UI_UX_SPEC §1.2, UX-A05와 같은 상수). 별명 칸 글은 30 px이지만 굵지 않아 3:1 완화를
## 쓰지 않는다. 자리 글은 쓴 글과 다른 색(이미 쓴 것처럼 보이지 않게). 칸은 밝고 모서리가 둥글며, 테두리(카드와) · 커서(칸과) ≥ 3:1, 커서 ≥ 2 px, 글 30 px(WF-01).
## 포커스 링 숫자는 test_p6_f1_focus_rings.gd(BUG-0074)가 본다. 고치기 전 테마(엔진 기본 — 60 % 검정 칸 · 회색 글)에서 실패한다
func test_the_nickname_field_is_readable() -> void:
	var screen: FirstRunScreen = _open()
	var s: AppServices = _rig["services"]
	screen.press_next()
	var field: LineEdit = screen.get_field()
	var problems := PackedStringArray()
	var fills: Array[Color] = []
	for hc: bool in [false, true]:
		s.settings.set_value(&"accessibility", &"high_contrast", hc)
		for i: int in range(3):
			await get_tree().process_frame
		assert_bool(field.is_visible_in_tree()).is_true()
		var where: String = "high contrast" if hc else "normal"
		var need: float = UiCheck.CONTRAST_HIGH if hc else UiCheck.CONTRAST_TEXT
		var card: Color = UiCheck.backdrop_color(field, true) as Color
		var fill: Color = _over(_box_of(field, &"normal").bg_color, card)
		var off: Color = _over(_box_of(field, &"read_only").bg_color, card)
		var selected: Color = _over(field.get_theme_color(&"selection_color"), fill)
		fills.append(fill)
		for row: Array in [["text", &"font_color", fill, need], ["placeholder", &"font_placeholder_color", fill, need],
				["uneditable text", &"font_uneditable_color", off, need], ["selected text", &"font_selected_color", selected, need],
				["caret", &"caret_color", fill, MARK_MIN]]:
			var seen: Color = _over(field.get_theme_color(row[1] as StringName), row[2] as Color)
			var ratio: float = UiCheck.contrast_ratio(seen, row[2] as Color)
			print("BUG-0115 %s %s %.2f (%s on %s)" % [where, row[0], ratio, seen.to_html(false), (row[2] as Color).to_html(false)])
			if ratio < float(row[3]):
				problems.append("%s: %s contrast %.2f < %.1f (%s on %s)" % [where, row[0], ratio, float(row[3]), seen.to_html(false), (row[2] as Color).to_html(false)])
		var box: StyleBoxFlat = _box_of(field, &"normal")
		var edge: float = UiCheck.contrast_ratio(_over(box.border_color, card), card) if box.border_width_left > 0 else 1.0
		if edge < MARK_MIN:
			problems.append("%s: field edge against the card %.2f < %.1f" % [where, edge, MARK_MIN])
		if UiCheck.relative_luminance(fill) < 0.8:
			problems.append("%s: the field is dark (%s)" % [where, fill.to_html(false)])
		if box.corner_radius_top_left < UiTokens.RADIUS_S:
			problems.append("%s: corners are not rounded (%d px)" % [where, box.corner_radius_top_left])
		if field.get_theme_constant(&"caret_width") < 2:
			problems.append("%s: the caret is %d px wide" % [where, field.get_theme_constant(&"caret_width")])
		if field.get_theme_color(&"font_placeholder_color").is_equal_approx(field.get_theme_color(&"font_color")):
			problems.append("%s: the placeholder looks like typed text" % where)
		if field.get_theme_font_size(&"font_size") != 30:
			problems.append("%s: text is %d px, WF-01 says 30" % [where, field.get_theme_font_size(&"font_size")])
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	assert_int(fills.size()).is_equal(2)
	assert_bool(field.context_menu_enabled).is_false()   # 엔진 기본 메뉴(어두운 영어 창)를 띄우지 않는다
	assert_array(Array(problems)).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(problems)]).is_empty()


static func _box_of(field: LineEdit, state: StringName) -> StyleBoxFlat:
	return field.get_theme_stylebox(state) as StyleBoxFlat


## 반투명 색을 뒤 색 위에 얹은 보이는 색
static func _over(top: Color, under: Color) -> Color:
	return under.lerp(Color(top.r, top.g, top.b, 1.0), clampf(top.a, 0.0, 1.0))
