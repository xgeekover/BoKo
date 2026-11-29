extends GdUnitTestSuite
func test_push_error_only() -> void:
	push_error("unexpected push_error inside test")
	assert_bool(true).is_true()
