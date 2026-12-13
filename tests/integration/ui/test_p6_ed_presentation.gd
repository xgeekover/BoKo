extends GdUnitTestSuite
## (P6-ED 단계 1a — 계획 ID 없음) 새 블록 카드 연출 자리 · 🔊 끼우기 자리 · 다시 보여 주기 API를 **실제 셸 퍼즐 화면 + 실제 W1 모듈 + 실제 입력**으로 본다.
##   ⑥ 새 블록 카드(N-ED-07): 블록마다 그림 자리(Demo) — 그림 제공자(AR 몫, 여기서는 시험 대역 Callable)가 준 그림이 그 자리에 · 움직임 줄이기 값이 제공자에게
##      간다 · 제공자가 없으면 자리는 숨고 카드는 예전 그대로. 「알았어!」 → 팔레트의 그 블록 타일에 "NEW" 리본 · 움직임 있으면 날아가는 그림(400 ms — 카드
##      블록 자리에서 타일 자리로) · 움직임 줄이기면 날지 않음 · 그 블록을 처음 넣으면 리본이 사라짐(다른 새 블록 리본은 그대로).
##   ⑦ 🔊 자리(N-ED-08 · 1b CR-AX-2): 미션 패널 · 힌트 카드 · 실패 패널마다 SpeakSlot — AX SpeakButton이 끼워져 있고 음성 포트가 없으면(셸 기본 — 조립은
##      I0) 단추·자리 숨김 · 읽을 문장 = 그 패널에 **지금 그려진** 번역 문장 · (따로 만든 자리에 대역 단추를 끼우면) 단추가 보일 때만 자리가 보임.
##      단추가 보일 때의 읽기·키보드는 test_p6_ed_1b.gd.
##   ⑧ 다시 보여 주기(N-ED-09 — OD-15 c): 기준 해답으로 성공 → 보상 뒤 start_replay() = 처음 보드에서 같은 프로그램을 다시 움직임(started_by replay ·
##      exploration) · 평가 신호 없음 · 저장 기록(스테이지 기록 · 통계 · 코인 · XP · 업적) 그대로 · 끝 = "해냈어!" 배너만(§6.12 — 보상 화면 없음 · 1b Q-ED-1 색종이 없음) · 실행 중에는 거절.
## **실물**: 셸 전부 · 실제 W1 모듈 · StageManager · CodingEditorScreen · BlockEditor · PaletteView · NewBlockCard · BoardOverlay · HintCard · FailurePanel ·
##   MissionPanel · ExecutionController. **대역**: TestServices(InMemory 저장 · FakeClock) · 그림 제공자 Callable(AR 그림 대신 ColorRect) · 🔊 단추(Button —
##   AX 위젯 대신).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const WORLD: StringName = &"adventure_island"
const S02: StringName = &"adventure_island.s02"
const S04: StringName = &"adventure_island.s04"
const WAIT_MAX_MS: int = 20000

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null
var _evaluated: int = 0
var _demo_calls: Array = []


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)
	_evaluated = 0
	_demo_calls = []


func after_test() -> void:
	NewBlockCard.demo_provider = Callable()
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 1.0)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.services.stage_manager.allow_locked = false
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _enter(stage_id: StringName, seen_blocks: Array) -> bool:
	_sh.services.progression.mark_world_entered(WORLD)
	_sh.services.save.get_data().ui_state["seen_blocks"] = seen_blocks
	_sh.services.save.get_data().ui_state["seen_tips"] = ["tutorial:" + String(stage_id), "step_mode"]
	_sh.services.stage_manager.allow_locked = true
	var game: GameManager = _sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _sh.idle()
	if not game.enter_stage(stage_id).ok:
		return false
	await _sh.idle()
	_screen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	if _screen == null or stage == null:
		return false
	stage.get_camera_rig().skip_intro()
	_sh.services.stage_manager.stage_evaluated.connect(func(_r: StageResult, _g: RewardGrant) -> void: _evaluated += 1)
	await _sh.frames(3)
	return true


func _all_blocks_but(skip: Array) -> Array:
	var out: Array = []
	for d: BlockDefinition in _sh.services.blocks.get_all():
		if not skip.has(String(d.block_id)):
			out.append(String(d.block_id))
	return out


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	await _sh.frames(1)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(3)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(2)


func _ctl() -> ExecutionController:
	return _screen.get_controller()


func _demo(block_id: StringName, reduce_motion: bool) -> Control:
	_demo_calls.append([String(block_id), reduce_motion])
	var r := ColorRect.new()
	r.name = "FakeDemo_" + String(block_id)
	r.color = Color(0.2, 0.6, 0.9)
	r.custom_minimum_size = Vector2(120.0, 90.0)
	return r


