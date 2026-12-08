extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 F군 「의존성 오류」(원문 §14, REQ-TEST-018, REQ-MOD-033·040) — **표 구동**(§12.2 패치 표).
## 견본: 기준 `tests/fixtures/modules/manifest_cases/sky_garden_min`을 mod_a·mod_b…로 이름만 바꿔 복사(module_id는 3자 이상이라
## 정본의 a·b·c → mod_a·mod_b·mod_c) + 표 `deps/dependency_cases.json`(사례 13 — 시나리오 하나 = §12.2 deps/의 하위 루트 하나).
## 실행 = 제품 ModuleService.discover_all(부팅 경로: 검증 → module_id 중복 → DependencyResolver → 등록). MT-078만 모듈 하나(검증기 G5).
## MT-079는 출처 4개(s_f·s_e·s_d·s_g 차례 — "f·e·d 차례로 발견")로 같은 입력을 두 번 돌려 순서가 같은지도 본다.
## Mock: InMemoryModuleSource(출처 여럿·external 흉내). 실물: 제품 ModuleValidator·ModuleService·DependencyResolver·WorldRegistry·Core 데이터.
## 표의 `pending` 사례 = 검증기 대기(P4-M, 메모 PHASE4_NOTES_T). P4-T.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const TABLE: String = "res://tests/fixtures/modules/deps/dependency_cases.json"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## @test-id MT-070..MT-079
func test_dependency_error_table() -> void:
	var r: Dictionary = Table.run_table(TABLE, Table.id_range("MT-", 70, 79))
	var failures: PackedStringArray = r["failures"]
	assert_array(failures).override_failure_message("\n".join(failures)).is_empty()
	assert_int(int(r["cases"])).is_equal(13)
	assert_int(int(r["matched"]) + (r["pending"] as PackedStringArray).size()).is_equal(int(r["cases"]))
