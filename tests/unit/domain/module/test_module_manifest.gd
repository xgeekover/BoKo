extends GdUnitTestSuite
## ModuleManifest.parse / from_dict (DATA_MODEL §9.2, MODULE_SYSTEM §3.4 코드). 잘못된 Manifest 사례 — 계획 ID 없음
## (같은 사례의 계획 케이스는 P4 모듈 그룹이라 태그하지 않는다).

const REQUIRED: Array[String] = ["module_id", "module_version", "minimum_core_version", "display_name", "description",
		"thumbnail", "entry_scene", "stage_list", "dependencies", "learning_categories", "supported_locales"]


func _valid() -> Dictionary:
	return {
		"format": "boko.manifest", "schema_version": 1, "module_id": "sky_garden_min", "module_version": "1.0.0",
		"minimum_core_version": "0.1.0", "display_name": "sky_garden_min.world.name",
		"description": "sky_garden_min.world.description", "thumbnail": "assets/ui/thumbnail.png",
		"entry_scene": "scenes/hub.tscn", "stage_list": ["sky_garden_min.s01", "sky_garden_min.s02"],
		"dependencies": [], "learning_categories": ["sequencing"], "supported_locales": ["ko", "en"],
	}


func _parse(d: Dictionary) -> Array:
	var issues: Array[SchemaIssue] = []
	var m: ModuleManifest = ModuleManifest.parse(d, issues)
	return [m, issues]


func _has(issues: Array, code: String, json_path: String = "") -> bool:
	for i: SchemaIssue in issues:
		if String(i.code) == code and (json_path == "" or i.json_path == json_path):
			return true
	return false


func _errors(issues: Array) -> int:
	var n := 0
	for i: SchemaIssue in issues:
		if i.is_error():
			n += 1
	return n


func test_valid_manifest_has_no_issues_and_fields() -> void:
	var r: Array = _parse(_valid())
	var m: ModuleManifest = r[0]
	assert_object(m).is_not_null()
	assert_array(r[1]).is_empty()
	assert_str(String(m.module_id)).is_equal("sky_garden_min")
	assert_str(str(m.module_version)).is_equal("1.0.0")
	assert_int(m.stage_list.size()).is_equal(2)
	assert_str(String(m.stage_list[1])).is_equal("sky_garden_min.s02")
	assert_str(m.world_file).is_equal("world.json")
	assert_str(String(m.content_kind)).is_equal("world")
	assert_str(String(m.trust_level)).is_equal("")
	assert_str(ModuleManifest.stage_file_of(m.stage_list[0])).is_equal("stages/s01.json")


func test_each_required_field_missing() -> void:
	for key: String in REQUIRED:
		var d := _valid()
		d.erase(key)
		var r: Array = _parse(d)
		assert_bool(_has(r[1], "MANIFEST_MISSING_FIELD", "$." + key)).override_failure_message("missing " + key).is_true()


func test_identity_errors_short_circuit_to_null() -> void:
	var d := _valid()
	d["module_id"] = "Sky-Garden"
	var r: Array = _parse(d)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "ID_BAD_MODULE_ID", "$.module_id")).is_true()
	d["module_id"] = "core"
	r = _parse(d)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "ID_BAD_MODULE_ID")).is_true()
	var d2 := _valid()
	d2["format"] = "boko.world"
	r = _parse(d2)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "MANIFEST_BAD_FORMAT", "$.format")).is_true()
	var d3 := _valid()
	d3["schema_version"] = 2
	r = _parse(d3)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "VERSION_SCHEMA_UNSUPPORTED", "$.schema_version")).is_true()


func test_schema_version_integer_rule() -> void:
	var d := _valid()
	d["schema_version"] = 1.0   # Godot JSON이 주는 꼴 — 정수로 받는다
	assert_object(_parse(d)[0]).is_not_null()
	d["schema_version"] = 1.5
	var r: Array = _parse(d)
	assert_object(r[0]).is_null()
	assert_bool(_has(r[1], "MANIFEST_NOT_INTEGER", "$.schema_version")).is_true()


