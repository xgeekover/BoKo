extends GdUnitTestSuite
## SCN-05 `test_learning_objectives_coverage`(TEST_PLAN §3.14 · REQ-PROC-143 ① · REQ-PROG-022 · GAME_DESIGN §5.6 · adventure_island.md §2.1) — P4-I2. headless(C6).
## ① **데이터 검사**: W1 학습 주제 5개(원문 §6 — (a) 이동 (b) 방향 전환 (c) 점프 (d) 순차 실행 (e) 간단한 경로 찾기 → world.json 학습 목표
##    obj_move · obj_turn · obj_jump · obj_sequence · obj_pathfinding)마다 그 목표를 가진 W1 스테이지 ≥ 1 — 실제 W1 모듈(부팅 검증을 지난 레지스트리).
##    모든 스테이지의 learning.objectives는 world.json에 있는 목표만(정의 없는 목표 0), 모든 목표는 스테이지 ≥ 1(빈 목표 0).
## ② **완료 기록으로 달성 계산**(PROG-022 — ProgressionService.learning_progress): 새 저장 = 모든 목표 0/total → 스테이지를 **공개 흐름**
##    (GameManager T5·T6·T7 · MissionService.accept · 세션 실행 = 제품 InstantPresenter · 평가 사슬 StageManager → StageOutcomeService →
##    ProgressionService)으로 ★3 기준 해답을 차례로 끝낼 때마다 목표별 completed = "그 목표를 가진 끝낸 스테이지 수"(스테이지 데이터로 따로 셈) ·
##    total 불변 → 12개 끝 = 모든 목표 completed = total. 저장을 직접 꾸미지 않는다(VR-2).
## (P5부터 원문 월드 주제 19개 전부 — PRD §7.1, 이 시험은 그때 월드 표를 늘린다. W1 = P4 원형 — 변형 아님.)
## **실물**: 제품 조립(TestServices → CompositionRoot) · 실제 W1(ResModuleSource res://modules) · 실제 Core 데이터(CoreDataLoader — blocks·mechanics·
##   rewards·xp_levels) · GameManager·StageManager·StageOutcomeService·ProgressionService·MissionService·WorldManager·SaveManager · 제품 InstantPresenter.
## **대역**: FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink · FakeTranslation(TestServices 기본). SceneManager 자리 = 이 suite가
##   GameManager.on_route_finished(route)를 바로 부른다(tests/integration/stage/test_stage_mission_flow.gd와 같은 공개 경로 — 화면 전이는 SCN-04).

const W1: StringName = &"adventure_island"
## 원문 W1 학습 주제 → world.json 학습 목표(adventure_island.md §2.1 "원문 W1 주제" 열)
const TOPICS: Dictionary = {
	"(a) move": &"adventure_island.obj_move",
	"(b) turn": &"adventure_island.obj_turn",
	"(c) jump": &"adventure_island.obj_jump",
	"(d) sequencing": &"adventure_island.obj_sequence",
	"(e) simple pathfinding": &"adventure_island.obj_pathfinding",
}
const ES := ExecutionController.State

var _s: AppServices = null
var _log: MemoryLogSink = null


func before_test() -> void:
	_log = MemoryLogSink.new()
	var clock := FakeClock.new()
	_s = TestServices.build({"clock": clock, "log": _log, "save_storage": InMemorySaveStorage.new(clock),
			"core_data": CoreDataLoader.new(), "module_sources": [ResModuleSource.new("res://modules")]})
	assert_array(_s.boot_errors).is_empty()
	_s.localization.load_core_catalogs()
	_s.settings.load_or_default()
	_s.modules.discover_all()
	assert_bool(_s.worlds.has_world(W1)).override_failure_message(str(_s.modules.get_report().to_dict())).is_true()
	_s.save.load_or_create()
	_s.game.route_requested.connect(func(route: Route) -> void: _s.game.on_route_finished(route))


func after_test() -> void:
	if _s != null:
		_s.stage_manager.close_stage(&"leave")
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


