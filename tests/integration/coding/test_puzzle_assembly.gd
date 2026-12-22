extends GdUnitTestSuite
## 퍼즐 화면 조립 확인(P3-H 단계 4 — 계획 ID 없음): 화면 ↔ 세션 ↔ 컨트롤러 ↔ 편집기 ↔ 오버레이 연결과 일시정지 메뉴 목적지 규칙(Queen D-061).
## ① 일시정지 메뉴는 목적지 화면이 있는 항목만(SceneManager.SCREEN_ROUTES — 표와 실제 전환이 같은지도. P4: 표에 HUB·WORLD_MAP — P4-G 단계 3) ② 화면이 호스트에 들어온 PuzzleStage의
## 컨트롤러로 연결되고 실행 표시(강조·실행 번호·발자국·경고 "앗!"·실패 패널·둘러보기·검증 말풍선)가 실제 실행에서 나온다
## ③ BlockEditor.show_step_info(AR v0.9.8): 한 단계 중 블록 옆 꼬리표(반복·조건 설명)·변수 띠 지금 값, 처음 자리로 = 지움.
## **실물**: 화면·편집기·오버레이·PuzzleStage·StageSession·컨트롤러·디버거·BoardSimulation·일시정지 메뉴·실제 셸(①의 전환). **대역**: TestServices·
##   견본 모듈 engine_lab·BoardFixtures(③) — 프레임은 퍼즐 리그(puzzle_rig_harness.gd)의 결정적 진행.

const S := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const PAUSE_MENU: String = "res://presentation/menus/pause/pause_menu.tscn"
const PauseMenuScript := preload("res://presentation/menus/pause/pause_menu.gd")

var _h: H = null
var _sh: ShellFixture = null


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message(str(errs)).is_empty()
	if _sh != null:
		await _sh.close()
		_sh = null


# ① D-061 — 목적지 규칙(원칙 그대로: 떠나는 항목은 목적지 화면이 있을 때만). **P4(P4-G 단계 3 — 목적지 집합을 원형으로)**: SceneManager에
#   HUB·WORLD_MAP 경로가 생겼다 → 퍼즐 일시정지 메뉴에 「섬으로」가 보인다(WF-10 — 퍼즐 = 섬으로, 월드맵은 허브 일시정지 항목). 보이는 떠나는 항목은
#   모두 목적지가 표에 있다. 표(SCREEN_ROUTES)가 실제 SceneManager 동작과 같다: 표 안의 WORLD_MAP·HUB 요청은 처리된다(screen_unavailable 0).
#   (P3 기대 = HUB·WORLD_MAP 표 밖 → 두 항목 없음 · 두 요청 screen_unavailable 이었다.)
func test_pause_menu_shows_only_reachable_destinations() -> void:
	for k: Route.Kind in [Route.Kind.MAIN_MENU, Route.Kind.PUZZLE, Route.Kind.TEST_SCENE, Route.Kind.BOOT_ERROR, Route.Kind.HUB,
			Route.Kind.WORLD_MAP]:
		assert_bool(SceneManager.has_destination(k)).override_failure_message(Route.kind_name(k)).is_true()
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
	_h.mount_screen()
	# 떠나는 항목 = 목적지가 있는 것만 — 항목마다 목적지 Route(섬으로 = HUB, 허브에 못 들어가면 WORLD_MAP · 월드맵 = WORLD_MAP)가 표에 있다
	var needs: Dictionary = {&"to_hub": [Route.Kind.HUB, Route.Kind.WORLD_MAP], &"world_map": [Route.Kind.WORLD_MAP]}
	var names: Array[String] = []
	for item: Dictionary in PauseMenuScript.leave_items(_h.services):
		names.append(String(item["name"]))
		for k2: Route.Kind in needs.get(StringName(item["action"]), []):
			assert_bool(SceneManager.has_destination(k2)).override_failure_message("%s needs %s" % [item["name"], Route.kind_name(k2)]).is_true()
	assert_array(names).contains(["ToHub"])
	assert_bool(_h.services.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	var menu: Control = (load(PAUSE_MENU) as PackedScene).instantiate() as Control
	menu.call(&"setup", _h.services, {})
	add_child(menu)
	assert_object(menu.find_child("ToHub", true, false)).override_failure_message("섬으로 must appear once HUB·WORLD_MAP have screens").is_not_null()
	for n: String in ["Resume", "Restart", "Reset", "Settings", "ToMain"]:
		assert_object(menu.find_child(n, true, false)).override_failure_message("pause menu lacks %s" % n).is_not_null()
	menu.queue_free()
	_h.services.game.set_overlay(GameState.Overlay.PAUSED, false)
	# 표 = 실제 전환: 표 안의 WORLD_MAP·HUB(견본 engine_lab 허브)는 SceneManager가 끝까지 처리한다(실패 0)
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(S.FIXTURE_ROOT)]})
	var failed: Array[String] = []
	var finished: Array[String] = []
	_sh.scenes().transition_failed.connect(func(r: Route, _g: int, e: BokoError) -> void: failed.append("%s:%s" % [Route.kind_name(r.kind), e.code]))
	_sh.scenes().transition_finished.connect(func(r: Route, _g: int) -> void: finished.append(Route.kind_name(r.kind)))
	for route: Route in [Route.world_map(), Route.hub(&"engine_lab")]:
		_sh.scenes().request(route)
		await _sh.idle(3)                                                     # 스레드 로딩 끝까지(벽시계 상한 — ShellFixture)
	assert_array(failed).is_empty()
	assert_array(finished).is_equal(["world_map", "hub"])
	_sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	_sh.mem_log.consume(BokoLog.Level.DEBUG, &"scene")



