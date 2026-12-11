extends GdUnitTestSuite
## Reward Calculation (코인·XP·레벨·잠금 해제) — RW-T01~T18(TEST_PLAN §3.2, RewardCalculator — DATA_MODEL §11.1 규칙 1~10 · 값 GAME_DESIGN §7.4·§7.3). P4-A.
## 실물: RewardCalculator·UnlockEvaluator·실제 core/data/progression/rewards.json·xp_levels.json(RewardTable·XpTable 제품 읽기) ·
##   StageDefinition·SaveData·ProgressView · 레지스트리가 필요한 행(RW-T09·T10·T16)은 제품 ModuleService.discover_all로 등록한 **실제 모듈**
##   (`res://modules` — 출시 4개, P5-I 원형: RW-T16 = 실제 W2~W4 해금 사슬). (P4-FT — Queen D-086 · 반박 검토 RA-07:
##   전에는 W1 대역(p4_world_fixture — 정본 표를 옮긴 견본)이었다.) RW-T07은 실제 SaveManager(InMemorySaveStorage 대역 + FakeClock 대역)·
##   ProgressionService.apply_success로 "적용 후 best_stars 유지"를 본다.
## 대역(Mock): InMemoryModuleSource(규칙 행의 스테이지 한 장 — p4_world_fixture.stage_doc, 보드 `...G`) · InMemorySaveStorage · FakeClock ·
##   MemoryLogSink.
## 레벨 업이 끼면 보상 행의 코인 합이 달라진다 — 규칙 2~4 행은 레벨 경계를 넘지 않는 XP에서 시작하고, 경계를 넘는 RW-T03(정본 "첫 성공 35 XP
## → Lv 2")은 coins_breakdown.stage(스테이지 몫)와 level_up 몫을 따로 단언한다(PHASE4_NOTES_A N-A03).

const Fixture := preload("res://tests/support/p4_world_fixture.gd")
const REWARDS_PATH: String = "res://core/data/progression/rewards.json"
const XP_PATH: String = "res://core/data/progression/xp_levels.json"
const GAME_DESIGN_PATH: String = "res://docs/game-design/GAME_DESIGN.md"
const W1: String = "adventure_island"
const SID: StringName = &"adventure_island.s03"

var _table: RewardTable = null
var _xp: XpTable = null


func before() -> void:
	_table = RewardTable.from_dict(_json(REWARDS_PATH)).value
	_xp = XpTable.from_dict(_json(XP_PATH)).value
	assert_object(_table).is_not_null()
	assert_object(_xp).is_not_null()


func after() -> void:
	_table = null
	_xp = null


func _json(path: String) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).override_failure_message(path).is_equal(OK)
	return j.data


func _stage(kind: String = "normal", rewards: Dictionary = {}, sid: String = String(SID), coins: int = 1) -> StageDefinition:
	var d: Dictionary = Fixture.stage_doc(sid, "", kind, {})
	if not rewards.is_empty():
		d["rewards"] = rewards
	if coins == 2:
		d["entities"] = [{"id": "coin_1", "type": "coin", "cell": [1, 0]}, {"id": "coin_2", "type": "coin", "cell": [2, 0]}]
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).is_true()
	return r.value


func _result(success: bool, stars: int, sid: StringName = SID, coins: PackedStringArray = PackedStringArray()) -> StageResult:
	var res := StageResult.new()
	res.stage_id = sid
	res.success = success
	res.stars = stars if success else 0
	res.blocks_used = 1
	res.commands_executed = 3
	res.coins_collected = coins
	return res


## stages = stage_id → StageProgress 일부(빠진 칸은 SaveData 기본). xp·coins = 지갑
func _view(stages: Dictionary = {}, xp: int = 0, coins: int = 0, extra: Dictionary = {}) -> ProgressView:
	var s := SaveData.new()
	for k: Variant in stages.keys():
		s.stages[String(k)] = (stages[k] as Dictionary).duplicate(true)
	s.xp_total = xp
	s.coins = coins
	for k2: Variant in extra.get("missions", {}).keys():
		s.missions[String(k2)] = extra["missions"][k2]
	for k3: Variant in extra.get("worlds", {}).keys():
		s.worlds[String(k3)] = extra["worlds"][k3]
	for c: Variant in extra.get("owned", []):
		s.cosmetics_owned.append(String(c))
	return ProgressView.new(s)


