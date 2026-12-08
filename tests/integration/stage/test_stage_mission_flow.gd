extends GdUnitTestSuite
## Stage ↔ Mission 연동 — IT-SM-01~11(TEST_PLAN §3.5, ARCHITECTURE §5.14.5 ST-1·ST-2·ST-5 · §5.14.10 · §6.5 · DATA_MODEL §8.3·§11.1·§12.3). P4-A.
## 조립 = 제품 CompositionRoot(TestServices) — GameManager·StageManager·StageOutcomeService·ProgressionService·MissionService·WorldManager·
##   SaveManager·ModuleService·실제 blocks.json·mechanics.json·rewards.json·xp_levels.json(CoreDataLoader) 모두 실물. 실행 = 세션 컨트롤러 +
##   제품 InstantPresenter(headless 제품 경로 — TEST_PLAN §1.4 (가)), 연출을 붙잡아야 하는 행(IT-SM-06·09·11 ②)만 RecordingPresenter 대역.
## 대역(Mock): InMemorySaveStorage · InMemoryModuleSource(tests/support/p4_world_fixture.gd — W1 대역 + W2 견본 robo_factory) · FakeClock ·
##   FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink · RecordingPresenter. SceneManager 자리에서 이 suite가
##   GameManager.on_route_finished(route)를 바로 부른다(공개 API — tests/integration/save/flow_support.gd와 같은 방식).
## W1 대역 = 정본 미션 표·보상·완료 규칙을 옮긴 견본(보드는 한 줄 `...G`) — 실제 W1(modules/adventure_island)은 아직 main에 없다(P4-C 가지,
##   Q-P4-15) → 단계 4(P4-I)에 실제 W1로 다시 돈다(PHASE4_NOTES_A §6).

const Fixture := preload("res://tests/support/p4_world_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const W1: String = "adventure_island"
const W2: String = "robo_factory"
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const S03: StringName = &"adventure_island.s03"
const S10: StringName = &"adventure_island.s10"
const M01: StringName = &"adventure_island.m01"
const M02: StringName = &"adventure_island.m02"
const LUMI: StringName = &"adventure_island.npc_lumi"
const ES := ExecutionController.State

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _src: InMemoryModuleSource = null
var _s: AppServices = null
var _evaluated: Array[Array] = []     # [StageResult, RewardGrant] — stage_evaluated 순서대로
var _routes: Array[Route] = []


func before_test() -> void:
	_src = Fixture.source()
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_s = _build()


func after_test() -> void:
	if _s != null:
		_s.stage_manager.close_stage(&"leave")
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


## 같은 저장소(_storage)·같은 모듈 출처로 서비스를 (다시) 조립한다 — §6.1 화면 밖 단계(카탈로그 → 설정 → 모듈 → 저장)
func _build() -> AppServices:
	_evaluated.clear()
	_routes.clear()
	var s: AppServices = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": [_src]})
	assert_array(s.boot_errors).is_empty()
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	assert_bool(s.worlds.has_world(&"adventure_island")).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	assert_bool(s.worlds.has_world(&"robo_factory")).is_true()
	s.save.load_or_create()
	s.game.route_requested.connect(_on_route.bind(s))
	s.stage_manager.stage_evaluated.connect(_on_evaluated)
	return s


func _on_route(route: Route, s: AppServices) -> void:
	_routes.append(route)
	s.game.on_route_finished(route)


func _on_evaluated(result: StageResult, grant: RewardGrant) -> void:
	_evaluated.append([result, grant])


func _view() -> ProgressView:
	return _s.save.get_progress_view()


func _to_hub() -> void:
	_s.game.start()
	assert_bool(_s.game.open_world_map().ok).is_true()
	assert_bool(_s.game.enter_world(&"adventure_island").ok).is_true()
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.HUB)


func _enter(stage_id: StringName) -> StageSession:
	var r: Result = _s.game.enter_stage(stage_id)
	assert_bool(r.ok).override_failure_message(str(r.error.code if not r.ok else "")).is_true()
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	return _s.stage_manager.get_session()


## 편집 원본을 nodes(ProgramBuilder 문장 노드)로 바꾼다 — 제품 편집 연산(EditOp)으로
func _set_program(session: StageSession, nodes: Array) -> void:
	var m: ProgramModel = session.get_program()
	var ids: Array[String] = []
	for n: ProgramNode in m.get_main():
		ids.append(n.node_id)
	for id: String in ids:
		assert_bool(m.apply(EditOp.remove_node(id)).ok).is_true()
	for i: int in range(nodes.size()):
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(m.apply(EditOp.insert_node(nodes[i], at)).ok).is_true()