# ② 조립: 화면 = PuzzleStage 컨트롤러 · 실행 강조·실행 번호·발자국 · 비종료 경고 "앗!" 말풍선 · 종료 실패 패널(칸 고리) · 처음 자리로 = 지움
func test_screen_runs_the_stage_controller() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_BLOCKED)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var c: ExecutionController = _h.controller()
	assert_object(screen.get_controller()).is_same(c)
	assert_object(c).is_same(_h.stage_node.get_controller())
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var warned: Array[String] = []
	overlay.warning_bubble.visibility_changed.connect(func() -> void:
		if overlay.warning_bubble.visible:
			warned.append(S.first_key(overlay.warning_bubble)))
	screen.control_bar.run_button.pressed.emit()
	assert_bool(screen.editor.is_locked()).is_true()
	var node_id: String = String((_h.session.get_program().to_dict()["main"] as Array)[0]["node_id"])
	_h.frame()
	assert_bool(screen.editor.block_view(node_id).head.highlight).is_true()          # 지금 블록 강조(세대 대조 뒤)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_array(warned).override_failure_message("no 앗! bubble for the blocked steps").is_not_empty()
	assert_str(warned[0]).starts_with("core.warn.blocked")
	assert_bool(overlay.failure_panel.visible).is_true()                              # 종료 실패(목표 미달) — 실패 패널
	assert_bool(screen.editor.is_locked()).is_false()
	assert_int(screen.control_bar.get_ui_state()).is_equal(ControlBar.UiState.FAILED)
	assert_int(screen.control_bar.get_warning_count()).is_equal(c.get_last_report().warnings.size())
	assert_bool(c.get_last_report().warnings.size() > 0).is_true()
	# 처음 자리로: 보드·표시 지움
	screen.control_bar.reset_pressed.emit()
	_h.frame()
	assert_int(c.get_state()).is_equal(ExecutionController.State.IDLE)
	assert_bool(overlay.failure_panel.visible).is_false()
	assert_bool(screen.editor.block_view(node_id).head.highlight).is_false()


# ② 상단 바 목표 칩 = 보드의 지금 목표 상태(성공하면 1/1, 처음 자리로 = 0/1)
func test_goal_chips_follow_the_board() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var chip: Button = screen.top_bar.get_goal_chips()[0]
	var shown := func() -> String: return tr("core.ui.goal.progress").format({"current": 1, "required": 1})
	assert_str(chip.text).is_not_equal(shown.call())
	screen.control_bar.run_button.pressed.emit()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_str(chip.text).is_equal(shown.call())
	screen.control_bar.reset_pressed.emit()
	assert_str(chip.text).is_equal(tr("core.ui.goal.progress").format({"current": 0, "required": 1}))


# ② 즉시 실행(▶ 해 보기)의 낙하 = 보통 실패 설명(CODING_ENGINE IX-R3·R6 — 실패 패널), 목표 없이 끝나면 둘러보기(EXPLORED, 성공 배너 없음 — IX-R2)
func test_instant_run_failure_and_explore() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s02", {})).is_not_null()                 # s02 = 아래 줄이 구멍·물
	var screen: CodingEditorScreen = _h.mount_screen()
	var c: ExecutionController = _h.controller()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	screen.editor.instant_requested.emit(P.program(P.main([P.move(1)])))               # 한 칸 — 실패 없이 끝
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(c.get_state()).is_equal(ExecutionController.State.EXPLORED)
	assert_bool(overlay.failure_panel.visible).is_false()
	assert_bool(overlay.banner.visible).is_false()                                     # 목표에 안 닿음 — 배너 없음(성공 아님)
	screen.editor.instant_requested.emit(P.program(P.main([P.right(), P.move(1)])))   # 남쪽 구멍으로 — 종료 실패
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_bool(c.get_last_report().exploration).is_true()
	assert_bool(overlay.failure_panel.visible).override_failure_message("instant-run fall must show the failure panel (IX-R3)").is_true()