func _reward_in(stage: StageDefinition, result: StageResult, view: ProgressView) -> RewardInput:
	var i := RewardInput.new()
	i.stage = stage
	i.result = result
	i.progress = view
	i.table = _table
	i.xp_table = _xp
	return i


func _done(stars: int = 3, attempts: int = 1) -> Dictionary:
	return {"completed": true, "best_stars": stars, "attempts": attempts}


## 실제 W1 + 견본 W2 등록(제품 ModuleService.discover_all) — 레지스트리 질의가 필요한 행
func _registry() -> WorldRegistry:
	var b: Dictionary = Fixture.boot_sources(Fixture.real_sources())
	var reg: WorldRegistry = b["registry"]
	assert_bool(reg.has_world(&"adventure_island")).override_failure_message(str((b["report"] as ModuleLoadReport).to_dict())).is_true()
	assert_bool(reg.has_world(Fixture.real_w2())).is_true()   # 지금의 W2(실제 robo_factory 또는 견본 sample_w2 — P5-T)
	assert_str(reg.get_world(&"adventure_island").root).contains("res://modules")         # 실제 W1(메모리 대역이 아님)
	assert_int(reg.get_world(&"adventure_island").stages.size()).is_equal(12)
	return reg


## W1 스테이지 s01..s<upto> 완료(3별) 기록
func _w1_done(upto: int, except: Array = []) -> Dictionary:
	var out: Dictionary = {}
	for i: int in range(1, upto + 1):
		var sid: String = "%s.s%02d" % [W1, i]
		if not except.has(sid):
			out[sid] = _done(3)
	return out


func _registry_input(reg: WorldRegistry, sid: StringName, result: StageResult, view: ProgressView) -> RewardInput:
	var i: RewardInput = _reward_in(reg.get_stage(sid), result, view)
	i.mission = reg.get_mission_for_stage(sid)
	i.world = reg.get_world(reg.get_stage_world_id(sid))
	i.registry = reg
	return i


## @test-id RW-T01
func test_failure_grants_nothing_never_negative() -> void:
	var view: ProgressView = _view({String(SID): {"completed": false, "best_stars": 0, "attempts": 3}}, 100, 50)
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(false, 0, SID, PackedStringArray(["coin_1"])), view))
	assert_object(g).is_not_null()
	assert_int(g.coins).is_equal(0)
	assert_int(g.xp).is_equal(0)                                                  # 실패 XP 없음(U-DM-08)
	assert_bool(g.first_clear).is_false()
	assert_int(g.new_stars).is_equal(0)
	assert_array(Array(g.items)).is_empty()
	assert_array(Array(g.achievements)).is_empty()
	assert_array(Array(g.new_coin_entities)).is_empty()                           # 실패한 실행의 코인은 보여 주기만(규칙 8)
	assert_int(g.level_after).is_equal(g.level_before)
	var d: Dictionary = g.to_dict()
	for part: Variant in (d["coins_breakdown"] as Dictionary).values() + (d["xp_breakdown"] as Dictionary).values():
		assert_int(int(part)).is_equal(0)
	for kind: Variant in (d["unlocked"] as Dictionary).values():
		assert_array(kind).is_empty()
	# 입력 지갑·XP 그대로(차감 없음 — D-026)
	assert_int(view.get_coins()).is_equal(50)
	assert_int(view.get_xp_total()).is_equal(100)
	assert_int(view.get_stage_attempts(SID)).is_equal(3)


## @test-id RW-T02
func test_first_clear_normal_two_stars() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 2), _view({}, 48)))   # Lv 3(48) — 경계 안
	assert_int(g.coins).is_equal(10 + 5 * 2)
	assert_int(g.xp).is_equal(20 + 5 * 2)
	assert_bool(g.first_clear).is_true()
	assert_int(g.new_stars).is_equal(2)
	assert_int(g.coins_breakdown[&"stage"]).is_equal(20)
	assert_int(g.xp_breakdown[&"stage"]).is_equal(30)
	assert_int(g.level_before).is_equal(3)
	assert_int(g.level_after).is_equal(3)


## @test-id RW-T03
func test_first_clear_three_stars() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({}, 0)))
	assert_int(g.coins_breakdown[&"stage"]).is_equal(25)                          # 10 + 5×3
	assert_int(g.xp).is_equal(35)                                                 # 20 + 5×3 — GAME_DESIGN "첫 성공 35 XP → Lv 2"
	assert_int(g.level_before).is_equal(1)
	assert_int(g.level_after).is_equal(2)
	assert_int(g.coins_breakdown[&"level_up"]).is_equal(10)                       # 규칙 10 — Lv 2 레벨 보상(코인 10)
	assert_int(g.coins).is_equal(25 + 10)
	assert_int(g.new_stars).is_equal(3)


