extends GdUnitTestSuite
## 메커닉·스테이지 구조(MODULE_SYSTEM §12.3 K군 MT-140~149 · §3.4.6 G7 · §3.9 TPV — REQ-MOD-042·902). P4-M.
## 표 구동: `tests/fixtures/modules/structure_cases/stage_cases.json`(기준 `manifest_cases/sky_garden_min` + 패치 — P4-T 견본) →
## 제품 ModuleValidator(FULL · 실물 Core 데이터 · Core 카탈로그 색인 · 제품 StageSolutionChecker). 판정 = 문제 (코드·파일·json_path)
## 부분 집합 + 상태 정확히(§12.1). Mock: InMemoryModuleSource·FakeModuleProbe(허브 씬 노드 — 기본 통과). 실물: 검증기·StageRules·Core 데이터.

const Runner := preload("res://tests/module/module_case_runner.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")
const TABLE: String = "res://tests/fixtures/modules/structure_cases/stage_cases.json"


## @test-id MT-140..MT-149
func test_stage_structure_table() -> void:
	var r: Dictionary = Runner.run_table(TABLE, Runner.id_range("MT-", 140, 149))
	assert_array(Array(r["failures"])).override_failure_message("\n".join(r["failures"])).is_empty()
	assert_array(Array(r["pending"])).override_failure_message("\n".join(r["pending"])).is_empty()


## presets.json `tile_style` 이름 목록 = G7·G6 타일 양식 검사가 받는 집합(Queen D-076 Q-S10 — 코드에 따로 두지 않는다: 검사기가 파일을 읽는다).
## 목록의 모든 이름은 통과, 목록 밖 이름은 WORLD_BAD_VALUE(월드)·STAGE_BAD_VALUE(스테이지 theme_override). 계획 ID 없음.
func test_tile_style_check_accepts_exactly_the_presets_names() -> void:
	var names: PackedStringArray = Kit.presets().names(&"tile_style")
	assert_int(names.size()).is_greater(0)
	for n: String in names:
		var ok: Dictionary = Runner.run_case(_tile_case(n, "loaded"))
		assert_array(Array(ok["problems"])).override_failure_message("%s: %s" % [n, ok["actual"]]).is_empty()
	var bad: Dictionary = Runner.run_case(_tile_case("lava_rock", "quarantined"))
	assert_array(Array(bad["problems"])).override_failure_message(str(bad["actual"])).is_empty()


func _tile_case(style: String, status: String) -> Dictionary:
	var issues: Array = []
	if status == "quarantined":
		issues = [{"code": "WORLD_BAD_VALUE", "file": "world.json", "json_path": "$.theme.tile_style"},
				{"code": "STAGE_BAD_VALUE", "file": "stages/s01.json", "json_path": "$.presentation.theme_override.tile_style"}]
	return {"case_id": "tile_style", "patch": [
			{"op": "replace", "file": "world.json", "path": "/theme/tile_style", "value": style},
			{"op": "add", "file": "stages/s01.json", "path": "/presentation/theme_override", "value": {"tile_style": style}}],
			"options": {"solve": false}, "expect": {"status": status, "issues": issues}}
