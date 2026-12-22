extends GdUnitTestSuite
## (P8-J — 계획 ID 없음 · Phase 8 단계 5 항목 ④, UI_UX_SPEC §4.1 · §4.3 · WF-06 "섬 이름 · 3 제목") 퍼즐 상단 바 제목 앞의 섬 이름과 스테이지 번호.
## ① 실제 셸로 들어간 퍼즐: 그 섬의 이름(모듈 manifest display_name)이 언어를 따라, 번호와 함께 보인다
## ② 번호 = **스테이지 선택 화면의 그 타일에 그려진 번호**(44 스테이지 모두 — 실제 화면의 글끼리 견줌)
## ③ 모든 스테이지 × 배치 셋(Compact 1280 · Regular 1920 · 1760) × ko · en · xx × 보통 · 큰 글자: 보이면 제목과 겹치지 않고 제목 블록 안, 글이 잘리지 않음.
##    **둘은 남는 자리만 쓴다**: 번호를 뺀 · 섬 이름을 뺀 · 둘 다 뺀 같은 배치와 견주어 미션 줄 · 제목 글자 · 목표 칩 · 보상 미리보기가 하나도 다르지 않다.
##    번호가 먼저다: 섬 이름만 있고 번호가 없는 배치는 없고, 섬 이름이 있다고 번호가 사라지지도 않는다
## ④ ko · en: 번호는 언제나 보인다. 섬 이름은 ko와 Regular에서 언제나, Compact en에서는 긴 제목 몇(보통 2 · 큰 글자 7)만 빼고 보인다 — 더 숨으면 실패
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · TopBar. **대역**: TestServices · (③ ④) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
## ko · en에서 섬 이름이 숨어도 되는 스테이지 수(44 가운데 — 제목이 길어 번호까지 놓으면 자리가 없다: 보통 = W3 s10 "Forest Keeper's Challenge" · W4 s03).
## 표에 없는 조합 = 0
const ISLAND_HIDDEN_MAX: Dictionary = {"compact/1280/en/normal": 2, "compact/1280/en/large": 7}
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
	for row: Array in [[&"adventure_island.s07", "모험섬", "Adventure Island", "7"], [&"robo_factory.s02", "로보 공장섬", "Robo Factory", "2"]]:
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
			var number: Label = _label(p.screen.top_bar, "StageNumber")
			assert_bool(number != null and number.is_visible_in_tree()).override_failure_message("%s: no stage number in the top bar" % row[0]).is_true()
			assert_str(number.text).is_equal(String(row[3]))
			assert_bool(world.get_global_rect().end.x <= number.get_global_rect().position.x).is_true()        # 섬 이름 · 3 제목 차례
			assert_bool(number.get_global_rect().end.x <= _label(p.screen.top_bar, "Title").get_global_rect().position.x).is_true()
		_sh.services.localization.set_locale("ko")
		assert_bool(p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
		await p.idle()


func test_the_number_is_the_one_on_the_stage_select_tile() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	var n: int = 0
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		var select := _sh.ui().push(&"stage_select", {"world_id": w.module_id}) as StageSelectScreen
		await _sh.frames(2)
		var drawn: Dictionary = {}                                         # stage_id → 타일에 그려진 번호
		for id: StringName in select.get_tile_ids():
			drawn[id] = (select.get_tile(id).find_child("Number", true, false) as Label).text
		_sh.ui().pop()
		await _sh.frames(1)
		assert_int(drawn.size()).is_equal(_sh.services.worlds.list_stages(w.module_id).size())
		for id2: StringName in drawn.keys():
			var tb: TopBar = L.open_screen(_sh, L.stage_session(_sh, _sh.services.worlds.get_stage(id2))).top_bar
			await _sh.frames(1)
			var number: Label = _label(tb, "StageNumber")
			assert_bool(number != null and number.is_visible_in_tree()).override_failure_message("%s: no stage number in the top bar" % id2).is_true()
			assert_str(number.text).override_failure_message("%s: puzzle says %s, stage select says %s" % [id2, number.text, drawn[id2]]).is_equal(String(drawn[id2]))
			n += 1 if Shipped.has(w.module_id) else 0
			_sh.ui().pop()
			await _sh.frames(1)
	assert_int(n).is_equal(Shipped.STAGES)


## 섬 이름 · 번호 말고 상단 바의 모습 전부
static func _rest(tb: TopBar) -> Array:
	var b: Label = _label(tb, "Briefing")
	return [AutoFit.shown_text(b), b.max_lines_visible, b.get_theme_font_size(&"font_size"), b.position, b.size, tb.is_briefing_ellipsized(),
			_label(tb, "Title").get_theme_font_size(&"font_size"), tb.title_block.size, tb.get_goal_chips().map(func(c: Button) -> Rect2: return c.get_global_rect()),
			tb.reward_slot.visible, tb.reward_slot.position, tb.is_layout_ok()]


func test_name_and_number_only_use_spare_room() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	L.register_module_pseudo(_sh, "res://modules", problems)
	var names: Dictionary = {}
	var numbers: Dictionary = {}
	var total: Dictionary = {}
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			var tb: TopBar = L.open_screen(_sh, L.stage_session(_sh, st)).top_bar
			await _sh.frames(1)
			var world: Label = _label(tb, "WorldName")
			var number: Label = _label(tb, "StageNumber")
			assert_str(world.text).is_equal(w.manifest.display_name)
			assert_str(number.text).is_not_empty()
			for text: String in ["normal", "large"]:
				_sh.ui().apply_text_size(text)
				for lang: String in ["ko", "en", "xx"]:
					_sh.services.localization.set_locale(lang)
					await _sh.frames(1)
					for place: Array in PLACES:
						var tag: String = "%s/%d/%s/%s" % [place[0], int(place[1]), lang, text]
						var who: String = "%s %s" % [st.stage_id, tag]
						tb.apply_layout(String(place[0]), float(place[1]))
						total[tag] = int(total.get(tag, 0)) + 1
						names[tag] = int(names.get(tag, 0)) + (1 if world.visible else 0)
						numbers[tag] = int(numbers.get(tag, 0)) + (1 if number.visible else 0)
						if world.visible and not number.visible:
							problems.append("%s: the island name took the room of the number" % who)
						problems.append_array(_line_problems(tb, who))
						var with: Array = _rest(tb)
						var had_number: bool = number.visible
						for gone: Array in [[number], [world], [number, world]]:           # 뺀 같은 배치 셋
							var keep: Array = gone.map(func(l: Label) -> String: return l.text)
							for l: Label in gone:
								l.text = ""
							tb.relayout()
							var without: Array = _rest(tb)
							if with != without:
								problems.append("%s: %s changed the bar\n  with    %s\n  without %s" % [who, gone.map(func(l: Label) -> String: return l.name), with, without])
							if not gone.has(number) and number.visible != had_number:
								problems.append("%s: the number depends on the island name" % who)
							for i: int in range(gone.size()):
								(gone[i] as Label).text = keep[i]
						tb.relayout()
			_sh.ui().apply_text_size("normal")
			_sh.services.localization.set_locale("ko")
			_sh.ui().pop()
			await _sh.frames(1)
	for k: Variant in total.keys():
		print("TITLE_LEAD_SHOWN %s number %d/%d island %d/%d" % [k, int(numbers[k]), int(total[k]), int(names[k]), int(total[k])])
		if String(k).contains("/xx/"):
			continue
		assert_int(int(numbers[k])).override_failure_message("%s hides the stage number" % k).is_equal(int(total[k]))
		assert_int(int(total[k]) - int(names[k])).override_failure_message("%s hides the island name on more stages than before" % k) \
				.is_less_equal(int(ISLAND_HIDDEN_MAX.get(k, 0)))
	assert_array(problems).override_failure_message(L.summary(problems)).is_empty()


## 제목 줄에 보이는 것들(섬 그림 · 이름 · 번호 · 제목)이 차례대로, 겹치지 않고, 잘리지 않고, 제목 블록 안에 있는가
static func _line_problems(tb: TopBar, who: String) -> Array:
	var out: Array = []
	var title: Label = _label(tb, "Title")
	var x: float = 0.0
	for c: Control in [tb.find_child("WorldIcon", true, false) as Control, _label(tb, "WorldName"), _label(tb, "StageNumber"), title]:
		if not c.visible:
			continue
		if c.position.x < x - 0.01 or c.position.y < -0.5:
			out.append("%s: %s overlaps what is before it" % [who, c.name])
		x = c.position.x + c.size.x
		if c is Label and (c != title or title.position.x > 0.0):             # 제목만 있을 때의 넘침은 이 시험 몫이 아니다(예전 그대로)
			var need: float = AutoFit.text_width(c, AutoFit.shown_text(c), c.get_theme_font_size(&"font_size"))
			if need > c.size.x + 0.5:
				out.append("%s: %s is cut" % [who, c.name])
	if x > tb.title_block.size.x + 0.5:
		out.append("%s: the title line leaves its block" % who)
	return out
