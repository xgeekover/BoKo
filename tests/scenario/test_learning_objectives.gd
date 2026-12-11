extends GdUnitTestSuite
## SCN-05 `test_learning_objectives_coverage`(TEST_PLAN §3.14 · REQ-PROC-143 ① · REQ-PROG-022 · PRD §7.1 「학습 주제 커버리지」 · GAME_DESIGN §5.6 ·
## 월드 파일 §2.1) — P4-I2, **P5-I 원형: 원문 월드 주제 19개 전부**(REQ-WORLD-005·008·011·014 — W1 5 · W2 4 · W3 5 · W4 5). headless(C6).
## ① **데이터 검사**: 원문 주제마다(아래 TOPICS — 원문 §6 주제 → 그 월드 world.json 학습 목표, 월드 파일 §2.1 "원문 주제" 열) 그 목표가 world.json에 있고
##    그 목표를 가진 그 월드 스테이지 ≥ 1 — 실제 모듈(부팅 검증을 지난 레지스트리). 모든 스테이지의 learning.objectives는 그 world.json에 있는 목표만
##    (정의 없는 목표 0), 모든 목표는 스테이지 ≥ 1(빈 목표 0). 등록됐는데 표에 없는 월드 = 경고 한 줄(G-3 리허설 다섯째 월드 — 실패 아님).
## ② **완료 기록으로 달성 계산**(PROG-022 — ProgressionService.learning_progress): 새 저장 = 모든 목표 0/total → 월드 차례(map.order)대로 스테이지를
##    **공개 흐름**(GameManager T5·T6·T7 · MissionService.accept · 세션 실행 = 제품 InstantPresenter · 평가 사슬 StageManager → StageOutcomeService →
##    ProgressionService)으로 ★3 기준 해답(편집 연산 — 함수·변수 포함, ProgramFill)을 차례로 끝낼 때마다 목표별 completed = "그 목표를 가진 끝낸
##    스테이지 수"(스테이지 데이터로 따로 셈) · total 불변 → 그 월드를 다 끝내면 모든 목표 completed = total. 다음 월드는 앞 월드 진행이 연 것으로만
##    들어간다(해금 = 실제 world.json). 저장을 직접 꾸미지 않는다(VR-2).
## **실물**: 제품 조립(TestServices → CompositionRoot) · 실제 모듈(ResModuleSource res://modules) · 실제 Core 데이터(CoreDataLoader — blocks·mechanics·
##   rewards·xp_levels) · GameManager·StageManager·StageOutcomeService·ProgressionService·MissionService·WorldManager·SaveManager · 제품 InstantPresenter.
## **대역**: FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink · FakeTranslation(TestServices 기본). SceneManager 자리 = 이 suite가
##   GameManager.on_route_finished(route)를 바로 부른다(tests/integration/stage/test_stage_mission_flow.gd와 같은 공개 경로 — 화면 전이는 SCN-04 · W2~W4 대본).

