extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 D군 「중복 ID」(원문 §14, REQ-TEST-016, REQ-MOD-039) — **표 구동**(§12.2 패치 표).
## 견본: 기준 `tests/fixtures/modules/manifest_cases/sky_garden_min` + 표 `dup_module/duplicate_cases.json`(사례 11).
## MT-050(§12.2 dup_module "같은 module_id 두 디렉터리 + external 루트 사본")은 기준을 메모리에서 두 디렉터리·두 출처로 복사해
## 제품 ModuleService.discover_all(부팅 경로)로 돈다. 나머지는 제품 ModuleValidator(FULL — 어휘 검사 항상, MT-056·057).
## Mock: InMemoryModuleSource(builtin·external 출처 흉내) · FakeModuleProbe(쓰지 않음 — F1 끔). 실물: 제품 검증기·서비스·
##   DependencyResolver·WorldRegistry·Core 데이터. 표의 `pending` 사례 = 검증기 대기(P4-M, 메모 PHASE4_NOTES_T). P4-T.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/dup_module/duplicate_cases.json"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## @test-id MT-050..MT-057
func test_duplicate_id_table() -> void:
	var r: Dictionary = Table.run_table(TABLE, Table.id_range("MT-", 50, 57))
	var failures: PackedStringArray = r["failures"]
	assert_array(failures).override_failure_message("\n".join(failures)).is_empty()
	assert_int(int(r["cases"])).is_equal(11)
	assert_int(int(r["matched"]) + (r["pending"] as PackedStringArray).size()).is_equal(int(r["cases"]))