## @test-id RW-T04
func test_first_clear_challenge() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("challenge"), _result(true, 3), _view({}, 240)))   # Lv 6 경계 안
	assert_int(g.coins).is_equal(30 + 10 * 3)
	assert_int(g.xp).is_equal(50 + 10 * 3)
	assert_bool(g.first_clear).is_true()
	assert_int(g.level_after).is_equal(g.level_before)


## @test-id RW-T05
func test_replay_with_new_stars() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({String(SID): _done(1)}, 240)))
	assert_int(g.coins).is_equal(5 * 2)
	assert_int(g.xp).is_equal(5 * 2)
	assert_bool(g.first_clear).is_false()
	assert_int(g.new_stars).is_equal(2)


## @test-id RW-T06
func test_replay_without_new_stars() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({String(SID): _done(3)}, 240)))
	assert_int(g.coins).is_equal(0)                                               # replay 코인 0(파밍 방지)
	assert_int(g.xp).is_equal(2)
	assert_int(g.new_stars).is_equal(0)
	assert_bool(g.first_clear).is_false()


## @test-id RW-T07
func test_replay_fewer_stars_keeps_best() -> void:
	var clock := FakeClock.new()
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var log_ := BokoLog.new(sinks, BokoLog.Level.DEBUG)
	var save := SaveManager.new(InMemorySaveStorage.new(clock), clock, EventManager.new(), log_)
	save.load_or_create()
	save.get_data().stages[String(SID)] = {"completed": true, "best_stars": 3, "best_blocks": 1, "best_commands": 3, "attempts": 2,
			"first_cleared_at": 1, "gems_collected": [], "hints_used_max_level": 0}
	save.get_data().xp_total = 240
	var ps := ProgressionService.new(save, null, _table, _xp, EventManager.new(), clock, log_)
	var stage: StageDefinition = _stage()
	var res: StageResult = _result(true, 1)
	res.blocks_used = 7
	var input: RewardInput = ps.reward_input(stage, res)
	var g: RewardGrant = RewardCalculator.calculate(input)
	assert_int(g.coins).is_equal(0)                                               # replay
	assert_int(g.xp).is_equal(2)
	assert_int(g.new_stars).is_equal(0)
	ps.apply_success(stage, res, g)
	var view: ProgressView = save.get_progress_view()
	assert_int(view.get_stage_best_stars(SID)).is_equal(3)                        # 최고 기록 유지(F9)
	assert_int(int(view.get_stage_record(SID)["best_blocks"])).is_equal(1)
	assert_int(view.get_stage_attempts(SID)).is_equal(3)
	assert_int(view.get_xp_total()).is_equal(242)
	assert_array(sink.unconsumed_errors()).is_empty()


## @test-id RW-T08
func test_persistence_bonus_once() -> void:
	# 첫 성공 전 실패 ≥ 1(저장 attempts 2, completed false) → XP +5 한 번(D-073 · DATA_MODEL §11.1 규칙 9)
	var failed_before: ProgressView = _view({String(SID): {"completed": false, "best_stars": 0, "attempts": 2}}, 240)
	var g1: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), failed_before))
	assert_int(g1.xp_breakdown[&"persistence"]).is_equal(5)
	assert_int(g1.xp).is_equal(35 + 5)
	assert_int(g1.coins).is_equal(25)                                             # 끈기는 XP만
	# 두 번째 성공(이미 completed) → 없음
	var g2: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({String(SID): _done(2, 3)}, 280)))
	assert_int(g2.xp_breakdown[&"persistence"]).is_equal(0)
	# 첫 시도에 성공(attempts 0) → 없음
	var g3: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({}, 240)))
	assert_int(g3.xp_breakdown[&"persistence"]).is_equal(0)
	assert_int(g3.xp).is_equal(35)


