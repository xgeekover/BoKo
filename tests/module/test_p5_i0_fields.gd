extends GdUnitTestSuite
## (P5-I0 — Queen D-098) 단계 1.5 검증 보강. 계획 ID 없음.
##   ① 스테이지 `presentation.fog_reveal`(DATA_MODEL §7.12 v0.7.12 — CR-C3-5): 엔티티 id 배열|null · 꼴 = STAGE_WRONG_TYPE ·
##      이 스테이지에 없는 id = REF_UNKNOWN_ID(새 코드 없음 — MODULE_SYSTEM §3.4 "P5 새 선택 필드" 표)
##   ② `presentation` 안 모르는 키 = STAGE_UNKNOWN_FIELD 경고(DATA_MODEL R-5 — 전에는 조용히 지나갔다: C3 가지의 `fog_reveal`이 그 꼴)
##   ③ (Q-C4-1) 데이터 결함 두 가지(팔레트 `max_functions` 기본값 0인데 잠긴 함수 정의 · 미리 만든 변수를 프로그램이 선언하지 않음)가
##      엔진 실행 전에 **모듈 오류**(STAGE_PROGRAM_INVALID — 부팅 G7 = 첫 해답, FULL F3 = 모든 해답)로 잡힌다
## 사례 = 기준 견본 `manifest_cases/sky_garden_min` 메모리 사본 + 패치 → 제품 ModuleValidator(실물 Core 데이터). Mock: InMemoryModuleSource·FakeModuleProbe.

const Runner := preload("res://tests/module/module_case_runner.gd")
const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const S1: String = "stages/s01.json"
const BOOT: Dictionary = {"profile": "full", "solve": false}
const SOLVE: Dictionary = {"profile": "full", "solve": true}


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


func _run(cases: Array, options: Dictionary = BOOT) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Variant in cases:
		var case: Dictionary = (c as Dictionary).duplicate(true)
		case["options"] = options
		var res: Dictionary = Runner.run_case(case)
		if str(res["error"]) != "":
			out.append("%s: %s" % [case.get("label", "?"), res["error"]])
			continue
		for p: String in (res["problems"] as PackedStringArray):
			out.append("%s: %s | actual=%s" % [case.get("label", "?"), p, res["actual"]])
	return out


static func _fog(value: Variant) -> Array:
	return [{"op": "add", "file": S1, "path": "/presentation/fog_radius", "value": 2},
			{"op": "add", "file": S1, "path": "/presentation/fog_reveal", "value": value}]


## ① fog_reveal — 있는 엔티티 id 목록·null·빈 목록 = 통과(문제 0), 꼴·참조가 틀리면 그 자리에서 오류
func test_fog_reveal_shape_and_references() -> void:
	var at: String = "$.presentation.fog_reveal"
	var cases: Array = [
		{"label": "existing entity = ok", "patch": _fog(["gem_1"]), "expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "null = ok", "patch": _fog(null), "expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "empty = ok", "patch": _fog([]), "expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "unknown entity", "patch": _fog(["gem_1", "switch_9"]), "expect": {"status": "quarantined", "issues": [
				{"code": "REF_UNKNOWN_ID", "file": S1, "json_path": at + "[1]", "details": {"kind": "entity", "id": "switch_9"}}]}},
		{"label": "not an array", "patch": _fog("gem_1"), "expect": {"status": "quarantined", "issues": [
				{"code": "STAGE_WRONG_TYPE", "file": S1, "json_path": at}]}},
		{"label": "element not a string", "patch": _fog([3]), "expect": {"status": "quarantined", "issues": [
				{"code": "STAGE_WRONG_TYPE", "file": S1, "json_path": at + "[0]"}]}},
	]
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	var res: Dictionary = Runner.run_case({"options": BOOT, "patch": _fog(["gem_1", "gem_1"])})
	var st: StageDefinition = (res["record"] as ModuleRecord).stages[&"sky_garden_min.s01"]
	assert_array(st.fog_reveal()).is_equal([&"gem_1"] as Array[StringName])          # 겹친 id는 하나로
	assert_dict(BoardFog.reveal_of(st.to_dict())).is_equal({"gem_1": true})           # 화면 읽기 = 같은 값