# ② 검증 한 길: 일시정지 메뉴 「다시 실행」처럼 화면 밖 prepare도 세션 prepared → 화면 검증 표시(실행 버튼 흔들림·상태 칩·편집기 오류 테두리)
func test_validation_from_session_prepare_is_shown() -> void:
	_h = H.new(self, true)
	var bad: Dictionary = P.main([{"block_id": "repeat_until", "body": [P.wait()]}])     # ◇ 조건 칸이 빈 반복 — 검증 오류 empty_slot
	assert_object(_h.enter_flow(&"engine_lab.s08", {})).is_not_null()                 # s08 팔레트 = repeat_until·sense_blocked 포함
	var screen: CodingEditorScreen = _h.mount_screen()
	var at := SlotAddress.new()
	at.slot = &"main"
	at.index = 0
	assert_bool(_h.session.get_program().apply(EditOp.insert_node((bad["main"] as Array)[0], at)).ok).is_true()
	var issues: Array[ValidationIssue] = _h.session.prepare()                          # 화면 밖(일시정지 메뉴 「다시 실행」과 같은 길)
	assert_bool(ProgramValidator.has_errors(issues)).is_true()
	assert_str(screen.editor.last_notice_key()).starts_with("core.validate.")
	# 화면의 실행 버튼도 같은 길(session.prepare) — 오류면 실행하지 않는다
	screen.control_bar.run_button.pressed.emit()
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.IDLE)


# ③ BlockEditor.show_step_info(AR v0.9.8): 한 단계마다 지금 블록 옆 꼬리표(반복 "n번 중 i번째"·조건 설명)·변수 띠 "= 값", 처음 자리로 = 지움
func test_step_info_badge_and_variable_values() -> void:
	_h = H.new(self)
	var palette: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "repeat_times", "if", "sense_blocked",
			"variable_change", "value_number"], "max_variables": 2}
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . #"]), [{"type": "reach"}], {"palette": palette})
	var prog: Dictionary = P.main([P.repeat(2, [P.change_var("v1", 1), P.if_(P.blocked(), [P.right()]), P.move(1)])], [],
			[{"variable_id": "v1", "label": "칸", "initial": 0}])
	assert_object(_h.session_for(st, prog)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var ed: BlockEditor = screen.editor
	assert_dict(ed.program_area.variable_value_texts()).is_equal({"v1": "= 0"})
	var keys: Array[String] = []
	var values: Array[String] = []
	var bar: ControlBar = screen.control_bar
	for i: int in range(14):
		bar.step_pressed.emit()
		for f: int in range(40):
			_h.frame()
			if _h.controller().get_state() != ExecutionController.State.WAITING_PRESENTATION \
					and _h.controller().get_state() != ExecutionController.State.STEPPING:
				break
		keys.append(ed.step_badge_key())
		values.append(String(ed.program_area.variable_value_texts().get("v1", "")))
		if [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED].has(_h.controller().get_state()):
			break
	assert_array(keys).contains(["core.debug.loop.times"])
	var cond: Array = keys.filter(func(k: String) -> bool: return k.begins_with("core.debug.sense.blocked"))
	assert_array(cond).override_failure_message("no condition explanation badge in %s" % str(keys)).is_not_empty()
	assert_array(values).contains(["= 1", "= 2"])
	assert_bool(ed.step_badge().get_global_rect().intersects(ed.get_global_rect())).is_true()
	# 처음 자리로 = 꼬리표·값 지움
	bar.reset_pressed.emit()
	assert_str(ed.step_badge_key()).is_equal("")
	assert_dict(ed.program_area.variable_value_texts()).is_equal({"v1": "= 0"})
	# 꼬리표 그림 = 보이는 근거 문장의 예/아니요(판단 전체가 아니라 — "아니다(앞이 막혔나?)"에서 감지가 '예'면 ✔). 감지가 없으면 판단 전체
	var info := StepInfo.new()
	info.statement_id = "n1"
	var ce := ConditionExplanation.new()
	ce.statement_id = "n1"
	ce.value = false
	ce.nodes = [{"node_id": "n2", "block_id": &"logic_not", "value": false, "reason_key": "core.debug.logic.not", "args": {"v": false}},
			{"node_id": "n3", "block_id": &"sense_blocked", "value": true, "reason_key": "core.debug.sense.blocked.wall", "args": {}}]
	info.condition = ce
	var content: Array = BlockEditor.step_badge_content(info)
	assert_str(String(content[0])).is_equal("core.debug.sense.blocked.wall")
	assert_str(String(content[2])).ends_with("check.svg")
	ce.nodes = [ce.nodes[0]]
	content = BlockEditor.step_badge_content(info)
	assert_str(String(content[0])).is_equal("core.debug.logic.not")
	assert_str(String(content[2])).ends_with("close.svg")
