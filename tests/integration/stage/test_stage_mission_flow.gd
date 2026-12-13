extends GdUnitTestSuite
## Stage ↔ Mission 연동 — IT-SM-01~11(TEST_PLAN §3.5, ARCHITECTURE §5.14.5 ST-1·ST-2·ST-5 · §5.14.10 · §6.5 · DATA_MODEL §8.3·§11.1·§12.3). P4-A.
## 조립 = 제품 CompositionRoot(TestServices) — GameManager·StageManager·StageOutcomeService·ProgressionService·MissionService·WorldManager·
##   SaveManager·ModuleService·실제 blocks.json·mechanics.json·rewards.json·xp_levels.json(CoreDataLoader) 모두 실물. 실행 = 세션 컨트롤러 +
##   제품 InstantPresenter(headless 제품 경로 — TEST_PLAN §1.4 (가)), 연출을 붙잡아야 하는 행(IT-SM-06·09·11 ②)만 RecordingPresenter 대역.
## 모듈 = **실제 모듈**(`res://modules` — 출시 4개, ResModuleSource — P5-I 원형: IT-SM-08의 해금 대상 = 실제 robo_factory, 사슬 다음 칸 = 실제 W3·W4).
##   프로그램 = 그 스테이지 JSON의 **기준 해답**(★3 `par` · ★2 · 실패 예시 — 데이터가 정한 것, 편집 연산으로 넣음).
##   (P4-FT — Queen D-086 · 반박 검토 RA-07: 전에는 W1 대역(p4_world_fixture — 보드 한 줄 `...G`)으로 돌았다. 대역과 실제 W1의 미션 표·보상 값은
##   같았지만(R-α 대조 어긋남 0) 값이 갈라지면 시험이 못 잡으므로 실제 W1로 바꿨다.)
## 대역(Mock): InMemorySaveStorage · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink · RecordingPresenter.
##   SceneManager 자리에서 이 suite가 GameManager.on_route_finished(route)를 바로 부른다(공개 API — tests/integration/save/flow_support.gd와
##   같은 방식).
## (P6-PR — DATA_MODEL §11.1 규칙 11 · ARCHITECTURE §5.14.10 PS-5) 실제 Core 업적 카탈로그(achievements.json)가 들어와 실행을 시작하면
##   `core.ach_first_run`(runs_total 1 — 코인 10)을 실행 시작 때 받는다(스테이지 평가 밖). 지갑 기대값 = 평가 보상 + _first_run_coins().

const Fixture := preload("res://tests/support/p4_world_fixture.gd")
const W1: String = "adventure_island"
## 지금의 W2(P5-T — 실제 robo_factory가 res://modules에 있으면 그것, 없으면 견본 sample_w2 — TestModuleRoots)
var W2: String = String(TestModuleRoots.w2_id())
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
var _sources: Array = []
var _s: AppServices = null
var _evaluated: Array[Array] = []     # [StageResult, RewardGrant] — stage_evaluated 순서대로
var _routes: Array[Route] = []


func before_test() -> void:
	_sources = Fixture.real_sources()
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
			"core_data": CoreDataLoader.new(), "module_sources": _sources})
	assert_array(s.boot_errors).is_empty()
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	assert_bool(s.worlds.has_world(&"adventure_island")).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	assert_bool(s.worlds.has_world(StringName(W2))).is_true()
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


## (P6-PR) 실행 시작 업적 core.ach_first_run의 코인(받았으면 — 카탈로그 값, 아니면 0). 스테이지 보상이 아니다(PS-5 — 실패·Stop도 실행 시작)
func _first_run_coins() -> int:
	if not _view().has_achievement(&"core.ach_first_run"):
		return 0
	return int(_s.progression.get_achievement(&"core.ach_first_run").reward.get("coins", 0))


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


## 실제 스테이지의 기준 해답 프로그램(`boko.program`). kind = "par"(성공 ★3) · "two"(성공 ★2) · "fail"(실패 예시 — 첫째)
func _ref(stage_id: StringName, kind: String) -> Dictionary:
	var st: StageDefinition = _s.worlds.get_stage(stage_id)
	assert_object(st).override_failure_message("no stage %s" % stage_id).is_not_null()
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		var ok: bool = (kind == "fail" and not bool(e.get("success", true))) or \
				(kind != "fail" and bool(e.get("success", false)) and int(e.get("stars", 0)) == (3 if kind == "par" else 2))
		if ok:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	assert_bool(false).override_failure_message("%s has no %s reference solution" % [stage_id, kind]).is_true()
	return {}


## 편집 원본을 program(`boko.program`)의 main 문장으로 바꾼다 — 제품 편집 연산(EditOp)으로
func _set_program(session: StageSession, program: Dictionary) -> void:
	var m: ProgramModel = session.get_program()
	var src_r: Result = ProgramModel.from_dict(program)
	assert_bool(src_r.ok).is_true()
	var ids: Array[String] = []
	for n: ProgramNode in m.get_main():
		ids.append(n.node_id)
	for id: String in ids:
		assert_bool(m.apply(EditOp.remove_node(id)).ok).is_true()
	var i: int = 0
	for n2: ProgramNode in (src_r.value as ProgramModel).get_main():
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(m.apply(EditOp.insert_node(n2.to_dict(), at)).ok).is_true()
		i += 1


