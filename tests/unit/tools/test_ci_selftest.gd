extends GdUnitTestSuite
## SELF — CI 판정기 자기 검증, 기록 재생 방식 (TEST_PLAN §3.12·§4.5, REQ-TEST-901·REQ-PROC-115).
## 견본 tests/fixtures/ci_selftest/<id>/ = selftest_live.py가 실제 파이프라인을 임시 사본에서 돌려 기록한 산출물(run/)과 기대(expected.json).
## 각 테스트는 judge_ci.py --selftest --only <id>(엔진 밖 판정기, 하위 프로세스)를 돌려 기대 판정(PASS 1 · FAIL + 검사 ID)과 같은지 본다.
## 실제 실행 표(느림 — Phase 게이트마다)는 tools/ci/selftest_live.sh가 따로 만든다.

const FIXTURES := "res://tests/fixtures/ci_selftest"


func _replay(case_id: String) -> String:
	var judge := SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py"
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", judge, "--selftest",
		ProjectSettings.globalize_path(FIXTURES), "--only", case_id]), 120)
	var out := String(res["output"])
	assert_str(out).override_failure_message("%s replay\n%s" % [case_id, out]).contains("CI_SELFTEST RESULT: PASS cases=1 mismatches=0")
	assert_int(int(res["exit"])).is_equal(0)
	return out


func _expected_result(case_id: String) -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + case_id + "/expected.json"))
	return String(d["result"])


## @test-id SELF-01
func test_assert_failure_is_fail() -> void:
	_replay("self_01")
	assert_str(_expected_result("self_01")).is_equal("FAIL")


## @test-id SELF-02
func test_push_error_is_fail() -> void:
	_replay("self_02")


## @test-id SELF-03
func test_runtime_error_is_fail() -> void:
	_replay("self_03")


## @test-id SELF-04
func test_test_file_parse_error_is_fail() -> void:
	_replay("self_04")


## @test-id SELF-05
func test_skipped_import_is_fail() -> void:
	_replay("self_05")


## @test-id SELF-06
func test_infinite_loop_times_out() -> void:
	_replay("self_06")


## @test-id SELF-07
func test_stale_results_xml_is_fail() -> void:
	_replay("self_07")


## @test-id SELF-08
func test_missing_suite_and_fail_fast_are_fail() -> void:
	_replay("self_08a")
	_replay("self_08b")


## @test-id SELF-09
func test_broken_non_test_script_is_fail() -> void:
	_replay("self_09")


## @test-id SELF-10
func test_missing_and_typo_test_ids_are_fail() -> void:
	_replay("self_10a")
	_replay("self_10b")


## @test-id SELF-11
func test_push_error_setting_removed_is_fail() -> void:
	_replay("self_11")


## @test-id SELF-12
func test_control_run_is_pass() -> void:
	_replay("self_12")
	assert_str(_expected_result("self_12")).is_equal("PASS")


## @test-id SELF-13
func test_unconsumed_boko_log_error_is_fail() -> void:
	_replay("self_13")


## @test-id SELF-14
func test_pre_import_violation_stops_before_import() -> void:
	_replay("self_14")


func test_every_self_id_has_a_fixture() -> void:
	var ids := PackedStringArray()
	for d: String in DirAccess.get_directories_at(FIXTURES):
		var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + d + "/expected.json"))
		if not ids.has(String(expected["self_id"])):
			ids.append(String(expected["self_id"]))
	ids.sort()
	var want := PackedStringArray()
	for k: int in range(1, 15):
		want.append("SELF-%02d" % k)
	assert_array(ids).contains_exactly(want)