## 지금 세션에서 nodes를 끝까지 실행(제품 InstantPresenter — 결과 연출까지 같은 호출 안에서 끝남)
func _play(nodes: Array) -> RunReport:
	var session: StageSession = _s.stage_manager.get_session()
	assert_object(session).is_not_null()
	_set_program(session, nodes)
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	assert_object(c).is_not_null()
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	for i: int in range(500):
		if _ended(c.get_state()):
			break
		c.tick(0.016)
	assert_bool(_ended(c.get_state())).override_failure_message("run did not end: %d" % c.get_state()).is_true()
	return c.get_last_report()


static func _ended(st: ExecutionController.State) -> bool:
	return st == ES.SUCCEEDED or st == ES.FAILED or st == ES.STOPPED


func _last_grant() -> RewardGrant:
	return _evaluated[_evaluated.size() - 1][1]


func _last_result() -> StageResult:
	return _evaluated[_evaluated.size() - 1][0]


func _stored() -> Dictionary:
	var v: Variant = JSON.parse_string(_storage.get_text(SaveManager.DOC))
	return v if typeof(v) == TYPE_DICTIONARY else {}


func _seed_completed(stage_ids: Array) -> void:
	for sid: Variant in stage_ids:
		_s.save.get_data().stages[String(sid)] = {"completed": true, "best_stars": 3, "attempts": 1, "best_blocks": 1,
				"best_commands": 3, "first_cleared_at": 1, "gems_collected": [], "hints_used_max_level": 0}


## @test-id IT-SM-01
func test_accept_mission_saves_state() -> void:
	_to_hub()
	assert_str(String(_s.missions.npc_indicator(LUMI))).is_equal("new")
	var offer: MissionOffer = _s.missions.get_offer(LUMI)
	assert_str(String(offer.state)).is_equal("available")
	assert_str(String(offer.mission.mission_id)).is_equal(String(M01))
	assert_str(String(offer.next_stage_id)).is_equal(String(S01))
	var writes_before: int = _storage.write_ops_for(SaveManager.DOC)
	assert_bool(_s.missions.accept(M01).ok).is_true()
	assert_int(_storage.write_ops_for(SaveManager.DOC) - writes_before).is_equal(1)          # 즉시 저장 1회(§6.5 "미션 수락")
	var rec: Dictionary = _view().get_mission_record(M01)
	assert_str(String(rec["state"])).is_equal("accepted")
	assert_str(String(rec["current_stage_id"])).is_equal(String(S01))                     # 첫 스테이지
	assert_int(int(rec["accepted_at"])).is_equal(_clock.unix_now())
	var stored: Dictionary = _stored()["progress"]["missions"][String(M01)]
	assert_str(String(stored["state"])).is_equal("accepted")                               # 파일에 있다
	assert_str(String(stored["current_stage_id"])).is_equal(String(S01))
	# 다시 수락 = ok, 쓰기 없음 · 표식 = 진행 중
	assert_bool(_s.missions.accept(M01).ok).is_true()
	assert_int(_storage.write_ops_for(SaveManager.DOC) - writes_before).is_equal(1)
	assert_str(String(_s.missions.npc_indicator(LUMI))).is_equal("in_progress")
	# 잠긴 미션(첫 스테이지 s03이 잠김)·모르는 미션
	assert_bool(_s.missions.accept(M02).has_error_code(&"mission_locked")).is_true()
	assert_bool(_s.missions.accept(&"adventure_island.m99").has_error_code(&"mission_unknown")).is_true()


## @test-id IT-SM-02
func test_enter_stage_from_mission() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	var draft: Dictionary = P.main(Fixture.two_star())
	_s.save.put_draft(S01, draft)
	var session: StageSession = _enter(S01)
	assert_object(session).is_not_null()
	assert_str(String(session.stage.stage_id)).is_equal(String(S01))
	assert_str(String(_routes[_routes.size() - 1].stage_id)).is_equal(String(S01))
	var main: Array = session.get_program().to_dict()["main"]                              # 초안 복원
	assert_int(main.size()).is_equal(3)
	for n: Variant in main:
		assert_str(String((n as Dictionary)["block_id"])).is_equal("move_forward")
	assert_int(session.get_attempt_info().attempt_index).is_equal(1)
	assert_str(String(_view().get_last_location().get("stage_id", ""))).is_equal(String(S01))   # GM-5