## @test-id RW-T09
func test_mission_complete_bonus_once() -> void:
	var reg: WorldRegistry = _registry()
	var s10 := StringName(W1 + ".s10")
	assert_str(String(reg.get_mission_for_stage(s10).mission_id)).is_equal(W1 + ".m04")   # m04 = s09·s10(정본 표)
	var before: ProgressView = _view(_w1_done(9), 240)
	var g: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s10, _result(true, 3, s10), before))
	assert_int(g.coins_breakdown[&"mission"]).is_equal(20)
	assert_int(g.xp_breakdown[&"mission"]).is_equal(30)
	# 다시 성공(미션 이미 완료) → 없음
	var again: ProgressView = _view(_w1_done(10), 400, 0, {"missions": {W1 + ".m04": {"state": "completed"}}})
	var g2: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s10, _result(true, 3, s10), again))
	assert_int(g2.coins_breakdown[&"mission"]).is_equal(0)
	assert_int(g2.xp_breakdown[&"mission"]).is_equal(0)
	# 미션 첫 스테이지만 성공(나머지 남음) → 없음
	var s09 := StringName(W1 + ".s09")
	var g3: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s09, _result(true, 3, s09), _view(_w1_done(8), 240)))
	assert_int(g3.coins_breakdown[&"mission"]).is_equal(0)


## @test-id RW-T10
func test_world_complete_bonus_once() -> void:
	var reg: WorldRegistry = _registry()
	var s12 := StringName(W1 + ".s12")
	var world_doc: Dictionary = reg.get_world(&"adventure_island").world.to_dict()
	var ach_r: Result = AchievementDefinition.from_dict((world_doc["achievements"] as Array)[0])
	assert_bool(ach_r.ok).is_true()
	# 도전 s12 포함 모든 스테이지 첫 충족(s01~s11 완료 + s12 첫 성공)
	var before: ProgressView = _view(_w1_done(11), 600, 0, {"missions": {W1 + ".m01": {"state": "completed"}}})
	var input: RewardInput = _registry_input(reg, s12, _result(true, 3, s12), before)
	input.achievements = [ach_r.value]
	var g: RewardGrant = RewardCalculator.calculate(input)
	assert_int(g.coins_breakdown[&"world"]).is_equal(100)
	assert_int(g.xp_breakdown[&"world"]).is_equal(150)
	assert_array(Array(g.items)).contains([W1 + ".cos_hat_leaf"])                 # 월드 꾸미기 1
	assert_array(Array(g.achievements)).contains([W1 + ".ach_world_complete"])    # world_completed 업적(보상 null)
	assert_int(g.coins_breakdown[&"achievement"]).is_equal(0)
	# 그 뒤(월드 이미 완료) → 없음
	var done: Dictionary = _w1_done(12)
	var after: ProgressView = _view(done, 900, 0, {"worlds": {W1: {"unlocked": true, "completed": true}},
			"missions": {W1 + ".m05": {"state": "completed"}}, "owned": [W1 + ".cos_hat_leaf"]})
	var g2: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s12, _result(true, 3, s12), after))
	assert_int(g2.coins_breakdown[&"world"]).is_equal(0)
	assert_int(g2.xp_breakdown[&"world"]).is_equal(0)
	assert_array(Array(g2.items)).is_empty()
	# 도전 하나가 남으면(s12 미완) 일반 스테이지 마지막을 깨도 월드 완료 아님
	var s11 := StringName(W1 + ".s11")
	var g3: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s11, _result(true, 3, s11), _view(_w1_done(10), 600)))
	assert_int(g3.coins_breakdown[&"world"]).is_equal(0)


## @test-id RW-T11
func test_achievement_reward_added() -> void:
	var a := AchievementDefinition.new()
	a.achievement_id = &"adventure_island.ach_first_clear"
	a.condition = {"type": "stages_completed_total", "count": 1}
	a.reward = {"coins": 10, "xp": 0, "items": []}
	var quiet := AchievementDefinition.new()                                      # 아직 충족 안 됨
	quiet.achievement_id = &"adventure_island.ach_ten"
	quiet.condition = {"type": "stages_completed_total", "count": 10}
	quiet.reward = {"coins": 20, "xp": 0, "items": []}
	var input: RewardInput = _reward_in(_stage(), _result(true, 2), _view({}, 48))
	input.achievements = [a, quiet]
	var g: RewardGrant = RewardCalculator.calculate(input)
	assert_array(Array(g.achievements)).contains_exactly(["adventure_island.ach_first_clear"])
	assert_int(g.coins_breakdown[&"achievement"]).is_equal(10)
	assert_int(g.coins).is_equal(20 + 10)                                         # 스테이지 20 + 업적 10 합산
	# 이미 가진 업적은 다시 주지 않는다
	var s := SaveData.new()
	s.achievements["adventure_island.ach_first_clear"] = {"unlocked_at": 1}
	s.xp_total = 48
	var input2: RewardInput = _reward_in(_stage(), _result(true, 2), ProgressView.new(s))
	input2.achievements = [a]
	var g2: RewardGrant = RewardCalculator.calculate(input2)
	assert_array(Array(g2.achievements)).is_empty()
	assert_int(g2.coins_breakdown[&"achievement"]).is_equal(0)


