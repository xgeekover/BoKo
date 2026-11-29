extends GdUnitTestSuite
## SemVer (core/domain/common/semver.gd — MODULE_SYSTEM §5.4, DATA_MODEL §1.3·§9.3).


## @test-id MT-067
func test_semver_boundaries() -> void:
	# 0.10.0 > 0.9.0 (문자열이 아니라 숫자 비교)
	assert_int(SemVer.parse("0.10.0").compare(SemVer.parse("0.9.0"))).override_failure_message("MT-067 0.10.0 > 0.9.0").is_equal(1)
	# 1.0.0 == 1.0.0
	assert_int(SemVer.parse("1.0.0").compare(SemVer.parse("1.0.0"))).override_failure_message("MT-067 1.0.0 == 1.0.0").is_equal(0)
	# 01.0.0 거부(선행 0)
	assert_object(SemVer.parse("01.0.0")).override_failure_message("MT-067 01.0.0 rejected").is_null()
	# in_range 상한 배타
	var lo := SemVer.parse("1.0.0")
	var hi := SemVer.parse("2.0.0")
	assert_bool(SemVer.parse("2.0.0").in_range(lo, hi)).override_failure_message("MT-067 upper bound exclusive").is_false()
	assert_bool(SemVer.parse("1.0.0").in_range(lo, hi)).override_failure_message("MT-067 lower bound inclusive").is_true()
	assert_bool(SemVer.parse("1.5.0").in_range(lo, hi)).is_true()
	assert_bool(SemVer.parse("0.9.0").in_range(lo, hi)).is_false()


func test_parse_rejects_bad_forms() -> void:
	for bad: String in ["", "1", "1.0", "1.0.0.0", "1.0.0-beta", "1.0.0+build", "v1.0.0", "1..0", "1.0.-1", " 1.0.0", "1.0.0 ", "a.b.c", "1.00.0", "1.0.01"]:
		assert_object(SemVer.parse(bad)).override_failure_message("should reject '%s'" % bad).is_null()


func test_parse_accepts_and_prints() -> void:
	var v := SemVer.parse("0.1.0")
	assert_int(v.major).is_equal(0)
	assert_int(v.minor).is_equal(1)
	assert_int(v.patch).is_equal(0)
	assert_str(str(v)).is_equal("0.1.0")
	assert_str(str(SemVer.parse("10.20.30"))).is_equal("10.20.30")


func test_compare_orders_major_minor_patch() -> void:
	assert_int(SemVer.parse("1.2.3").compare(SemVer.parse("1.2.4"))).is_equal(-1)
	assert_int(SemVer.parse("1.3.0").compare(SemVer.parse("1.2.9"))).is_equal(1)
	assert_int(SemVer.parse("2.0.0").compare(SemVer.parse("1.99.99"))).is_equal(1)
	assert_int(SemVer.parse("0.0.1").compare(null)).is_equal(1)
	assert_bool(SemVer.parse("1.2.3").equals(SemVer.make(1, 2, 3))).is_true()


func test_in_range_without_upper_bound() -> void:
	assert_bool(SemVer.parse("99.0.0").in_range(SemVer.parse("1.0.0"), null)).is_true()


func test_core_compatibility_rules() -> void:
	# DATA_MODEL §9.3 / MODULE_SYSTEM MT-060~062 경계
	assert_str(String(SemVer.core_compatibility(SemVer.parse("0.1.0"), SemVer.parse("0.2.0")))).is_equal("too_old")
	assert_str(String(SemVer.core_compatibility(SemVer.parse("0.1.0"), SemVer.parse("0.1.0")))).is_equal("ok")
	assert_str(String(SemVer.core_compatibility(SemVer.parse("0.9.0"), SemVer.parse("0.1.0")))).is_equal("ok")
	assert_str(String(SemVer.core_compatibility(SemVer.parse("1.2.0"), SemVer.parse("2.0.0")))).is_equal("too_old")
	assert_str(String(SemVer.core_compatibility(SemVer.parse("2.0.0"), SemVer.parse("1.4.0")))).is_equal("major_mismatch")
	assert_str(String(SemVer.core_compatibility(SemVer.parse("1.4.0"), SemVer.parse("1.0.0")))).is_equal("ok")
	assert_str(SemVer.core_compatibility(null, SemVer.parse("1.0.0"))).is_equal("too_old")
