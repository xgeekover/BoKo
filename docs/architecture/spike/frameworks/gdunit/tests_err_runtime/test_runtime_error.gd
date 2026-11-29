extends GdUnitTestSuite
func test_runtime_null() -> void:
	var n: Node = null
	n.get_name()
	assert_bool(true).is_true()
func test_after() -> void:
	assert_bool(true).is_true()
