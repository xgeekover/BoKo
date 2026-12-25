extends GdUnitTestSuite
## (P8-J — 계획 ID 없음 · Phase 8 단계 5 항목 ②, UI_UX_SPEC §6.11) 스테이지를 깨면 "해냈어!" 대신 **그 스테이지의 말**(success_key)이 말풍선으로 나온다.
## ① 실제 실행(「실행」 클릭): 말풍선 = 그 스테이지의 말 + 미션을 준 NPC, 실행이 끝나고 1.2 s 뒤 보상 화면. 고치기 전 = 언제나 "해냈어!" 배너
## ② 말풍선이나 보드를 누르면(진짜 마우스) 기다리지 않고 바로 보상 — 결과 연출 중에도. 보상을 닫은 뒤에는 말풍선만 닫힌다
## ③ 등록된 모든 스테이지: ko · en 말이 있고, 말하는 이 = 미션 NPC. 단 말 속에 그 NPC 이름이 나오면 보코(지금 셋)
## ④ 모든 스테이지 × Compact · Regular × (ko · en 보통 · 큰 글자, xx 큰 글자): 말이 잘리지 않고 보드 안에 있으며 다른 표시와 겹치지 않는다. 보코가 어느 칸에서
##    끝나도 보코를 가리지 않는다. 낱말 가운데에서 줄이 바뀌지 않는다
## ⑤ 말이 없는 스테이지 = 예전 배너
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · BoardOverlay · 평가 사슬 · 보상 화면. **대역**: TestServices · (③④⑤) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const S01: StringName = &"adventure_island.s01"
const S09: StringName = &"adventure_island.s09"
const S10: StringName = &"adventure_island.s10"
## 말 속에 미션 NPC 이름이 나오는 스테이지 → 보코가 말한다(이 시험이 문장을 읽고 고른 것 — ko · en 같음)
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const BOKO_SAYS: Array[String] = ["adventure_island.s07", "adventure_island.s12", "space_adventure.s12"]
const SCREENS: Dictionary = {"compact": Vector2(1280.0, 720.0), "regular": Vector2(1920.0, 1080.0)}

var _p: P4Shell = null
var _sh: ShellFixture = null


func after_test() -> void:
	var sh: ShellFixture = _p.sh if _p != null else _sh
	if sh == null:
		return
	sh.services.localization.set_locale("ko")
	sh.ui().apply_text_size("normal")
	var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
	await sh.close()
	_p = null
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _run_to(stage_id: StringName, state: ExecutionController.State) -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, _p.reference_program(stage_id))).is_true()
	_p.set_speed(3.0)
	await _click_at(_p.screen.control_bar.run_button.get_global_rect().get_center())
	assert_bool(await _p.wait_state(state)).override_failure_message(_p.state_name()).is_true()


func _click_at(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await _p.sh.frames(2)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


## 보이는 말(줄바꿈을 띄어쓰기로) — 화면의 글 그대로
static func _said(ov: BoardOverlay) -> String:
	return (ov.success_bubble.find_child("Text", true, false) as Label).text.replace("\n", " ") if ov.success_bubble.visible else ""


static func _speaker(ov: BoardOverlay) -> String:
	return (ov.success_bubble.find_child("Speaker", true, false) as Label).text if ov.success_bubble.visible else ""


func _top() -> StringName:
	return _p.sh.ui().top_screen_id()


func _stages() -> Array[StageDefinition]:
	var out: Array[StageDefinition] = []
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		out.append_array(_sh.services.worlds.list_stages(w.module_id))
	return out


# ------------------------------------------------------------------ ① · ②

func test_clearing_a_stage_shows_its_own_line_then_the_reward() -> void:
	await _run_to(S09, ExecutionController.State.ENDING)
	var ov: BoardOverlay = _overlay()
	assert_str(_said(ov)).is_equal("고맙구나, 우리 보코! 따끈따끈하네.")
	assert_str(_speaker(ov)).is_equal("솔 할머니")
	assert_bool(ov.banner.visible).override_failure_message("the old banner must not show together with the line").is_false()
	assert_bool(ov.is_confetti_playing()).is_true()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	var t0: int = Time.get_ticks_msec()
	assert_bool(await _p.wait_until(func() -> bool: return _top() == &"reward")).is_true()
	assert_int(Time.get_ticks_msec() - t0).override_failure_message("the 1.2 s reading time changed").is_between(1100, 1700)
	assert_bool(ov.is_success_shown()).override_failure_message("a half covered line stays behind the reward card").is_false()


func test_a_click_skips_to_the_reward() -> void:
	await _run_to(S01, ExecutionController.State.ENDING)
	var ov: BoardOverlay = _overlay()
	assert_str(_said(ov)).is_equal("와, 네가 시킨 대로 갔어!")
	await _click_at(ov.success_bubble.get_global_rect().get_center())                    # 결과 연출이 아직 도는 중에 말풍선을 누름
	assert_str(String(_top())).override_failure_message("clicking the line did not open the reward (%s)" % _p.state_name()).is_equal("reward")
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	_p.game().dismiss_result()
	_p.sh.ui().close_modal(&"reward")
	await _p.sh.frames(3)
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.ENDING)).is_true()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	assert_str(_said(ov)).is_not_empty()
	await _click_at(ov.get_global_rect().position + Vector2(24.0, 160.0))                 # 1.2 s를 기다리는 중에 보드의 빈 자리를 누름
	assert_str(String(_top())).override_failure_message("clicking the board did not open the reward").is_equal("reward")
	_p.game().dismiss_result()
	_p.sh.ui().close_modal(&"reward")
	await _p.sh.frames(3)
	assert_str(String(_top())).is_equal("coding_editor")
	ov.show_success("adventure_island.stage.s01.success")                                # 보상이 이미 끝난 뒤의 말풍선 = 닫히기만
	await _p.sh.frames(2)
	await _click_at(ov.success_bubble.get_global_rect().get_center())
	assert_bool(ov.success_bubble.visible).is_false()
	assert_str(String(_top())).is_equal("coding_editor")