## 지금 세션 스테이지의 기준 해답(kind — _ref)을 끝까지 실행(제품 InstantPresenter — 결과 연출까지 같은 호출 안에서 끝남)
func _play(kind: String) -> RunReport:
	var session: StageSession = _s.stage_manager.get_session()
	assert_object(session).is_not_null()
	_set_program(session, _ref(session.stage.stage_id, kind))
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
	var draft: Dictionary = _ref(S01, "two")                                              # s01 ★2 해답(앞으로 1 × 3 — 블록 하나 더)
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
	var report: RunReport = _play("par")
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
	_play("par")
	var g1: RewardGrant = _last_grant()
	assert_int(g1.coins_breakdown[&"mission"]).is_equal(0)
	assert_bool(_s.game.next_stage().ok).is_true()
	_play("par")
	var g2: RewardGrant = _last_grant()
	assert_int(g2.coins_breakdown[&"mission"]).is_equal(20)                                # 미션 보상 1회(정본 표 m01 20/30)
	assert_int(g2.xp_breakdown[&"mission"]).is_equal(30)
	var rec: Dictionary = _view().get_mission_record(M01)
	assert_str(String(rec["state"])).is_equal("completed")
	assert_int(int(rec["completed_at"])).is_equal(_clock.unix_now())
	assert_int(_view().get_coins()).is_equal(g1.coins + g2.coins + _first_run_coins())            # + 실행 시작 업적(P6 — 규칙 11)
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
	var report: RunReport = _play("fail")
	assert_str(String(report.failure.code)).is_equal("goals_not_met")
	assert_int(_evaluated.size()).is_equal(1)
	assert_bool(_last_result().success).is_false()
	assert_object(_last_grant()).is_null()                                                 # 실패면 grant = null
	assert_int(_view().get_stage_attempts(S01)).is_equal(1)                                # attempts +1
	assert_bool(_view().is_stage_completed(S01)).is_false()
	assert_int(_view().get_stage_best_stars(S01)).is_equal(0)
	assert_int(_first_run_coins()).is_greater(0)                                           # (P6) 실행 시작 = core.ach_first_run(실패와 무관)
	assert_int(_view().get_coins()).is_equal(_first_run_coins())                           # 지갑·XP 그대로(차감도 지급도 없음 — D-026)
	assert_int(_view().get_xp_total()).is_equal(0)
	assert_dict(_view().get_mission_record(M01)).is_equal(mission_before)                 # 미션 그대로
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	_play("fail")
	assert_int(_view().get_stage_attempts(S01)).is_equal(2)
	assert_int(_s.stage_manager.get_session().get_attempt_info().attempt_index).is_equal(3)   # 다음 실행 = 저장 attempts + 1
	# 실패 뒤 첫 성공 = 끈기 보너스(D-073)
	_play("par")
	assert_int(_last_grant().xp_breakdown[&"persistence"]).is_equal(5)
	assert_int(_view().get_stage_attempts(S01)).is_equal(3)


## @test-id IT-SM-06
func test_stop_is_not_an_attempt() -> void:
	_to_hub()
	var session: StageSession = _enter(S01)
	_set_program(session, _ref(S01, "par"))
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
	assert_int(_view().get_coins()).is_equal(_first_run_coins())                           # 보상 0(실행 시작 업적만 — P6 규칙 11)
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
	_play("par")
	assert_bool(_s.game.next_stage().ok).is_true()
	_play("par")
	var done: Dictionary = _view().get_mission_record(M01)
	assert_str(String(done["state"])).is_equal("completed")
	assert_bool(_s.game.leave_stage(Route.Kind.HUB).ok).is_true()
	_clock.advance_sec(120)                                                               # 시각이 바뀌어도 완료 기록은 그대로여야 한다
	_enter(S01)
	_play("par")                                                           # 완료한 미션의 스테이지 다시 성공
	var g: RewardGrant = _last_grant()
	assert_bool(g.first_clear).is_false()
	assert_int(g.coins_breakdown[&"mission"]).is_equal(0)
	assert_int(g.xp).is_equal(2)                                                          # replay
	assert_dict(_view().get_mission_record(M01)).is_equal(done)                           # completed 유지(시각·현재 스테이지 그대로)
	assert_bool(_s.game.dismiss_result().ok).is_true()
	_play("fail")                                                                 # 다시 하다 실패해도
	assert_str(String(_view().get_mission_state(M01))).is_equal("completed")
	assert_str(String(_s.missions.mission_state(M01))).is_equal("completed")