## @test-id IT-SM-03
func test_success_advances_mission() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	var report: RunReport = _play(Fixture.three_star())
	assert_object(report.failure).is_null()
	assert_int(_evaluated.size()).is_equal(1)
	assert_bool(_last_result().success).is_true()
	assert_int(_last_result().stars).is_equal(3)
	assert_bool(_last_grant().first_clear).is_true()
	var rec: Dictionary = _view().get_mission_record(M01)
	assert_str(String(rec["state"])).is_equal("accepted")                                  # 미션 진행 중
	assert_str(String(rec["current_stage_id"])).is_equal(String(S02))                     # = 다음
	assert_str(String(_s.missions.get_offer(LUMI).next_stage_id)).is_equal(String(S02))
	assert_str(String(_s.missions.npc_indicator(LUMI))).is_equal("in_progress")
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.RESULT)                        # T8
	assert_bool(_s.game.next_stage().ok).is_true()                                         # T10 — 같은 미션 다음
	assert_str(String(_s.stage_manager.get_session().stage.stage_id)).is_equal(String(S02))


## @test-id IT-SM-04
func test_last_stage_completes_mission() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	_play(Fixture.three_star())
	var g1: RewardGrant = _last_grant()
	assert_int(g1.coins_breakdown[&"mission"]).is_equal(0)
	assert_bool(_s.game.next_stage().ok).is_true()
	_play(Fixture.three_star())
	var g2: RewardGrant = _last_grant()
	assert_int(g2.coins_breakdown[&"mission"]).is_equal(20)                                # 미션 보상 1회(정본 표 m01 20/30)
	assert_int(g2.xp_breakdown[&"mission"]).is_equal(30)
	var rec: Dictionary = _view().get_mission_record(M01)
	assert_str(String(rec["state"])).is_equal("completed")
	assert_int(int(rec["completed_at"])).is_equal(_clock.unix_now())
	assert_int(_view().get_coins()).is_equal(g1.coins + g2.coins)
	assert_int(_view().get_xp_total()).is_equal(g1.xp + g2.xp)
	# 다음 미션 열림: m02(첫 스테이지 s03이 열림) — 보상 화면 🔓 목록에도
	assert_str(String(_s.missions.mission_state(M02))).is_equal("available")
	assert_array(g2.unlocked[&"missions"]).contains([String(M02)])
	assert_bool(_s.stage_manager.get_stage_card(S03).unlocked).is_true()
	assert_str(String(_s.missions.npc_indicator(LUMI))).is_equal("new")                    # 루미의 다음 오퍼 = m02
	# 미션 끝 「다음」 → 허브 + outro, 미션 NPC 마커(world.json hub_anchor)
	assert_bool(_s.game.next_stage().ok).is_true()
	var r: Route = _routes[_routes.size() - 1]
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.args.get("outro_mission", ""))).is_equal(String(M01))
	assert_str(String(r.anchor)).is_equal("NpcLumi")
	assert_str(String(_view().get_last_location().get("anchor", ""))).is_equal("NpcLumi")


## @test-id IT-SM-05
func test_failure_changes_nothing_but_attempts() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	var mission_before: Dictionary = _view().get_mission_record(M01)
	var report: RunReport = _play(Fixture.fail())
	assert_str(String(report.failure.code)).is_equal("goals_not_met")
	assert_int(_evaluated.size()).is_equal(1)
	assert_bool(_last_result().success).is_false()
	assert_object(_last_grant()).is_null()                                                 # 실패면 grant = null
	assert_int(_view().get_stage_attempts(S01)).is_equal(1)                                # attempts +1
	assert_bool(_view().is_stage_completed(S01)).is_false()
	assert_int(_view().get_stage_best_stars(S01)).is_equal(0)
	assert_int(_view().get_coins()).is_equal(0)                                            # 지갑·XP 그대로(차감도 지급도 없음 — D-026)
	assert_int(_view().get_xp_total()).is_equal(0)
	assert_dict(_view().get_mission_record(M01)).is_equal(mission_before)                 # 미션 그대로
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	_play(Fixture.fail())
	assert_int(_view().get_stage_attempts(S01)).is_equal(2)
	assert_int(_s.stage_manager.get_session().get_attempt_info().attempt_index).is_equal(3)   # 다음 실행 = 저장 attempts + 1
	# 실패 뒤 첫 성공 = 끈기 보너스(D-073)
	_play(Fixture.three_star())
	assert_int(_last_grant().xp_breakdown[&"persistence"]).is_equal(5)
	assert_int(_view().get_stage_attempts(S01)).is_equal(3)


