extends GdUnitTestSuite
## (P8-M — BUG-0117 · UI_UX_SPEC §6.14 "NPC 한마디 = 말풍선" · CODING_ENGINE §8.5) 퍼즐 보드의 NPC가 하는 말이 **글로** 보인다. 고치기 전에는 목소리와 몸짓만 있어서,
## 소포 없이 NPC 앞에서 손을 쓴 아이가 왜 안 되는지 말로 듣지 못했다(글은 ko · en 모두 이미 있었다).
## ① 실제 실행(「실행」 클릭): 빈손이면 부탁하는 말 + 그 NPC의 이름 · 얼굴 색, 건네면 "고마워!" — W1 s09 · s11 · W3 s08
## ② 언제까지: 1.2 s ÷ 배속 · 한 단계 모드 = 다음 단계까지 · 부탁하는 말로 끝난 실패 = 실패 패널이 있는 동안(처음 자리로 · 다음 실행에서 사라짐)
## ③ 자리: NPC가 나오는 스테이지 전부 × Compact · Regular × (ko · en 보통 · 큰 글자, xx 큰 글자) × 보코가 설 수 있는 NPC 옆 칸 × (보통 · 실패 패널 · 한 단계 칩 · 힌트 카드 ·
##    성공 말풍선): 말이 잘리지 않고 보드 안에 있으며 보코 · 그 NPC · 다른 표시를 덮지 않는다. 실패 패널 옆에도 언제나 자리가 있다(판이 비킨다 —
##    BoardRoom. 전에는 1280×720 · en · 큰 글자 · W3 s08에서 패널을 접어야 돌아왔다)
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · BoardOverlay · BoardPresenter · 평가 사슬. **대역**: TestServices · (③) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const S09: StringName = &"adventure_island.s09"
const S11: StringName = &"adventure_island.s11"
const W3_S08: StringName = &"mystery_forest.s08"
const SCREENS: Dictionary = {"compact": Vector2(1280.0, 720.0), "regular": Vector2(1920.0, 1080.0)}
const AWAY_MAX: int = 42                  # 꼬리 없이 떨어져 놓인 장면 수(1280×720에서 실패 패널이 NPC까지 덮은 때)
const LOOKS: Array = [["ko", "normal"], ["en", "normal"], ["ko", "large"], ["en", "large"], ["xx", "large"]]

var _p: P4Shell = null
var _sh: ShellFixture = null


func after_test() -> void:
	var sh: ShellFixture = _p.sh if _p != null else _sh
	if sh == null:
		return
	if _p != null and sh.services != null:
		_p.set_speed(1.0)
	sh.services.localization.set_locale("ko")
	sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	sh.ui().apply_text_size("normal")
	var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
	await sh.close()
	_p = null
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open() -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))


func _enter(stage_id: StringName, program: Dictionary, speed: float) -> void:
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).is_true()
	_p.set_speed(speed)


## 스테이지 데이터의 해답 하나(solution_id)
func _solution(stage_id: StringName, solution_id: String) -> Dictionary:
	for w: String in ["adventure_island", "mystery_forest"]:
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s.json" % [w, String(stage_id).get_slice(".", 1)]))
		if String(doc["stage_id"]) == String(stage_id):
			for sol: Dictionary in doc["reference_solutions"]:
				if String(sol["solution_id"]) == solution_id:
					return sol["program"]
	return {}


func _click(c: Control) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = c.get_global_rect().get_center()
		ev.global_position = ev.position
		get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


## 보드 위에 **그려진** 글 가운데 이 말이 있는가(줄바꿈은 띄어쓰기로) — 어느 노드가 그리는지는 묻지 않는다
func _on_board(text: String) -> bool:
	for n: Node in _overlay().find_children("*", "Label", true, false):
		var l := n as Label
		if l.is_visible_in_tree() and l.get_parent_control().modulate.a > 0.0 and l.text.replace("\n", " ") == text:
			return true
	return false


func _ms() -> int:
	return Time.get_ticks_msec()


