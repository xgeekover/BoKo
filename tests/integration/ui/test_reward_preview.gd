extends GdUnitTestSuite
## (P8-H — 계획 ID 없음 · Phase 8 단계 1.5 항목 ⑪, UI_UX_SPEC §4.3 · §4.4 · §4.8 보상 미리보기) 상단 바의 ☆☆☆ 🪙 +n.
## ① 값 = 미션 패널(📜)이 그 스테이지에 보이는 값과 같다 — 아직 못 깬 스테이지 · 이미 깬 스테이지(코인 없음 · 칠한 별) 모두, 등록된 모든 스테이지
## ② 누르면(진짜 마우스) 미션 패널이 열린다 · 키보드 Tab 사슬에서 📜 바로 앞 ③ 같은 화면에서 처음 깨고 「다시 하기」 → 코인이 사라지고 별이 칠해진다
## ④ **미션 줄이 먼저**: 모든 스테이지 × ko · en · xx × 보통 · 큰 글자 × Regular 두 너비(1920 · 1760)에서, 미리보기가 있을 때와 없을 때 미션 줄의 줄 수 ·
##    보이는 글 · 글자 크기 · 목표 칩 수가 같다(글을 잃지도 작아지지도 않음). ko · en 보통 글자 1920에서는 언제나 보인다. Compact = 언제나 숨김
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · TopBar · MissionPanel · 저장 · 보상 사슬(③ 실제 실행 · 보상 화면). **대역**: TestServices · (①④) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Main = preload("res://tools/development/auto_playcheck/p4_main.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const S01: StringName = &"adventure_island.s01"

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh == null:
		return
	_sh.services.settings.set_locale("ko")
	_sh.ui().apply_text_size("normal")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 화면 배선 한 줄(coding_editor_screen.gd `_load_stage` — Queen이 병합 때 넣는다). 병합 때 이 함수와 부르는 줄을 지우면 이 시험이 배선도 지킨다
static func wire_if_missing(sh: ShellFixture, screen: CodingEditorScreen, stage: StageDefinition) -> void:
	if screen.top_bar.get_reward().is_empty():
		screen.top_bar.bind_stage(sh.services, stage, screen.board_frame.get_overlay().show_goals)


func _stages() -> Array[StageDefinition]:
	var out: Array[StageDefinition] = []
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		out.append_array(_sh.services.worlds.list_stages(w.module_id))
	return out


func _open_stage(st: StageDefinition) -> CodingEditorScreen:
	var screen: CodingEditorScreen = L.open_screen(_sh, L.stage_session(_sh, st))
	wire_if_missing(_sh, screen, st)
	await _sh.frames(2)
	return screen


## 화면에 그려진 별(칠한 수) · 코인 글
static func _drawn(tb: TopBar) -> Dictionary:
	var stars: int = 0
	for i: int in range(3):
		var t: TextureRect = tb.reward_slot.find_child("Star%d" % i, true, false) as TextureRect
		stars += 1 if t.texture.resource_path.ends_with("banner_star.svg") else 0
	var coin: Label = tb.reward_slot.find_child("Coins", true, false) as Label
	return {"stars": stars, "coins": coin.text if coin.is_visible_in_tree() else ""}


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await _sh.frames(3)


## ① · ② 처음 저장(모두 못 깸)과 W1만 끝낸 저장
func test_preview_shows_what_the_mission_panel_shows() -> void:
	for done: int in [0, 1]:
		var p := P4Shell.new()
		await p.open(self, {"window_size": Vector2i(1920, 1080)}, ["res://modules"], JSON.stringify(P4Main.worlds_done_data(1700000000, done).to_dict()))
		_sh = p.sh
		var cleared: int = 0
		for st: StageDefinition in _stages():
			var screen: CodingEditorScreen = await _open_stage(st)
			var tb: TopBar = screen.top_bar
			assert_str(screen.get_layout_mode()).is_equal("regular")
			assert_bool(tb.reward_slot.is_visible_in_tree()).override_failure_message("%s: no preview" % st.stage_id).is_true()
			var got: Dictionary = _drawn(tb)
			await _click(tb.reward_slot)
			assert_str(String(_sh.ui().top_screen_id())).override_failure_message("%s: preview did not open the mission panel" % st.stage_id).is_equal("mission_panel")
			var shown: Dictionary = (_sh.ui().get_top_screen() as MissionPanel).get_shown()
			assert_int(int(got["stars"])).is_equal(int(shown["best_stars"]))
			var preview: Dictionary = shown["preview"]
			cleared += 1 if preview.is_empty() else 0
			assert_str(String(got["coins"])).override_failure_message("%s: %s vs %s" % [st.stage_id, got, shown]) \
					.is_equal("" if preview.is_empty() else "+%d" % int(preview["coins"]))
			_sh.ui().close_modal(&"mission_panel")
			await _sh.frames(1)
			_sh.ui().pop()
			await _sh.frames(1)
		assert_int(cleared).is_equal(12 if done == 1 else 0)                              # 이미 깬 W1 12 스테이지 = 코인 없음
		if done == 0:
			await _sh.close()
			_sh = null


func test_preview_is_a_tab_stop_before_the_mission_button() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")], "window_size": Vector2i(1920, 1080)})
	var screen: CodingEditorScreen = await _open_stage(_sh.services.worlds.get_stage(S01))
	var chain: Array[Control] = screen.focus_chain()
	assert_int(chain.find(screen.top_bar.reward_slot)).is_equal(chain.find(screen.top_bar.mission_button) - 1)
	assert_bool(screen.top_bar.reward_slot.size.x >= 64.0 and screen.top_bar.reward_slot.size.y >= 64.0).is_true()
	screen.size = Vector2(1280.0, 720.0)                                                   # Compact = 숨김(§4.4) → 사슬에서도 빠진다
	await _sh.frames(2)
	assert_str(screen.get_layout_mode()).is_equal("compact")
	assert_bool(screen.top_bar.reward_slot.visible).is_false()
	assert_bool(screen.focus_chain().has(screen.top_bar.reward_slot)).is_false()


## ③ 실제 실행 → 보상 화면 → 「다시 하기」(같은 화면 그대로)
func test_preview_updates_after_the_first_clear_on_the_same_screen() -> void:
	var p := P4Shell.new()
	await p.open(self, {"window_size": Vector2i(1920, 1080)}, ["res://modules"])
	_sh = p.sh
	_sh.services.progression.mark_world_entered(&"adventure_island")
	p.mark_stage_guides_seen(S01)
	assert_bool(p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await p.idle()
	assert_bool(await p.enter_stage(S01, p.reference_program(S01))).is_true()
	wire_if_missing(_sh, p.screen, p.session().stage)
	await _sh.frames(2)
	assert_dict(_drawn(p.screen.top_bar)).is_equal({"stars": 0, "coins": "+10"})
	p.set_speed(3.0)
	p.press_run()
	assert_bool(await p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	await _sh.frames(3)
	assert_dict(_drawn(p.screen.top_bar)).is_equal({"stars": 3, "coins": ""})
	assert_dict(TopBar.reward_of(_sh.services, p.session().stage)).is_equal({"best": 3, "coins": -1})


## ④ 미션 줄 모습 [줄 수, 그려질 글, 줄임표인가, 글자 크기, 제목 글자 크기, 칩 수, 맞춤 성공]
static func _mission_look(tb: TopBar) -> Array:
	var b: Label = tb.find_child("Briefing", true, false) as Label
	return [b.max_lines_visible, AutoFit.shown_text(b), tb.is_briefing_ellipsized(), b.get_theme_font_size(&"font_size"),
			(tb.find_child("Title", true, false) as Label).get_theme_font_size(&"font_size"), tb.get_goal_chips().size(), tb.is_layout_ok()]


func test_preview_never_costs_the_mission_line_its_text() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")], "window_size": Vector2i(1920, 1080)})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	L.register_module_pseudo(_sh, "res://modules", problems)
	var shown: Dictionary = {}
	var total: Dictionary = {}
	for st: StageDefinition in _stages():
		var screen: CodingEditorScreen = await _open_stage(st)
		var tb: TopBar = screen.top_bar
		for text: String in ["normal", "large"]:
			_sh.ui().apply_text_size(text)
			for lang: String in ["ko", "en", "xx"]:
				_sh.services.localization.set_locale(lang)
				await _sh.frames(1)
				for w: float in [1920.0, 1760.0]:
					var tag: String = "%s/%s/%d" % [lang, text, int(w)]
					tb.apply_layout("regular", w)
					var with: Array = _mission_look(tb)
					var visible: bool = tb.reward_slot.visible
					total[tag] = int(total.get(tag, 0)) + 1
					shown[tag] = int(shown.get(tag, 0)) + (1 if visible else 0)
					if visible and tb.reward_slot.position.x < tb.get_goal_chips()[-1].get_parent_control().position.x + tb.get_goal_chips()[-1].get_parent_control().size.x + 15.5:
						problems.append("%s %s: preview touches the goal chips" % [st.stage_id, tag])
					tb.bind_stage(null, null)                                       # 미리보기 없는 같은 배치
					tb.apply_layout("regular", w)
					var without: Array = _mission_look(tb)
					tb.bind_stage(_sh.services, st)
					if with != without:
						problems.append("%s %s: with preview %s, without %s" % [st.stage_id, tag, str(with), str(without)])
		_sh.ui().apply_text_size("normal")
		_sh.services.localization.set_locale("ko")
		_sh.ui().pop()
		await _sh.frames(1)
	var keys: Array = total.keys()
	for k: Variant in keys:
		print("REWARD_PREVIEW_SHOWN %s %d/%d" % [k, int(shown[k]), int(total[k])])
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems.map(func(x: Variant) -> String: return String(x))))).is_empty()
	for tag: String in ["ko/normal/1920", "en/normal/1920", "ko/normal/1760", "ko/large/1920"]:
		assert_int(int(shown[tag])).override_failure_message("%s hides the preview" % tag).is_equal(int(total[tag]))
