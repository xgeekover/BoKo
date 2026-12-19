extends GdUnitTestSuite
## C8 살아 있는 자기 검증 견본 소스(엔진이 가져오지 않는 .gdignore 폴더 — check_required_tests.py만 읽는다).
## headless 폴더의 결함 회귀 태그(BUG-9002)는 지금처럼 headless XML(gdunit)에서 찾는다.

## @test-id ZQ-T01
func test_alpha() -> void:
	pass


## @test-id ZQ-T02
func test_beta() -> void:
	pass


## @test-id BUG-9002
func test_bug_headless_regression() -> void:
	pass
