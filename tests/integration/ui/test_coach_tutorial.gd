extends GdUnitTestSuite
## (P4-R — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8 · Q-P4-5·Q-P4-16·Q-P4-17) **튜토리얼 진행 · 새 블록 카드 · 퍼즐 → 보상 요청**을
## 실제 W1(`modules/adventure_island` s01·s02)·실제 셸 퍼즐 화면·실제 실행 엔진·실제 입력(Viewport.push_input 누름)으로 본다:
##   ① s01: 새 블록 카드(move_forward — 스테이지 맥락 키 s01.new_block) → 닫으면 seen_blocks 기록 → 코치 t1(구멍 = 팔레트 앞으로 가기 타일 ·
##     어두운 곳 누름은 막힘 · 구멍 안 타일 누름은 들어감 — block_added) → t2 → t3(실행 단추) → 실행 시작 → t4(대상 없음 = 말풍선만) →
##     성공 = 튜토리얼 끝 + seen_tips "tutorial:<stage>" → GameManager RESULT → 배너 1.2 s 뒤 보상 요청(overlay_requested reward {stage_id}).
##   ② s02(다음 단계 T10): 새 블록 카드 = 돌기 둘(한 카드) → 코치 t1이 실행 끝을 기다리는 동안 일부러 못 가는 실행이 실패로 끝나도
##     **실패 패널을 띄우지 않는다**(Q-P4-16) → t2로 넘어감. 건너뛰기 → 끝 기록 → 같은 실패 실행이 이제는 실패 패널을 띄운다(대조).
##   ③ 한 단계 첫 코치 말풍선: 처음 한 단계 → 말풍선(대상 = 한 단계 단추) → [다음] 닫기 → 두 번째에는 없음(seen_tips step_mode).
##   ④ 안내 = 본 기록만(Q-R1 되돌림 — Queen D-086 · P4-FP RB-03): 본 기록(seen_blocks·seen_tips)이 있으면 섬 첫 진입 기록이 없어도 카드·코치 없음
##     (없을 때 뜨는 쪽은 test_fp_coach_keyboard.gd RB-03).
##   ⑤ presets 이름 일치(Queen D-076 Q-S10): CoachOverlay.TARGETS == presets.json tutorial_targets · 화면 해석기가 모든 이름을 푼다.
## **실물**: 셸 전부(App.boot·SceneManager PUZZLE·UIManager·InputManager)·W1 모듈(ResModuleSource)·StageManager·평가 사슬·GameManager·
##   CodingEditorScreen·PuzzleStage(절차 리그)·ExecutionController·ProgressionService·SaveManager. **대역**: TestServices(InMemory 저장·FakeClock 등).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const WORLD: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const S03: StringName = &"adventure_island.s03"
const WAIT_MAX_MS: int = 20000

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null
var _requests: Array = []


func before_test() -> void:
	_requests.clear()
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)


func after_test() -> void:
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 1.0)
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 시험 씬 → T7 → 퍼즐 화면(실제 SceneManager PUZZLE). entered = 그 섬에 들어온 기록(허브 첫 진입이 하는 것)을 먼저 남길지 — 안내와는 무관(RB-03)
func _enter(stage_id: StringName, entered: bool = true) -> bool:
	if entered:
		_sh.services.progression.mark_world_entered(WORLD)
	var game: GameManager = _sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _sh.idle()
	if not game.enter_stage(stage_id).ok:
		return false
	await _sh.idle()
	return await _bind_screen()


func _bind_screen() -> bool:
	_screen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	if _screen == null or stage == null:
		return false
	stage.get_camera_rig().skip_intro()
	if not _screen.overlay_requested.is_connected(_on_request):
		_screen.overlay_requested.connect(_on_request)
	await _sh.frames(3)
	return true


func _on_request(id: StringName, args: Dictionary) -> void:
	_requests.append([String(id), args.duplicate()])


func _controller() -> ExecutionController:
	return _screen.get_controller()