## 다음 말이 보일 때까지 → 그 말이 사라질 때까지(ms, 상한 max_ms). 안 보이면 −1
func _shown_ms(text: String, max_ms: int) -> int:
	if not await _p.wait_until(func() -> bool: return _on_board(text), 15000):
		return -1
	var t0: int = _ms()
	await _p.wait_until(func() -> bool: return not _on_board(text), max_ms)
	return _ms() - t0


# ------------------------------------------------------------------ ① · ②

## @test-id BUG-0117
## ①
func test_the_npc_says_in_words_what_is_missing() -> void:
	await _open()
	for row: Array in [[S09, "fail_empty_hands", "빵 바구니를 먼저 챙겨 오렴.", "솔 할머니"], [W3_S08, "fail_no_pickup", "등불 소포를 먼저 챙겨 와 줘!", "반디"]]:
		await _enter(row[0], _solution(row[0], row[1]), 3.0)
		await _click(_p.screen.control_bar.run_button)
		var said: bool = await _p.wait_until(func() -> bool: return _on_board(String(row[2])) or _p.controller().get_state() == ExecutionController.State.FAILED, 15000)
		assert_bool(said and _on_board(String(row[2]))).override_failure_message("%s: the NPC never said \"%s\" on the board (%s)" % [row[0], row[2], _p.state_name()]).is_true()
		assert_bool(_on_board(String(row[3]))).override_failure_message("%s: nobody can tell who speaks" % row[0]).is_true()
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()


func test_the_npc_says_thanks() -> void:
	await _open()
	for sid: StringName in [S09, S11, W3_S08]:
		await _enter(sid, _p.reference_program(sid), 3.0)
		await _click(_p.screen.control_bar.run_button)
		assert_bool(await _p.wait_until(func() -> bool: return _on_board("고마워!"), 20000)).override_failure_message("%s: no thanks (%s)" % [sid, _p.state_name()]).is_true()
		assert_str(_overlay().npc_bubble.speaker_key()).is_equal({S09: "adventure_island.npc.npc_sol.name", S11: "adventure_island.npc.npc_lumi.name",
				W3_S08: "mystery_forest.npc.npc_bandi.name"}[sid])
		assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
		await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		_p.sh.ui().close_modal(&"reward")
		await _p.idle()


## ② 실행 중: 1.2 s ÷ 배속(말한 뒤에도 할 일이 남은 프로그램)
func test_the_words_follow_the_speed() -> void:
	var program: Dictionary = _solution(S09, "fail_empty_hands").duplicate(true)
	for i: int in range(6):
		(program["main"] as Array).append({"node_id": "n%d" % (20 + i), "block_id": "turn_left"})
	program["next_node_seq"] = 40
	await _open()
	for speed: float in [1.0, 2.0]:
		await _enter(S09, program, speed)
		await _click(_p.screen.control_bar.run_button)
		var ms: int = await _shown_ms("빵 바구니를 먼저 챙겨 오렴.", 5000)
		var want: float = 1000.0 * UiTokens.WARNING_SEC / speed
		assert_float(float(ms)).override_failure_message("speed %.0f: shown for %d ms, expected about %.0f" % [speed, ms, want]).is_between(want - 60.0, want + 400.0)
		assert_int(_p.controller().get_state()).override_failure_message("the program ended too early to see it").is_not_equal(ExecutionController.State.FAILED)
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()


## ② 한 단계 모드: 다음 단계를 누를 때까지
func test_in_step_mode_the_words_wait_for_the_next_step() -> void:
	var program: Dictionary = _solution(S09, "fail_empty_hands").duplicate(true)
	(program["main"] as Array).append({"node_id": "n20", "block_id": "turn_left"})
	program["next_node_seq"] = 40
	await _open()
	await _enter(S09, program, 3.0)
	var line: String = "빵 바구니를 먼저 챙겨 오렴."
	for i: int in range(12):
		await _click(_p.screen.control_bar.step_button)
		await _p.wait_until(func() -> bool: return _on_board(line) or _p.controller().get_state() == ExecutionController.State.PAUSED, 5000)
		await _p.wait_state(ExecutionController.State.PAUSED)
		if _on_board(line):
			break
	assert_bool(_on_board(line)).is_true()
	var t0: int = _ms()
	await _p.wait_until(func() -> bool: return _ms() - t0 > 1500)
	assert_bool(_on_board(line)).override_failure_message("the words left while the child was still on this step").is_true()
	assert_array(Array(_overlay().layout_problems())).is_empty()
	await _click(_p.screen.control_bar.step_button)
	await _p.sh.frames(2)
	assert_bool(_on_board(line)).override_failure_message("the words of the last step are still there").is_false()


