extends GdUnitTestSuite
## LC — 계층 검사기 자기 검증 (TEST_PLAN §3.11, ARCHITECTURE §2.4 "검사기 자체 검증").
## 견본 = tests/fixtures/layer_check/<case>/{bad,ok}/ (.gdignore — 엔진이 가져오지 않는 루트 = 텍스트 흉내 경로).
## 판정: ① 그 케이스가 겨냥한 규칙의 위반 수 = TEST_PLAN 표의 수(cases.json doc_bad) ② 전체 LAYER_VIOLATION 목록 = expected_<bad|ok>.txt
##   (다른 규칙이 같이 걸리는 견본은 그 줄도 기대 목록에 적혀 있다 — 예: domain의 preload는 R-4도 건다. PHASE1_NOTES N-12)
## ③ ok 루트에서 겨냥한 규칙의 위반 0.
## LC-T31·T32 (나)는 견본을 임시 프로젝트에 복사해 `--import` 뒤 엔진 출력으로 하위 프로세스 판정(본 프로젝트에 틀린 견본을 가져오지 않는다).

const CORE_PATH := "res://tools/development/layer_check_core.gd"
const RULES := "res://tools/development/layer_rules.json"
const FIX := "res://tests/fixtures/layer_check/"


func _run(root: String, rules: String = RULES) -> Dictionary:
	var core: RefCounted = (load(CORE_PATH) as GDScript).new()
	return core.call("run", root, rules)


func _expected(case_name: String, kind: String) -> PackedStringArray:
	var out := PackedStringArray()
	var text := FileAccess.get_file_as_string(FIX + case_name + "/expected_" + kind + ".txt")
	for l: String in text.split("\n"):
		if l.strip_edges() != "":
			out.append(l.strip_edges())
	return out


func _meta(case_name: String) -> Dictionary:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIX + "cases.json"))
	return meta[case_name]   # {rule, doc_bad} — "_note" 참고


func _count_rule(lines: PackedStringArray, rule: String) -> int:
	if rule == "*":
		return lines.size()
	var n := 0
	for l: String in lines:
		if l.contains(" " + rule + " "):
			n += 1
	return n


## 한 케이스: bad는 목록 일치 + 겨냥 규칙 수 = 문서 수, ok는 목록 일치 + 겨냥 규칙 0.
func _check_case(case_name: String, test_id: String) -> void:
	var meta := _meta(case_name)
	var rule: String = meta["rule"]
	var bad := _run(FIX + case_name + "/bad/")
	assert_array(bad["errors"]).override_failure_message("%s checker errors: %s" % [test_id, str(bad["errors"])]).is_empty()
	var bad_lines: PackedStringArray = bad["lines"]
	assert_array(bad_lines).override_failure_message("%s bad list\n%s" % [test_id, "\n".join(bad_lines)]) \
		.contains_exactly(_expected(case_name, "bad"))
	assert_int(_count_rule(bad_lines, rule)).override_failure_message("%s %s count" % [test_id, rule]).is_equal(int(meta["doc_bad"]))
	assert_str(String(bad["result"])).is_equal("FAIL")
	if DirAccess.dir_exists_absolute(FIX + case_name + "/ok/"):
		var ok := _run(FIX + case_name + "/ok/")
		var ok_lines: PackedStringArray = ok["lines"]
		assert_array(ok_lines).override_failure_message("%s ok list\n%s" % [test_id, "\n".join(ok_lines)]) \
			.contains_exactly(_expected(case_name, "ok"))
		assert_int(_count_rule(ok_lines, rule)).override_failure_message("%s ok %s" % [test_id, rule]).is_equal(0)


## @test-id LC-T01
func test_r1_res_path_literal() -> void:
	_check_case("lc_t01", "LC-T01")


## @test-id LC-T02
func test_r2_class_name_reference() -> void:
	_check_case("lc_t02", "LC-T02")


## @test-id LC-T03
func test_r3_autoload_name() -> void:
	_check_case("lc_t03", "LC-T03")


## @test-id LC-T04
func test_r4_forbidden_identifiers_domain() -> void:
	_check_case("lc_t04", "LC-T04")


## @test-id LC-T05
func test_r5_node_inheritance() -> void:
	_check_case("lc_t05", "LC-T05")


## @test-id LC-T06
func test_r6_tool_annotation() -> void:
	_check_case("lc_t06", "LC-T06")


## @test-id LC-T07
func test_r7_module_scene_script_reference() -> void:
	_check_case("lc_t07", "LC-T07")


## @test-id LC-T08
func test_r8_module_id_literal() -> void:
	_check_case("lc_t08", "LC-T08")


## @test-id LC-T09
func test_r9_module_gd_location_and_native() -> void:
	_check_case("lc_t09", "LC-T09")