func _ui_state(key: String) -> Array:
	var v: Variant = _sh.services.save.get_progress_view().get_ui_state().get(key, [])
	return v as Array if v is Array else []


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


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
		await _sh.frames(1)
	await _sh.frames(3)


# ------------------------------------------------------------------ 시험

## ① s01 전체: 새 블록 카드 → 코치 t1~t4(실제 누름) → 성공 → 튜토리얼 끝 기록 → RESULT → 보상 요청
func test_s01_new_block_card_then_tutorial_then_reward_request() -> void:
	assert_bool(await _enter(S01)).override_failure_message("puzzle did not open").is_true()
	# 새 블록 카드(모달 — 이 화면 자식)
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).override_failure_message("new block card did not open").is_not_null()
	assert_array(Array(card.block_ids())).is_equal(["move_forward"])
	assert_array(Array(card.sentence_keys())).is_equal(["adventure_island.stage.s01.new_block"])     # 스테이지 맥락 키 우선(Q-P4-17)
	assert_bool(_screen.tutorial.is_active()).is_false()                                            # 카드가 먼저
	await _click(card.ok_button())
	assert_bool(is_instance_valid(_screen.new_block_card)).is_false()
	assert_bool(_ui_state("seen_blocks").has("move_forward")).is_true()
	# 코치 t1: 구멍 = 팔레트 "앞으로 가기" 타일
	assert_bool(_screen.tutorial.is_active()).is_true()
	assert_int(_screen.tutorial.current_index()).is_equal(0)
	assert_str(_screen.coach.current_text_key()).is_equal("adventure_island.tutorial.s01.1")
	var tile: Control = _screen.editor.palette_tile(&"move_forward")
	assert_object(_screen.coach.current_target()).is_same(tile)
	assert_bool(_screen.coach.hole_rect().has_area()).is_true()
	# 어두운 곳(속도 단추 — 누르면 배속이 바뀌는 단추)을 누르면 막힌다 — 배속 그대로
	var speed: float = _screen.control_bar.get_speed()
	await _click(_screen.control_bar.speed_button)
	assert_float(_screen.control_bar.get_speed()).is_equal(speed)
	assert_int(_controller().get_state()).is_equal(ExecutionController.State.IDLE)
	assert_int(_screen.tutorial.current_index()).is_equal(0)
	# 구멍 안 타일 누름 → 블록이 들어감(block_added) → t2 → 한 번 더 → t3
	await _click(tile)
	assert_int(_screen.editor.block_count()).is_equal(1)
	assert_int(_screen.tutorial.current_index()).is_equal(1)
	await _click(_screen.editor.palette_tile(&"move_forward"))
	assert_int(_screen.tutorial.current_index()).is_equal(2)
	# 편집기 소리(GAME_DESIGN §10.2): 탭으로 넣기 = 끼움 소리 — 실제 셸 AudioManager가 키를 파일로 풀어 틀었다
	assert_int(_screen.sfx.get_log().count(&"core.sfx.block_snap")).is_equal(2)
	var audio: AudioManager = (_sh.scenes().get_current_content() as PuzzleStage).get_audio()
	assert_object(audio).is_not_null()
	assert_int(audio.played_count(&"core.sfx.block_snap")).is_equal(2)
	# 월드 표현(P4-R): 보드 팔레트 = W1 world.json theme.palette
	var w1: RegisteredWorld = _sh.services.worlds.get_world(WORLD)
	assert_dict((_sh.scenes().get_current_content() as PuzzleStage).get_theme_palette()).is_equal(w1.world.theme.get("palette", {}))
	assert_object(_screen.coach.current_target()).is_same(_screen.control_bar.run_button)
	# t3 → 실행 단추(구멍 안) → run_started → t4: 대상 없음 = 어둡게 하지 않고 말풍선만
	await _click(_screen.control_bar.run_button)
	assert_int(_screen.tutorial.current_index()).is_equal(3)
	assert_bool(_screen.coach.hole_rect().has_area()).is_false()
	for d: Node in _screen.coach.find_children("Dim*", "ColorRect", false, false):
		assert_bool((d as ColorRect).visible).is_false()
	# 성공 → 튜토리얼 끝(seen_tips) → RESULT → 1.2 s 뒤 보상 요청
	assert_bool(await _wait(func() -> bool: return _controller().get_state() == ExecutionController.State.SUCCEEDED)).is_true()
	assert_bool(_screen.tutorial.is_active()).is_false()
	assert_bool(_ui_state("seen_tips").has("tutorial:" + String(S01))).is_true()
	assert_int(_sh.services.game.get_state()).is_equal(GameState.Flow.RESULT)
	assert_bool(await _wait(func() -> bool: return not _requests.is_empty())).override_failure_message("reward was not requested").is_true()
	assert_str(String(_requests[0][0])).is_equal("reward")
	assert_str(String((_requests[0][1] as Dictionary)["stage_id"])).is_equal(String(S01))
	assert_object(_sh.services.game.get_last_grant()).is_not_null()                                  # 보상 화면이 읽을 값이 있다


