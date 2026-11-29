extends GdUnitTestSuite
## SaveMigrator · SettingsMigrator (DATA_MODEL §12.5 M-1~M-8, ADR-0007 결정 4, TEST_PLAN SD-T09~T11). domain — 대역 없음.
## SD-T10은 테스트 전용 단계 함수(v1→v2→v3)를 생성자에 넘긴다 — 제품 사슬(SaveMigrator.standard())은 v1뿐이라 비어 있다.

const FIXTURE_ROOT := "res://tests/fixtures/saves"
const NOW := 1795900000

var _calls: Array = []


static func _parse(text: String) -> Dictionary:
	var j := JSON.new()
	assert(j.parse(text) == OK)
	return j.data


## 테스트 전용 단계 v1 → v2: 이름 바꾸기(형식을 깨는 변경 흉내) + 시각은 인수로만(M-3)
func _step_1_to_2(d: Dictionary, now_unix: int) -> Dictionary:
	_calls.append("1->2")
	d["xp"] = d["xp_total"]
	d.erase("xp_total")
	d["migrated_at"] = now_unix
	d["tags"] = ["first"]
	return d


## 테스트 전용 단계 v2 → v3: 앞 단계 결과를 받는다(순서). 버전을 잘못 적어도 사슬이 from + 1로 맞춘다.
func _step_2_to_3(d: Dictionary, _now_unix: int) -> Dictionary:
	_calls.append("2->3")
	(d["tags"] as Array).append("second")
	d["schema_version"] = 99
	return d


func _assert_same(actual: Variant, expected: Variant, label: String) -> void:
	assert_bool(actual == expected).override_failure_message("%s differs:\n actual   %s\n expected %s" % [
			label, JSON.stringify(actual, "", true), JSON.stringify(expected, "", true)]).is_true()


## @test-id SD-T09
func test_migration_v1_identity() -> void:
	var m := SaveMigrator.standard()
	assert_int(m.current_version).is_equal(CoreInfo.max_schema("boko.save"))
	assert_int(m.current_version).is_equal(1)
	assert_str(m.format).is_equal("boko.save")
	assert_bool(m.has_complete_chain()).is_true()   # 사슬 존재(v1뿐이라 빈 사슬도 완전하다)
	var raw := _parse(FileAccess.get_file_as_string(FIXTURE_ROOT + "/v1/example_full.json"))
	var before: Dictionary = raw.duplicate(true)
	assert_bool(m.needs_migration(raw)).is_false()
	var r := m.migrate(raw, NOW)
	assert_bool(r.ok).is_true()
	_assert_same(r.value, before, "v1 → v1")
	_assert_same(raw, before, "input untouched")
	(r.value as Dictionary)["xp_total"] = -1   # 결과는 복사본이다
	assert_float(float(raw["xp_total"])).is_equal(340.0)
	# 설정 사슬도 같은 규칙(M-8)
	var sm := SettingsMigrator.standard()
	assert_int(sm.current_version).is_equal(CoreInfo.max_schema("boko.settings"))
	assert_bool(sm.has_complete_chain()).is_true()


## @test-id SD-T10
func test_migration_chain_order_and_purity() -> void:
	_calls.clear()
	var steps := {1: _step_1_to_2, 2: _step_2_to_3}
	var m := SaveMigrator.new(3, steps)
	assert_bool(m.has_complete_chain()).is_true()
	var raw := _parse(FileAccess.get_file_as_string(FIXTURE_ROOT + "/v1/new_default.json"))
	var before: Dictionary = raw.duplicate(true)
	var r := m.migrate(raw, NOW)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	_assert_same(_calls, ["1->2", "2->3"], "step order")
	var out: Dictionary = r.value
	assert_int(out["schema_version"]).is_equal(3)
	assert_bool(out.has("xp_total")).is_false()
	assert_float(float(out["xp"])).is_equal(0.0)
	assert_int(out["migrated_at"]).is_equal(NOW)
	_assert_same(out["tags"], ["first", "second"], "chained results")
	_assert_same(raw, before, "input unchanged (purity)")
	# 같은 입력·같은 시각 → 같은 결과(결정적)
	_calls.clear()
	_assert_same(m.migrate(raw, NOW).value, out, "deterministic")
	# 중간 버전에서 시작하면 그 단계부터
	_calls.clear()
	var v2: Dictionary = raw.duplicate(true)
	v2["schema_version"] = 2
	v2["tags"] = []
	assert_bool(m.migrate(v2, NOW).ok).is_true()
	_assert_same(_calls, ["2->3"], "start at v2")
	# 실패: 빠진 단계 · 더 새 버전 · 정수 아님 · 단계가 객체가 아닌 값
	var gap := SaveMigrator.new(3, {1: steps[1]})
	assert_bool(gap.has_complete_chain()).is_false()
	assert_bool(gap.migrate(raw, NOW).has_error_code(&"migration_step_missing")).is_true()
	var newer: Dictionary = raw.duplicate(true)
	newer["schema_version"] = 4
	assert_bool(m.migrate(newer, NOW).has_error_code(&"schema_newer")).is_true()
	assert_bool(m.is_newer(newer)).is_true()
	var fractional: Dictionary = raw.duplicate(true)
	fractional["schema_version"] = 1.5
	assert_bool(m.migrate(fractional, NOW).has_error_code(&"schema_missing")).is_true()
	var broken := SaveMigrator.new(2, {1: func(_d: Dictionary, _t: int) -> Variant: return null})
	assert_bool(broken.migrate(raw, NOW).has_error_code(&"migration_step_failed")).is_true()


## @test-id SD-T11
func test_all_fixture_versions_migrate() -> void:
	# tests/fixtures/saves/v*/ 아래 *.json을 전부 열거한다 — 새 버전 견본을 넣으면 자동으로 포함된다(M-6 영구)
	var files := PackedStringArray()
	for dir_name: String in DirAccess.get_directories_at(FIXTURE_ROOT):
		if dir_name.begins_with("v"):
			_collect_json(FIXTURE_ROOT + "/" + dir_name, files)
	assert_int(files.size()).is_greater_equal(2)
	var m := SaveMigrator.standard()
	for path: String in files:
		var raw := _parse(FileAccess.get_file_as_string(path))
		var r := m.migrate(raw, NOW)
		assert_bool(r.ok).override_failure_message("%s: %s" % [path, str(r.to_dict())]).is_true()
		var migrated: Dictionary = r.value
		assert_int(int(migrated["schema_version"])).override_failure_message(path).is_equal(m.current_version)
		var parsed := SaveData.from_dict(migrated)
		assert_bool(parsed.ok).override_failure_message("%s: %s" % [path, str(parsed.to_dict())]).is_true()


func _collect_json(dir_path: String, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir_path):
		if f.ends_with(".json"):
			out.append(dir_path + "/" + f)
	for d: String in DirAccess.get_directories_at(dir_path):
		_collect_json(dir_path + "/" + d, out)