## ② 부탁하는 말로 끝난 실패: 실패 패널과 함께 남는다(3배속 — 0.4 s로는 읽을 수 없다). 처음 자리로 = 사라짐
func test_a_run_that_ends_on_the_request_keeps_the_words() -> void:
	await _open()
	await _enter(S09, _solution(S09, "fail_empty_hands"), 3.0)
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	var t0: int = _ms()
	await _p.wait_until(func() -> bool: return _ms() - t0 > 1500)
	assert_bool(_overlay().failure_panel.visible).is_true()
	assert_bool(_on_board("빵 바구니를 먼저 챙겨 오렴.")).is_true()
	assert_array(Array(_overlay().layout_problems())).is_empty()
	await _click(_p.screen.control_bar.reset_button)
	await _p.sh.frames(2)
	assert_bool(_on_board("빵 바구니를 먼저 챙겨 오렴.")).is_false()


# ------------------------------------------------------------------ ③

func test_the_words_never_cover_anything() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)      # (D-193 검토) 카드를 비키는 판이 미끄러지지 않고 바로 — 자리는 같고, 재는 때마다 기다리지 않게
	var problems: Array = []
	L.register_module_pseudo(_sh, "res://modules", problems)
	var seen: int = 0
	var no_place: Dictionary = {}
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			for npc: Dictionary in (st.to_dict().get("entities", []) as Array).filter(func(e: Dictionary) -> bool: return String(e.get("type", "")) == "npc"):
				var shipped: bool = Shipped.has(w.module_id)             # 셈과 실측 상한은 출시 섬만, 말이 가리는지는 모든 섬
				seen += 1 if shipped else 0
				await _walk_around(st, npc, problems, no_place if shipped else {})
	print("NPC_BUBBLE_NO_PLACE %s" % str(no_place))
	assert_int(int(no_place.get("away from the NPC", 0))).override_failure_message("more words than before stand away from their NPC").is_less_equal(AWAY_MAX)
	assert_int(int(no_place.get("until folded", 0))).override_failure_message("scenes that have no room next to the failure panel").is_equal(0)      # (D-193 검토) 판이 비켜 준 뒤로는 없다(전에는 en · 큰 글자에서 넷)
	assert_int(seen).override_failure_message("a new NPC stage — look at it, then change this number").is_equal(3)
	assert_array(problems).override_failure_message(L.summary(problems)).is_empty()


