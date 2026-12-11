extends GdUnitTestSuite
## (P5-P) 안개 `presentation.fog_radius` — 제품 실행 경로(UI_UX_SPEC §6.16 · DATA_MODEL §7.12). 계획 ID 없음.
## 실물: StageDefinition(from_dict → to_dict — 스테이지 원본이 PuzzleStage → BoardPresenter.build까지 그대로 간다) · PuzzleStage(puzzle_stage.tscn) ·
##   StageSession.bind_presenter가 만든 ExecutionController·CommandDispatcher·디버거 · BoardSimulation · 실제 절차 리그(core.rig.boko).
##   프레임 = 리그 도우미(puzzle_rig_harness.gd — FakeClock + Tween.custom_step + tick, 메모 PHASE3_NOTES_G N-G10).
## 보는 것: 실행 재생·한 단계·멈춤·처음 자리로 뒤에 **그려진 안개**가 그려진 보코 칸을 따라가는지(엔티티·깃발 노드의 실제 보임, 타일 섞임 값) +
##   안개가 실행 결과를 바꾸지 않는지(엔진은 안개를 모른다 — 같은 프로그램을 안개 있음·없음으로 돌려 끝 보드·상태가 같다).
## 실제 W3 모듈은 아직 없다 — 시험 안 스테이지 사전(BoardFixtures + presentation).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
## 6 × 2 복도: 보코 (0, 0) 동쪽 · 동전 (4, 0) · 목표 (5, 0). r = 1이면 처음엔 동전·깃발 모두 안개
const ROWS: Array[String] = ["E→ . . . . G", ". . . . . ."]
const COIN: Vector2i = Vector2i(4, 0)
const GOAL: Vector2i = Vector2i(5, 0)
const SENSE_PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "wait", "interact", "repeat_until", "if",
		"sense_blocked", "sense_goal", "sense_item"]}

var _h: H = null


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _stage(radius: Variant) -> StageDefinition:
	var d: Dictionary = BoardFixtures.stage_dict(PackedStringArray(ROWS), [{"type": "reach"}],
			{"entities": [{"id": "coin_1", "type": "coin", "cell": [COIN.x, COIN.y]}], "palette": SENSE_PALETTE})
	if radius != null:
		d["presentation"] = {"fog_radius": radius}
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message("fixture stage invalid").is_true()
	return r.value


func _mount(radius: Variant, program: Dictionary) -> H:
	_h = H.new(self)
	assert_object(_h.session_for(_stage(radius), program)).override_failure_message("board could not be built").is_not_null()
	_h.mount()
	return _h


func _coin_drawn(h: H) -> bool:
	return h.presenter().get_entity_view("coin_1").is_visible_in_tree()


func _flag_hidden(h: H) -> bool:
	return h.presenter().get_board_view().is_goal_flag_hidden(GOAL)


## 지금 그린 안개가 칸 c 기준과 같은가(엔티티·깃발·타일 섞임 끝 모습)
func _assert_fog_at(h: H, c: Vector2i, why: String) -> void:
	var p: BoardPresenter = h.presenter()
	assert_vector(p.get_fog_center()).override_failure_message("%s: fog centre" % why).is_equal(c)
	var coin_ev: EntityView = p.get_entity_view("coin_1")
	var coin_should: bool = not BoardFog.is_fogged(COIN, c, 1) and not coin_ev.collected
	assert_bool(_coin_drawn(h)).override_failure_message("%s: coin drawn %s at centre %s" % [why, str(_coin_drawn(h)), str(c)]) \
			.is_equal(coin_should)
	assert_bool(_flag_hidden(h)).override_failure_message("%s: flag" % why).is_equal(BoardFog.is_fogged(GOAL, c, 1))
	p.advance_fog(BoardPresenter.FOG_FADE_SEC)                    # 경계 엷어짐 끝 모습으로
	var view: BoardView = p.get_board_view()
	for z: int in range(2):
		for x: int in range(6):
			var cell := Vector2i(x, z)
			assert_float(view.get_cell_fog(cell)).override_failure_message("%s: tile %s" % [why, str(cell)]) \
					.is_equal(1.0 if BoardFog.is_fogged(cell, c, 1) else 0.0)


