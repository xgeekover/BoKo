extends GdUnitTestSuite
## (P6-FL — Phase 6 단계 4 창 게이트 결함, Core 0.3.2 PATCH · 계획 ID 없음 — 결함 회귀) 창 시험 UX-A03(`tests/ui/test_puzzle_layout_windowed.gd`)이
## 찾은 두 결함의 **headless 배치 계산 몫** — 판정은 창 시험과 같은 몸통(`clip_problems`: 보이는 글 · 단추가 논리 화면 안 · 단추 겹침 0 · 글 넘침 0 ·
## 넘겨 볼 수 없는 곳에 다 가려진 누를 것 0). 배치는 그리기와 무관해 C6(headless)이 돌린다(test_puzzle_header_fit.gd와 같은 방법).
## ① BUG-0091 설정 쪽: 설명 글(_desc)이 최소 폭 800(카드 둘)으로 고정돼, 큰 글자 · 긴 번역으로 탭 줄이 넓어지면(xx · large — 탭 줄 336 px) 쪽이
##   그 폭으로 밀려 카드와 화면 오른쪽 밖으로 넘쳤다(정보 탭 1280×720: 483 + 800 > 1280 — 창 게이트 126줄 = 정보 접힘 63 + 펼침 63). 조합 = 창 시험과
##   같은 C-11(창 7 × UI 배율 3 × 언어 3 × 글자 크기 2) — 창 크기는 UIManager.window_size_override(배율 · 레이아웃 모드)와 화면 노드 크기(논리 화면 —
##   headless 창은 16:9 고정이라 16:10 · 21:9는 노드 크기로, test_puzzle_layout.gd run_matrix와 같음)로 만든다.
## ② BUG-0092 보상 카드: 몸통 높이 한도(_clamp_body)를 열 때 **한 번만** 재서, 큰 논리 화면에서 연 카드가 그 뒤 작아진 화면에서 단추 줄을 화면 아래로
##   밀었다. 창 시험에서는 보상 모달이 성공 배너 1.2 s(실제 시간 Timer) 뒤 열리는데 그때 퍼즐 성공 멈춤이 어느 조합을 재고 있었는지가 기계 빠르기에
##   따라 달라 "가끔"이었다(1920×1080@1.25 = 논리 1536×864에서 열리면 몸통 648 = 864 − 216 → 높이 720 · 768 논리 화면 54조합 × 단추 3 = 162줄).
##   이 시험은 그 조건을 일부러 만든다(큰 화면에서 열기 → 작은 화면으로).
## ③ BUG-0092 고침의 짝: 다시 재면 몸통 한도가 화면마다 달라져, 넘치는 몸통의 아래 끝이 🎬 다시 보기 단추를 가로질러 몇 px만 보이게 될 수 있다
##   (실제 W1 s01 보상 · Compact · xx를 1920×1080에서: 내용 929 · 한도 864 → 305×7 — 창 폴더 IT-LO-08이 찾음, 메모 6절 N-FL-05) → 그 줄 위에서 끊는다.
## **실물**: 셸(App.boot · UIManager 배율 · 테마 교체 · 글꼴 · Core 카탈로그 · 의사 로케일 xx) · 실제 W1 모듈 · SettingsScreen · RewardScreen(UIManager
##   open_modal — 실제 모달 자리) · ③은 screen_tour W1 흐름(실제 W1 + 견본 W2 모듈 · 실제 퍼즐 풀이 → GameManager 보상).
## **대역**: TestServices(ShellFixture 기본). ②의 보상 값은 시험이 만든 StageResult · RewardGrant(args — 화면이 GameManager에서 읽는 것과 같은 값 객체,
##   test_puzzle_overlays_fit.gd reward_full과 같은 꼴).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const S03: StringName = &"adventure_island.s03"
## 설정 상태(창 시험 화면 순회 = 소리 · 언어 · 정보 · 정보 라이선스 펼침) + _desc를 쓰는 다른 탭 둘(보기 편하게 · 보호자).
## 화면 · 게임 탭은 이 결함과 다른 원인(고정 폭 선택 단추 줄 — 줄바꿈 없음)으로 xx · 큰 글자에서 넘친다 — 고침 밖, PHASE6_NOTES_FL.md Q-FL-1
const SETTINGS_STATES: Array[String] = ["sound", "language", "accessibility", "parent", "info", "info_licenses"]
## 설정 Compact 탭 폭(settings_screen.gd TAB_SIZE_COMPACT.x) — 큰 글자 · xx에서 탭 줄이 이보다 넓어진 것이 결함 조건
const TAB_COMPACT_W: float = 240.0
## 보상을 여는 큰 논리 화면: [창, 수동 배율] — 1536×864(BUG-0092 실측 조건 · Compact) · 1920×1080(Regular)
const REWARD_OPEN: Array = [[Vector2i(1920, 1080), 1.25], [Vector2i(1920, 1080), 0.0]]
## 열린 뒤 바뀌는 창(headless 창 16:9 — 논리 1280×720 · 1366×768 · 1536×864 · 1920×1080이 실제 뷰포트가 된다)
const REWARD_THEN: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1920, 1080)]
## reward_screen.gd _body_room이 몸통 밖에 두는 높이(위아래 GAP_L × 4 + 단추 줄 88 + GAP_M + 옆면 6 + 2) — 1280×720 몸통 한도 = 720 − 208 = 512
const REWARD_OUTSIDE_BODY: float = 208.0

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()