func test_versions() -> void:
	var d := _valid()
	d["module_version"] = "1.0"
	assert_bool(_has(_parse(d)[1], "VERSION_BAD_SEMVER", "$.module_version")).is_true()
	d["module_version"] = "1.0.0-beta"
	assert_bool(_has(_parse(d)[1], "VERSION_BAD_SEMVER", "$.module_version")).is_true()
	var d2 := _valid()
	d2["minimum_core_version"] = 1
	assert_bool(_has(_parse(d2)[1], "MANIFEST_WRONG_TYPE", "$.minimum_core_version")).is_true()


func test_localization_key_fields() -> void:
	var d := _valid()
	d["display_name"] = "하늘 정원"
	assert_bool(_has(_parse(d)[1], "MANIFEST_BAD_VALUE", "$.display_name")).is_true()
	var d2 := _valid()
	d2["description"] = ""
	assert_bool(_has(_parse(d2)[1], "MANIFEST_BAD_VALUE", "$.description")).is_true()


func test_asset_refs_escape_and_type() -> void:
	for bad: String in ["../robo_factory/assets/ui/thumbnail.png", "res://core/x.png", "/abs.png", "a\\b.png", "user://x.png"]:
		var d := _valid()
		d["thumbnail"] = bad
		assert_bool(_has(_parse(d)[1], "SECURITY_PATH_ESCAPE", "$.thumbnail")).override_failure_message(bad).is_true()
	var d2 := _valid()
	d2["entry_scene"] = "assets/ui/thumbnail.png"
	assert_bool(_has(_parse(d2)[1], "REF_BAD_ASSET_TYPE", "$.entry_scene")).is_true()


func test_stage_list_rules() -> void:
	var d := _valid()
	d["stage_list"] = []
	assert_bool(_has(_parse(d)[1], "MANIFEST_BAD_VALUE", "$.stage_list")).is_true()
	d["stage_list"] = ["sky_garden_min.s01", "sky_garden_min.s01"]
	var r: Array = _parse(d)
	assert_bool(_has(r[1], "ID_DUPLICATE_STAGE", "$.stage_list[1]")).is_true()
	assert_int((r[0] as ModuleManifest).stage_list.size()).is_equal(1)
	d["stage_list"] = ["robo_factory.s01"]
	assert_bool(_has(_parse(d)[1], "ID_FOREIGN_NAMESPACE", "$.stage_list[0]")).is_true()
	d["stage_list"] = ["s01"]
	assert_bool(_has(_parse(d)[1], "ID_BAD_NSID", "$.stage_list[0]")).is_true()
	var many: Array = []
	for i: int in range(65):
		many.append("sky_garden_min.s%02d" % i)
	d["stage_list"] = many
	assert_bool(_has(_parse(d)[1], "SIZE_TOO_MANY_STAGES", "$.stage_list")).is_true()


func test_dependencies_categories_locales() -> void:
	var d := _valid()
	d["dependencies"] = {}
	assert_bool(_has(_parse(d)[1], "MANIFEST_WRONG_TYPE", "$.dependencies")).is_true()
	d["dependencies"] = [{"module_id": "robo_factory", "min_version": "1.0"}]
	assert_bool(_has(_parse(d)[1], "VERSION_BAD_SEMVER", "$.dependencies[0].min_version")).is_true()
	d["dependencies"] = [{"module_id": "robo_factory", "min_version": "1.0.0", "max_version_exclusive": null, "optional": true}]
	var r: Array = _parse(d)
	assert_int(_errors(r[1])).is_equal(0)
	var dep: ModuleDependency = (r[0] as ModuleManifest).dependencies[0]
	assert_bool(dep.optional).is_true()
	assert_object(dep.max_version_exclusive).is_null()
	var d2 := _valid()
	d2["learning_categories"] = ["magic"]
	assert_bool(_has(_parse(d2)[1], "MANIFEST_BAD_VALUE", "$.learning_categories[0]")).is_true()
	var d3 := _valid()
	d3["supported_locales"] = ["ko"]
	assert_bool(_has(_parse(d3)[1], "LOC_REQUIRED_LOCALE_MISSING", "$.supported_locales")).is_true()


