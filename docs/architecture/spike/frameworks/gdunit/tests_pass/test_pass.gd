extends GdUnitTestSuite
func test_pass() -> void:
	assert_int(1 + 1).is_equal(2)