static func _find(n: Node, cls: String) -> Node:
	if n.get_class() == cls or (n.get_script() != null and (n.get_script() as Script).get_global_name() == cls):
		return n
	for c: Node in n.get_children():
		var f: Node = _find(c, cls)
		if f != null:
			return f
	return null


static func _slot_in(n: Node) -> SpeakSlot:
	return n.find_child("SpeakSlot", true, false) as SpeakSlot


# ------------------------------------------------------------------ ⑥ 새 블록 카드 연출 자리

## W1 s02(새 블록 = 왼쪽·오른쪽 돌기 둘): 그림 제공자가 있으면 블록마다 Demo 자리에 그 그림(보임 · 카드 안) · 제공자는 움직임 줄이기 값을 받음 →
## 「알았어!」(Enter) → 두 타일에 "NEW" 리본(번역 글) · 날아가는 그림 둘이 타일 쪽으로 · 400 ms 뒤 사라짐 → 왼쪽 돌기를 넣으면 그 리본만 사라짐
func test_new_block_card_demo_slot_ribbon_and_fly() -> void:
	NewBlockCard.demo_provider = _demo
	assert_bool(await _enter(S02, _all_blocks_but(["turn_left", "turn_right"]))).override_failure_message("puzzle did not open").is_true()
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).override_failure_message("new block card did not open").is_not_null()
	await _sh.frames(2)
	var slots: Array[Control] = card.demo_slots()
	assert_int(slots.size()).is_equal(2)
	for s: Control in slots:
		assert_bool(s.is_visible_in_tree()).override_failure_message("demo slot hidden: %s" % s.get_path()).is_true()
		assert_int(s.get_child_count()).is_equal(1)
		assert_bool(card.get_global_rect().encloses(s.get_global_rect()) or card.get_node(^"Card") == null).is_true()
	assert_array(_demo_calls).is_equal([["turn_left", false], ["turn_right", false]])
	var ok: Button = card.ok_button()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(ok)
	var from: Dictionary = card.preview_rects()
	await _key(KEY_ENTER)
	assert_bool(is_instance_valid(_screen.new_block_card)).is_false()
	var pv: PaletteView = _screen.editor.palette_view
	assert_array(Array(pv.fresh_ids())).contains_exactly_in_any_order(["turn_left", "turn_right"])
	var tile_l: BlockView.Part = _screen.editor.palette_tile(&"turn_left") as BlockView.Part
	var rib: Control = tile_l.get_node_or_null(^"NewRibbon") as Control
	assert_object(rib).override_failure_message("no NEW ribbon on the turn_left tile").is_not_null()
	var rib_label: Label = rib.find_child("*", true, false) as Label
	assert_str(rib_label.atr(rib_label.text)).is_equal(TranslationServer.translate("core.editor.new_block.ribbon"))
	assert_bool(tile_l.get_global_rect().encloses(rib.get_global_rect())).override_failure_message("ribbon %s outside tile %s" % [rib.get_global_rect(), tile_l.get_global_rect()]).is_true()
	var ghosts: Array[Control] = _screen.editor.fly_ghosts()
	assert_int(ghosts.size()).override_failure_message("no fly-in ghosts").is_equal(2)
	var g0: Control = ghosts[0]
	var start: Rect2 = g0.get_global_rect()
	assert_bool(start.intersects((from["turn_left"] as Rect2).grow(48.0)) or start.intersects((from["turn_right"] as Rect2).grow(48.0))) \
			.override_failure_message("ghost starts at %s, card blocks %s" % [start, from]).is_true()
	assert_bool(await _wait(func() -> bool: return _screen.editor.fly_ghosts().is_empty())).override_failure_message("ghosts never landed").is_true()
	# 처음 넣기 = 그 리본만 사라짐
	await _click(_screen.editor.palette_tile(&"turn_left"))
	assert_array(Array(pv.fresh_ids())).is_equal(["turn_right"])
	assert_object((_screen.editor.palette_tile(&"turn_left") as Control).get_node_or_null(^"NewRibbon")).is_null()
	assert_object((_screen.editor.palette_tile(&"turn_right") as Control).get_node_or_null(^"NewRibbon")).is_not_null()


