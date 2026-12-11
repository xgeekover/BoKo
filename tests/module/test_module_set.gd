extends GdUnitTestSuite
## 세트 검사(MODULE_SYSTEM §5.2 `validate_set` · §3.4.4 `REF_UNLOCK_TARGET_MISSING` · §8.3 독립성) — **4모듈 해금 사슬**(P5-V).
## 실제 W2~W4가 아직 없어(단계 2 콘텐츠 병합 전) **가짜 4모듈**로 시험한다: 기준 견본 `manifest_cases/sky_garden_min`(스테이지 2)을 출시 세트의
## module_id 넷으로 이름만 바꾼 메모리 사본 + GAME_DESIGN §7.1과 같은 꼴의 해금 사슬(다음 섬 = 앞 섬 스테이지 완료 — 가짜는 스테이지가 2개라
## 대상 = 앞 섬의 s02). 진짜 모듈 대조(W1 s10 · W2 s09 · W3 s09)는 단계 3(P5-I — MT-007 원형). 계획 ID 없음.
## 판정: ① 사슬이 다 있으면 문제 0 ② 하나씩 뺀 4구성 = 남은 모듈의 보고가 전체 때와 같고 차이는 뺀 모듈을 가리키는
## REF_UNLOCK_TARGET_MISSING 경고(reason not_loaded)뿐(MT-007 허용 차이 — E-1) ③ CLI --all 세트(set_mode · builtin) = 같은 자리 오류 → 격리
## ④ (P5-V 새 판정) 대상 모듈은 있는데 대상 스테이지·미션이 없거나(not_defined) 조건 수가 그 모듈로 닿지 않음(out_of_range) — 부팅 = 경고,
## 세트 = 오류 ⑤ 허브 hidden_when도 같은 잠금 조건.
## Mock: InMemoryModuleSource(견본 사본). 실물: ModuleService·ModuleValidator(Core 데이터)·DependencyResolver·WorldRegistry·UnlockEvaluator.

const Kit := preload("res://tests/module/module_test_kit.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const CODE: String = "REF_UNLOCK_TARGET_MISSING"
## 출시 세트 순서(GAME_DESIGN §7.1) — 가짜 모듈 id
const CHAIN: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


static func _after(prev: String) -> Dictionary:
	return {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "%s.s02" % prev}]}


## 가짜 4모듈 명세(빼는 모듈 · 모듈별 덧패치) → Table.build_sources 사례
static func _case(skip: String = "", extra: Dictionary = {}) -> Dictionary:
	var mods: Array = []
	for i: int in range(CHAIN.size()):
		var id: String = CHAIN[i]
		if id == skip:
			continue
		var patch: Array = [{"op": "replace", "file": "world.json", "path": "/map/order", "value": i + 1}]
		if i > 0:
			patch.append({"op": "replace", "file": "world.json", "path": "/unlock", "value": _after(CHAIN[i - 1])})
		patch.append_array(extra.get(id, []))
		mods.append({"id": id, "patch": patch})
	return {"modules": mods}


## 부팅(set_mode false) 또는 CLI --all 세트(set_mode true)로 discover_all → {module_id: ModuleRecord}
func _discover(case: Dictionary, set_mode: bool) -> Dictionary:
	var built: Dictionary = Table.build_sources(case)
	assert_str(str(built["error"])).is_empty()
	var sources: Array[ModuleSourcePort] = []
	for s: InMemoryModuleSource in built["sources"]:
		sources.append(s)
	var so := ModuleServiceOptions.new()
	so.validation = Kit.opts(false)
	so.validation.set_mode = set_mode
	var svc := ModuleService.new(sources, Kit.validator(null, false), WorldRegistry.new(), null, null, null, null, so)
	svc.discover_all()
	var out: Dictionary = {}
	for r: ModuleRecord in svc.list_records():
		out[String(r.module_id)] = r
	return out


static func _lines(rec: ModuleRecord) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		out.append("%s %s %s %s" % [i.severity, i.code, i.file, i.json_path])
	return out


static func _target_issues(rec: ModuleRecord) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	for i: ModuleIssue in rec.issues:
		if String(i.code) == CODE:
			out.append(i)
	return out


