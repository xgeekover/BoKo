extends GutTest
func test_fail() -> void:
	assert_eq(1 + 1, 3, "intentional failure")