## 움직임 줄이기: 제공자에게 true · 날아가는 그림 없음 · 리본은 그대로 · 그림이 없으면(제공자가 null) Demo 자리는 숨음(1b — 대역 없으면 AR 그림:
## test_p6_ed_1b.gd)
func test_new_block_card_respects_reduce_motion_and_hides_empty_slot() -> void:
	NewBlockCard.demo_provider = _demo
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	assert_bool(await _enter(S02, _all_blocks_but(["turn_left", "turn_right"]))).is_true()
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).is_not_null()
	assert_array(_demo_calls).is_equal([["turn_left", true], ["turn_right", true]])
	await _click(card.ok_button())
	assert_int(_screen.editor.fly_ghosts().size()).override_failure_message("reduce_motion still flies").is_equal(0)
	assert_array(Array(_screen.editor.palette_view.fresh_ids())).contains_exactly_in_any_order(["turn_left", "turn_right"])
	# 그림 없음(제공자가 null — 예전 카드 그대로, 자리 숨김)
	NewBlockCard.demo_provider = func(_id: StringName, _rm: bool) -> Control: return null
	var bare := NewBlockCard.new()
	bare.setup(_sh.services, {"block_ids": ["turn_left"], "stage_id": String(S02)})
	add_child(bare)
	await _sh.frames(2)
	var s: Array[Control] = bare.demo_slots()
	assert_int(s.size()).is_equal(1)
	assert_bool(s[0].visible).override_failure_message("empty demo slot is visible").is_false()
	assert_int(s[0].get_child_count()).is_equal(0)
	bare.queue_free()
	await _sh.frames(1)


# ------------------------------------------------------------------ ⑦ 🔊 자리

## 미션 패널 · 힌트 카드 · 실패 패널: 자리 = AX SpeakButton이 끼워짐 · 음성 포트 없음 = 숨김 · 읽을 문장 = 그려진 번역 문장(키가 아님 · 비지 않음) ·
## 따로 만든 자리에 대역 단추를 끼우면 단추가 보일 때만 자리가 보임
func test_speak_slots_carry_the_drawn_text() -> void:
	assert_bool(await _enter(S04, _all_blocks_but([]))).is_true()
	# 미션 패널
	_screen.top_bar.mission_pressed.emit()
	await _sh.idle(3)
	var panel: MissionPanel = _find(get_tree().root, "MissionPanel") as MissionPanel
	assert_object(panel).is_not_null()
	var ms: SpeakSlot = _slot_in(panel)
	assert_object(ms).override_failure_message("mission panel has no SpeakSlot").is_not_null()
	assert_bool(ms.visible).is_false()
	assert_bool(ms.is_mounted()).is_true()
	assert_object(ms.button() as SpeakButton).override_failure_message("mission slot holds no SpeakButton").is_not_null()
	assert_bool(ms.button().visible).override_failure_message("🔊 shown without a speech port").is_false()
	var st: StageDefinition = _sh.services.worlds.get_stage(S04)
	assert_str(ms.spoken_text()).contains(TranslationServer.translate(st.briefing_key))
	assert_str(ms.spoken_text()).not_contains(st.briefing_key)
	var loose := SpeakSlot.new(func() -> String: return "")
	add_child(loose)
	var fake := Button.new()
	fake.name = "FakeSpeak"
	loose.mount(fake)
	assert_bool(loose.visible).is_true()
	assert_object(loose.button()).is_same(fake)
	fake.visible = false
	assert_bool(loose.visible).override_failure_message("slot stays when the button hides (no voices)").is_false()
	loose.queue_free()
	await _key(KEY_ESCAPE)
	await _sh.idle(2)
	# 힌트 카드
	var overlay: BoardOverlay = _screen.board_frame.get_overlay()
	await _click(_screen.control_bar.hint_button)
	assert_bool(overlay.hint_card.is_visible_in_tree()).is_true()
	var hs: SpeakSlot = _slot_in(overlay.hint_card)
	assert_object(hs).override_failure_message("hint card has no SpeakSlot").is_not_null()
	assert_bool(hs.visible).is_false()
	assert_object(hs.button() as SpeakButton).is_not_null()
	var hint_key: String = ""
	for h: Variant in st.to_dict().get("hints", []):
		if int((h as Dictionary).get("level", 0)) == 1:
			hint_key = String((h as Dictionary).get(CodingEditorScreen.HINT_KEY_FIELD, ""))
	assert_str(hint_key).is_not_empty()
	assert_str(hs.spoken_text()).is_equal(TranslationServer.translate(hint_key))
	await _click(overlay.hint_card.close_button)
	# 실패 패널: 앞으로 한 번만 → 목표 미달
	await _click(_screen.editor.palette_tile(&"move_forward"))
	await _click(_screen.control_bar.run_button)
	assert_bool(await _wait(func() -> bool: return overlay.failure_panel.visible)).override_failure_message("no failure panel").is_true()
	var fs: SpeakSlot = _slot_in(overlay.failure_panel)
	assert_object(fs).override_failure_message("failure panel has no SpeakSlot").is_not_null()
	assert_bool(fs.visible).is_false()
	assert_object(fs.button() as SpeakButton).is_not_null()
	var said: String = fs.spoken_text()
	assert_str(said).is_not_empty()
	assert_str(said).not_contains("core.")
	for l: Node in [overlay.failure_panel.find_child("Cheer", true, false), overlay.failure_panel.find_child("Message", true, false)]:
		var lab: Label = l as Label
		assert_str(said).contains(lab.text)