## @test-id SCN-05
func test_learning_objectives_coverage() -> void:
	var stages: Array[StageDefinition] = _s.worlds.list_stages(W1)
	assert_int(stages.size()).is_equal(12)
	var declared: Dictionary = {}
	for o: LearningObjective in _s.worlds.list_objectives(W1):
		declared[o.objective_id] = o
	# ① 데이터: 주제마다 학습 목표가 world.json에 있고, 그 목표를 가진 스테이지 ≥ 1
	var by_objective: Dictionary = {}
	for st: StageDefinition in stages:
		for oid: StringName in st.learning_objectives:
			assert_bool(declared.has(oid)).override_failure_message("%s names undeclared objective %s" % [st.stage_id, oid]).is_true()
			if not by_objective.has(oid):
				by_objective[oid] = []
			(by_objective[oid] as Array).append(String(st.stage_id).get_slice(".", 1))
	for topic: String in TOPICS.keys():
		var oid: StringName = TOPICS[topic]
		assert_bool(declared.has(oid)).override_failure_message("topic %s: objective %s not in world.json" % [topic, oid]).is_true()
		var list: Array = by_objective.get(oid, [])
		print("SCN_05 topic %s → %s stages %s" % [topic, oid, str(list)])
		assert_int(list.size()).override_failure_message("topic %s has no stage" % topic).is_greater_equal(1)
	for oid2: Variant in declared.keys():
		assert_int((by_objective.get(oid2, []) as Array).size()).override_failure_message("objective %s has no stage" % oid2).is_greater_equal(1)
	# ② 새 저장 = 모든 목표 0/total
	var totals: Dictionary = {}
	for oid3: Variant in declared.keys():
		totals[oid3] = (by_objective.get(oid3, []) as Array).size()
	_assert_progress(totals, {}, "new save")
	# 공개 흐름으로 W1 12 스테이지(미션 순서) — 끝낼 때마다 계산 다시 대조
	_s.game.start()
	assert_bool(_s.game.open_world_map().ok).is_true()
	assert_bool(_s.game.enter_world(W1).ok).is_true()
	var done: Dictionary = {}
	var w: RegisteredWorld = _s.worlds.get_world(W1)
	for m: MissionDefinition in w.world.missions:
		assert_bool(_s.missions.accept(m.mission_id).ok).override_failure_message("accept %s" % m.mission_id).is_true()
		for sid: StringName in m.stage_ids:
			_play_reference(sid)
			assert_bool(_s.save.get_progress_view().is_stage_completed(sid)).override_failure_message("%s not completed" % sid).is_true()
			for oid4: StringName in _s.worlds.get_stage(sid).learning_objectives:
				done[oid4] = int(done.get(oid4, 0)) + 1
			_assert_progress(totals, done, "after " + String(sid))
			var back: Result = _s.game.leave_stage(Route.Kind.HUB)
			assert_bool(back.ok).override_failure_message("leave %s: %s" % [sid, back.error.code if not back.ok else ""]).is_true()
	var final: Dictionary = _s.progression.learning_progress(W1)
	for oid5: Variant in final.keys():
		var e: Dictionary = final[oid5]
		print("SCN_05 achieved %s %d/%d" % [oid5, int(e["completed"]), int(e["total"])])
		assert_int(int(e["completed"])).override_failure_message("%s not fully achieved" % oid5).is_equal(int(e["total"]))
	print("SCN_05 RESULT: topics=%d objectives=%d stages=%d" % [TOPICS.size(), declared.size(), stages.size()])


## ProgressionService.learning_progress(W1) = 기대(completed = done 셈 · total = 데이터 셈) — 목표 집합도 같음
func _assert_progress(totals: Dictionary, done: Dictionary, when: String) -> void:
	var lp: Dictionary = _s.progression.learning_progress(W1)
	assert_int(lp.size()).override_failure_message("%s: objectives %s" % [when, str(lp.keys())]).is_equal(totals.size())
	for oid: Variant in totals.keys():
		var e: Dictionary = lp.get(oid, {}) as Dictionary
		assert_int(int(e.get("total", -1))).override_failure_message("%s: %s total" % [when, oid]).is_equal(int(totals[oid]))
		assert_int(int(e.get("completed", -1))).override_failure_message("%s: %s completed" % [when, oid]).is_equal(int(done.get(oid, 0)))


## 허브에서 T7 → 세션 편집 원본 = ★3 기준 해답(제품 편집 연산) → 실행(제품 InstantPresenter) → 끝까지 → RESULT
func _play_reference(stage_id: StringName) -> void:
	var r: Result = _s.game.enter_stage(stage_id)
	assert_bool(r.ok).override_failure_message("enter %s: %s" % [stage_id, r.error.code if not r.ok else ""]).is_true()
	var session: StageSession = _s.stage_manager.get_session()
	var program: Dictionary = {}
	for sol: Dictionary in session.stage.reference_solutions():
		var ex: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(ex.get("success", false)) and int(ex.get("stars", 0)) == 3:
			program = sol.get("program", {}) as Dictionary
			break
	assert_bool(program.is_empty()).override_failure_message("%s: no ★3 reference solution" % stage_id).is_false()
	var model: ProgramModel = session.get_program()
	var parsed: Result = ProgramModel.from_dict(program)
	assert_bool(parsed.ok).is_true()
	var i: int = 0
	for n: ProgramNode in (parsed.value as ProgramModel).get_main():
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(model.apply(EditOp.insert_node(n.to_dict(), at)).ok).is_true()
		i += 1
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	for k: int in range(2000):
		if c.get_state() == ES.SUCCEEDED or c.get_state() == ES.FAILED or c.get_state() == ES.STOPPED:
			break
		c.tick(0.016)
	assert_int(c.get_state()).override_failure_message("%s ended %d" % [stage_id, c.get_state()]).is_equal(ES.SUCCEEDED)
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.RESULT)
