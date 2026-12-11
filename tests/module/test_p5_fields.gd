extends GdUnitTestSuite
## P5 새 선택 필드의 검증(MODULE_SYSTEM §3.4 "P5 새 선택 필드가 내는 코드" 표 · DATA_MODEL v0.7.11 §8.2.2 `hidden_when` · §8.2
## `completion.finale` · §7.8 `solve_together` · §7.12 `fog_radius`) — P5-V. 계획 ID 없음(MT-165는 test_schema_export.gd).
## 사례마다 기준 견본 `manifest_cases/sky_garden_min`(P4-T) 메모리 사본 + 패치 한 곳 → 제품 ModuleValidator(실물 Core 데이터 — FULL, 풀이 생략)
## → 기대 코드·자리(부분 집합)와 상태. 변이 판별: 각 필드의 "통과" 사례(문제 0 — exact)와 "실패" 사례가 같은 자리에서 갈린다.
## Mock: InMemoryModuleSource·FakeModuleProbe(기준 허브 씬 노드). 실물: ModuleValidator·StageDefinition·WorldDefinition·StageRules·Core 데이터.

const Runner := preload("res://tests/module/module_case_runner.gd")
const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const WF: String = "world.json"
const S1: String = "stages/s01.json"
const OPTS: Dictionary = {"profile": "full", "solve": false}


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## 사례 표를 돌려 기대와 다른 점을 모은다(사례 이름을 붙여)
func _run(cases: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Variant in cases:
		var case: Dictionary = (c as Dictionary).duplicate(true)
		case["options"] = OPTS
		var res: Dictionary = Runner.run_case(case)
		if str(res["error"]) != "":
			out.append("%s: %s" % [case.get("label", "?"), res["error"]])
			continue
		for p: String in (res["problems"] as PackedStringArray):
			out.append("%s: %s | actual=%s" % [case.get("label", "?"), p, res["actual"]])
	return out


static func _prop(extra: Dictionary) -> Dictionary:
	var p: Dictionary = {"node": "MissionBoard"}
	p.merge(extra)
	return p


static func _spec(cond: Dictionary) -> Dictionary:
	return {"mode": "all", "requires": [cond]}


## hub.state_props[].hidden_when — 꼴 = UnlockSpec 공통 검사 · 둘 다 없음 = WORLD_MISSING_FIELD(visible_when 자리) ·
## 이 모듈 대상 없음 = REF_UNKNOWN_ID(G5 — P5-V) · 다른 모듈 대상 = 단독 검증에서는 문제 없음(세트 검사 몫 — test_module_set.gd)
func test_hidden_when_shape_and_references() -> void:
	var at: String = "$.hub.state_props[0]"
	var own_ok: Dictionary = _spec({"type": "stage_completed", "stage_id": "sky_garden_min.s02"})
	var own_bad: Dictionary = _spec({"type": "stage_completed", "stage_id": "sky_garden_min.s09"})
	var other: Dictionary = _spec({"type": "stage_completed", "stage_id": "other_world.s01"})
	var cases: Array = [
		{"label": "hidden_when only (own stage) = ok", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"hidden_when": own_ok})]}], "expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "visible_when + hidden_when = ok", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"visible_when": own_ok, "hidden_when": own_ok})]}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "hidden_when own stage missing", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"hidden_when": own_bad})]}], "expect": {"status": "quarantined", "issues": [
				{"code": "REF_UNKNOWN_ID", "file": WF, "json_path": at + ".hidden_when.requires[0].stage_id",
				"details": {"kind": "stage", "id": "sky_garden_min.s09"}}]}},
		{"label": "visible_when own stage missing (same check)", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"visible_when": own_bad})]}], "expect": {"status": "quarantined", "issues": [
				{"code": "REF_UNKNOWN_ID", "file": WF, "json_path": at + ".visible_when.requires[0].stage_id"}]}},
		{"label": "hidden_when other module = no single-module issue", "patch": [{"op": "add", "file": WF,
				"path": "/hub/state_props", "value": [_prop({"hidden_when": other})]}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "hidden_when is a string", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"visible_when": own_ok, "hidden_when": "soon"})]}], "expect": {"status": "quarantined",
				"issues": [{"code": "WORLD_WRONG_TYPE", "file": WF, "json_path": at + ".hidden_when"}]}},
		{"label": "hidden_when bad condition type", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"hidden_when": _spec({"type": "moon_phase"})})]}], "expect": {"status": "quarantined",
				"issues": [{"code": "WORLD_BAD_VALUE", "file": WF, "json_path": at + ".hidden_when.requires[0].type"}]}},
		{"label": "neither visible_when nor hidden_when", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({})]}], "expect": {"status": "quarantined", "issues": [
				{"code": "WORLD_MISSING_FIELD", "file": WF, "json_path": at + ".visible_when"}]}},
		{"label": "hidden_when null and no visible_when", "patch": [{"op": "add", "file": WF, "path": "/hub/state_props",
				"value": [_prop({"hidden_when": null})]}], "expect": {"status": "quarantined", "issues": [
				{"code": "WORLD_MISSING_FIELD", "file": WF, "json_path": at + ".visible_when"}]}},
	]
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## completion.finale — bool(true·false)은 통과, 그 밖 = WORLD_WRONG_TYPE. 값은 WorldDefinition.completion_finale로 읽힌다
func test_completion_finale_is_a_bool() -> void:
	var cases: Array = [
		{"label": "finale true", "patch": [{"op": "add", "file": WF, "path": "/completion/finale", "value": true}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "finale false", "patch": [{"op": "add", "file": WF, "path": "/completion/finale", "value": false}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "finale 1", "patch": [{"op": "add", "file": WF, "path": "/completion/finale", "value": 1}],
				"expect": {"status": "quarantined", "issues": [
				{"code": "WORLD_WRONG_TYPE", "file": WF, "json_path": "$.completion.finale"}]}},
		{"label": "finale null", "patch": [{"op": "add", "file": WF, "path": "/completion/finale", "value": null}],
				"expect": {"status": "quarantined", "issues": [
				{"code": "WORLD_NULL_NOT_ALLOWED", "file": WF, "json_path": "$.completion.finale"}]}},
	]
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	var res: Dictionary = Runner.run_case({"options": OPTS, "patch": [{"op": "add", "file": WF, "path": "/completion/finale",
			"value": true}]})
	var rec: ModuleRecord = res["record"]
	assert_bool(rec.world.completion_finale).is_true()
	var res2: Dictionary = Runner.run_case({"options": OPTS})
	assert_bool((res2["record"] as ModuleRecord).world.completion_finale).is_false()


## 스테이지 solve_together — 객체·null만(STAGE_WRONG_TYPE) · npc_id 필수(STAGE_MISSING_FIELD) · NsId 꼴(ID_BAD_NSID) · 모르는 키 경고 ·
## 이 모듈 npcs[]에 없음(다른 모듈 NPC 포함) = REF_UNKNOWN_ID
func test_solve_together_shape_and_npc_reference() -> void:
	var at: String = "$.solve_together"
	var cases: Array = [
		{"label": "own npc = ok", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": {"npc_id": "sky_garden_min.npc_poppy"}}], "expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "null = ok (no helper)", "patch": [{"op": "add", "file": S1, "path": "/solve_together", "value": null}],
				"expect": {"status": "loaded", "issues": [], "exact": true}},
		{"label": "npc not in this module", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": {"npc_id": "sky_garden_min.npc_nova"}}], "expect": {"status": "quarantined", "issues": [
				{"code": "REF_UNKNOWN_ID", "file": S1, "json_path": at + ".npc_id",
				"details": {"kind": "npc", "id": "sky_garden_min.npc_nova"}}]}},
		{"label": "npc of another module", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": {"npc_id": "other_world.npc_poppy"}}], "expect": {"status": "quarantined", "issues": [
				{"code": "REF_UNKNOWN_ID", "file": S1, "json_path": at + ".npc_id"}]}},
		{"label": "npc_id not an NsId", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": {"npc_id": "npc_poppy"}}], "expect": {"status": "quarantined", "issues": [
				{"code": "ID_BAD_NSID", "file": S1, "json_path": at + ".npc_id"}]}},
		{"label": "solve_together is a string", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": "sky_garden_min.npc_poppy"}], "expect": {"status": "quarantined", "issues": [
				{"code": "STAGE_WRONG_TYPE", "file": S1, "json_path": at}]}},
		{"label": "npc_id missing", "patch": [{"op": "add", "file": S1, "path": "/solve_together", "value": {}}],
				"expect": {"status": "quarantined", "issues": [{"code": "STAGE_MISSING_FIELD", "file": S1, "json_path": at + ".npc_id"}]}},
		{"label": "npc_id is a number", "patch": [{"op": "add", "file": S1, "path": "/solve_together", "value": {"npc_id": 3}}],
				"expect": {"status": "quarantined", "issues": [{"code": "STAGE_WRONG_TYPE", "file": S1, "json_path": at + ".npc_id"}]}},
		{"label": "unknown key = warning only", "patch": [{"op": "add", "file": S1, "path": "/solve_together",
				"value": {"npc_id": "sky_garden_min.npc_poppy", "after_failures": 5}}], "expect": {"status": "loaded", "exact": true,
				"issues": [{"code": "STAGE_UNKNOWN_FIELD", "file": S1, "json_path": at + ".after_failures", "severity": "warning"}]}},
	]
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	var res: Dictionary = Runner.run_case({"options": OPTS, "patch": [{"op": "add", "file": S1, "path": "/solve_together",
			"value": {"npc_id": "sky_garden_min.npc_poppy"}}]})
	var st: StageDefinition = (res["record"] as ModuleRecord).stages[&"sky_garden_min.s01"]
	assert_str(String(st.solve_together_npc())).is_equal("sky_garden_min.npc_poppy")