## 실행 재생: 명령 연출이 끝날 때마다(완료 신호 시점) 안개 기준 = 그려진 보코 칸. 동전은 1칸 안에 들어올 때 나타나고 밟으면 사라진다
func test_run_playback_redraws_fog_after_each_command() -> void:
	var h: H = _mount(1, P.main([P.move(5)]))
	var p: BoardPresenter = h.presenter()
	assert_int(p.get_fog_radius()).override_failure_message("stage presentation.fog_radius did not reach the board").is_equal(1)
	_assert_fog_at(h, Vector2i(0, 0), "idle")                      # 실행 전에도 시작 칸 기준(§6.16 "실행 전")
	assert_bool(_coin_drawn(h)).is_false()
	var seen: Array = []                                             # 명령 완료마다 [그린 보코 칸, 안개 기준, 동전 보임, 깃발 숨김]
	h.stage_node.get_adapter().presentation_completed.connect(func(_g: int, seq: int) -> void:
		if seq >= 0:
			seen.append([h.actor_cell(), p.get_fog_center(), _coin_drawn(h), _flag_hidden(h)]))
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(seen.size()).is_equal(5)
	for i: int in range(seen.size()):
		var row: Array = seen[i]
		assert_vector(row[1] as Vector2i).override_failure_message("command %d: fog centre %s, boko %s" % [i, str(row[1]), str(row[0])]) \
				.is_equal(row[0] as Vector2i)
	assert_array(seen.map(func(r: Array) -> bool: return r[2])).is_equal([false, false, true, false, false])   # (3, 0)에서 보이고 (4, 0)에서 주움
	assert_array(seen.map(func(r: Array) -> bool: return r[3])).is_equal([true, true, true, false, false])    # 깃발 = (4, 0)부터
	_assert_fog_at(h, GOAL, "after run")


## 한 단계 · 멈춤 · 처음 자리로: 단계마다 그린 보코 칸 기준, 멈춤·처음 자리로 = 그 자리(스냅숏) 기준으로 즉시
func test_step_stop_and_reset_redraw_fog() -> void:
	var h: H = _mount(1, P.main([P.move(5)]))
	var c: ExecutionController = h.controller()
	assert_bool(ProgramValidator.has_errors(h.session.prepare())).is_false()
	var cells: Array[Vector2i] = []
	for n: int in range(6):
		c.step()
		for i: int in range(60):
			h.frame(33)
		if c.get_state() == ExecutionController.State.SUCCEEDED:
			break
		_assert_fog_at(h, h.actor_cell(), "step %d" % n)
		if cells.is_empty() or cells[-1] != h.actor_cell():
			cells.append(h.actor_cell())
	assert_bool(cells.has(Vector2i(2, 0))).override_failure_message("steps never moved boko: %s" % str(cells)).is_true()
	# 처음 자리로(reset): 시작 칸 기준 즉시 — 엷어지는 중이 아님
	c.reset()
	assert_bool(h.presenter().is_fog_fading()).is_false()
	_assert_fog_at(h, Vector2i(0, 0), "reset")
	assert_bool(_coin_drawn(h)).is_false()
	# 실행 중 멈춤: 걷는 도중 → 시뮬레이션 칸으로 즉시 맞춤(sync_to) — 안개도 그 칸
	assert_bool(ProgramValidator.has_errors(h.session.prepare())).is_false()
	c.set_speed(1.0)
	c.run()
	for i: int in range(40):
		h.frame(20)
	c.stop()
	var sim_cell: Vector2i = Vector2i(h.session.get_world().snapshot().actor["cell"])
	assert_vector(h.actor_cell()).is_equal(sim_cell)
	_assert_fog_at(h, sim_cell, "stop")


## 엔진은 안개를 모른다: 감지(앞이 목표인가·물건이 있나)를 쓰는 같은 프로그램을 안개 있음·없음으로 돌리면 끝 상태·보드가 같다
func test_fog_does_not_change_the_result() -> void:
	var prog: Dictionary = P.main([P.until(P.goal(), [P.if_(P.item(), [P.interact()]), P.move(1)])])
	var out: Array[Dictionary] = []
	for radius: Variant in [null, 1]:
		var h: H = _mount(radius, prog)
		assert_bool(h.start(3.0)).is_true()
		assert_int(h.run_to_end()).is_greater_equal(0)
		var snap: BoardSnapshot = h.session.get_world().snapshot()
		var rep: RunReport = h.controller().get_last_report()
		out.append({"state": h.controller().get_state(), "actor": snap.actor["cell"], "tick": snap.tick,
				"entities": str(snap.entities), "ended_by": rep.ended_by, "steps": rep.steps_executed,
				"commands": rep.commands_executed, "trace": rep.trace.size()})
		var errs: Array[Dictionary] = h.log_sink.unconsumed_errors()
		assert_array(errs).is_empty()
		h.dispose()
		_h = null
	assert_dict(out[1]).is_equal(out[0])
	assert_int(int(out[0]["state"])).is_equal(ExecutionController.State.SUCCEEDED)


## 실제 퍼즐 화면(CodingEditorScreen + BoardFrame SubViewport 안 PuzzleStage — SceneManager S5 순서): 편집기 쪽 배선 없이 스테이지 원본만으로 안개가 켜지고
## 실행 끝까지 오류 없이 보코를 따라간다
func test_puzzle_screen_draws_fog_from_stage_data_alone() -> void:
	_h = H.new(self)
	assert_object(_h.session_for(_stage(1), P.main([P.move(5)]))).is_not_null()
	_h.mount_screen()
	_assert_fog_at(_h, Vector2i(0, 0), "screen idle")
	assert_bool(_h.start(3.0)).is_true()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	_assert_fog_at(_h, GOAL, "screen after run")
