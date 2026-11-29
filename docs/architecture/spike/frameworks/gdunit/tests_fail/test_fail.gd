extends GdUnitTestSuite
func test_fail() -> void:
	assert_int(1 + 1).is_equal(3)
