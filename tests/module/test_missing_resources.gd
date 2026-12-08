extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 C군 「누락된 리소스」(원문 §14, REQ-TEST-015, REQ-MOD-037·038) — **표 구동**(§12.2 패치 표).
## 견본: 기준 `tests/fixtures/modules/manifest_cases/sky_garden_min` + 표 `resources_missing/resource_cases.json`(사례 11).
## "부재"(§12.2 resources_missing)는 기준의 메모리 사본에서 파일을 지우는 `delete` op로 만든다 — 실제 디렉터리 복제 대신(메모 N-T02).
## MT-046(허브 마커 없음 — BOOT/FULL/통합)은 P4-M 배정(test_module_discovery.gd)이라 이 표에 없다.
## Mock: InMemoryModuleSource · FakeModuleProbe(MT-048 — F1 씬 로드 결과 주입, 제품 GodotModuleProbe는 P4-K) ·
##   InMemoryModuleSource.scene_inspections(MT-047 — inspect_scene 의존 목록 주입). 실물: 제품 ModuleValidator·Core 데이터.
## 표의 `pending` 사례 = 검증기 대기(P4-M — 실패로 세지 않고 `MT_TABLE … PENDING` 줄·메모 PHASE4_NOTES_T에). P4-T.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/resources_missing/resource_cases.json"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## @test-id MT-040..MT-045, MT-047..MT-048
func test_missing_resource_table() -> void:
	var ids: PackedStringArray = Table.id_range("MT-", 40, 45)
	ids.append_array(Table.id_range("MT-", 47, 48))
	var r: Dictionary = Table.run_table(TABLE, ids)
	var failures: PackedStringArray = r["failures"]
	assert_array(failures).override_failure_message("\n".join(failures)).is_empty()
	assert_int(int(r["cases"])).is_equal(11)
	assert_int(int(r["matched"]) + (r["pending"] as PackedStringArray).size()).is_equal(int(r["cases"]))