## ① 사슬이 다 있으면(부팅·세트 둘 다) 넷 모두 loaded · 문제 0
func test_full_chain_has_no_issues() -> void:
	for set_mode: bool in [false, true]:
		var recs: Dictionary = _discover(_case(), set_mode)
		assert_int(recs.size()).is_equal(4)
		for id: String in CHAIN:
			var rec: ModuleRecord = recs[id]
			assert_str(String(rec.report_status())).override_failure_message("%s set=%s %s" % [id, set_mode, _lines(rec)]) \
					.is_equal("loaded")
			assert_array(Array(_lines(rec))).override_failure_message("%s set=%s" % [id, set_mode]).is_empty()


## ② 하나씩 뺀 4구성(부팅) — 남은 모듈 보고 = 전체 때 + (뺀 모듈을 가리키는 REF_UNLOCK_TARGET_MISSING 경고뿐) · 모두 loaded
func test_removing_one_module_only_adds_target_missing_warnings() -> void:
	var full: Dictionary = _discover(_case(), false)
	for k: int in range(CHAIN.size()):
		var removed: String = CHAIN[k]
		var recs: Dictionary = _discover(_case(removed), false)
		assert_int(recs.size()).is_equal(3)
		for id: String in recs.keys():
			var rec: ModuleRecord = recs[id]
			assert_str(String(rec.report_status())).is_equal("loaded")
			var before: PackedStringArray = _lines(full[id])
			var extra: Array[String] = []
			for i: ModuleIssue in rec.issues:
				var line: String = "%s %s %s %s" % [i.severity, i.code, i.file, i.json_path]
				if before.has(line):
					continue
				var allowed: bool = String(i.code) == CODE and not i.is_error() and str(i.details.get("module_id", "")) == removed \
						and str(i.details.get("reason", "")) == "not_loaded"
				if not allowed:
					extra.append(line)
			assert_array(extra).override_failure_message("removed %s → %s: %s" % [removed, id, extra]).is_empty()
			# 사슬의 다음 섬만 경고 하나를 더 받는다
			var expect_warn: int = 1 if k + 1 < CHAIN.size() and id == CHAIN[k + 1] else 0
			assert_int(_target_issues(rec).size()).override_failure_message("removed %s → %s" % [removed, id]) \
					.is_equal(expect_warn)


## ③ 세트 검사(builtin) — 빠진 앞 섬을 가리키는 다음 섬 = 오류로 격리, 나머지 loaded · 부팅에서는 같은 조건이 "충족 간주"(열림)
func test_set_mode_turns_missing_target_into_an_error() -> void:
	var recs: Dictionary = _discover(_case("robo_factory"), true)
	var forest: ModuleRecord = recs["mystery_forest"]
	assert_str(String(forest.report_status())).is_equal("quarantined")
	var hits: Array[ModuleIssue] = _target_issues(forest)
	assert_int(hits.size()).is_equal(1)
	assert_bool(hits[0].is_error()).is_true()
	assert_str(hits[0].json_path).is_equal("$.unlock.requires[0].stage_id")
	assert_str(str(hits[0].details["reason"])).is_equal("not_loaded")
	assert_str(String((recs["adventure_island"] as ModuleRecord).report_status())).is_equal("loaded")
	assert_str(String((recs["space_adventure"] as ModuleRecord).report_status())).is_equal("loaded")
	# 부팅: 같은 구성에서 숲섬은 열린다(간주) — 제품 UnlockEvaluator
	var built: Dictionary = Table.build_sources(_case("robo_factory"))
	var sources: Array[ModuleSourcePort] = []
	for s: InMemoryModuleSource in built["sources"]:
		sources.append(s)
	var worlds := WorldRegistry.new()
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	var st: UnlockStatus = UnlockEvaluator.world_status(&"mystery_forest", UnlockEvaluator.make_context(ProgressView.new(), worlds))
	assert_bool(st.unlocked).is_true()
	assert_int(st.assumed.size()).is_equal(1)