## ② s02: 돌기 둘 = 카드 하나 · Q-P4-16 — 실행 끝을 기다리는 동안의 실패는 실패 패널 없이 다음 단계 · 건너뛴 뒤에는 실패 패널(대조)
func test_s02_tutorial_waits_run_finished_without_failure_panel() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 3, "attempts": 1}      # s02 열림(앞 스테이지 완료)
	data.ui_state["seen_blocks"] = ["move_forward"]
	assert_bool(await _enter(S02)).override_failure_message("puzzle did not open").is_true()
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).is_not_null()
	assert_array(Array(card.block_ids())).is_equal(["turn_left", "turn_right"])                     # 한 카드에 둘
	assert_array(Array(card.sentence_keys())).is_equal(["adventure_island.stage.s02.new_block"])
	await _click(card.ok_button())
	assert_bool(_screen.tutorial.is_active()).is_true()
	assert_str(String(_screen.tutorial.waiting_for())).is_equal("run_finished")
	assert_bool(_screen.tutorial.suppresses_failure()).is_true()
	await _click(_screen.control_bar.run_button)                                                   # 시작 프로그램(앞으로 2) — 깃발에 못 감
	var advanced: bool = await _wait(func() -> bool: return _screen.tutorial.current_index() == 1)
	assert_bool(advanced).override_failure_message("tutorial did not advance on run_finished (state %s)" % ExecutionController.State.keys()[_controller().get_state()]).is_true()
	assert_int(_controller().get_state()).is_equal(ExecutionController.State.FAILED)
	assert_bool(_screen.board_frame.get_overlay().failure_panel.visible).is_false()                 # Q-P4-16
	assert_object(_screen.coach.current_target()).is_same(_screen.editor.palette_tile(&"turn_right"))
	# 건너뛰기 → 끝 기록 · 같은 실패 실행이 이제는 실패 패널(평소 길)
	await _click(_screen.coach.skip_button())
	assert_bool(_screen.tutorial.is_active()).is_false()
	assert_bool(_ui_state("seen_tips").has("tutorial:" + String(S02))).is_true()
	_screen.control_bar.run_button.pressed.emit()
	var panel_shown: bool = await _wait(_failed_with_panel)
	assert_bool(panel_shown).override_failure_message("failure panel did not show after the tutorial").is_true()


