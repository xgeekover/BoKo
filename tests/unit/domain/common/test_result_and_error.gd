extends GdUnitTestSuite
## Result · BokoError (core/domain/common — ARCHITECTURE §5.1, ADR-0028). 계획 ID 없음(공통 타입 보강 테스트).


func test_success_holds_value_and_no_error() -> void:
	var r := Result.success(42)
	assert_bool(r.ok).is_true()
	assert_int(r.value).is_equal(42)
	assert_object(r.error).is_null()
	assert_int(r.warnings.size()).is_equal(0)


func test_success_without_value_is_null() -> void:
	var r := Result.success()
	assert_bool(r.ok).is_true()
	assert_object(r.value).is_null()


func test_failure_carries_error() -> void:
	var e := BokoError.make(&"save_corrupt", "slot_1 is not valid JSON", "core.parent.save_corrupt", {"line": 3})
	var r := Result.failure(e)
	assert_bool(r.ok).is_false()
	assert_object(r.error).is_same(e)
	assert_bool(r.has_error_code(&"save_corrupt")).is_true()
	assert_bool(r.has_error_code(&"other")).is_false()


func test_failure_with_null_error_still_has_error() -> void:
	var r := Result.failure(null)
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code)).is_equal("internal_error")


func test_failure_code_shorthand_builds_error() -> void:
	var r := Result.failure_code(&"bad_transition", "not allowed in BOOT")
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code)).is_equal("bad_transition")
	assert_str(r.error.message).is_equal("not allowed in BOOT")


func test_add_warning_chains_and_skips_null() -> void:
	var w := BokoError.make(&"lexical_skipped", "release builtin boot")
	var r := Result.success(1).add_warning(w).add_warning(null)
	assert_int(r.warnings.size()).is_equal(1)
	assert_object(r.warnings[0]).is_same(w)


func test_error_make_copies_args() -> void:
	var args := {"n": 1}
	var e := BokoError.make(&"x", "m", "", args)
	args["n"] = 2
	assert_int(e.args["n"]).is_equal(1)


func test_error_to_dict_with_cause() -> void:
	var root := BokoError.make(&"io_error", "disk full")
	var e := BokoError.make(&"save_failed", "write failed", "core.parent.save_failed").with_cause(root)
	var d := e.to_dict()
	assert_str(d["code"]).is_equal("save_failed")
	assert_str(d["user_message_key"]).is_equal("core.parent.save_failed")
	assert_str((d["cause"] as Dictionary)["code"]).is_equal("io_error")
	assert_bool(BokoError.make(&"a", "b").to_dict().has("cause")).is_false()


func test_result_to_dict() -> void:
	var d := Result.failure_code(&"x", "y").add_warning(BokoError.make(&"w", "z")).to_dict()
	assert_bool(d["ok"]).is_false()
	assert_str((d["error"] as Dictionary)["code"]).is_equal("x")
	assert_int((d["warnings"] as Array).size()).is_equal(1)