# ------------------------------------------------------------------ ⑧ 다시 보여 주기

## W1 s04 기준 해답으로 성공(평가 1번 · 저장 기록) → start_replay() = 처음 보드에서 다시 움직임(started_by replay · exploration · 편집 잠금) →
## 끝(목표 충족) = "해냈어!" 배너(core.ui.success.header) · 평가 신호 없음 · 저장 기록 그대로 · 보상 요청 없음. 실행 중에는 거절(false)
func test_replay_moves_again_without_evaluation() -> void:
	assert_bool(await _enter(S04, _all_blocks_but([]))).is_true()
	var sol: Dictionary = {}
	for r: Variant in _sh.services.worlds.get_stage(S04).reference_solutions():
		if String((r as Dictionary).get("solution_id", "")) == "par":
			sol = (r as Dictionary)["program"]
	assert_dict(sol).is_not_empty()
	assert_bool(ProgramFill.fill(_screen.editor.get_program(), sol).ok).is_true()
	await _sh.frames(3)
	assert_bool(_screen.start_replay()).override_failure_message("replay before any success should still play (no evaluation)").is_true()
	assert_bool(_screen.start_replay()).override_failure_message("replay while replaying must be refused").is_false()
	_ctl().stop()
	await _sh.frames(2)
	_ctl().reset()
	await _sh.frames(2)
	await _click(_screen.control_bar.run_button)
	assert_bool(await _wait(func() -> bool: return _evaluated == 1 and _ctl().get_state() == ExecutionController.State.SUCCEEDED)) \
			.override_failure_message("par run did not succeed (state %s)" % [_ctl().get_state()]).is_true()
	var overlay: BoardOverlay = _screen.board_frame.get_overlay()
	assert_bool(overlay.is_confetti_playing()).override_failure_message("a real success should throw confetti").is_true()
	var data: SaveData = _sh.services.save.get_data()
	var before: String = JSON.stringify([data.stages.get(String(S04), {}), data.stats, data.coins, data.xp_total, data.achievements])
	var gen0: int = _ctl().get_generation()
	var reward_reqs: Array = []
	_screen.overlay_requested.connect(func(id: StringName, _a: Dictionary) -> void: reward_reqs.append(String(id)))
	assert_bool(await _wait(func() -> bool: return _screen.reward_delay_timer().is_stopped())).is_true()
	await _sh.idle(2)
	if _sh.ui().get_top_screen() != _screen:                           # 보상 화면이 떴으면 닫는다(🎬 단추 = CS 몫 — 닫힌 뒤 부르는 꼴)
		_sh.ui().close_modal(_sh.ui().top_screen_id())
		await _sh.idle(2)
	reward_reqs.clear()
	var finished: Array = []
	_ctl().run_finished.connect(func(rep: RunReport) -> void: finished.append(rep))
	assert_bool(_screen.start_replay()).is_true()
	assert_int(_ctl().get_generation()).is_greater(gen0)
	assert_bool(_screen.editor.is_locked()).override_failure_message("editing not locked during the replay").is_true()
	assert_bool(_screen.is_replaying()).is_true()
	assert_bool(await _wait(func() -> bool: return not finished.is_empty())).override_failure_message("replay never finished").is_true()
	var rep: RunReport = finished[0]
	assert_str(String(rep.started_by)).is_equal("replay")
	assert_bool(rep.exploration).is_true()
	assert_array(["goals_met", "finished"]).override_failure_message("ended_by %s" % rep.ended_by).contains([String(rep.ended_by)])
	assert_object(rep.failure).is_null()
	assert_int(_ctl().get_state()).is_equal(ExecutionController.State.EXPLORED)
	await _sh.frames(3)
	assert_str(_screen.board_frame.get_overlay().banner_key()).is_equal("core.ui.success.header")    # §6.12 — "해냈어!" 배너만
	assert_bool(overlay.is_confetti_playing()).override_failure_message("replay banner threw confetti (Q-ED-1)").is_false()
	assert_int(_evaluated).override_failure_message("replay was evaluated").is_equal(1)
	assert_str(JSON.stringify([data.stages.get(String(S04), {}), data.stats, data.coins, data.xp_total, data.achievements])).override_failure_message("replay changed the save").is_equal(before)
	await _sh.frames(int(UiTokens.BANNER_SEC * 60.0) + 10)
	assert_array(reward_reqs).override_failure_message("replay asked for a reward").not_contains(["reward"])
	assert_bool(_screen.is_replaying()).is_false()
	assert_bool(_screen.editor.is_locked()).is_false()
