extends GdUnitTestSuite
## StageDefinition P1 필드·from_dict (ARCHITECTURE §13.0, DATA_MODEL §7.2). 내용 규칙(G7)은 P3·P4. 계획 ID 없음.


func _valid() -> Dictionary:
	return InMemoryModuleSource.stage_doc("sky_garden_min.s01", "sky_garden_min.m01")


func _parse(d: Dictionary) -> Array:
	var issues: Array[SchemaIssue] = []
	var s: StageDefinition = StageDefinition.parse(d, issues, "sky_garden_min")
	return [s, issues]


func _has(issues: Array, code: String, json_path: String = "") -> bool:
	for i: SchemaIssue in issues:
		if String(i.code) == code and (json_path == "" or i.json_path == json_path):
			return true
	return false


func test_valid_stage_card_fields() -> void:
	var r: Array = _parse(_valid())
	var s: StageDefinition = r[0]
	assert_array(r[1]).is_empty()
	assert_str(String(s.stage_id)).is_equal("sky_garden_min.s01")
	assert_str(String(s.mission_id)).is_equal("sky_garden_min.m01")
	assert_str(String(s.kind)).is_equal("normal")
	assert_str(s.title_key).is_equal("sky_garden_min.stage.s01.title")
	assert_bool(s.has_unlock).is_false()
	assert_str(String(s.goal_evaluate())).is_equal("on_program_end")
	assert_dict(s.to_dict()).is_equal(_valid())


func test_header_and_required_fields() -> void:
	var d := _valid()
	d["schema_version"] = 2
	var r: Array = _parse(d)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "VERSION_SCHEMA_UNSUPPORTED", "$.schema_version")).is_true()
	for key: String in ["title_key", "board", "goals", "palette", "par", "hints", "reference_solutions"]:
		var d2 := _valid()
		d2.erase(key)
		assert_bool(_has(_parse(d2)[1], "STAGE_MISSING_FIELD", "$." + key)).override_failure_message(key).is_true()
	var d3 := _valid()
	d3["board"] = []
	assert_bool(_has(_parse(d3)[1], "STAGE_WRONG_TYPE", "$.board")).is_true()


func test_identity_and_kind() -> void:
	var d := _valid()
	d["stage_id"] = "robo_factory.s01"
	assert_bool(_has(_parse(d)[1], "ID_FOREIGN_NAMESPACE", "$.stage_id")).is_true()
	var d2 := _valid()
	d2["kind"] = "boss"
	assert_bool(_has(_parse(d2)[1], "STAGE_BAD_VALUE", "$.kind")).is_true()
	var d3 := _valid()
	d3["kind"] = "challenge"
	d3["unlock"] = {"mode": "all", "requires": [{"type": "always"}]}
	var s: StageDefinition = _parse(d3)[0]
	assert_str(String(s.kind)).is_equal("challenge")
	assert_bool(s.has_unlock).is_true()
	assert_bool(SchemaReader.is_always_open(s.unlock)).is_true()


## learning.objectives(DATA_MODEL §7.3 — Array[NsId], 1개 이상). 모듈 안 존재 대조는 ModuleValidator(REF_UNKNOWN_ID)
func test_learning_objectives_are_read_with_format_checks() -> void:
	var s: StageDefinition = _parse(_valid())[0]
	assert_array(s.learning_objectives).contains_exactly([&"sky_garden_min.obj_sequence"])
	var cases: Dictionary = {
		"missing": [null, "STAGE_MISSING_FIELD", "$.learning.objectives"],
		"empty": [[], "STAGE_BAD_VALUE", "$.learning.objectives"],
		"not_array": ["sky_garden_min.obj_sequence", "STAGE_WRONG_TYPE", "$.learning.objectives"],
		"bad_id": [["obj sequence"], "ID_BAD_NSID", "$.learning.objectives[0]"],
		"not_string": [[3], "STAGE_WRONG_TYPE", "$.learning.objectives[0]"],
	}
	for name: String in cases.keys():
		var c: Array = cases[name]
		var d := _valid()
		if c[0] == null:
			(d["learning"] as Dictionary).erase("objectives")
		else:
			(d["learning"] as Dictionary)["objectives"] = c[0]
		assert_bool(_has(_parse(d)[1], String(c[1]), String(c[2]))).override_failure_message(name).is_true()


func test_from_dict_uses_own_namespace() -> void:
	var r: Result = StageDefinition.from_dict(_valid())
	assert_bool(r.ok).is_true()
	assert_object(r.value).is_instanceof(StageDefinition)
	var bad := _valid()
	bad.erase("par")
	assert_bool(StageDefinition.from_dict(bad).has_error_code(&"STAGE_MISSING_FIELD")).is_true()