## @test-id RW-T12
func test_owned_cosmetic_not_regranted() -> void:
	var rewards: Dictionary = {"first_clear": {"coins": 10, "xp": 20, "items": ["adventure_island.cos_hat_leaf", "adventure_island.cos_scarf"]}}
	var owned: ProgressView = _view({}, 48, 0, {"owned": ["adventure_island.cos_hat_leaf"]})
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("normal", rewards), _result(true, 2), owned))
	assert_array(Array(g.items)).contains_exactly(["adventure_island.cos_scarf"])  # 가진 것은 빠짐
	var fresh: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("normal", rewards), _result(true, 2), _view({}, 48)))
	assert_array(Array(fresh.items)).contains_exactly(["adventure_island.cos_hat_leaf", "adventure_island.cos_scarf"])
	assert_int(g.coins).is_equal(fresh.coins)                                     # 코인 환산 없음
	assert_int(g.xp).is_equal(fresh.xp)


## @test-id RW-T13
func test_level_boundaries() -> void:
	assert_int(_xp.level_for(0)).is_equal(1)
	assert_int(_xp.level_for(15)).is_equal(1)
	assert_int(_xp.level_for(16)).is_equal(2)                                     # 정확히 16 = Lv 2
	assert_int(_xp.level_for(3040)).is_equal(20)
	assert_int(_xp.level_for(3100)).is_equal(20)                                  # 최대 유지
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({}, 0)))   # 0 → 35
	assert_int(g.level_before).is_equal(1)
	assert_int(g.level_after).is_equal(2)
	var top: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({}, 3030)))   # 3030 → 3065
	assert_int(top.level_before).is_equal(19)
	assert_int(top.level_after).is_equal(20)
	assert_str(top.new_title_key).is_equal("core.ui.rank.blockwind_master.title")
	assert_array(Array(top.items)).contains(["core.cos_color_gold"])               # Lv 20 꾸미기(GAME_DESIGN §7.6 — D-076 지급 기록)
	var over: RewardGrant = RewardCalculator.calculate(_reward_in(_stage(), _result(true, 3), _view({}, 3100)))
	assert_int(over.level_before).is_equal(20)
	assert_int(over.level_after).is_equal(20)
	assert_int(over.coins_breakdown[&"level_up"]).is_equal(0)


## @test-id RW-T14
func test_stage_coins_once_per_entity() -> void:
	var stage: StageDefinition = _stage("normal", {}, String(SID), 2)
	var both := PackedStringArray(["coin_1", "coin_2"])
	var g1: RewardGrant = RewardCalculator.calculate(_reward_in(stage, _result(true, 3, SID, both), _view({}, 48)))
	assert_int(g1.coins_breakdown[&"stage_coins"]).is_equal(2)
	assert_array(Array(g1.new_coin_entities)).contains_exactly(["coin_1", "coin_2"])
	var rec: Dictionary = _done(3)
	rec["coins_collected"] = ["coin_1", "coin_2"]
	var g2: RewardGrant = RewardCalculator.calculate(_reward_in(stage, _result(true, 3, SID, both), _view({String(SID): rec}, 100)))
	assert_int(g2.coins_breakdown[&"stage_coins"]).is_equal(0)                   # 같은 스테이지 재성공 = 엔티티당 평생 1회
	assert_array(Array(g2.new_coin_entities)).is_empty()
	var g3: RewardGrant = RewardCalculator.calculate(_reward_in(stage, _result(false, 0, SID, both), _view({}, 48)))
	assert_int(g3.coins_breakdown[&"stage_coins"]).is_equal(0)                   # 실패한 실행 = 보여 주기만
	assert_int(g3.coins).is_equal(0)