func _walk_around(st: StageDefinition, npc: Dictionary, problems: Array, no_place: Dictionary) -> void:
	var screen: CodingEditorScreen = L.open_screen(_sh, L.stage_session(_sh, st))
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	await _sh.frames(1)
	var ov: BoardOverlay = screen.board_frame.get_overlay()
	var view: BoardView = (screen.get_3d_host().get_child(0) as PuzzleStage).get_presenter().get_board_view()
	var at: Vector2i = EntityView.cell_of(npc["cell"])
	for mode: String in SCREENS.keys():
		screen.size = SCREENS[mode]
		for look: Array in LOOKS:
			_sh.ui().apply_text_size(String(look[1]))
			_sh.services.localization.set_locale(String(look[0]))
			await _sh.frames(2)
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				if view.get_tile(at + d) == BoardView.VOID_TILE or not Rect2i(Vector2i.ZERO, view.get_board_size()).has_point(at + d):
					continue
				for line: String in [String((npc["params"] as Dictionary)["line_key"]), "core.dialog.npc_thanks"]:
					for with: String in ["", "failure", "step", "hint", "success"]:
						var tag: String = "%s/%s/%s/%s Boko %s %s %s" % [st.stage_id, mode, look[0], look[1], at + d, line.get_slice(".", 3), with]
						ov.clear()
						ov.hide_hint()
						ov.reset_failure_streak()
						ov.set_actor_cell(at + d)
						if with == "failure":                                      # 실제 차례: 말이 먼저, 패널이 그다음
							ov.failure_panel.visible = false
							ov.show_npc_line(String(npc["id"]), line)
							_stage_the_scene(ov, screen, with)
							await get_tree().create_timer(BoardOverlay.NPC_SETTLE_SEC + 0.03).timeout
						else:
							_stage_the_scene(ov, screen, with)
							ov.show_npc_line(String(npc["id"]), line)
						await _sh.frames(2)                                      # 상자들이 제 크기를 찾은 뒤(아이가 보는 모습)
						if not ov.npc_bubble.visible and with == "failure":              # 패널이 보드를 거의 다 덮은 작은 화면 — 접으면 돌아온다
							no_place["until folded"] = int(no_place.get("until folded", 0)) + 1
							ov.fold_failure()
							await _sh.frames(2)
						if not ov.npc_bubble.visible:
							no_place[with] = int(no_place.get(with, 0)) + 1
							if with != "hint" and look[0] != "xx":
								problems.append("%s: no place for the words" % tag)
							continue
						if int(ov.npc_bubble.get("_side")) == NpcBubble.NO_TAIL:
							no_place["away from the NPC"] = int(no_place.get("away from the NPC", 0)) + 1
							if mode == "regular" and with != "hint" and (Shipped.has_stage(st.stage_id) or look[0] != "xx"):   # 끼운 섬은 실제 언어만(xx = 늘인 가짜 글)
								problems.append("%s: the words stand away from the NPC although there is room" % tag)
						problems.append_array(_problems(ov, tag, look[0] == "xx"))
	_sh.ui().apply_text_size("normal")
	_sh.services.localization.set_locale("ko")
	_sh.ui().pop()
	await _sh.frames(1)


func _stage_the_scene(ov: BoardOverlay, screen: CodingEditorScreen, with: String) -> void:
	match with:
		"failure":
			var e := FailureExplanation.new()
			e.code = &"goals_not_met"
			e.message_key = "core.fail.goals_not_met.deliver"
			e.message_args = {"item": tr("core.mechanic.package.name"), "npc": tr("core.mechanic.npc.name")}
			e.tip_key = "core.fail.goals_not_met.deliver.hint"
			e.mark_cells = [ov.get("_actor_cell")]                             # 실제 실행과 같은 꼴(단추 셋 · 표시 칸 = 보코)
			e.suggest = {"try_step": true, "hint_level": 1}
			ov.show_failure(e)
		"step":
			var info := StepInfo.new()
			info.actor = {"inventory": {"package": 1, "gem": 2}}
			ov.show_step_info(info)
		"hint":
			ov.show_hint(1, 3, String((screen.get("_hints") as Array)[0]["text_key"]))
		"success":
			screen.show_success_line()


func _problems(ov: BoardOverlay, tag: String, pseudo: bool) -> Array:
	var out: Array = []
	for p: String in ov.layout_problems():
		out.append("%s: %s" % [tag, p])
	var text: Label = ov.npc_bubble.find_child("Text", true, false) as Label
	if text.get_visible_line_count() < text.get_line_count() or text.size.x < text.get_minimum_size().x - 0.5:
		out.append("%s: the words are cut" % tag)
	if not pseudo and text.get_line_count() != text.text.count("\n") + 1:
		out.append("%s: a word was broken: %s" % [tag, text.text.c_escape()])
	var r := Rect2(ov.npc_bubble.position, ov.npc_bubble.size)
	for who: Array in [["Boko", ov.get("_actor_cell")], ["the NPC", ov.get("_npc_cell")]]:
		var at: Vector2 = ov.marks.cell_point(who[1]) as Vector2
		var px: float = ov.marks.cell_px(who[1])
		if r.intersects(Rect2(at - Vector2(px * 0.3, px * 0.9), Vector2(px * 0.6, px * 1.2))):
			out.append("%s: hides %s" % [tag, who[0]])
	return out
