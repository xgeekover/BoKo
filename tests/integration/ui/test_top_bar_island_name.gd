extends GdUnitTestSuite
## (P8-J — 계획 ID 없음 · Phase 8 단계 5 항목 ④, UI_UX_SPEC §4.1 · §4.3 "World Name") 퍼즐 상단 바 제목 줄 맨 앞의 섬 이름.
## ① 실제 셸로 들어간 퍼즐: 그 섬의 이름(모듈 manifest display_name — 허브 · 월드맵과 같은 이름)이 언어를 따라 보인다
## ② 모든 스테이지 × 배치 셋(Compact 1280 · Regular 1920 · 1760) × ko · en · xx × 보통 · 큰 글자: 보이면 제목과 겹치지 않고 제목 블록 안, 글이 잘리지 않음.
##    **섬 이름은 남는 자리만 쓴다**: 섬 이름을 뺀 같은 배치와 견주어 미션 줄 · 제목 글자 · 목표 칩 · 보상 미리보기가 하나도 다르지 않다
## ③ ko · en 보통 글자에서는 언제나 보인다(Compact 포함)
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · TopBar. **대역**: TestServices · (② ③) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const PLACES: Array[Array] = [["compact", 1280.0], ["regular", 1920.0], ["regular", 1760.0]]

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh == null:
		return
	_sh.services.localization.set_locale("ko")
	_sh.ui().apply_text_size("normal")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


static func _label(tb: TopBar, node_name: String) -> Label:
	return tb.find_child(node_name, true, false) as Label


func test_the_puzzle_shows_the_island_name() -> void:
	var p := P4Shell.new()
	await p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	_sh = p.sh
	for row: Array in [[&"adventure_island.s07", "모험섬", "Adventure Island"], [&"robo_factory.s02", "로보 공장섬", "Robo Factory"]]:
		assert_bool(p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
		await p.idle()
		p.mark_stage_guides_seen(row[0] as StringName)
		assert_bool(await p.enter_stage(row[0] as StringName)).is_true()
		for i: int in range(2):
			_sh.services.localization.set_locale(["ko", "en"][i])
			await _sh.frames(3)
			var world: Label = _label(p.screen.top_bar, "WorldName")
			assert_bool(world != null and world.is_visible_in_tree()).override_failure_message("%s: no island name in the top bar" % row[0]).is_true()
			assert_str(world.atr(world.text)).is_equal(String(row[1 + i]))
			assert_bool(world.get_global_rect().end.x <= _label(p.screen.top_bar, "Title").get_global_rect().position.x).is_true()
		_sh.services.localization.set_locale("ko")
		assert_bool(p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
		await p.idle()


## 섬 이름 말고 상단 바의 모습 전부
static func _rest(tb: TopBar) -> Array:
	var b: Label = _label(tb, "Briefing")
	return [AutoFit.shown_text(b), b.max_lines_visible, b.get_theme_font_size(&"font_size"), b.position, b.size, tb.is_briefing_ellipsized(),
			_label(tb, "Title").get_theme_font_size(&"font_size"), tb.title_block.size, tb.get_goal_chips().map(func(c: Button) -> Rect2: return c.get_global_rect()),
			tb.reward_slot.visible, tb.reward_slot.position, tb.is_layout_ok()]


func test_the_island_name_only_uses_spare_room() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	L.register_module_pseudo(_sh, "res://modules", problems)
	var shown: Dictionary = {}
	var total: Dictionary = {}
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			var tb: TopBar = L.open_screen(_sh, L.stage_session(_sh, st)).top_bar
			await _sh.frames(1)
			var world: Label = _label(tb, "WorldName")
			var title: Label = _label(tb, "Title")
			for text: String in ["normal", "large"]:
				_sh.ui().apply_text_size(text)
				for lang: String in ["ko", "en", "xx"]:
					_sh.services.localization.set_locale(lang)
					await _sh.frames(1)
					for place: Array in PLACES:
						var tag: String = "%s/%d/%s/%s" % [place[0], int(place[1]), lang, text]
						tb.apply_layout(String(place[0]), float(place[1]))
						total[tag] = int(total.get(tag, 0)) + 1
						shown[tag] = int(shown.get(tag, 0)) + (1 if world.visible else 0)
						if world.visible:
							var icon: Control = tb.find_child("WorldIcon", true, false) as Control
							var need: float = AutoFit.text_width(title, AutoFit.shown_text(title), title.get_theme_font_size(&"font_size"))
							if world.get_minimum_size().x > world.size.x + 0.5 or need > title.size.x + 0.5:
								problems.append("%s %s: cut text" % [st.stage_id, tag])
							if icon.position.x < 0.0 or icon.position.x + icon.size.x > world.position.x or world.position.x + world.size.x > title.position.x \
									or title.position.x + title.size.x > tb.title_block.size.x + 0.5 or world.position.y < -0.5:
								problems.append("%s %s: overlap" % [st.stage_id, tag])
						var with: Array = _rest(tb)
						var key: String = world.text
						assert_str(key).is_equal(w.manifest.display_name)
						world.text = ""                                                # 섬 이름만 뺀 같은 배치
						tb.relayout()
						var without: Array = _rest(tb)
						world.text = key
						if with != without:
							problems.append("%s %s: the island name changed the bar\n  with    %s\n  without %s" % [st.stage_id, tag, with, without])
			_sh.ui().apply_text_size("normal")
			_sh.services.localization.set_locale("ko")
			_sh.ui().pop()
			await _sh.frames(1)
	for k: Variant in total.keys():
		print("ISLAND_NAME_SHOWN %s %d/%d" % [k, int(shown[k]), int(total[k])])
		if not String(k).contains("/xx/") and (String(k).ends_with("/normal") or String(k).begins_with("regular/1920")):
			assert_int(int(shown[k])).override_failure_message("%s hides the island name" % k).is_equal(int(total[k]))
	assert_array(problems).override_failure_message(L.summary(problems)).is_empty()