const W1: StringName = &"adventure_island"
## 원문 월드 주제(PRD REQ-WORLD-005·008·011·014) → world.json 학습 목표(월드 파일 §2.1 "원문 주제" 열) — 19개
const TOPICS: Dictionary = {
	&"adventure_island": {
		"W1 (a) move": &"adventure_island.obj_move",
		"W1 (b) turn": &"adventure_island.obj_turn",
		"W1 (c) jump": &"adventure_island.obj_jump",
		"W1 (d) sequencing": &"adventure_island.obj_sequence",
		"W1 (e) simple pathfinding": &"adventure_island.obj_pathfinding",
	},
	&"robo_factory": {
		"W2 (a) repeat": &"robo_factory.obj_repeat",
		"W2 (b) repeat count": &"robo_factory.obj_count",
		"W2 (c) nested repeat": &"robo_factory.obj_nested",
		"W2 (d) optimize commands": &"robo_factory.obj_optimize",
	},
	&"mystery_forest": {
		"W3 (a) if": &"mystery_forest.obj_if",
		"W3 (b) if / else": &"mystery_forest.obj_if_else",
		"W3 (c) sense obstacles": &"mystery_forest.obj_sense_blocked",
		"W3 (d) sense items": &"mystery_forest.obj_sense_item",
		"W3 (e) act on conditions": &"mystery_forest.obj_choose",
	},
	&"space_adventure": {
		"W4 (a) define functions": &"space_adventure.obj_func_define",
		"W4 (b) call functions": &"space_adventure.obj_func_call",
		"W4 (c) variables": &"space_adventure.obj_variable",
		"W4 (d) change variables": &"space_adventure.obj_variable_change",
		"W4 (e) complex problem solving": &"space_adventure.obj_problem",
	},
}
const TOPIC_TOTAL: int = 19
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
	var topic_count: int = 0
	for wid: Variant in TOPICS.keys():
		topic_count += (TOPICS[wid] as Dictionary).size()
	assert_int(topic_count).override_failure_message("원문 월드 주제 표").is_equal(TOPIC_TOTAL)
	# ① 데이터: 월드마다(표에 있는 월드) 주제 → 목표가 world.json에 있고 그 목표를 가진 스테이지 ≥ 1
	var plan: Array[StringName] = []                      # 표에 있는 등록 월드(월드 차례 — WorldRegistry = map.order → module_id)
	var totals: Dictionary = {}                           # world_id → {objective_id: total}
	var stages_total: int = 0
	var topics_seen: int = 0
	for rw: RegisteredWorld in _s.worlds.list_worlds():
		if not TOPICS.has(rw.module_id):
			print("SCN_05_WARNING 원문 주제 표에 없는 월드: %s (표 TOPICS에 그 월드 주제를 더한다 — G-3 리허설이면 정상)" % rw.module_id)
			continue
		plan.append(rw.module_id)
		var stages: Array[StageDefinition] = _s.worlds.list_stages(rw.module_id)
		stages_total += stages.size()
		var declared: Dictionary = {}
		for o: LearningObjective in _s.worlds.list_objectives(rw.module_id):
			declared[o.objective_id] = o
		var by_objective: Dictionary = {}
		for st: StageDefinition in stages:
			for oid: StringName in st.learning_objectives:
				assert_bool(declared.has(oid)).override_failure_message("%s names undeclared objective %s" % [st.stage_id, oid]).is_true()
				if not by_objective.has(oid):
					by_objective[oid] = []
				(by_objective[oid] as Array).append(String(st.stage_id).get_slice(".", 1))
		var topics: Dictionary = TOPICS[rw.module_id]
		for topic: String in topics.keys():
			var oid: StringName = topics[topic]
			assert_bool(declared.has(oid)).override_failure_message("topic %s: objective %s not in world.json" % [topic, oid]).is_true()
			var list: Array = by_objective.get(oid, [])
			print("SCN_05 topic %s → %s stages %s" % [topic, oid, str(list)])
			assert_int(list.size()).override_failure_message("topic %s has no stage" % topic).is_greater_equal(1)
			topics_seen += 1
		for oid2: Variant in declared.keys():
			assert_int((by_objective.get(oid2, []) as Array).size()).override_failure_message("objective %s has no stage" % oid2).is_greater_equal(1)
		var t: Dictionary = {}
		for oid3: Variant in declared.keys():
			t[oid3] = (by_objective.get(oid3, []) as Array).size()
		totals[rw.module_id] = t
	for rid: String in TestModuleRoots.release_worlds():
		assert_bool(plan.has(StringName(rid))).override_failure_message("release world %s missing from the topic plan %s" % [rid, str(plan)]).is_true()
	assert_int(topics_seen).override_failure_message("topics checked").is_equal(TOPIC_TOTAL)
	# ② 새 저장 = 모든 목표 0/total
	for wid2: StringName in plan:
		_assert_progress(wid2, totals[wid2], {}, "new save")
	# 공개 흐름으로 월드 차례대로 · 미션 차례대로 — 끝낼 때마다 계산 다시 대조
	_s.game.start()
	var played: int = 0
	for wid3: StringName in plan:
		assert_bool(_s.game.open_world_map().ok).override_failure_message("world map before %s" % wid3).is_true()
		var enter: Result = _s.game.enter_world(wid3)
		assert_bool(enter.ok).override_failure_message("enter %s: %s (the world before must have opened it)" % [wid3,
				enter.error.code if not enter.ok else ""]).is_true()
		var done: Dictionary = {}
		var w: RegisteredWorld = _s.worlds.get_world(wid3)
		for m: MissionDefinition in w.world.missions:
			assert_bool(_s.missions.accept(m.mission_id).ok).override_failure_message("accept %s" % m.mission_id).is_true()
			for sid: StringName in m.stage_ids:
				_play_reference(sid)
				played += 1
				assert_bool(_s.save.get_progress_view().is_stage_completed(sid)).override_failure_message("%s not completed" % sid).is_true()
				for oid4: StringName in _s.worlds.get_stage(sid).learning_objectives:
					done[oid4] = int(done.get(oid4, 0)) + 1
				_assert_progress(wid3, totals[wid3], done, "after " + String(sid))
				var back: Result = _s.game.leave_stage(Route.Kind.HUB)
				assert_bool(back.ok).override_failure_message("leave %s: %s" % [sid, back.error.code if not back.ok else ""]).is_true()
		var final: Dictionary = _s.progression.learning_progress(wid3)
		for oid5: Variant in final.keys():
			var e: Dictionary = final[oid5]
			print("SCN_05 achieved %s %d/%d" % [oid5, int(e["completed"]), int(e["total"])])
			assert_int(int(e["completed"])).override_failure_message("%s not fully achieved" % oid5).is_equal(int(e["total"]))
	assert_int(played).is_equal(stages_total)
	print("SCN_05 RESULT: worlds=%d topics=%d stages=%d played=%d" % [plan.size(), topics_seen, stages_total, played])


