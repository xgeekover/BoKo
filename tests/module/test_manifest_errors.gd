extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 B군 「잘못된 Manifest」(원문 §14, REQ-TEST-014, REQ-MOD-025~036) — **표 구동**(§12.2 패치 표).
## 견본: 기준 `tests/fixtures/modules/manifest_cases/sky_garden_min` + 표 `manifest_cases/manifest_cases.json`(사례 30 — MT-035는 3꼴).
## 표 구동기·키 = `manifest_cases/module_case_table.gd`(머리 주석). 판정 = §12.1(문제는 부분 집합, 상태는 정확히).
## Mock: InMemoryModuleSource(기준 사본 + 패치) · FakeModuleProbe(F1 대역 — 이 표는 F1을 켜지 않음).
## 실물: 제품 ModuleValidator(FULL)·Core 데이터 레지스트리, 기준 견본 검사에는 제품 ResModuleSource(실제 파일)도.
## 표의 `pending` 사례 = 검증기 대기(P4-M 몫 — 실패로 세지 않고 `MT_TABLE … PENDING` 줄·메모 PHASE4_NOTES_T에). P4-T.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/manifest_cases/manifest_cases.json"


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(검증기 자기 결함 CORE_VALIDATOR_FAULT 등)
	Support.assert_no_unexpected_errors(self)


## @test-id MT-010..MT-037
func test_manifest_error_table() -> void:
	var r: Dictionary = Table.run_table(TABLE, Table.id_range("MT-", 10, 37))
	var failures: PackedStringArray = r["failures"]
	assert_array(failures).override_failure_message("\n".join(failures)).is_empty()
	assert_int(int(r["cases"])).is_equal(30)
	assert_int(int(r["matched"]) + (r["pending"] as PackedStringArray).size()).is_equal(int(r["cases"]))


## 기준 견본이 정본 형식 그대로다(메모리 사본·실제 파일 모두 FULL 문제 0) — 모든 표가 기대는 전제. 계획 ID 없음.
func test_base_fixture_is_clean() -> void:
	var problems: PackedStringArray = Table.check_base()
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
