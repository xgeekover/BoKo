extends GdUnitTestSuite
## 풀이 가능성(MODULE_SYSTEM §12.3 I군 MT-110~119 · §3.7 F3 — D-021, REQ-WORLD-903). P4-M. `test_reference_solutions`와 **다른 suite**
## (C7 S1 셈에 섞이지 않게 — PHASE4_PLAN 부록 A).
## MT-110~118 = 표 `tests/fixtures/modules/solvability/solvability_cases.json`(기준 `manifest_cases/sky_garden_min` + 패치) → 제품
## ModuleValidator FULL + 제품 StageSolutionChecker(HeadlessRunner·BoardSimulation·StarRater — 실물). pending 사례 0(P4-A 병합으로 풀림).
## MT-119 = 대역 러너 `FlakyHeadlessRunner`(tests/support — 두 번째 실행에서 이벤트 하나 더)를 검사기에 넣어 결정성 오류를 본다.

const Runner := preload("res://tests/module/module_case_runner.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/solvability/solvability_cases.json"


## @test-id MT-110..MT-118
func test_solvability_table() -> void:
	var r: Dictionary = Runner.run_table(TABLE, Runner.id_range("MT-", 110, 118))
	assert_array(Array(r["failures"])).override_failure_message("\n".join(r["failures"])).is_empty()
	assert_array(Array(r["pending"])).override_failure_message("\n".join(r["pending"])).is_empty()


## @test-id MT-119
func test_nondeterministic_runner_is_reported() -> void:
	var src: InMemoryModuleSource = Table.build_sources({})["modules"][0]["source"]
	var rec: ModuleRecord = Kit.validator(null, false).validate_module(src.path_of("sky_garden_min", ""), src,
			Runner.options({"solve": false}))
	var stage: StageDefinition = rec.stages.get(&"sky_garden_min.s01", null)
	assert_object(stage).is_not_null()
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	var flaky := FlakyHeadlessRunner.new(b, m)
	flaky.flaky_from_run = 2
	var issues: Array[ModuleIssue] = Kit.checker(b, m, flaky).check(stage)
	assert_bool(Kit.has_issue(issues, "STAGE_SOLUTION_NONDETERMINISTIC", "stages/s01.json", "$.reference_solutions[0]")) \
			.override_failure_message(str(Kit.issue_lines(issues))).is_true()
	# 대조: 같은 검사기에 제품 러너면 결정성 문제 없음
	var steady: Array[ModuleIssue] = Kit.checker(b, m).check(stage)
	assert_bool(Kit.has_issue(steady, "STAGE_SOLUTION_NONDETERMINISTIC")).is_false()