## @test-id LC-T10
func test_r10_duplicate_class_name() -> void:
	_check_case("lc_t10", "LC-T10")


## @test-id LC-T11
func test_r11_assembled_load_path() -> void:
	_check_case("lc_t11", "LC-T11")


## @test-id LC-T12
func test_r12_network_and_external_exec() -> void:
	_check_case("lc_t12", "LC-T12")


## @test-id LC-T13
func test_r13_static_var() -> void:
	_check_case("lc_t13", "LC-T13")


## @test-id LC-T14
func test_marker_and_wrapper_verdict_on_hang() -> void:
	# 진입 함수 런타임 오류로 끝나지 않는 검사기 → check_layers.sh가 시간 초과·표식 없음으로 FAIL(종료 코드 ≠ 0)
	var res := SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/tools/ci/check_layers.sh",
		"--timeout", "8", "--script", FIX + "lc_t14/hang_checker.gd"]), 60)
	assert_int(int(res["exit"])).override_failure_message("LC-T14 wrapper exit\n" + String(res["output"])).is_not_equal(0)
	assert_str(String(res["output"])).contains("[check_layers] FAIL reason=timeout")
	# 같은 감싸기로 실제 검사기를 돌리면 PASS(대조)
	var good := SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/tools/ci/check_layers.sh",
		"--timeout", "120"]), 180)
	assert_int(int(good["exit"])).override_failure_message("LC-T14 control\n" + String(good["output"])).is_equal(0)


## @test-id LC-T15
func test_exception_without_approver_is_invalid() -> void:
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RULES))
	for ex: Dictionary in rules["exceptions"]:
		if ex["file"] == "res://presentation/app/app.gd":
			ex.erase("approved_by")
	var dir := SubprocessRunner.fresh_dir("test/layer_rules/lc_t15")
	var path := dir.path_join("rules_no_approver.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(rules))
	f.close()
	var res := _run(FIX + "lc_t24/ok/", path)
	var errors: PackedStringArray = res["errors"]
	assert_int(errors.size()).override_failure_message("LC-T15 expected checker error").is_equal(1)
	assert_str(errors[0]).contains("exception-invalid")
	assert_str(String(res["result"])).is_equal("FAIL")
	# 예외가 무효이므로 App → CompositionRoot 첫 줄도 위반이 된다(LC-T24 셋째 조건)
	var lines: PackedStringArray = res["lines"]
	assert_int(_count_rule(lines, "R-2")).override_failure_message("LC-T15 app.gd R-2\n" + "\n".join(lines)).is_equal(1)


## @test-id LC-T16
## ① 편집기 → 실행 엔진 이름·경로(lc_t16) ② (Phase 3 단계 6b — Queen D-065 C6-7, ARCHITECTURE v0.9.9 §2.4 R-14 ②) 편집기·HUD가 세션의
## 월드 포트를 받는 호출 `get_world`(호출·저장한 참조·이름 문자열 — 이름 기준, lc_t16_world) — 같은 ID 안의 견본 한 쌍(계획 ID 불변)
func test_r14_editor_must_not_reference_engine() -> void:
	_check_case("lc_t16", "LC-T16")
	_check_case("lc_t16_world", "LC-T16 ②")


## @test-id LC-T17
func test_r15_module_code_must_not_execute_strings() -> void:
	_check_case("lc_t17", "LC-T17")


## @test-id LC-T18
func test_r16_os_queries_and_scene_change() -> void:
	_check_case("lc_t18", "LC-T18")


## @test-id LC-T19
func test_r17_test_double_prefix_location() -> void:
	_check_case("lc_t19", "LC-T19")


## @test-id LC-T20
func test_r1_relative_paths_resolved() -> void:
	_check_case("lc_t20", "LC-T20")


## @test-id LC-T21
func test_r1_uid_paths_resolved() -> void:
	_check_case("lc_t21", "LC-T21")


## @test-id LC-T22
func test_r4_allowed_globals_application() -> void:
	_check_case("lc_t22", "LC-T22")


## @test-id LC-T23
func test_r3_tree_root_access() -> void:
	_check_case("lc_t23", "LC-T23")


## @test-id LC-T24
func test_r2_app_composition_exception() -> void:
	_check_case("lc_t24", "LC-T24")


## @test-id LC-T25
func test_r16_os_prefix_everything() -> void:
	_check_case("lc_t25", "LC-T25")


## @test-id LC-T26
func test_r18_tree_pause_only_in_main() -> void:
	_check_case("lc_t26", "LC-T26")


## @test-id LC-T27
func test_r19_presentation_flow_and_save_calls() -> void:
	_check_case("lc_t27", "LC-T27")


# 수정 라운드 C-4(검토 B-07 우회 견본 — 계획 표 밖 회귀): R-18은 main.gd 밖의 `paused` 속성 쓰기를 받는 쪽 식과 무관하게
# (변수에 담은 트리·set(&"paused")·set_deferred·이름 호출·Callable·첨자 대입), R-19는 금지 메서드를 이름·저장한 참조로 부르는 것까지.
func test_r18_aliased_tree_and_named_pause_writes() -> void:
	_check_case("lc_r18_bypass", "R-18 bypass")


func test_r19_named_calls_and_stored_method_refs() -> void:
	_check_case("lc_r19_bypass", "R-19 bypass")


## @test-id LC-T28
func test_alg4_uid_first_presentation_scene() -> void:
	_check_case("lc_t28", "LC-T28")
	_check_case("lc_t28_unresolved", "LC-T28")


## @test-id LC-T29
func test_r7_module_scene_real_target_and_uid_duplicate() -> void:
	_check_case("lc_t29", "LC-T29")
	_check_case("lc_t29_copy", "LC-T29")


## @test-id LC-T30
func test_r10_hides_native_class() -> void:
	_check_case("lc_t30", "LC-T30")


## 견본 루트를 임시 프로젝트로 만들어 `--import` 뒤 엔진 출력으로 판정한다(하위 프로세스·외부 시간 제한).
func _engine_run(case_name: String, kind: String) -> PackedStringArray:
	var dir := SubprocessRunner.fresh_dir("test/layer_rules/%s_%s_proj" % [case_name, kind])
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(FIX + case_name + "/" + kind), dir)
	DirAccess.make_dir_recursive_absolute(dir.path_join("tools/development"))
	for f: String in ["layer_check.gd", "layer_check_core.gd", "layer_rules.json", "gdscript_globals_4_7.json"]:
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/development/" + f), dir.path_join("tools/development/" + f))
	var pf := FileAccess.open(dir.path_join("project.godot"), FileAccess.WRITE)
	pf.store_string("config_version=5\n\n[application]\n\nconfig/name=\"lc-engine-%s\"\n" % case_name)
	pf.close()
	var imp := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", dir, "--import"]), 180)
	assert_int(int(imp["exit"])).override_failure_message("import failed: " + String(imp["output"])).is_equal(0)
	var res := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", dir, "--script",
		"res://tools/development/layer_check.gd", "--", "--rules", "res://tools/development/layer_rules.json"]), 180)
	var markers := SubprocessRunner.lines_with_prefix(String(res["output"]), "LAYER_CHECK RESULT:")
	assert_int(markers.size()).override_failure_message("engine run marker\n" + String(res["output"])).is_equal(1)
	return SubprocessRunner.lines_with_prefix(String(res["output"]), "LAYER_VIOLATION ")


