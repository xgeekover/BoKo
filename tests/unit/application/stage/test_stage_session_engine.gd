extends GdUnitTestSuite
## StageSession·StageManager 실행 연결(ARCHITECTURE §5.14.5 — P3-G 단계 3). 계획 ID 없음.
## 실물: StageSession·StageManager·ExecutionController·BoardSimulation·실제 blocks.json·mechanics.json(TestServices real_catalogs —
## 제품 CompositionRoot). 대역: RecordingPresenter(수동 완료 — 편집 잠금 관찰)·FakeClock·MemoryLogSink(tests/support).
## 스테이지 = 견본 모듈 engine_lab(tests/fixtures/modules/p3_engine — StageManager.open_stage 공개 경로).

const P := preload("res://tests/support/program_builder.gd")
const FIXTURE_ROOT: String = "res://tests/fixtures/modules/p3_engine"

var _s: AppServices = null
var _clock: FakeClock = null
var _log: MemoryLogSink = null


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_s = TestServices.build({"real_catalogs": true, "clock": _clock, "log": _log,
			"module_sources": [ResModuleSource.new(FIXTURE_ROOT)]})
	_s.localization.load_core_catalogs()
	_s.settings.load_or_default()
	_s.modules.discover_all()
	_s.save.load_or_create()