## (P5-I 원형 — VR-4) 원형 입력 = **실제 robo_factory world.json** 해금(GAME_DESIGN §7.1 `stage_completed adventure_island.s10` — 기대 조건은 그 모듈
## 데이터에서 읽는다, 도전 s12 불필요). 더해 사슬의 다음 칸: W1 s10 성공 뒤에도 W2·W3 스테이지를 문지기로 둔 월드(W3·W4)는 locked 그대로이고
## 그 미충족 조건 = 각 world.json 해금 조건(간주 없음 — 앞 월드가 등록돼 있다)
## @test-id IT-SM-08
func test_world_unlock_follows_data() -> void:
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	var w2_unlock: Dictionary = _s.worlds.get_world(StringName(W2)).world.unlock
	assert_array(w2_unlock.get("requires", []) as Array).has_size(1)
	var w1_to_s09: Array = []
	for i: int in range(1, 10):
		w1_to_s09.append("%s.s%02d" % [W1, i])
	_seed_completed(w1_to_s09)                                                            # 충족 직전 진행(s01~s09)
	var before: WorldCard = _s.world_manager.get_world_card(StringName(W2))
	assert_str(String(before.state)).is_equal("locked")
	assert_int(before.unlock.unmet.size()).is_equal(1)
	assert_dict(before.unlock.unmet[0].to_dict()).is_equal((w2_unlock["requires"] as Array)[0] as Dictionary)   # 실제 W2 데이터
	assert_dict(before.unlock.unmet[0].to_dict()).is_equal({"type": "stage_completed", "stage_id": String(S10)})   # = GAME_DESIGN §7.1
	assert_array(before.unlock.assumed).is_empty()                                        # W1이 등록돼 있어 간주 없음
	assert_bool(_s.world_manager.check_enter(StringName(W2)).has_error_code(&"world_locked")).is_true()
	_to_hub()
	_enter(S10)
	_play("par")
	assert_array(_last_grant().unlocked[&"worlds"]).contains_exactly([W2])
	var after: WorldCard = _s.world_manager.get_world_card(StringName(W2))
	assert_str(String(after.state)).is_equal("open")                                      # 열림
	assert_bool(_s.world_manager.check_enter(StringName(W2)).ok).is_true()
	assert_bool(_view().is_stage_completed(&"adventure_island.s12")).is_false()           # 도전 s12 미완 그대로
	assert_bool(_view().is_stage_completed(&"adventure_island.s11")).is_false()
	assert_bool(_view().is_world_unlocked(StringName(W2))).is_true()                     # SV-4 기록
	assert_bool(bool(_stored()["progress"]["worlds"][W2]["unlocked"])).is_true()          # 파일에도(stage_success 저장)
	assert_str(String(_s.world_manager.get_world_card(&"adventure_island").state)).is_equal("open")   # s11·s12가 남아 월드 완료 아님
	# 사슬의 다음 칸(W2·W3 스테이지를 문지기로 둔 월드) — 아직 locked, 미충족 = 그 world.json 해금 조건
	var later: int = 0
	for rw: RegisteredWorld in _s.worlds.list_worlds():
		if rw.module_id == StringName(W1) or rw.module_id == StringName(W2):
			continue
		var reqs: Array = rw.world.unlock.get("requires", []) as Array
		if reqs.is_empty():
			continue
		var card: WorldCard = _s.world_manager.get_world_card(rw.module_id)
		assert_str(String(card.state)).override_failure_message("%s opened by W1 s10" % rw.module_id).is_equal("locked")
		assert_array(card.unlock.assumed).is_empty()
		var unmet: Array = []
		for c: UnlockCondition in card.unlock.unmet:
			unmet.append(c.to_dict())
		assert_array(unmet).override_failure_message("%s unmet %s" % [rw.module_id, str(unmet)]).is_equal(reqs)
		later += 1
	print("IT_SM_08 w2=%s later_locked=%d" % [W2, later])
	assert_int(later).is_greater_equal(TestModuleRoots.release_worlds().size() - 2)


## @test-id IT-SM-09
func test_exit_stage_saves_draft_and_stops() -> void:
	_to_hub()
	var session: StageSession = _enter(S01)
	_set_program(session, _ref(S01, "two"))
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
	assert_int(_view().get_coins()).is_equal(_first_run_coins())                           # 평가 보상 0(실행 시작 업적만 — P6 규칙 11)
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.HUB)


## @test-id IT-SM-10
func test_mission_progress_survives_rebuild() -> void:
	_to_hub()
	assert_bool(_s.missions.accept(M01).ok).is_true()
	_enter(S01)
	_play("par")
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
	_play("par")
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
	_set_program(s2, _ref(S01, "par"))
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
	_play("par")                                                          # 다시 성공해도 첫 클리어·스테이지 코인은 없다
	assert_bool(_last_grant().first_clear).is_false()
	assert_int(_last_grant().coins_breakdown[&"stage"]).is_equal(0)
	assert_int(_last_grant().coins_breakdown[&"stage_coins"]).is_equal(0)
	assert_int(_view().get_stage_attempts(S01)).is_equal(2)
