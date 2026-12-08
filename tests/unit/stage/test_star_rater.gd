extends GdUnitTestSuite
## Reward Calculation (별) — ST-T01~T10(TEST_PLAN §3.2, StarRater — DATA_MODEL §7.7 공식 · GAME_DESIGN §7.2 값 · OD-19 D-072). P4-A.
## 입력 = 견본 스테이지(tests/support/p4_world_fixture.gd stage_doc — par만 표 기준 blocks 4 · commands 9로 바꿈) + StageResult.
## 실물: StarRater·StageDefinition(제품 parse) · ST-T09는 실제 blocks.json BlockRegistry의 ProgramModel.count_blocks(CE EV-1 — 컨트롤러가
## RunReport.blocks_used를 만드는 유일한 계산). 대역: ProgramBuilder(AST 도우미)만. Mock 없음.

const Fixture := preload("res://tests/support/p4_world_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"


## par.blocks 4 · par.commands 9(표 머리) — stars(StarRules)는 rules가 비면 없음(기본 규칙)
func _stage(par_commands: Variant = 9, rules: Dictionary = {}) -> StageDefinition:
	var d: Dictionary = Fixture.stage_doc("adventure_island.s03", "", "normal", {})
	d["par"] = {"blocks": 4, "commands": par_commands}
	if not rules.is_empty():
		d["stars"] = rules
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.error.message if not r.ok else "")).is_true()
	return r.value


func _result(success: bool, blocks: int, commands: int) -> StageResult:
	var res := StageResult.new()
	res.stage_id = &"adventure_island.s03"
	res.success = success
	res.blocks_used = blocks
	res.commands_executed = commands
	return res


## @test-id ST-T01
func test_failure_zero_stars() -> void:
	assert_int(StarRater.rate(_stage(), _result(false, 4, 9))).is_equal(0)
	assert_int(StarRater.rate(_stage(), _result(false, 1, 1))).is_equal(0)        # 블록·명령이 좋아도 실패는 0
	assert_int(StarRater.rate(_stage(), null)).is_equal(0)


## @test-id ST-T02
func test_success_at_least_one_star() -> void:
	assert_int(StarRater.rate(_stage(), _result(true, 20, 40))).is_equal(1)     # D-026 "성공하면 최소 1"
	assert_int(StarRater.rate(_stage(), _result(true, 99, 999))).is_equal(1)


## @test-id ST-T03
func test_three_star_exact_par() -> void:
	assert_int(StarRater.rate(_stage(), _result(true, 4, 9))).is_equal(3)
	assert_int(StarRater.rate(_stage(), _result(true, 5, 9))).is_equal(2)
	assert_int(StarRater.rate(_stage(), _result(true, 3, 8))).is_equal(3)       # par보다 적어도 ★★★


## @test-id ST-T04
func test_three_star_needs_commands() -> void:
	assert_int(StarRater.rate(_stage(), _result(true, 4, 10))).is_equal(2)      # 2별은 명령 수를 안 봄(two_star_command_slack null)
	assert_int(StarRater.rate(_stage(), _result(true, 4, 99))).is_equal(2)


## @test-id ST-T05
func test_two_star_block_slack_boundary() -> void:
	assert_int(StarRater.rate(_stage(), _result(true, 6, 9))).is_equal(2)       # par + 2
	assert_int(StarRater.rate(_stage(), _result(true, 7, 9))).is_equal(1)       # par + 3


## @test-id ST-T06
func test_par_commands_null() -> void:
	var s: StageDefinition = _stage(null)
	assert_int(s.par_commands()).is_equal(-1)
	assert_int(StarRater.rate(s, _result(true, 4, 99))).is_equal(3)             # 명령 수는 별에 안 씀
	assert_int(StarRater.rate(s, _result(true, 6, 99))).is_equal(2)


## @test-id ST-T07
func test_two_star_command_slack_set() -> void:
	var s: StageDefinition = _stage(9, {"two_star_block_slack": 2, "two_star_command_slack": 0})
	assert_int(StarRater.rate(s, _result(true, 5, 10))).is_equal(1)             # 블록은 ★★ 안이지만 명령 9 + 0 초과
	assert_int(StarRater.rate(s, _result(true, 5, 9))).is_equal(2)
	var s1: StageDefinition = _stage(9, {"two_star_command_slack": 1})
	assert_int(StarRater.rate(s1, _result(true, 5, 10))).is_equal(2)


## @test-id ST-T08
func test_process_metrics_never_reduce_stars() -> void:
	for pair: Array in [[4, 9, 3], [5, 9, 2], [7, 9, 1]]:
		var plain: StageResult = _result(true, pair[0], pair[1])
		var busy: StageResult = _result(true, pair[0], pair[1])
		busy.hints_used_max_level = 3
		busy.step_mode_used = true
		busy.attempt_index = 10
		busy.fixed_after_failure = true
		assert_int(StarRater.rate(_stage(), busy)).is_equal(StarRater.rate(_stage(), plain))
		assert_int(StarRater.rate(_stage(), busy)).is_equal(int(pair[2]))


## @test-id ST-T09
func test_blocks_used_includes_locked_start_blocks() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog(j.data).ok).is_true()
	reg.freeze()
	# 잠긴 시작 repeat_until(1) + 자식 3(조건 sense_goal · move 2개) + value_number 2개(숫자 칸 — 블록 수에 안 셈, BD-3)
	var loop: Dictionary = P.until(P.goal(), [P.move(P.num(2)), P.move(P.num(1))])
	loop["locked"] = true
	var m: ProgramModel = P.program(P.main([loop]))
	assert_object(m).is_not_null()
	assert_bool(m.find_node("n1").locked).is_true()
	assert_int(m.count_block(&"value_number")).is_equal(2)
	var used: int = m.count_blocks(reg)                                         # CE EV-1 — RunReport.blocks_used의 계산
	assert_int(used).is_equal(4)
	# 잠긴 시작 블록도 세므로 par.blocks 4면 ★★★, par.blocks 3이면 ★★(par는 시작 블록 포함해 정한다 — EV-1)
	assert_int(StarRater.rate(_stage(), _result(true, used, 9))).is_equal(3)
	var d: Dictionary = Fixture.stage_doc("adventure_island.s03", "", "normal", {})
	d["par"] = {"blocks": 3, "commands": 9}
	assert_int(StarRater.rate(StageDefinition.from_dict(d).value, _result(true, used, 9))).is_equal(2)


## @test-id ST-T10
func test_star_rules_defaults() -> void:
	var s: StageDefinition = _stage()
	assert_dict(s.star_rules()).is_empty()                                      # StarRules 없음
	assert_int(StarRater.rate(s, _result(true, 6, 99))).is_equal(2)            # block slack 기본 2 · command slack 기본 null
	assert_int(StarRater.rate(s, _result(true, 7, 9))).is_equal(1)
	var bad: StageDefinition = _stage(9, {"two_star_block_slack": "x", "two_star_command_slack": -1})
	assert_int(StarRater.rate(bad, _result(true, 6, 99))).is_equal(2)          # 꼴이 틀린 값 = 기본 규칙