func after_test() -> void:
	var ui: UIManager = _sh.ui()
	ui.window_size_override = Vector2i.ZERO
	_sh.services.settings.set_value(&"display", &"ui_scale_auto", true)
	_sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
	ui.apply_text_size("normal")
	ui.recompute_scale()
	_sh.services.localization.set_locale("ko")
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 조합 하나를 제품 길로: 창(UIManager.window_size_override → 배율 · 레이아웃 모드) · UI 배율 설정(0 = 자동) · 글자 크기 설정(테마 교체) · 언어
func _set_combo(win: Vector2i, manual: float, text_size: String, lang: String) -> void:
	var ui: UIManager = _sh.ui()
	var settings: SettingsService = _sh.services.settings
	ui.window_size_override = win
	settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
	if manual > 0.0:
		settings.set_value(&"display", &"ui_scale", manual)
	ui.recompute_scale()
	settings.set_value(&"accessibility", &"text_size", text_size)
	ui.apply_text_size(text_size)
	_sh.services.localization.set_locale(lang)


static func _tag(win: Vector2i, manual: float, lang: String, text_size: String) -> String:
	return "%dx%d@%s/%s/%s" % [win.x, win.y, "auto" if manual == 0.0 else str(manual), lang, text_size]


## @test-id BUG-0091
## 설정 쪽 글이 어느 창 · 배율 · 언어 · 글자 크기에서도 화면 안(UX-A03 판정 몸통) — 정보 탭(접힘 · 라이선스 전문 펼침) · 소리 · 언어 · 보기 편하게 · 보호자.
## 정보 탭은 쪽(InfoScroll)이 카드 안쪽(Pages) 폭을 넘지 않는다(글이 쪽 폭에서 줄바꿈). 조건이 실제로 섰다: xx · 큰 글자 1280×720에서 탭 줄이
## Compact 탭 폭(240)보다 넓고 제품 이름이 쪽 폭에서 줄바꿈한다.
## 변이(메모 PHASE6_NOTES_FL.md 3절): _desc에 최소 폭 800을 되돌리면 정보 접힘 · 펼침 줄로 실패(창 게이트와 같은 줄 — Product [P: (483, 163), S: (800, 47)] …)
func test_settings_pages_stay_on_screen_with_large_text() -> void:
	var ui: UIManager = _sh.ui()
	var screen: Control = ui.push(&"settings", {})
	assert_object(screen).override_failure_message("settings did not open").is_not_null()
	await _sh.frames(3)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var tabs: Control = screen.find_child("Tabs", true, false) as Control
	var pages: Control = screen.find_child("Pages", true, false) as Control
	var info_page: Control = screen.find_child("Page_info", true, false) as Control
	var product: Label = screen.find_child("Product", true, false) as Label
	var problems: Array = []
	var judged: int = 0
	var stress_seen: bool = false
	for win: Vector2i in Layout.WINDOWS:
		for manual: float in Layout.UI_SCALES:
			for text_size: String in Layout.TEXT_SIZES:
				for lang: String in Layout.LANGS:
					_set_combo(win, manual, text_size, lang)
					var logical: Vector2 = Layout.logical_size(win, manual)
					screen.position = Vector2.ZERO
					screen.size = logical
					for st: String in SETTINGS_STATES:
						screen.call(&"select_tab", StringName("info" if st == "info_licenses" else st))
						screen.call(&"set_licenses_shown", st == "info_licenses")
						await _sh.frames(2)
						var where: String = "%s/settings:%s" % [_tag(win, manual, lang, text_size), st]
						problems.append_array(Array(Windowed.clip_problems(screen, Rect2(Vector2.ZERO, logical), where)))
						if st.begins_with("info") and info_page.get_global_rect().end.x > pages.get_global_rect().end.x + Windowed.EPS:
							problems.append("%s: info page %s is wider than the card area %s" % [where, info_page.get_global_rect(), pages.get_global_rect()])
						if st == "info" and win == Vector2i(1280, 720) and manual == 0.0 and lang == "xx" and text_size == "large":
							stress_seen = tabs.size.x > TAB_COMPACT_W and product.get_line_count() > 1
						judged += 1
	ui.pop()
	await _sh.frames(2)
	assert_int(judged).is_equal(Layout.WINDOWS.size() * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size() * SETTINGS_STATES.size())
	assert_bool(stress_seen).override_failure_message("xx · large 1280×720 did not widen the tab column / wrap the product name — the test lost its case").is_true()
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()


