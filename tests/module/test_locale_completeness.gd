extends GdUnitTestSuite
## 로컬라이즈 완전성(MODULE_SYSTEM §12.3 J군 MT-130~137 · §3.8 G9 · §3.4.8 — REQ-L10N-001·002·901·902). P4-M.
## 표 구동: `tests/fixtures/modules/locale_cases/locale_cases.json`(기준 `manifest_cases/sky_garden_min` + 패치) → 제품 ModuleValidator
## (FULL · 실물 Core 데이터 · **Core 카탈로그 색인**(실제 localization/ — core.* 참조 대조) · F4 로케일 심화). 판정 = 부분 집합 + 상태.
## Mock: InMemoryModuleSource·FakeModuleProbe. 실물: 검증기·JsonCatalogLoader 규칙·Core 카탈로그.

const Runner := preload("res://tests/module/module_case_runner.gd")
const TABLE: String = "res://tests/fixtures/modules/locale_cases/locale_cases.json"


## @test-id MT-130..MT-137
func test_locale_completeness_table() -> void:
	var r: Dictionary = Runner.run_table(TABLE, Runner.id_range("MT-", 130, 137))
	assert_array(Array(r["failures"])).override_failure_message("\n".join(r["failures"])).is_empty()
	assert_array(Array(r["pending"])).override_failure_message("\n".join(r["pending"])).is_empty()
