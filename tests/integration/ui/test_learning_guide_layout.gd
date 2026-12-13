extends GdUnitTestSuite
## (P6-LG — 화면 기능 시험, 계획 ID 없음) 배움 노트가 **화면 안에 들어가고 쓸 수 있다**: 탭 5개 × UI 배율 자동(Regular)·1.5(Compact 1280×720) ×
## 글자 크기 보통·크게 × 고대비 끔·켬 × ko·en·xx(의사 로케일 — en × 1.4 + 【】) = 120 조합(창 = UIManager.window_size_override 1920×1080 Regular ·
## 1280×720 Compact — screen_tour와 같은 방식) — 보이는 글·단추가 화면 밖·겹침·글자 넘침 없음
## (판정 몸통 = 창 모드 UX-A03 clip_problems — tests/ui/test_puzzle_layout_windowed.gd) · 히트 영역 ≥ 64 · 간격 ≥ 12(ui_check UX-A01·A02) ·
## 볼 길이 없이 가려진 누를 것 없음 · 글자 ≥ 22(UX-A04) · 넘기는 쪽의 누를 것은 넘겨서 보이게 하면 ≥ 64(UX-H13 — settings AX 시험과 같은 방식).
## 그리고 일시정지 메뉴(퍼즐 — 가장 긴 단추 열: 계속하기 · 다시 실행/처음 자리로 · 섬으로 · 📖 · 설정 · 메인 메뉴 + 어른과 함께 상자)가 📖을 더해도
## Compact 1280×720 · 큰 글자 · xx에서 화면 안(UX-H13).
## **등록 전(N-LG-02)**: 배움 노트는 셸의 UIManager 화면 호스트에 **씬을 직접 붙여** 연다(setup → bind_ui → 호스트 — UIManager._instance와 같은 차례).
##   일시정지 📖은 화면 표에 있을 때만 생기므로 메뉴에 `GuideUi`(has_screen 참 — 트리 밖, 누르지 않음)를 bind_ui로 한 번 더 건네 단추를 만든다.
## **실물**: 셸(App.boot · SceneManager · UIManager · ThemeFactory 테마·글꼴 · Core 카탈로그 + 의사 로케일) · 실제 모듈 4개 · 실제 W1 퍼즐(s01).
## **대역**: TestServices 기본(ShellFixture — 첫 실행을 마친 저장) · 진행 기록은 시험이 SaveData를 직접 채운다(많이 그리게 — 본 블록 전부 · W1 전부 완료 · W2 진입).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const Uxh = preload("res://tools/development/uxh_check.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const GUIDE_SCENE: String = "res://presentation/menus/learning_guide/learning_guide_screen.tscn"
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720)]   # Regular · Compact(screen_tour와 같은 덮어쓰기 — headless 창 고정)


class GuideUi:
	extends UIManager

	func has_screen(screen_id: StringName) -> bool:
		return screen_id == &"learning_guide" or super.has_screen(screen_id)


var _sh: ShellFixture = null
var _extra: Array[Node] = []


func before_test() -> void:
	_sh = await ScreenTour.open_shell(self, {"module_sources": TestModuleRoots.sources([TestModuleRoots.REAL_ROOT])})


func after_test() -> void:
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	s.settings.set_value(&"accessibility", &"text_size", "normal")
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.ui().recompute_scale()
	s.localization.set_locale("ko")
	for n: Node in _extra:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.free()
	_extra.clear()
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 많이 그리게: 본 블록 = 쓸 수 있는 전부 · W1 스테이지 전부 완료(도장 셋) · W1 완료 · W2 첫 진입 · 튜토리얼 다 봄
func _seed_rich(s: AppServices) -> void:
	var d: SaveData = s.save.get_data()
	var seen: Array = []
	for b: BlockDefinition in s.blocks.get_all():
		if b.availability_enabled:
			seen.append(String(b.block_id))
	d.ui_state["seen_blocks"] = seen
	var tips: Array = []
	for w: RegisteredWorld in s.worlds.list_worlds():
		for st: StageDefinition in s.worlds.list_stages(w.module_id):
			if not st.tutorial_steps().is_empty():
				tips.append("tutorial:" + String(st.stage_id))
	d.ui_state["seen_tips"] = tips
	var w1: StringName = s.worlds.list_worlds()[0].module_id
	for st2: StageDefinition in s.worlds.list_stages(w1):
		d.stages[String(st2.stage_id)] = {"completed": true, "best_stars": 3, "attempts": 2,
				"process_stamps": ["used_step", "fixed_after_failure", "used_hint"]}
	d.worlds[String(w1)] = {"unlocked": true, "completed": true, "first_entered_at": 1795800000}
	for w2: RegisteredWorld in s.worlds.list_worlds():
		if w2.module_id != w1:
			d.worlds[String(w2.module_id)] = {"unlocked": true, "first_entered_at": 1795800100}
			break


## 셸 화면 호스트에 씬을 직접 붙인다(UIManager._instance와 같은 차례 — setup → bind_ui → 트리)
func _open_guide(args: Dictionary) -> Control:
	var ui: UIManager = _sh.ui()
	var node: Control = (load(GUIDE_SCENE) as PackedScene).instantiate() as Control
	node.call(&"setup", _sh.services, args)
	node.call(&"bind_ui", ui)
	ui.get_node(^"ScreenHost").add_child(node)
	_extra.append(node)
	await _sh.frames(3)
	return node