## 말풍선이 떠 있는 동안 숨긴 아래 칩 둘(보코 상태 · 박자)은 말풍선을 닫으면 돌아온다
func test_the_chips_come_back_when_the_line_is_closed() -> void:
	await _run_to(S10, ExecutionController.State.SUCCEEDED)
	var ov: BoardOverlay = _overlay()
	var info := StepInfo.new()
	info.actor = {"inventory": {"gem": 2}}
	ov.show_step_info(info)                                                                # 보석을 든 보코(s10에는 주울 것이 없어 만든 값)
	await _p.sh.frames(2)
	assert_bool(ov.success_bubble.visible).is_true()
	assert_bool(ov.actor_chip.visible or ov.rhythm_chip.visible).override_failure_message("the line and the chips must not share the bottom edge").is_false()
	await _click_at(ov.success_bubble.get_global_rect().get_center())
	assert_bool(ov.success_bubble.visible).is_false()
	assert_bool(ov.actor_chip.visible).override_failure_message("Boko's chip did not come back").is_true()
	assert_bool(ov.rhythm_chip.visible).override_failure_message("the beat chip did not come back").is_true()
	assert_array(Array(ov.layout_problems())).is_empty()


# ------------------------------------------------------------------ ③ · ④ · ⑤

func test_every_stage_has_a_line_and_the_right_speaker() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	var n: int = 0
	for st: StageDefinition in _stages():
		n += 1 if Shipped.has_stage(st.stage_id) else 0
		var npc: NpcDefinition = _sh.services.worlds.get_npc(_sh.services.worlds.get_mission_for_stage(st.stage_id).npc_id)
		var screen: CodingEditorScreen = L.open_screen(_sh, L.stage_session(_sh, st))
		await _sh.frames(1)
		var ov: BoardOverlay = screen.board_frame.get_overlay()
		for lang: String in ["ko", "en"]:
			_sh.services.localization.set_locale(lang)
			await _sh.frames(1)
			screen.show_success_line()
			var tag: String = "%s/%s" % [st.stage_id, lang]
			assert_str(_said(ov)).override_failure_message("%s: no line of its own" % tag).is_equal(tr(st.success_key))
			assert_str(_said(ov)).is_not_equal(st.success_key)
			var who: String = tr("core.ui.character") if BOKO_SAYS.has(String(st.stage_id)) else tr(npc.name_key)
			assert_str(_speaker(ov)).override_failure_message("%s \"%s\": said by %s, expected %s" % [tag, _said(ov), _speaker(ov), who]).is_equal(who)
		_sh.services.localization.set_locale("ko")
		_sh.ui().pop()
		await _sh.frames(1)
	assert_int(n).is_equal(Shipped.STAGES)


func test_a_name_counts_only_as_a_word() -> void:
	for row: Array in [["바우가 엄지척.", "바우", true], ["세지 않아도 돼.", "도", false], ["바람길도 반짝!", "도", false], ["도, 고마워!", "도", true],
			["Lumi calls you.", "Lumi", true], ["Done! Shipped!", "Do", false], ["고마워!", "", false], ["새바우 섬", "바우", false]]:
		assert_bool(CodingEditorScreen.mentions_name(String(row[0]), String(row[1]))).override_failure_message(str(row)).is_equal(bool(row[2]))