## ProgressionService.learning_progress(world) = 기대(completed = done 셈 · total = 데이터 셈) — 목표 집합도 같음
func _assert_progress(world_id: StringName, totals: Dictionary, done: Dictionary, when: String) -> void:
	var lp: Dictionary = _s.progression.learning_progress(world_id)
	assert_int(lp.size()).override_failure_message("%s %s: objectives %s" % [world_id, when, str(lp.keys())]).is_equal(totals.size())
	for oid: Variant in totals.keys():
		var e: Dictionary = lp.get(oid, {}) as Dictionary
		assert_int(int(e.get("total", -1))).override_failure_message("%s: %s total" % [when, oid]).is_equal(int(totals[oid]))
		assert_int(int(e.get("completed", -1))).override_failure_message("%s: %s completed" % [when, oid]).is_equal(int(done.get(oid, 0)))


## 허브에서 T7 → 세션 편집 원본 = ★3 기준 해답 전체(제품 편집 연산 — ProgramFill: main · 함수 · 변수) → 실행(제품 InstantPresenter) → 끝까지 → RESULT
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
	var filled: Result = ProgramFill.fill(session.get_program(), program)
	assert_bool(filled.ok).override_failure_message("%s: %s" % [stage_id, filled.error.message if not filled.ok else ""]).is_true()
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	for k: int in range(4000):
		if c.get_state() == ES.SUCCEEDED or c.get_state() == ES.FAILED or c.get_state() == ES.STOPPED:
			break
		c.tick(0.016)
	assert_int(c.get_state()).override_failure_message("%s ended %d" % [stage_id, c.get_state()]).is_equal(ES.SUCCEEDED)
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.RESULT)