## @test-id RW-T15
func test_stage_rewards_override_core_defaults() -> void:
	var g: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("normal", {"first_clear": {"coins": 15}}), _result(true, 2), _view({}, 48)))
	assert_int(g.coins_breakdown[&"stage"]).is_equal(15 + 5 * 2)                 # first_clear 코인 15 사용(Core 10 대신)
	assert_int(g.xp_breakdown[&"stage"]).is_equal(20 + 5 * 2)                    # 덮어쓰지 않은 칸 = Core 기본(N-A04)
	var star: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("normal", {"per_new_star": {"coins": 1, "xp": 1}}),
			_result(true, 2), _view({}, 48)))
	assert_int(star.coins_breakdown[&"stage"]).is_equal(10 + 1 * 2)
	var rep: RewardGrant = RewardCalculator.calculate(_reward_in(_stage("normal", {"replay": {"coins": 3, "xp": 4}}),
			_result(true, 3), _view({String(SID): _done(3)}, 240)))
	assert_int(rep.coins).is_equal(3)
	assert_int(rep.xp).is_equal(4)


## (P5-I 원형 — VR-4) 원형 입력 = **실제 robo_factory world.json** 해금(GAME_DESIGN §7.1 `stage_completed adventure_island.s10` — 조건은 코드가 아니라
## 실제 모듈 데이터에서 읽는다). 더해 실제 사슬 전부: 등록된 월드마다 world.json 해금이 "스테이지 하나 완료"이면 그 스테이지 성공(같은 월드 앞
## 스테이지 완료 상태)이 그 월드 **하나만** 열고, 그 앞 스테이지 성공은 열지 않는다(W2 ← W1 s10 · W3 ← W2 s09 · W4 ← W3 s09 — 데이터에서 셈)
## @test-id RW-T16
func test_unlocked_lists() -> void:
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	var reg: WorldRegistry = _registry()
	var s10 := StringName(W1 + ".s10")
	var g: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s10, _result(true, 3, s10), _view(_w1_done(9), 240)))
	assert_array(g.unlocked[&"worlds"]).contains_exactly([String(Fixture.real_w2())])
	# 실제 사슬(데이터): 월드 X의 해금 = stage_completed S(월드 Y) — S 성공은 X 하나만, S 바로 앞 스테이지 성공은 아무 월드도
	var links: int = 0
	for rw: RegisteredWorld in reg.list_worlds():
		var reqs: Array = rw.world.unlock.get("requires", []) as Array
		if reqs.size() != 1 or String((reqs[0] as Dictionary).get("type", "")) != "stage_completed":
			continue
		var gate := StringName(String((reqs[0] as Dictionary)["stage_id"]))
		var y: StringName = reg.get_stage_world_id(gate)
		var order: Array[StringName] = []
		for st: StageDefinition in reg.list_stages(y):
			order.append(st.stage_id)
		var at: int = order.find(gate)
		assert_int(at).override_failure_message("%s gate %s not in %s" % [rw.module_id, gate, y]).is_greater(0)
		var before: Dictionary = {}
		for i: int in range(at - 1):
			before[String(order[i])] = _done(3)
		var g_prev: RewardGrant = RewardCalculator.calculate(_registry_input(reg, order[at - 1], _result(true, 3, order[at - 1]), _view(before, 240)))
		assert_array(g_prev.unlocked[&"worlds"]).override_failure_message("%s success opened %s" % [order[at - 1], str(g_prev.unlocked)]).is_empty()
		before[String(order[at - 1])] = _done(3)
		var g_gate: RewardGrant = RewardCalculator.calculate(_registry_input(reg, gate, _result(true, 3, gate), _view(before, 240)))
		assert_array(g_gate.unlocked[&"worlds"]).override_failure_message("%s → %s" % [gate, str(g_gate.unlocked)]).contains_exactly([String(rw.module_id)])
		links += 1
		print("RW_T16 %s ← %s(%s)" % [rw.module_id, gate, y])
	assert_int(links).override_failure_message("no stage-gated world in the registry").is_greater_equal(TestModuleRoots.release_worlds().size() - 1)
	assert_array(g.unlocked[&"stages"]).contains_exactly([W1 + ".s11"])          # 그 성공 스테이지의 다음 스테이지
	assert_array(g.unlocked[&"missions"]).contains_exactly([W1 + ".m05"])        # s11이 열리면 m05(첫 스테이지 규칙)
	# 조건을 이미 충족한 뒤의 성공(s10 재성공)은 새로 열린 것이 없다
	var g2: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s10, _result(true, 3, s10), _view(_w1_done(10), 400)))
	assert_array(g2.unlocked[&"worlds"]).is_empty()
	assert_array(g2.unlocked[&"stages"]).is_empty()
	# 해금 직전(s09)의 성공은 월드를 열지 않는다(s10만 열림)
	var s09 := StringName(W1 + ".s09")
	var g3: RewardGrant = RewardCalculator.calculate(_registry_input(reg, s09, _result(true, 3, s09), _view(_w1_done(8), 240)))
	assert_array(g3.unlocked[&"worlds"]).is_empty()
	assert_array(g3.unlocked[&"stages"]).contains_exactly([W1 + ".s10"])