func test_unknown_fields_warn_and_x_prefix_is_ignored() -> void:
	var d := _valid()
	d["theme_song"] = 1
	d["x_note"] = "memo"
	var r: Array = _parse(d)
	assert_object(r[0]).is_not_null()
	assert_int((r[1] as Array).size()).is_equal(1)
	var w: SchemaIssue = (r[1] as Array)[0]
	assert_str(String(w.code)).is_equal("MANIFEST_UNKNOWN_FIELD")
	assert_bool(w.is_error()).is_false()


func test_script_declarations() -> void:
	var d := _valid()
	d["scripts"] = [{"script_id": "hub_birds", "hook": "hub_presentation", "path": "scripts/hub_birds.gd"}]
	var r: Array = _parse(d)
	assert_int(_errors(r[1])).is_equal(0)
	assert_object((r[0] as ModuleManifest).find_script(&"hub_birds")).is_not_null()
	d["scripts"] = [{"script_id": "x", "hook": "magic", "path": "scripts/x.gd"}]
	assert_bool(_has(_parse(d)[1], "SECURITY_UNKNOWN_HOOK", "$.scripts[0].hook")).is_true()
	d["scripts"] = [{"script_id": "x", "hook": "cutscene", "path": "assets/x.gd"}]
	assert_bool(_has(_parse(d)[1], "SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR", "$.scripts[0].path")).is_true()
	d["scripts"] = [{"script_id": "x", "hook": "cutscene", "path": "scripts/a.gd"},
			{"script_id": "x", "hook": "cutscene", "path": "scripts/b.gd"}]
	assert_bool(_has(_parse(d)[1], "ID_DUPLICATE", "$.scripts[1].script_id")).is_true()


func test_from_dict_result_form() -> void:
	var ok: Result = ModuleManifest.from_dict(_valid())
	assert_bool(ok.ok).is_true()
	assert_object(ok.value).is_instanceof(ModuleManifest)
	assert_dict((ok.value as ModuleManifest).to_dict()).is_equal(_valid())
	var d := _valid()
	d.erase("thumbnail")
	var bad: Result = ModuleManifest.from_dict(d)
	assert_bool(bad.ok).is_false()
	assert_bool(bad.has_error_code(&"MANIFEST_MISSING_FIELD")).is_true()
	assert_str(String(bad.error.args["json_path"])).is_equal("$.thumbnail")


## world_file = 모듈 **루트**의 .json 파일 하나(MODULE_SYSTEM §2.1 "world.json(또는 world_file이 가리키는 루트의 .json)") — 하위 폴더는
## 내보내기 필터(modules/*/*.json)에 없어 릴리스 빌드에서만 그 월드가 격리된다(검토 A-11). manifest 자신도 월드 파일이 될 수 없다.
func test_world_file_must_be_a_root_json_file() -> void:
	for ok_name: String in ["world.json", "sky_world.json"]:
		var d := _valid()
		d["world_file"] = ok_name
		var r: Array = _parse(d)
		assert_int(_errors(r[1])).override_failure_message(ok_name).is_equal(0)
		assert_str((r[0] as ModuleManifest).world_file).is_equal(ok_name)
	for bad_name: String in ["data/world.json", "stages/s01.json", "locales/ko.json", "manifest.json"]:
		var d2 := _valid()
		d2["world_file"] = bad_name
		var r2: Array = _parse(d2)
		assert_bool(_has(r2[1], "MANIFEST_BAD_VALUE", "$.world_file")).override_failure_message(bad_name).is_true()
	var d3 := _valid()
	d3["world_file"] = "../other/world.json"
	assert_bool(_has(_parse(d3)[1], "SECURITY_PATH_ESCAPE", "$.world_file")).is_true()   # 탈출은 기존 코드 그대로