## ④ 대상 모듈은 있는데 대상이 없음(not_defined) · 조건 수가 닿지 않음(out_of_range) — 부팅 = 경고(loaded), 세트 = 오류(격리).
## 가짜 W1은 스테이지 2·미션 m01이므로 진짜 사슬 꼴(W2 = W1 s10)이 바로 not_defined로 잡힌다. 경계값(별 6 = 2 × 3 · 스테이지 2 · 별 3)은 통과
func test_present_module_with_unreachable_target() -> void:
	var w1: String = "adventure_island"
	var bad: Array = [
		["not_defined", {"type": "stage_completed", "stage_id": w1 + ".s10"}, "stage_id"],
		["not_defined", {"type": "mission_completed", "mission_id": w1 + ".m09"}, "mission_id"],
		["out_of_range", {"type": "stages_completed_in_world", "world_id": w1, "count": 3}, "world_id"],
		["out_of_range", {"type": "world_stars_at_least", "world_id": w1, "stars": 7}, "world_id"],
		["out_of_range", {"type": "stage_stars_at_least", "stage_id": w1 + ".s01", "stars": 4}, "stage_id"],
	]
	for b: Array in bad:
		var spec: Dictionary = {"mode": "all", "requires": [b[1]]}
		var case: Dictionary = _case("", {"robo_factory": [{"op": "replace", "file": "world.json", "path": "/unlock", "value": spec}]})
		for set_mode: bool in [false, true]:
			var rec: ModuleRecord = _discover(case, set_mode)["robo_factory"]
			var hits: Array[ModuleIssue] = _target_issues(rec)
			var tag: String = "%s set=%s %s" % [b[1], set_mode, _lines(rec)]
			assert_int(hits.size()).override_failure_message(tag).is_equal(1)
			assert_str(str(hits[0].details.get("reason", ""))).override_failure_message(tag).is_equal(b[0])
			assert_str(hits[0].json_path).is_equal("$.unlock.requires[0].%s" % b[2])
			assert_bool(hits[0].is_error()).override_failure_message(tag).is_equal(set_mode)
			assert_str(String(rec.report_status())).override_failure_message(tag).is_equal("quarantined" if set_mode else "loaded")
			assert_str(hits[0].message).contains("can never be met")
	var edge: Array = [
		{"type": "stages_completed_in_world", "world_id": w1, "count": 2},
		{"type": "world_stars_at_least", "world_id": w1, "stars": 6},
		{"type": "stage_stars_at_least", "stage_id": w1 + ".s01", "stars": 3},
		{"type": "mission_completed", "mission_id": w1 + ".m01"},
		{"type": "world_completed", "world_id": w1},
	]
	for c: Dictionary in edge:
		var case2: Dictionary = _case("", {"robo_factory": [{"op": "replace", "file": "world.json", "path": "/unlock",
				"value": {"mode": "all", "requires": [c]}}]})
		var rec2: ModuleRecord = _discover(case2, true)["robo_factory"]
		assert_array(Array(_lines(rec2))).override_failure_message(str(c)).is_empty()


## ⑤ 허브 상태 소품 hidden_when(P5)도 세트 검사 대상 — 다 있으면 0, 대상 섬을 빼면 경고(부팅)·오류(세트), 오타 = not_defined
func test_hidden_when_targets_are_checked_in_the_set() -> void:
	var prop: Array = [{"op": "add", "file": "world.json", "path": "/hub/state_props", "value": [{"node": "MissionBoard",
			"hidden_when": {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "mystery_forest.s02"}]}}]}]
	var at: String = "$.hub.state_props[0].hidden_when.requires[0].stage_id"
	var all_present: Dictionary = _discover(_case("", {"space_adventure": prop}), true)
	assert_array(Array(_lines(all_present["space_adventure"]))).is_empty()
	var boot: ModuleRecord = _discover(_case("mystery_forest", {"space_adventure": prop}), false)["space_adventure"]
	assert_bool(Kit.has_issue(boot.issues, CODE, "world.json", at)).override_failure_message(str(_lines(boot))).is_true()
	assert_str(String(boot.report_status())).is_equal("loaded")
	var strict: ModuleRecord = _discover(_case("mystery_forest", {"space_adventure": prop}), true)["space_adventure"]
	assert_bool(Kit.has_issue(strict.issues, CODE, "world.json", at)).is_true()
	assert_str(String(strict.report_status())).is_equal("quarantined")
	var typo: Array = [{"op": "add", "file": "world.json", "path": "/hub/state_props", "value": [{"node": "MissionBoard",
			"hidden_when": {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "mystery_forest.s99"}]}}]}]
	var rec: ModuleRecord = _discover(_case("", {"space_adventure": typo}), false)["space_adventure"]
	var hits: Array[ModuleIssue] = _target_issues(rec)
	assert_int(hits.size()).is_equal(1)
	assert_str(str(hits[0].details.get("reason", ""))).is_equal("not_defined")
	assert_str(hits[0].json_path).is_equal(at)