## @test-id RW-T17
func test_calculate_is_pure() -> void:
	var reg: WorldRegistry = _registry()
	var s10 := StringName(W1 + ".s10")
	var s := SaveData.new()
	for k: Variant in _w1_done(9).keys():
		s.stages[String(k)] = _done(3, 2)
	s.stages[String(s10)] = {"completed": false, "best_stars": 0, "attempts": 1, "coins_collected": []}
	s.xp_total = 240
	var view := ProgressView.new(s)
	var res: StageResult = _result(true, 3, s10, PackedStringArray(["coin_1"]))
	var input: RewardInput = _registry_input(reg, s10, res, view)
	var save_before: String = JSON.stringify(s.to_dict())
	var res_before: String = JSON.stringify(res.to_dict())
	var stage_before: String = JSON.stringify(input.stage.to_dict())
	var table_before: String = JSON.stringify(_table.to_dict())
	var xp_before: String = JSON.stringify(_xp.to_dict())
	var a: Dictionary = RewardCalculator.calculate(input).to_dict()
	var b: Dictionary = RewardCalculator.calculate(input).to_dict()
	assert_str(JSON.stringify(a)).is_equal(JSON.stringify(b))                    # 결정적
	assert_str(JSON.stringify(s.to_dict())).is_equal(save_before)               # 입력 불변
	assert_str(JSON.stringify(res.to_dict())).is_equal(res_before)
	assert_str(JSON.stringify(input.stage.to_dict())).is_equal(stage_before)
	assert_str(JSON.stringify(_table.to_dict())).is_equal(table_before)
	assert_str(JSON.stringify(_xp.to_dict())).is_equal(xp_before)
	assert_int(int(a["coins"])).is_greater(0)                                    # 빈 결과의 공허 통과가 아님


## 데이터 표류 감지: 실제 rewards.json·xp_levels.json(파일을 직접 읽음)이 GAME_DESIGN §7.4·§7.3·§7.6 표(문서를 직접 읽음)와 같다
## @test-id RW-T18
func test_values_match_rewards_json() -> void:
	var raw: Dictionary = _json(REWARDS_PATH)
	var gd: String = FileAccess.get_file_as_string(GAME_DESIGN_PATH)
	assert_str(gd).is_not_empty()
	var rows: Dictionary = _reward_rows(_section(gd, "### 7.4"))
	var expect: Dictionary = {                                                   # §7.4 행 → rewards.json 키
		"first_clear_normal": ["first_clear"], "first_clear_challenge": ["first_clear_challenge"],
		"per_new_star_normal": ["per_new_star"], "per_new_star_challenge": ["per_new_star_challenge"], "replay": ["replay"],
		"mission_complete": ["mission_complete"], "world_complete": ["world_complete"],
	}
	for row: String in expect.keys():
		assert_bool(rows.has(row)).override_failure_message("GAME_DESIGN §7.4 row missing: " + row).is_true()
		var key: String = expect[row][0]
		var file_r: Dictionary = raw[key]
		assert_int(int(file_r["coins"])).override_failure_message(row + " coins").is_equal(int(rows[row][0]))
		assert_int(int(file_r["xp"])).override_failure_message(row + " xp").is_equal(int(rows[row][1]))
	assert_int(int(raw["persistence_bonus"]["xp"])).is_equal(int(rows["persistence"][1]))
	assert_int(int(rows["persistence"][0])).is_equal(0)
	assert_int(int(raw["stage_coin_value"])).is_equal(int(rows["stage_coin"][0]))
	assert_int(_table.persistence_bonus_xp).is_equal(int(rows["persistence"][1]))   # 제품 읽기도 같은 값
	# §7.3 레벨 표(누적 XP 행) · 칭호 레벨 · 레벨 업 코인 · §7.6 레벨 꾸미기
	var sec73: String = _section(gd, "### 7.3")
	var xp_row: Array = []
	for line: String in sec73.split("\n"):
		if line.begins_with("| 누적 XP"):
			for cell: String in _cells(line).slice(1):
				xp_row.append(int(cell))
	assert_int(xp_row.size()).is_equal(20)
	var levels: Array = _json(XP_PATH)["levels"]
	assert_int(levels.size()).is_equal(20)
	var title_levels: Array = _title_levels(sec73)
	assert_array(title_levels).contains_exactly([1, 5, 10, 15, 20])
	var level_items: Dictionary = _level_cosmetics(_section(gd, "### 7.6"))
	assert_int(level_items.size()).is_equal(4)
	for i: int in range(20):
		var lv: Dictionary = levels[i]
		var n: int = i + 1
		assert_int(int(lv["level"])).is_equal(n)
		assert_int(int(lv["xp_required"])).override_failure_message("xp_required Lv%d" % n).is_equal(int(xp_row[i]))
		assert_int(int(lv["xp_required"])).is_equal(8 * n * (n - 1))
		assert_int(_xp.level_for(int(xp_row[i]))).is_equal(n)
		assert_bool(lv.has("title_key")).override_failure_message("title Lv%d" % n).is_equal(title_levels.has(n))
		if n == 1:
			assert_bool(lv.has("reward")).is_false()
			continue
		assert_int(int(lv["reward"]["coins"])).is_equal(10)                       # "레벨마다 코인 10"
		var items: Array = lv["reward"].get("items", [])
		if level_items.has(n):
			assert_array(items).contains_exactly([level_items[n]])
		else:
			assert_array(items).is_empty()