func test_guide_fits_every_combo_and_tab() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	_seed_rich(s)
	var screen: Control = await _open_guide({})
	var problems: Array = []
	var combos: int = 0
	var modes: Dictionary = {}
	var fonts: Array[int] = [0]
	for size: Vector2i in SIZES:
		ui.window_size_override = size
		ui.recompute_scale()
		for text_size: String in TEXT_SIZES:
			s.settings.set_value(&"accessibility", &"text_size", text_size)
			for hc: bool in [false, true]:
				s.settings.set_value(&"accessibility", &"high_contrast", hc)
				for lang: String in LANGS:
					assert_bool(s.localization.set_locale(lang).ok).is_true()
					for tab: StringName in LearningGuideModel.TABS:
						screen.call(&"select_tab", tab)
						if tab == &"blocks":
							screen.call(&"select_block", &"repeat_until")   # 칸 둘 + 식 칸 예시 · 긴 help
						elif tab == &"tutorial":
							screen.call(&"open_replay", &"controls")
						await _sh.frames(3)
						modes[ui.get_layout_mode()] = true
						var view: Rect2 = ui.get_viewport().get_visible_rect()
						var where: String = "guide/%s:%dx%d/%s/%s/%s" % [tab, size.x, size.y, lang, text_size, "hc" if hc else "normal"]
						problems.append_array(Array(Windowed.clip_problems(screen, view, where)))
						problems.append_array(Array(Uxh.usable_problems(screen, view, where)))
						var hits: Array[Control] = UiCheck.hit_controls(screen)
						problems.append_array(Array(UiCheck.spacing_problems(hits, screen, where)))
						problems.append_array(Array(UiCheck.control_font_problems(screen, where, fonts)))
						problems.append_array(await _scrolled_hit_problems(screen, tab, where))
						combos += 1
	assert_int(combos).is_equal(SIZES.size() * TEXT_SIZES.size() * 2 * LANGS.size() * LearningGuideModel.TABS.size())
	assert_bool(modes.has(UIManager.LayoutMode.COMPACT) and modes.has(UIManager.LayoutMode.REGULAR)) \
			.override_failure_message("both layout modes must be measured %s" % str(modes)).is_true()
	assert_int(fonts[0]).is_greater(combos)
	print("LG guide fit: %d combos, modes %s" % [combos, str(modes.keys())])
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 25)))]) \
			.is_empty()


## 넘기는 쪽: 누를 것마다 그 쪽 스크롤로 보이게 한 뒤 보이는 히트 영역 ≥ 64×64(끝까지 넘겨 쓸 수 있음)
func _scrolled_hit_problems(screen: Control, tab: StringName, where: String) -> Array:
	var out: Array = []
	var page: Control = screen.find_child("Page_" + String(tab), true, false) as Control
	assert_object(page).is_not_null()
	var scrolls: Array[ScrollContainer] = []
	if page is ScrollContainer:
		scrolls.append(page as ScrollContainer)
	for sc: Node in page.find_children("*", "ScrollContainer", true, false):
		scrolls.append(sc as ScrollContainer)
	for scroll: ScrollContainer in scrolls:
		for c: Node in scroll.find_children("*", "BaseButton", true, false):
			if not (c as Control).is_visible_in_tree():
				continue
			scroll.ensure_control_visible(c as Control)
			await _sh.frames(1)
			var one: Array[Control] = [c as Control]
			out.append_array(Array(UiCheck.min_size_problems(one, screen, where + "(scrolled)")))
		scroll.scroll_vertical = 0
	return out


func test_pause_menu_with_the_guide_button_fits_compact() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	# 가장 긴 단추 열 = 퍼즐 일시정지(실제 W1 s01 — 공개 흐름)
	assert_bool(s.game.open_world_map().ok).is_true()
	await _sh.idle()
	assert_bool(s.game.enter_stage(&"adventure_island.s01").ok).is_true()
	await _sh.idle()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	assert_bool(s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	await _sh.frames(3)
	assert_str(String(ui.top_screen_id())).is_equal("pause")
	var menu: Control = ui.get_top_screen()
	var guide_ui := GuideUi.new()
	_extra.append(guide_ui)
	menu.call(&"bind_ui", guide_ui)                        # 📖 단추를 만든다(화면 표에 있을 때의 모습)
	var guide: Button = menu.call(&"get_guide_button") as Button
	assert_object(guide).is_not_null()
	var problems: Array = []
	var combos: int = 0
	for size: Vector2i in SIZES:
		ui.window_size_override = size
		ui.recompute_scale()
		for text_size: String in TEXT_SIZES:
			s.settings.set_value(&"accessibility", &"text_size", text_size)
			for lang: String in LANGS:
				assert_bool(s.localization.set_locale(lang).ok).is_true()
				await _sh.frames(3)
				var view: Rect2 = ui.get_viewport().get_visible_rect()
				var where: String = "pause+guide/%dx%d/%s/%s" % [size.x, size.y, lang, text_size]
				problems.append_array(Array(Windowed.clip_problems(menu, view, where)))
				problems.append_array(Array(Uxh.usable_problems(menu, view, where)))
				assert_bool(guide.is_visible_in_tree()).is_true()
				combos += 1
	assert_int(combos).is_equal(12)
	print("LG pause fit: %d combos, compact view %s" % [combos, str(ui.get_viewport().get_visible_rect())])
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 25)))]) \
			.is_empty()
	s.game.set_overlay(GameState.Overlay.PAUSED, false)