func after_test() -> void:
	_s.stage_manager.close_stage(&"leave")
	assert_array(_log.unconsumed_errors()).is_empty()
	_s.dispose()
	if _s.translation is GodotTranslationAdapter:
		(_s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")


func _open(stage_id: StringName) -> StageSession:
	var r: Result = _s.stage_manager.open_stage(stage_id)
	assert_bool(r.ok).override_failure_message(str(r.error.message if not r.ok else "")).is_true()
	return r.value


func _insert(session: StageSession, nodes: Array) -> void:
	var i: int = 0
	for n: Variant in nodes:
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(session.get_program().apply(EditOp.insert_node(n, at)).ok).is_true()
		i += 1


func test_session_world_palette_limits_from_stage() -> void:
	var s: StageSession = _open(&"engine_lab.s08")
	assert_object(s.get_world()).is_instanceof(BoardSimulation)
	assert_bool((s.get_world() as BoardSimulation).is_loaded()).is_true()                # from_stage(실제 보드)
	assert_array(Array(s.get_palette().blocks)).contains([&"repeat_until", &"sense_blocked", &"logic_not"])
	assert_int(s.get_limits().max_commands).is_equal(ExecutionLimits.core_defaults().max_commands)
	# CR-E3: 구름 파라미터 = 메커닉 기본값 위에 배치 params
	assert_dict(s.cloud_params()).is_equal({"cloud_1": {"period": 4, "solid_ticks": 2, "phase": 1}})


func test_bind_presenter_once_and_prepares_board() -> void:
	var s: StageSession = _open(&"engine_lab.s01")
	assert_object(s.get_controller()).is_null()
	var rp := RecordingPresenter.new()
	var c: ExecutionController = s.bind_presenter(rp)
	assert_object(c).is_not_null()
	assert_object(s.bind_presenter(RecordingPresenter.new())).is_same(c)                   # 두 번째 = 기존 컨트롤러
	assert_object(s.get_debugger()).is_not_null()
	assert_object(c.logger).is_same(_s.logger)                                            # CR-E4 logger
	assert_int(rp.count(&"sync_to")).is_equal(1)                                           # bind = prepare 1회(EC-T01 — 처음 자리로)
	assert_int(c.get_state()).is_equal(ExecutionController.State.IDLE)


func test_signals_relayed_and_editing_locked_while_running() -> void:
	var s: StageSession = _open(&"engine_lab.s01")
	_insert(s, [P.move(1), P.jump()])
	var rp := RecordingPresenter.new()                                                    # 수동 완료 — WAITING을 붙잡는다
	var c: ExecutionController = s.bind_presenter(rp)
	var got: Array[String] = []
	s.run_started.connect(func(g: int, by: StringName) -> void: got.append("started:%d:%s" % [g, by]))
	s.run_concluded.connect(func(r: RunReport) -> void: got.append("concluded:%s" % r.ended_by))
	s.run_finished.connect(func(r: RunReport) -> void: got.append("finished:%s" % r.ended_by))
	assert_bool(ProgramValidator.has_errors(s.prepare())).is_false()
	c.run()
	c.tick(0.016)
	assert_int(c.get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	assert_bool(s.get_program().is_read_only()).is_true()                                 # CE §3.5 편집 잠금
	var at := SlotAddress.new()
	at.slot = &"main"
	at.index = 0
	assert_bool(s.get_program().apply(EditOp.insert_node(P.wait(), at)).has_error_code(&"edit_locked")).is_true()
	c.stop()
	assert_bool(s.get_program().is_read_only()).is_false()                                # 끝나면 바로 편집 가능
	assert_array(got).is_equal(["started:1:run", "finished:stopped"])                      # stop은 run_concluded 없음(ST-2)


func test_request_hint_levels_and_attempt() -> void:
	var s: StageSession = _open(&"engine_lab.s02")
	var levels: Array[int] = []
	s.hint_level_changed.connect(func(l: int) -> void: levels.append(l))
	var h1: Result = s.request_hint()
	assert_bool(h1.ok).is_true()
	assert_int((h1.value as HintDefinition).level).is_equal(1)
	assert_str((h1.value as HintDefinition).text_key).is_equal("engine_lab.stage.s02.hint.1")
	assert_int((s.request_hint().value as HintDefinition).level).is_equal(2)
	assert_int((s.request_hint().value as HintDefinition).level).is_equal(2)              # 마지막 단계 유지
	assert_array(levels).is_equal([1, 2])
	assert_int(s.get_hint_level()).is_equal(2)
	assert_int(s.get_attempt_info().hints_used_max_level).is_equal(2)
	assert_int(s.get_attempt_info().to_facts().hints_used_max_level).is_equal(2)


func test_attempt_counts_failures_until_success() -> void:
	var s: StageSession = _open(&"engine_lab.s01")
	_insert(s, [P.move(1)])                                                              # 목표 미달
	var c: ExecutionController = s.bind_presenter(InstantPresenter.new())
	s.prepare()
	c.run()
	for i: int in range(50):
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_int(s.get_attempt_info().failures_before_success).is_equal(1)
	assert_str(c.get_last_report().failure.node_id).is_equal("n1")                         # goals_not_met "여기서 끝났어" = 마지막 블록
	assert_int(c.get_last_report().failure.command_seq).is_equal(1)
	var facts: Array[AttemptFacts] = []
	s.run_concluded.connect(func(_r: RunReport) -> void: facts.append(s.get_attempt_info().to_facts()))
	assert_bool(s.get_program().apply(EditOp.remove_node("n1")).ok).is_true()
	_insert(s, [P.move(1), P.jump(), P.jump(), P.move(1)])
	s.prepare()
	c.run()
	for i: int in range(50):
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(facts[0].failures_before_success).is_equal(1)                              # 평가가 읽는 순간 = 성공 전 실패 1
	assert_int(s.get_attempt_info().failures_before_success).is_equal(0)                  # 성공 뒤 다시 0


func test_draft_debounced_then_written_on_close() -> void:
	var s: StageSession = _open(&"engine_lab.s01")
	_insert(s, [P.move(1)])
	assert_bool(_s.stage_manager.is_draft_pending()).is_true()
	assert_dict(_s.save.get_draft(&"engine_lab.s01")).is_empty()                         # 아직 아님(디바운스)
	_clock.advance(StageManager.DRAFT_DEBOUNCE_MS - 1)
	_s.stage_manager.poll()
	assert_dict(_s.save.get_draft(&"engine_lab.s01")).is_empty()
	_clock.advance(1)
	_s.stage_manager.poll()
	assert_dict(_s.save.get_draft(&"engine_lab.s01")).is_equal(s.get_program().to_dict())   # 만기 → put_draft
	assert_bool(_s.stage_manager.is_draft_pending()).is_false()
	_insert(s, [P.wait()])                                                               # 다시 편집 → 닫을 때 기다리던 초안을 넣는다
	_s.stage_manager.close_stage(&"leave")
	assert_dict(_s.save.get_draft(&"engine_lab.s01")).is_equal(s.get_program().to_dict())
	var reopened: StageSession = _open(&"engine_lab.s01")
	assert_dict(reopened.get_program().to_dict()).is_equal(s.get_program().to_dict())   # 초안 복원(IT-SL-03 퍼즐 몫의 엔진 쪽)


func test_broken_stage_board_opens_without_board_and_warns() -> void:
	var sd: Dictionary = BoardFixtures.stage_dict(PackedStringArray(["E→ . G"]), [{"type": "reach"}])
	sd["entities"] = [{"id": "x", "type": "no_such_mechanic", "cell": [1, 0]}]
	var st: StageDefinition = StageDefinition.from_dict(sd).value
	# StageManager와 같은 규칙: 보드를 만들 수 없으면 빈 보드(세션은 열고 실행하면 internal_error) — open_stage 안 _make_world
	var r: Result = BoardSimulation.from_stage(st, _s.mechanics)
	assert_bool(r.ok).is_false()
	assert_object(_s.stage_manager._make_world(st)).is_instanceof(BoardSimulation)
	assert_int(_log.consume(BokoLog.Level.WARN, &"exec", &"stage_board_invalid")).is_equal(1)


## (P3-I 단계 6 — R-α A11) 구름 파라미터 = 시뮬레이션과 같은 대응(그 메커닉 CycleSpec의 *_param 이름 → TimedPlatformRule 입력, TP-8).
## 파라미터 이름이 다른 순환 메커닉에서도 맞다 — 고치기 전에는 종류 이름(timed_platform)·키 이름(period·solid_ticks·phase)을 고정해
## 다시 조립해서 이 메커닉을 빠뜨렸다("다음 박자" 예고가 어긋남)
func test_cloud_params_follow_cycle_spec_mapping() -> void:
	var def := MechanicDefinition.new()
	def.mechanic_id = &"blinker"
	def.kind = &"entity"
	def.params = [{"name": "beat", "type": "int", "default": 5}, {"name": "on", "type": "int", "default": 1},
			{"name": "offset", "type": "int", "default": 0}]
	def.cycle = MechanicDefinition.CycleSpec.new()
	def.cycle.period_param = "beat"
	def.cycle.on_param = "on"
	def.cycle.phase_param = "offset"
	def.cycle.state_on = &"solid"
	def.cycle.state_off = &"gone"
	var reg := MechanicRegistry.new()
	assert_bool(reg.register(def).ok).is_true()
	var sd: Dictionary = BoardFixtures.stage_dict(PackedStringArray(["E→ . G"]), [{"type": "reach"}])
	sd["entities"] = [{"id": "b1", "type": "blinker", "cell": [1, 0], "params": {"beat": 3, "offset": 2}}]
	var st: StageDefinition = StageDefinition.from_dict(sd).value
	var s := StageSession.new(st, &"fixture", null, null, AttemptInfo.new(), 1)
	s.attach_engine(null, reg, FakeClock.new(), null)
	assert_dict(s.cloud_params()).is_equal({"b1": {"period": 3, "solid_ticks": 1, "phase": 2}})
	assert_dict(def.cycle.rule_params({"beat": 3, "on": 1, "offset": 2})).is_equal(s.cloud_params()["b1"])
	assert_bool(TimedPlatformRule.is_solid(s.cloud_params()["b1"], 1)).is_true()          # (1 + 2) mod 3 = 0 < 1
	assert_bool(TimedPlatformRule.is_solid(s.cloud_params()["b1"], 2)).is_false()
