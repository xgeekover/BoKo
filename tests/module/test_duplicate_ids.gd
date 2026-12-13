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
	# (P6-PR — MODULE_SYSTEM v0.7.18 §12.3 MT-054·055 덧붙임, 새 ID 아님) hub.collectibles — 표 밖 사례를 이 함수에서 직접(BOOT: 꼴·id만)
	var cases: Array = [
		# MT-054: 남의 네임스페이스 collectible_id
		["MT-054", [_bell("robo_factory.bell_01", "Bells/B1", 5)],
				[{"code": "ID_FOREIGN_NAMESPACE", "file": "world.json", "json_path": "$.hub.collectibles[0].collectible_id"}]],
		# MT-055: 같은 collectible_id 둘 · 같은 marker 둘 = ID_DUPLICATE × 2
		["MT-055", [_bell("sky_garden_min.bell_01", "Bells/B1", 5), _bell("sky_garden_min.bell_01", "Bells/B2", 5),
				_bell("sky_garden_min.bell_03", "Bells/B1", 5)],
				[{"code": "ID_DUPLICATE", "file": "world.json", "json_path": "$.hub.collectibles[1].collectible_id"},
				{"code": "ID_DUPLICATE", "file": "world.json", "json_path": "$.hub.collectibles[2].marker"}]],
		# MT-055: coins −1 · marker "bell/01"(소문자 마디) = WORLD_BAD_VALUE × 2
		["MT-055", [_bell("sky_garden_min.bell_01", "Bells/B1", -1), _bell("sky_garden_min.bell_02", "bell/01", 5)],
				[{"code": "WORLD_BAD_VALUE", "file": "world.json", "json_path": "$.hub.collectibles[0].coins"},
				{"code": "WORLD_BAD_VALUE", "file": "world.json", "json_path": "$.hub.collectibles[1].marker"}]],
	]
	var seventeen: Array = []                                                      # MT-055: 17개 = WORLD_BAD_VALUE(셋째)
	for i: int in range(17):
		seventeen.append(_bell("sky_garden_min.bell_%02d" % (i + 1), "Bells/B%d" % (i + 1), 1))
	cases.append(["MT-055", seventeen, [{"code": "WORLD_BAD_VALUE", "file": "world.json", "json_path": "$.hub.collectibles"}]])
	var bad_values: int = 0
	for c: Array in cases:
		var issues: Array = c[2]
		var res: Dictionary = Table.run_case({"case_id": c[0], "options": {"profile": "boot", "solve": false},
				"patch": [{"op": "add", "file": "world.json", "path": "/hub/collectibles", "value": c[1]}],
				"expect": {"status": "quarantined", "errors": issues.size(), "issues": issues, "exact": true}})
		assert_str(str(res["error"])).is_empty()
		assert_array(Array(res["problems"])).override_failure_message("%s %s" % [c[0], res["actual"]]).is_empty()
		for w: Dictionary in issues:
			if String(w["code"]) == "WORLD_BAD_VALUE":
				bad_values += 1
	assert_int(bad_values).is_equal(3)


static func _bell(id: String, marker: String, coins: int) -> Dictionary:
	return {"collectible_id": id, "marker": marker, "coins": coins}