## presentation.fog_radius — 1~16 · null 통과, 0·17·소수 = STAGE_BAD_VALUE(P4 규칙 그대로 — 이 시험은 P5 소비 전 회귀 고정)
func test_fog_radius_range() -> void:
	var at: String = "$.presentation.fog_radius"
	var cases: Array = []
	for v: Variant in [1, 3, 16, null]:
		cases.append({"label": "fog %s = ok" % str(v), "patch": [{"op": "add", "file": S1, "path": "/presentation/fog_radius",
				"value": v}], "expect": {"status": "loaded", "issues": [], "exact": true}})
	for v2: Variant in [0, 17, 2.5]:
		cases.append({"label": "fog %s = bad" % str(v2), "patch": [{"op": "add", "file": S1, "path": "/presentation/fog_radius",
				"value": v2}], "expect": {"status": "quarantined", "issues": [{"code": "STAGE_BAD_VALUE", "file": S1, "json_path": at}]}})
	var problems: PackedStringArray = _run(cases)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	var res: Dictionary = Runner.run_case({"options": OPTS, "patch": [{"op": "add", "file": S1, "path": "/presentation/fog_radius",
			"value": 3}]})
	assert_int(((res["record"] as ModuleRecord).stages[&"sky_garden_min.s01"] as StageDefinition).fog_radius()).is_equal(3)