## 보상 값이 많은 꼴(레벨 업 배너 · 코인 · XP + 끈기 · 새로 열림 셋 · 격려 · 도전 줄 — test_puzzle_overlays_fit.gd reward_full과 같은 꼴)
func _big_reward_args() -> Dictionary:
	var g := RewardGrant.empty()
	g.coins = 135
	g.xp = 250
	g.xp_breakdown[&"persistence"] = 5
	g.unlocked[&"stages"] = ["adventure_island.s04", "adventure_island.s05"]
	g.unlocked[&"missions"] = ["adventure_island.m02"]
	g.level_before = 2
	g.level_after = 3
	var r := StageResult.new()
	r.stage_id = S03
	r.success = true
	r.stars = 2
	r.blocks_used = 8
	r.commands_executed = 9
	r.attempt_index = 3
	return {"stage_id": S03, "result": r, "grant": g}


## 단추 줄(Buttons)이 보이고 논리 화면 안인가 — 문제 줄(빈 = 통과)
static func _buttons_outside(reward: Control, view: Rect2, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var row: Control = reward.find_child("Buttons", true, false) as Control
	if row == null or not row.is_visible_in_tree():
		out.append("%s: no visible buttons row" % where)
	elif not view.grow(Windowed.EPS).encloses(row.get_global_rect()):
		out.append("%s: buttons row %s outside the screen %s" % [where, row.get_global_rect(), view])
	return out


## @test-id BUG-0092
## 보상 카드를 큰 논리 화면(1536×864 · 1920×1080)에서 연 뒤 화면이 작아지거나(1280×720 · 1366×768) 언어 · 글자 크기가 바뀌어도 단추 줄(다시 하기 ·
## 섬으로 · 다음)은 늘 화면 안이고 UX-A03 판정 몸통 문제 0 — 몸통만 세로로 넘긴다. 조건이 실제로 섰다: 연 순간 몸통 높이가 1280×720의 몸통 한도
## (720 − 208 = 512)보다 컸던 열기가 있다(고치기 전에는 그 높이가 그대로 남아 단추 줄이 화면 밖 — 창 게이트 결함 줄 Retry [P: (216, 688), S: (240, 88)]).
## 변이(메모 3절): 다시 재기를 끊으면(열 때 한 번만) 1280×720 · 1366×768 줄로 실패한다.
func test_reward_buttons_stay_on_screen_after_the_screen_shrinks() -> void:
	var ui: UIManager = _sh.ui()
	var problems: Array = []
	var tall_opens: int = 0
	var judged: int = 0
	for open: Array in REWARD_OPEN:
		var open_win: Vector2i = open[0]
		var open_scale: float = float(open[1])
		for open_size: String in Layout.TEXT_SIZES:
			for open_lang: String in Layout.LANGS:
				_set_combo(open_win, open_scale, open_size, open_lang)
				await _sh.frames(2)
				var reward := ui.open_modal(&"reward", _big_reward_args()) as RewardScreen
				assert_object(reward).override_failure_message("reward did not open").is_not_null()
				reward.finish_animation()
				await _sh.frames(3)
				var opened: String = "open %s" % _tag(open_win, open_scale, open_lang, open_size)
				var body: Control = reward.find_child("Body", true, false) as Control
				if body.size.y > 720.0 - REWARD_OUTSIDE_BODY + Windowed.EPS:
					tall_opens += 1
				problems.append_array(Array(_buttons_outside(reward, reward.get_viewport_rect(), opened)))
				for win: Vector2i in REWARD_THEN:
					for manual: float in Layout.UI_SCALES:
						for text_size: String in Layout.TEXT_SIZES:
							for lang: String in Layout.LANGS:
								_set_combo(win, manual, text_size, lang)
								await _sh.frames(2)
								var view: Rect2 = reward.get_viewport_rect()
								var where: String = "%s → %s (%dx%d)/reward" % [opened, _tag(win, manual, lang, text_size), int(view.size.x), int(view.size.y)]
								problems.append_array(Array(_buttons_outside(reward, view, where)))
								problems.append_array(Array(Windowed.clip_problems(reward, view, where)))
								judged += 1
				ui.close_modal(&"reward")
				await _sh.frames(2)
	assert_int(judged).is_equal(REWARD_OPEN.size() * Layout.TEXT_SIZES.size() * Layout.LANGS.size()
			* REWARD_THEN.size() * Layout.UI_SCALES.size() * Layout.TEXT_SIZES.size() * Layout.LANGS.size())
	assert_int(tall_opens).override_failure_message("no opening made the body taller than the 1280×720 limit — the test lost its case").is_greater(0)
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()


## (BUG-0092 짝 — 태그 없음: 계획 ID · 결함 ID는 함수 하나에만(R2 중복 금지), BUG-0092 태그는 위 시험. BUG-0073 짝 시험과 같은 꼴)
## 실제 W1 첫 스테이지 보상(🎬 다시 보기 줄 포함 — 아래에 퍼즐 화면, screen_tour W1 흐름)을 Compact 1280×720 · xx에서 연 뒤(창 시험 IT-LO-08
## `test_pseudo_locale_xx_no_overflow`에서 보상이 열리는 순간과 같음) 창 · 배율 · 언어 · 글자 크기를 바꿔도 단추 줄이 화면 안 · UX-A03 판정 몸통 0 ·
## 누를 것의 보이는 크기 ≥ 64(IT-LO-08과 같은 `UiCheck.min_size_problems` — 보이는 사각형). 다시 잰 몸통 한도가 🎬 줄을 가로지르면 그 줄 위에서 끊는다
## (reward_screen.gd _cut_above_pressable).
## (그림 다듬기 D-193) 🎬 줄은 이제 몸통 맨 아래가 아니라 별 바로 아래(블록 · 걸음 비교 옆)다: ko · en은 모든 조합에서 🎬 단추가 넘기지 않고 다 보이고, 한도가 그 줄에
## 닿는 것은 xx · 큰 글자뿐이었다. (D-193 검토) 카드가 많으면 먼저 촘촘한 배치가 되어 그 조합도 이제 닿지 않는다 → 끊는 규칙은 **모든 조합에서 직접** 잰다: 한도를 🎬 줄
## 한가운데로 주면 그 줄 바로 위에서 끊는다(우연히 닿는 조합을 기다리지 않는다).
func test_reward_replay_row_is_not_cut_to_a_sliver() -> void:
	await _sh.close()
	_sh = await ScreenTour.open_shell(self)
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	_set_combo(Vector2i(1280, 720), 0.0, "normal", "xx")
	await _sh.frames(2)
	var problems: Array = []
	var judged: Array[int] = [0]
	var hidden: PackedStringArray = PackedStringArray()
	var crossed: PackedStringArray = PackedStringArray()
	var forced: Array[int] = [0]
	var tour := ScreenTour.new()
	var at_stop := func(stop: Dictionary) -> void:
		if String(stop["id"]) != "reward":
			return
		var reward := ScreenTour.root_of(stop) as RewardScreen
		var replay: Control = reward.find_child("ReplayRow", true, false) as Control if reward != null else null
		if replay == null:
			problems.append("reward:w1_s01: no reward screen with the replay row")
			return
		for win: Vector2i in REWARD_THEN:
			for manual: float in Layout.UI_SCALES:
				for text_size: String in Layout.TEXT_SIZES:
					for lang: String in Layout.LANGS:
						_set_combo(win, manual, text_size, lang)
						await _sh.frames(3)
						var view: Rect2 = reward.get_viewport_rect()
						var where: String = "open 1280x720@auto/xx/normal → %s (%dx%d)/reward:w1_s01" % [_tag(win, manual, lang, text_size), int(view.size.x), int(view.size.y)]
						problems.append_array(Array(_buttons_outside(reward, view, where)))
						problems.append_array(Array(Windowed.clip_problems(reward, view, where)))
						problems.append_array(Array(UiCheck.min_size_problems(UiCheck.hit_controls(reward), reward, where, {})))
						var body: Control = reward.find_child("Body", true, false) as Control
						if lang != "xx" and not body.get_global_rect().grow(0.5).encloses(reward.get_replay_button().get_global_rect()):
							hidden.append(where)
						var content: Control = body.find_child("Content", false, false) as Control
						var how: Control = content.find_child("How", false, false) as Control
						var cut: float = reward._cut_above_pressable(content, how.position.y + how.size.y * 0.5)
						if absf(cut - how.position.y) > 2.0:
							problems.append("%s: a limit through the replay row cuts at %.1f, the row starts at %.1f" % [where, cut, how.position.y])
						forced[0] += 1
						var limit: float = view.size.y - REWARD_OUTSIDE_BODY
						var top: float = replay.get_global_rect().position.y - content.get_global_rect().position.y
						if content.get_combined_minimum_size().y > limit and top < limit and top + replay.size.y > limit:
							crossed.append(where)
						judged[0] += 1
	await tour.walk(_sh, at_stop, ["w1"] as Array[String])
	assert_array(Array(tour.open_failures)).override_failure_message("W1 states that did not open: %s" % str(tour.open_failures)).is_empty()
	assert_int(judged[0]).is_equal(REWARD_THEN.size() * Layout.UI_SCALES.size() * Layout.TEXT_SIZES.size() * Layout.LANGS.size())
	assert_array(Array(hidden)).override_failure_message("the replay button is not in the part that shows without scrolling:\n%s" % "\n".join(hidden)).is_empty()
	assert_int(forced[0]).is_equal(judged[0])
	print("REWARD_REPLAY crossed: %s" % ", ".join(crossed))
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()