## @test-id IT-SM-06
func test_stop_is_not_an_attempt() -> void:
	_to_hub()
	var session: StageSession = _enter(S01)
	_set_program(session, Fixture.three_star())
	var rp := RecordingPresenter.new()                                                    # 수동 완료 — 실행 중을 붙잡는다
	var c: ExecutionController = session.bind_presenter(rp)
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	c.tick(0.016)
	assert_int(c.get_state()).is_equal(ES.WAITING_PRESENTATION)
	c.stop()
	assert_int(c.get_state()).is_equal(ES.STOPPED)
	assert_str(String(c.get_last_report().ended_by)).is_equal("stopped")
	assert_int(_evaluated.size()).is_equal(0)                                              # StageResult 없음(ST-2)
	assert_int(_view().get_stage_attempts(S01)).is_equal(0)                                # attempts 그대로
	assert_bool(_view().has_stage_record(S01)).is_false()
	assert_int(_view().get_coins()).is_equal(0)                                            # 보상 0
	assert_int(_view().get_xp_total()).is_equal(0)
	assert_int(_view().get_stat(&"runs_total")).is_equal(1)                                # runs_total +1(CE §12.3 · U-CE-08)
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	# 같은 ST-2 거름: 즉시 실행(exploration — 목표에 닿아도)은 평가·attempts·runs_total 밖
	rp.auto_complete = true
	c.reset()                                                                             # 즉시 실행은 보드를 되돌리지 않는다(CE §11) — 처음 자리에서
	assert_bool(ProgramValidator.has_errors(c.instant_run(session.get_program()))).is_false()
	for i: int in range(200):
		if c.get_state() == ES.EXPLORED:
			break
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ES.EXPLORED)
	assert_bool(c.get_last_report().exploration).is_true()
	assert_int(_evaluated.size()).is_equal(0)
	assert_int(_view().get_stage_attempts(S01)).is_equal(0)
	assert_int(_view().get_stat(&"runs_total")).is_equal(1)
	assert_int(_view().get_xp_total()).is_equal(0)


## @test-id IT-SM-07
func test_replay_completed_mission_no_regression() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	_play(Fixture.three_star())
	assert_bool(_s.game.next_stage().ok).is_true()
	_play(Fixture.three_star())
	var done: Dictionary = _view().get_mission_record(M01)
	assert_str(String(done["state"])).is_equal("completed")
	assert_bool(_s.game.leave_stage(Route.Kind.HUB).ok).is_true()
	_clock.advance_sec(120)                                                               # 시각이 바뀌어도 완료 기록은 그대로여야 한다
	_enter(S01)
	_play(Fixture.three_star())                                                           # 완료한 미션의 스테이지 다시 성공
	var g: RewardGrant = _last_grant()
	assert_bool(g.first_clear).is_false()
	assert_int(g.coins_breakdown[&"mission"]).is_equal(0)
	assert_int(g.xp).is_equal(2)                                                          # replay
	assert_dict(_view().get_mission_record(M01)).is_equal(done)                           # completed 유지(시각·현재 스테이지 그대로)
	assert_bool(_s.game.dismiss_result().ok).is_true()
	_play(Fixture.fail())                                                                 # 다시 하다 실패해도
	assert_str(String(_view().get_mission_state(M01))).is_equal("completed")
	assert_str(String(_s.missions.mission_state(M01))).is_equal("completed")


