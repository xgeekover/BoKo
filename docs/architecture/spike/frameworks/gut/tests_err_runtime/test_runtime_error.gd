extends GutTest
func test_runtime_null() -> void:
	var n: Node = null
	n.get_name()
	assert_true(true, "never reached")
func test_after() -> void:
	assert_true(true)