# --- GAME_DESIGN 표 읽기(마크다운) -----------------------------------------------------------
func _section(text: String, header: String) -> String:
	var start: int = text.find("\n" + header)
	assert_int(start).override_failure_message("section " + header).is_greater(-1)
	var end: int = text.find("\n### ", start + 1)
	return text.substr(start, end - start if end > start else -1)


func _cells(line: String) -> Array[String]:
	var out: Array[String] = []
	var parts: PackedStringArray = line.split("|")
	for i: int in range(1, parts.size() - 1):
		out.append(parts[i].strip_edges())
	return out


## 칸에서 첫 정수(** 강조·"/ 개" 꼬리 무시). 없으면 -1
func _first_int(cell: String) -> int:
	var re := RegEx.new()
	re.compile("\\d+")
	var m: RegExMatch = re.search(cell)
	return int(m.get_string()) if m != null else -1


## §7.4 표 → 행 이름 → [코인, XP]
func _reward_rows(sec: String) -> Dictionary:
	var out: Dictionary = {}
	for line: String in sec.split("\n"):
		if not line.begins_with("| "):
			continue
		var c: Array[String] = _cells(line)
		if c.size() < 3:
			continue
		var label: String = c[0]
		var key: String = ""
		if label.begins_with("`first_clear`"):
			key = "first_clear_challenge" if label.contains("도전") else "first_clear_normal"
		elif label.begins_with("`per_new_star`"):
			key = "per_new_star_challenge" if label.contains("도전") else "per_new_star_normal"
		elif label.begins_with("`replay`"):
			key = "replay"
		elif label.begins_with("끈기 보너스"):
			key = "persistence"
		elif label.begins_with("`mission_complete`"):
			key = "mission_complete"
		elif label.begins_with("`world_complete`"):
			key = "world_complete"
		elif label.begins_with("스테이지 안 `coin`"):
			key = "stage_coin"
		if not key.is_empty():
			out[key] = [_first_int(c[1]), _first_int(c[2])]
	return out


## §7.3 "칭호: Lv1 … · Lv5 …" → 레벨 목록
func _title_levels(sec: String) -> Array:
	var out: Array = []
	for line: String in sec.split("\n"):
		if line.begins_with("- 칭호:"):
			var re := RegEx.new()
			re.compile("Lv\\s?(\\d+)")
			for m: RegExMatch in re.search_all(line):
				out.append(int(m.get_string(1)))
	return out


## §7.6 표의 "reward | Lv N" 행 → {N: cosmetic_id}
func _level_cosmetics(sec: String) -> Dictionary:
	var out: Dictionary = {}
	for line: String in sec.split("\n"):
		if not line.begins_with("| `"):
			continue
		var c: Array[String] = _cells(line)
		if c.size() < 6 or c[4] != "reward" or not c[5].begins_with("Lv"):
			continue
		out[_first_int(c[5])] = c[0].replace("`", "")
	return out