## ③ 한 단계 첫 코치 말풍선: 처음 한 단계 → 말풍선(대상 = 한 단계 단추) → [다음] 닫기 → 기록(step_mode) → 다음 한 단계에는 없음
func test_first_step_mode_coach_bubble_once() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.stages[String(S02)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.ui_state["seen_blocks"] = ["move_forward", "turn_left", "turn_right", "interact"]
	assert_bool(await _enter(S03)).override_failure_message("puzzle did not open").is_true()
	assert_object(_screen.new_block_card).is_null()
	assert_bool(_screen.tutorial.is_active()).is_false()                                            # s03은 tutorial 없음
	_screen.editor.get_program().apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, _at(0)))
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	assert_bool(_screen.is_step_tip_open()).is_true()
	assert_str(_screen.coach.current_text_key()).is_equal("core.editor.coach.step_first")
	assert_object(_screen.coach.current_target()).is_same(_screen.control_bar.step_button)
	assert_bool(_ui_state("seen_tips").has("step_mode")).is_true()
	await _click(_screen.coach.next_button())
	assert_bool(_screen.is_step_tip_open()).is_false()
	assert_bool(_screen.coach.is_showing()).is_false()
	_controller().reset()
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	assert_bool(_screen.coach.is_showing()).is_false()


## ④ 안내 = 본 기록만(Q-R1 되돌림): 섬 첫 진입 기록이 없어도 안내를 띄울 수 있고(guides_allowed), 무엇을 띄울지는 본 기록이 정한다 —
## 블록·튜토리얼을 본 아이면 카드·코치 없음(시험이 안내를 보지 않으려면 이 기록을 준비한다 — 시험 셸 기본 저장은 그대로)
func test_guides_follow_seen_records_only() -> void:
	_mark_seen(S01)
	assert_bool(await _enter(S01, false)).override_failure_message("puzzle did not open").is_true()
	assert_bool(_screen.guides_allowed()).is_true()
	assert_object(_screen.new_block_card).is_null()
	assert_bool(_screen.tutorial.is_active()).is_false()
	assert_bool(_screen.coach.is_showing()).is_false()


## 안내를 이미 본 아이(제품이 카드를 닫고 튜토리얼을 끝낼 때 남기는 같은 기록 — ProgressionService.mark_seen)
func _mark_seen(stage_id: StringName) -> void:
	var prog: ProgressionService = _sh.services.progression
	for b: String in ["move_forward", "turn_left", "turn_right", "interact"]:
		prog.mark_seen(&"block", StringName(b))
	prog.mark_seen(&"tip", TutorialDirector.seen_id(stage_id))
	prog.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)


## ⑤ presets 이름 일치(Q-S10) + 해석기: tutorial_targets 이름 집합 == CoachOverlay.TARGETS · 화면 해석기가 모든 이름을 컨트롤로 푼다
func test_tutorial_targets_match_presets_and_resolve() -> void:
	var presets: PackedStringArray = _sh.services.presets.names(&"tutorial_targets")
	assert_int(presets.size()).is_greater(0)
	var a: Array = Array(presets)
	var b: Array = Array(CoachOverlay.TARGETS)
	a.sort()
	b.sort()
	assert_array(b).is_equal(a)
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 3, "attempts": 1}
	_mark_seen(S02)
	assert_bool(await _enter(S02, false)).is_true()                                                 # 시작 프로그램이 있는 스테이지(program_node 대상) · 안내는 본 아이
	var node_id: String = _screen.editor.get_program().get_main()[0].node_id
	var unresolved: Array = []
	for pattern: String in CoachOverlay.TARGETS:
		var concrete: String = pattern.replace("palette_block:*", "palette_block:move_forward") \
				.replace("program_node:*", "program_node:" + node_id).replace("param_chip:*:*", "param_chip:%s:steps" % node_id)
		assert_bool(_sh.services.presets.has_value(&"tutorial_targets", concrete)).is_true()
		if _screen.coach_target(concrete) == null:
			unresolved.append(concrete)
	assert_array(unresolved).override_failure_message("targets the puzzle screen cannot resolve: %s" % str(unresolved)).is_empty()
	assert_object(_screen.coach_target("no_such_target")).is_null()                                # 모르는 값 = 말풍선만


func _failed_with_panel() -> bool:
	return _controller().get_state() == ExecutionController.State.FAILED and _screen.board_frame.get_overlay().failure_panel.visible


static func _at(index: int) -> SlotAddress:
	var at := SlotAddress.new()
	at.parent_id = ""
	at.slot = &"main"
	at.index = index
	return at