func test_no_line_overflows_or_hides_boko() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	L.register_module_pseudo(_sh, "res://modules", problems)
	var placed: Dictionary = {"bottom": 0, "top": 0}
	for st: StageDefinition in _stages():
		var screen: CodingEditorScreen = L.open_screen(_sh, L.stage_session(_sh, st))
		screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
		await _sh.frames(1)
		var ov: BoardOverlay = screen.board_frame.get_overlay()
		var board: Vector2i = (screen.get_3d_host().get_child(0) as PuzzleStage).get_presenter().get_board_view().get_board_size()
		for mode: String in SCREENS.keys():
			screen.size = SCREENS[mode]
			for look: Array in [["ko", "normal"], ["en", "normal"], ["ko", "large"], ["en", "large"], ["xx", "large"]]:
				_sh.ui().apply_text_size(String(look[1]))
				_sh.services.localization.set_locale(String(look[0]))
				await _sh.frames(2)
				assert_str(screen.get_layout_mode()).is_equal(mode)
				for y: int in range(board.y):
					for x: int in range(board.x):
						var tag: String = "%s/%s/%s/%s Boko at %d,%d" % [st.stage_id, mode, look[0], look[1], x, y]
						ov.set_actor_cell(Vector2i(x, y))
						screen.show_success_line()
						problems.append_array(_bubble_problems(ov, Vector2i(x, y), tag, look[0] == "xx"))
						placed["bottom" if ov.success_bubble.position.y > ov.size.y * 0.45 else "top"] += 1
				await _sh.frames(2)                                       # 다시 배치(최소 크기 알림) 뒤에도 그대로
				problems.append_array(_bubble_problems(ov, board - Vector2i.ONE, "%s/%s/%s/%s settled" % [st.stage_id, mode, look[0], look[1]], look[0] == "xx"))
		_sh.ui().apply_text_size("normal")
		_sh.services.localization.set_locale("ko")
		_sh.ui().pop()
		await _sh.frames(1)
	print("SUCCESS_LINE_PLACED %s" % str(placed))
	assert_int(int(placed["top"])).override_failure_message("the upper place was never used — the test no longer covers it").is_greater(0)
	assert_array(problems).override_failure_message(L.summary(problems)).is_empty()


static func _bubble_problems(ov: BoardOverlay, boko: Vector2i, tag: String, pseudo: bool) -> Array:
	var out: Array = []
	for p: String in ov.layout_problems():
		out.append("%s: %s" % [tag, p])
	var text: Label = ov.success_bubble.find_child("Text", true, false) as Label
	if text.get_visible_line_count() < text.get_line_count() or text.size.x < text.get_minimum_size().x - 0.5:
		out.append("%s: the line is cut" % tag)
	if not pseudo and text.get_line_count() != text.text.count("\n") + 1:
		out.append("%s: a word was broken: %s" % [tag, text.text.c_escape()])
	var at: Vector2 = ov.marks.cell_point(boko) as Vector2
	var px: float = ov.marks.cell_px(boko)
	var body := Rect2(at - Vector2(px * 0.3, px * 0.9), Vector2(px * 0.6, px * 1.2))         # 보코 몸(칸 한 변의 0.6 × 1.2 — 발 = 칸 가운데 조금 아래)
	if not pseudo and Rect2(ov.success_bubble.position, ov.success_bubble.size).intersects(body):
		out.append("%s: %s hides Boko %s" % [tag, Rect2(ov.success_bubble.position, ov.success_bubble.size), body])
	return out


func test_a_stage_without_a_line_keeps_the_banner() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	L.register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = L.open_screen(_sh, L.sample_session())
	await _sh.frames(2)
	var ov: BoardOverlay = screen.board_frame.get_overlay()
	screen.show_success_line()
	assert_str(ov.banner_key()).is_equal("core.ui.success.header")
	assert_bool(ov.success_bubble.visible).is_false()
	ov.show_success("nowhere.stage.s99.success")                                          # 문장이 없는 키 = 키 글자를 보이지 않고 배너
	assert_str(ov.banner_key()).is_equal("core.ui.success.header")
	ov.show_success("core.ui.status.success", "core.ui.character")
	assert_bool(ov.success_bubble.visible).is_true()
	assert_str(ov.banner_key()).is_empty()
	ov.clear()
	assert_bool(ov.success_bubble.visible).is_false()