## P4 변형 — 원형은 P5(PHASE4_PLAN 부록 B-2): 원형 입력 = 실제 robo_factory world.json, 지금은 견본 robo_factory(world.json 해금 =
## GAME_DESIGN §7.1 그대로 `stage_completed adventure_island.s10` — 조건은 견본 데이터에서 읽는다, 도전 s12 불필요).
## @test-id IT-SM-08
func test_world_unlock_follows_data() -> void:
	var w1_to_s09: Array = []
	for i: int in range(1, 10):
		w1_to_s09.append("%s.s%02d" % [W1, i])
	_seed_completed(w1_to_s09)                                                            # 충족 직전 진행(s01~s09)
	var before: WorldCard = _s.world_manager.get_world_card(&"robo_factory")
	assert_str(String(before.state)).is_equal("locked")
	assert_int(before.unlock.unmet.size()).is_equal(1)
	assert_dict(before.unlock.unmet[0].to_dict()).is_equal({"type": "stage_completed", "stage_id": String(S10)})
	assert_array(before.unlock.assumed).is_empty()                                        # W1이 등록돼 있어 간주 없음
	assert_bool(_s.world_manager.check_enter(&"robo_factory").has_error_code(&"world_locked")).is_true()
	_to_hub()
	_enter(S10)
	_play(Fixture.three_star())
	assert_array(_last_grant().unlocked[&"worlds"]).contains_exactly([W2])
	var after: WorldCard = _s.world_manager.get_world_card(&"robo_factory")
	assert_str(String(after.state)).is_equal("open")                                      # 열림
	assert_bool(_s.world_manager.check_enter(&"robo_factory").ok).is_true()
	assert_bool(_view().is_stage_completed(&"adventure_island.s12")).is_false()           # 도전 s12 미완 그대로
	assert_bool(_view().is_stage_completed(&"adventure_island.s11")).is_false()
	assert_bool(_view().is_world_unlocked(&"robo_factory")).is_true()                     # SV-4 기록
	assert_bool(bool(_stored()["progress"]["worlds"][W2]["unlocked"])).is_true()          # 파일에도(stage_success 저장)
	assert_str(String(_s.world_manager.get_world_card(&"adventure_island").state)).is_equal("open")   # s11·s12가 남아 월드 완료 아님


## @test-id IT-SM-09
func test_exit_stage_saves_draft_and_stops() -> void:
	_to_hub()
	var session: StageSession = _enter(S01)
	_set_program(session, Fixture.two_star())
	var rp := RecordingPresenter.new()
	var c: ExecutionController = session.bind_presenter(rp)
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	c.tick(0.016)
	assert_int(c.get_state()).is_equal(ES.WAITING_PRESENTATION)
	var gen: int = c.get_generation()
	var writes_before: int = _storage.write_ops_for(SaveManager.DOC)
	assert_bool(_s.game.leave_stage(Route.Kind.HUB).ok).is_true()
	assert_bool(session.is_closed()).is_true()
	assert_int(c.get_generation()).is_equal(gen + 1)                                       # 실행 세대 +1(close — §6.4)
	assert_int(c.get_state()).is_equal(ES.CLOSED)
	assert_int(_storage.write_ops_for(SaveManager.DOC) - writes_before).is_greater_equal(1)   # 나감 = 즉시 저장(초안)
	var draft: Dictionary = _stored()["drafts"][String(S01)]["program"]
	assert_int((draft["main"] as Array).size()).is_equal(3)                                # 편집 원본이 초안으로
	# 늦은 완료: 붙잡혀 있던 표현 완료 · 같은 세대의 성공 보고서가 와도 평가 없음
	rp.complete_all()
	var late := RunReport.new()
	late.generation = gen
	late.ended_by = &"finished"
	late.blocks_used = 3
	late.commands_executed = 3
	late.goal_status = [{"goal_index": 0, "type": "reach", "satisfied": true, "current": 1, "required": 1}]
	session.run_concluded.emit(late)
	assert_int(_evaluated.size()).is_equal(0)
	assert_bool(_view().is_stage_completed(S01)).is_false()
	assert_int(_view().get_stage_attempts(S01)).is_equal(0)
	assert_int(_view().get_coins()).is_equal(0)
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.HUB)


## @test-id IT-SM-10
func test_mission_progress_survives_rebuild() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	_play(Fixture.three_star())
	assert_bool(_s.game.leave_stage(Route.Kind.HUB).ok).is_true()
	var mission: Dictionary = _view().get_mission_record(M01)
	var coins: int = _view().get_coins()
	var xp: int = _view().get_xp_total()
	_s.dispose()                                                                          # 같은 저장소로 서비스 다시 조립
	_s = _build()
	var rec: Dictionary = _view().get_mission_record(M01)
	assert_str(String(rec["state"])).is_equal("accepted")
	assert_str(String(rec["current_stage_id"])).is_equal(String(S02))                      # 현재 스테이지 복원
	assert_dict(rec).is_equal(mission)
	assert_bool(_view().is_stage_completed(S01)).is_true()
	assert_int(_view().get_stage_best_stars(S01)).is_equal(3)
	assert_int(_view().get_coins()).is_equal(coins)
	assert_int(_view().get_xp_total()).is_equal(xp)
	assert_str(String(_s.missions.get_offer(LUMI).next_stage_id)).is_equal(String(S02))
	assert_str(String(_s.missions.npc_indicator(LUMI))).is_equal("in_progress")
	assert_bool(_s.stage_manager.get_stage_card(S02).unlocked).is_true()