## @test-id LC-T31
func test_alg4_engine_output_equals_text_emulation() -> void:
	_check_case("lc_t31", "LC-T31")
	# (나) 엔진 출력 경로 — (가) 텍스트 흉내와 위반 목록이 같아야 한다
	assert_array(_engine_run("lc_t31", "bad")).override_failure_message("LC-T31 engine(bad) != text").contains_exactly(_expected("lc_t31", "bad"))
	assert_array(_engine_run("lc_t31", "ok")).override_failure_message("LC-T31 engine(ok) != text").contains_exactly(_expected("lc_t31", "ok"))


## @test-id LC-T32
func test_core_asset_copied_into_module_uid_duplicate() -> void:
	_check_case("lc_t32", "LC-T32")
	# (나) 엔진 표: 겹친 uid를 뒤에 스캔된 모듈 파일이 가져가 Core 씬의 참조가 모듈 파일로 넘어간다(V1-E4) → 4
	var eng := _engine_run("lc_t32", "bad")
	assert_int(_count_rule(eng, "R-1")).override_failure_message("LC-T32 engine\n" + "\n".join(eng)).is_equal(4)
	var dup := 0
	var mismatch := 0
	var to_modules := 0
	for l: String in eng:
		if l.ends_with("uid-duplicate"):
			dup += 1
		elif l.begins_with("LAYER_VIOLATION res://presentation/main.tscn") and l.ends_with("uid-mismatch"):
			mismatch += 1
		elif l.begins_with("LAYER_VIOLATION res://presentation/main.tscn") and l.contains("presentation->modules R-1"):
			to_modules += 1
	assert_int(dup).is_equal(2)
	assert_int(mismatch).is_equal(1)
	assert_int(to_modules).is_equal(1)
	# 대조: 모듈 사본의 uid를 끊으면 (나)도 0
	assert_array(_engine_run("lc_t32", "ok")).is_empty()


func test_real_project_has_no_layer_violations() -> void:
	var res := _run("res://")
	assert_array(res["errors"]).is_empty()
	assert_array(res["lines"]).override_failure_message("\n".join(res["lines"])).is_empty()
	assert_int(int(res["files"])).is_greater(0)