## ② presentation 안 모르는 키 = 경고(무시하고 계속 — 격리 아님), `x_` 확장 키는 조용히 허용, 알려진 키만이면 문제 0
func test_presentation_unknown_key_warns() -> void:
	var cases: Array = [
		{"label": "typo key = warning", "patch": [{"op": "add", "file": S1, "path": "/presentation/fog_radus", "value": 3}],
				"expect": {"status": "loaded", "exact": true, "issues": [{"code": "STAGE_UNKNOWN_FIELD", "file": S1,
				"json_path": "$.presentation.fog_radus", "severity": "warning"}]}},
		{"label": "x_ extension = quiet", "patch": [{"op": "add", "file": S1, "path": "/presentation/x_note", "value": "hi"}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "known keys only = quiet", "patch": _fog(["gem_1"]), "expect": {"status": "loaded", "issues": [], "exact": true}},
	]
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## ③-a 잠긴 함수 정의를 시작 블록으로만 주고 팔레트에 `function_define`도 `max_functions`도 없음(PaletteSpec 기본 0) → too_many_functions
static func _function_defect(solution_index: int) -> Array:
	var define: Dictionary = {"node_id": "n1", "block_id": "function_define", "params": {"function_id": "f1",
			"label_key": "core.func.preset_a"}, "body": [{"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1},
			"locked": true}], "locked": true}
	var program: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 6, "variables": [],
			"functions": [define], "main": [{"node_id": "n3", "block_id": "function_call", "params": {"function_id": "f1"}},
			{"node_id": "n4", "block_id": "function_call", "params": {"function_id": "f1"}},
			{"node_id": "n5", "block_id": "function_call", "params": {"function_id": "f1"}}]}
	var patch: Array = [
		{"op": "replace", "file": S1, "path": "/learning/level", "value": 4},
		{"op": "replace", "file": S1, "path": "/palette/blocks", "value": ["move_forward", "turn_left", "turn_right", "interact",
				"function_call"]},
		{"op": "remove", "file": S1, "path": "/palette/max_functions"},       # 기본값(함수 블록 중 정의가 팔레트에 없음 → 0)
	]
	patch.append({"op": "replace", "file": S1, "path": "/reference_solutions/%d/program" % solution_index, "value": program})
	return patch


## ③-b 미리 만든 변수(palette.preset_variables v1)를 해답 프로그램이 `variables`에 선언하지 않음 → unknown_variable
static func _variable_defect(solution_index: int) -> Array:
	var program: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 3, "variables": [], "functions": [],
			"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": {"node_id": "n2", "block_id": "value_variable",
			"params": {"variable_id": "v1"}}}}]}
	var patch: Array = [
		{"op": "replace", "file": S1, "path": "/learning/level", "value": 4},
		{"op": "replace", "file": S1, "path": "/palette/blocks", "value": ["move_forward", "turn_left", "turn_right", "interact",
				"value_number", "value_variable"]},
		{"op": "add", "file": S1, "path": "/palette/preset_variables", "value": [{"variable_id": "v1", "label_key": "core.var.preset_a",
				"initial": 4}]},
		{"op": "remove", "file": S1, "path": "/palette/max_variables"},       # 기본값(변수 블록이 있으면 PaletteSpec 기본)
	]
	patch.append({"op": "replace", "file": S1, "path": "/reference_solutions/%d/program" % solution_index, "value": program})
	return patch


## ③ Q-C4-1: 두 데이터 결함 모두 모듈 오류 — 부팅(G7, 첫 해답)에서 STAGE_PROGRAM_INVALID(details.issue_code = 그 검증 코드)로 격리되고,
## FULL 풀이 검사(F3 — StageSolutionChecker)는 첫 해답이 아닌 해답의 같은 결함도 그 해답 자리에서 잡는다(엔진 internal_error까지 가지 않음)
func test_palette_data_defects_are_module_errors() -> void:
	var boot_cases: Array = [
		{"label": "max_functions default 0 (first solution)", "patch": _function_defect(0), "expect": {"status": "quarantined",
				"issues": [{"code": "STAGE_PROGRAM_INVALID", "file": S1, "json_path": "$.reference_solutions[0].program",
				"details": {"issue_code": "too_many_functions"}}]}},
		{"label": "preset variable not declared (first solution)", "patch": _variable_defect(0), "expect": {"status": "quarantined",
				"issues": [{"code": "STAGE_PROGRAM_INVALID", "file": S1, "json_path": "$.reference_solutions[0].program",
				"details": {"issue_code": "unknown_variable"}}]}},
	]
	var problems: PackedStringArray = _run(boot_cases)
	var solve_cases: Array = [
		{"label": "max_functions default 0 (second solution — F3)", "patch": _function_defect(1), "expect": {"status": "quarantined",
				"issues": [{"code": "STAGE_PROGRAM_INVALID", "file": S1, "json_path": "$.reference_solutions[1].program",
				"details": {"issue_code": "too_many_functions"}}]}},
		{"label": "preset variable not declared (second solution — F3)", "patch": _variable_defect(1),
				"expect": {"status": "quarantined", "issues": [{"code": "STAGE_PROGRAM_INVALID", "file": S1,
				"json_path": "$.reference_solutions[1].program", "details": {"issue_code": "unknown_variable"}}]}},
	]
	problems.append_array(_run(solve_cases, SOLVE))
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
