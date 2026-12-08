extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 E군 「버전 불일치」(원문 §14, REQ-TEST-017, REQ-MOD-026·027·041·906) — **표 구동**(§12.2 패치 표).
## 견본: 기준 `tests/fixtures/modules/manifest_cases/sky_garden_min`(minimum_core_version 0.1.0) + 표 `version_cases/version_cases.json`
## (사례 10). Core 버전 = ValidationOptions.core_version(CLI `--core-version`과 같은 자리). MT-064는 시험용 MechanicRegistry
## (Core mechanics.json + since_core 0.2.0 가짜 엔티티 — 도우미 future_mechanic), MT-066은 제품 ModuleService.discover_all.
## MT-067(SemVer 단위)은 P1 배정이라 이 표에 없다.
## Mock: InMemoryModuleSource · 시험용 MechanicRegistry(MT-064). 실물: 제품 ModuleValidator·ModuleService·DependencyResolver·Core 데이터.
## 표의 `pending` 사례 = 검증기 대기(P4-M, 메모 PHASE4_NOTES_T). P4-T.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/version_cases/version_cases.json"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## @test-id MT-060..MT-066
func test_version_mismatch_table() -> void:
	var r: Dictionary = Table.run_table(TABLE, Table.id_range("MT-", 60, 66))
	var failures: PackedStringArray = r["failures"]
	assert_array(failures).override_failure_message("\n".join(failures)).is_empty()
	assert_int(int(r["cases"])).is_equal(10)
	assert_int(int(r["matched"]) + (r["pending"] as PackedStringArray).size()).is_equal(int(r["cases"]))
