extends GdUnitTestSuite
## (P5-E1 — 계획 ID 없음) RewardCalculator 규칙 5가 채우는 **RewardGrant.world_completed**(DATA_MODEL §11.1 v0.7.11 · Queen D-096 Q-S2):
## 그 월드 completion을 **처음** 충족한 성공 결과 = 그 world_id(world_complete 보상과 같은 조건 — **보상이 0이어도**), 그 밖(실패 · 이미 완료 ·
## 아직 남음) = &""(to_dict null). 월드 완료 흐름(GameManager GM-8)이 이 값만 보고 컷신·끝 화면을 정한다.
## 실물: RewardCalculator · 실제 core/data/progression/rewards.json·xp_levels.json · 제품 ModuleService.discover_all로 등록한 **실제 W1**
##   (`res://modules` — completion all_stages 12). 대역: flow_test_support(StubLocalization·StubReportSink·StubClock) · MemoryLogSink.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const W1: String = "adventure_island"
const S11 := &"adventure_island.s11"
const S12 := &"adventure_island.s12"

var _table: RewardTable = null
var _xp: XpTable = null
var _reg: WorldRegistry = null


func before_test() -> void:
	_table = RewardTable.from_dict(_json("res://core/data/progression/rewards.json")).value
	_xp = XpTable.from_dict(_json("res://core/data/progression/xp_levels.json")).value
	var b: Dictionary = Support.boot([ResModuleSource.new("res://modules")])
	_reg = b["registry"]
	assert_bool(_reg.has_world(StringName(W1))).is_true()
	assert_int(_reg.get_world(StringName(W1)).stages.size()).is_equal(12)


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


func _json(path: String) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).is_equal(OK)
	return j.data


## s01..s<upto> 완료(3별) + extra(worlds·missions) 진행
func _view(upto: int, extra: Dictionary = {}) -> ProgressView:
	var s := SaveData.new()
	for i: int in range(1, upto + 1):
		s.stages["%s.s%02d" % [W1, i]] = {"completed": true, "best_stars": 3, "attempts": 1}
	for k: Variant in extra.get("worlds", {}).keys():
		s.worlds[String(k)] = extra["worlds"][k]
	return ProgressView.new(s)


func _grant(sid: StringName, success: bool, view: ProgressView) -> RewardGrant:
	var res := StageResult.new()
	res.stage_id = sid
	res.success = success
	res.stars = 3 if success else 0
	res.blocks_used = 1
	res.commands_executed = 1
	var i := RewardInput.new()
	i.stage = _reg.get_stage(sid)
	i.result = res
	i.progress = view
	i.table = _table
	i.xp_table = _xp
	i.mission = _reg.get_mission_for_stage(sid)
	i.world = _reg.get_world(_reg.get_stage_world_id(sid))
	i.registry = _reg
	return RewardCalculator.calculate(i)


## 마지막 남은 스테이지(s12) 첫 성공 = 그 월드 처음 완료 → world_completed = world_id · to_dict 키 · 같은 결과에 world 보상(같은 조건)
func test_first_completion_names_the_world() -> void:
	var g: RewardGrant = _grant(S12, true, _view(11))
	assert_str(String(g.world_completed)).is_equal(W1)
	assert_str(String(g.to_dict()["world_completed"])).is_equal(W1)
	assert_int(int(g.coins_breakdown[&"world"])).is_greater(0)


## 이미 완료한 월드 · 아직 남은 스테이지 · 실패 = &""(to_dict null)
func test_no_world_completed_when_not_the_first_completion() -> void:
	var done: RewardGrant = _grant(S12, true, _view(12, {"worlds": {W1: {"unlocked": true, "completed": true}}}))
	assert_str(String(done.world_completed)).override_failure_message("an already completed world was completed again").is_equal("")
	assert_object(done.to_dict()["world_completed"]).is_null()
	var short: RewardGrant = _grant(S11, true, _view(10))
	assert_str(String(short.world_completed)).is_equal("")
	var failed: RewardGrant = _grant(S12, false, _view(11))
	assert_str(String(failed.world_completed)).is_equal("")
	assert_object(failed.to_dict()["world_completed"]).is_null()


## 보상이 0인 월드도 처음 완료면 world_completed(Q-S2 — "보상 내역 world > 0"으로 판단하면 틀리는 경우)
func test_zero_world_reward_still_names_the_world() -> void:
	_reg.get_world(StringName(W1)).world.rewards = {"world_complete": {"coins": 0, "xp": 0, "items": []}}
	var g: RewardGrant = _grant(S12, true, _view(11))
	assert_int(int(g.coins_breakdown[&"world"])).is_equal(0)
	assert_int(int(g.xp_breakdown[&"world"])).is_equal(0)
	assert_str(String(g.world_completed)).override_failure_message("zero reward hid the completion").is_equal(W1)