## R3 AR3-004 회귀(CODING_ENGINE EC-END3) — ① 같은 run_concluded 두 번 ② 결과 연출 전(ENDING) 폐기 → 다시 조립 → 재진입
## @test-id IT-SM-11
func test_reward_idempotent_per_attempt() -> void:
	# ① 성공 보고서 하나를 StageManager에 두 번(시험이 같은 run_concluded(report)를 다시 냄 — ST-5)
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	var session: StageSession = _enter(S01)
	var seen: Array[RunReport] = []
	session.run_concluded.connect(func(r: RunReport) -> void: seen.append(r))
	_play(Fixture.three_star())
	assert_int(seen.size()).is_equal(1)
	var coins: int = _view().get_coins()
	var xp: int = _view().get_xp_total()
	var stage_rec: Dictionary = _view().get_stage_record(S01)
	var mission_rec: Dictionary = _view().get_mission_record(M01)
	session.run_concluded.emit(seen[0])
	assert_int(_log.consume(BokoLog.Level.WARN, &"exec", &"attempt_duplicate")).is_equal(1)
	assert_int(_evaluated.size()).is_equal(1)                                              # 평가 1회만
	assert_int(_view().get_coins()).is_equal(coins)
	assert_int(_view().get_xp_total()).is_equal(xp)
	assert_dict(_view().get_stage_record(S01)).is_equal(stage_rec)                        # 별·attempts·코인 엔티티 1회
	assert_dict(_view().get_mission_record(M01)).is_equal(mission_rec)                    # 미션 진행 1회
	# ② 새 저장소 — 성공 저장 직후(결과 연출 전 = ENDING) 서비스 폐기 → 같은 저장소로 다시 조립 → 같은 스테이지 재진입
	_s.stage_manager.close_stage(&"leave")
	_s.dispose()
	_clock = FakeClock.new()
	_storage = InMemorySaveStorage.new(_clock)
	_s = _build()
	_to_hub()
	var s2: StageSession = _enter(S01)
	_set_program(s2, Fixture.three_star())
	var rp := RecordingPresenter.new()                                                    # 결과 연출을 붙잡는다
	var c: ExecutionController = s2.bind_presenter(rp)
	assert_bool(ProgramValidator.has_errors(s2.prepare())).is_false()
	c.run()
	for i: int in range(200):
		if c.get_state() == ES.ENDING:
			break
		c.tick(0.016)
		if c.get_state() == ES.WAITING_PRESENTATION:
			rp.complete_next()
	assert_int(c.get_state()).is_equal(ES.ENDING)                                          # 연출 전
	assert_int(rp.pending.size()).is_equal(1)                                              # present_outcome만 대기
	var saved: Dictionary = _stored()["progress"]["stages"][String(S01)]
	assert_bool(bool(saved["completed"])).is_true()                                        # 성공이 이미 파일에(QD-12)
	var coins2: int = int(_stored()["wallet"]["coins"])
	assert_int(coins2).is_greater(0)
	_s.dispose()                                                                          # 연출 중 종료(닫기 없음 — 크래시 흉내)
	_s = _build()
	assert_bool(_view().is_stage_completed(S01)).is_true()
	assert_int(_view().get_stage_attempts(S01)).is_equal(1)                                # 성공 기록 1개
	assert_int(_view().get_coins()).is_equal(coins2)
	_to_hub()
	_enter(S01)                                                                           # 재진입 — 다시 지급 0
	assert_int(_evaluated.size()).is_equal(0)
	assert_int(_view().get_coins()).is_equal(coins2)
	_play(Fixture.three_star())                                                          # 다시 성공해도 첫 클리어·스테이지 코인은 없다
	assert_bool(_last_grant().first_clear).is_false()
	assert_int(_last_grant().coins_breakdown[&"stage"]).is_equal(0)
	assert_int(_last_grant().coins_breakdown[&"stage_coins"]).is_equal(0)
	assert_int(_view().get_stage_attempts(S01)).is_equal(2)
