extends GdUnitTestSuite
## 격리·보고(MODULE_SYSTEM §12.3 L군 MT-151~154·157~158 · §4.1·§4.2 — REQ-MOD-046·905). P4-M.
## 기준 = `manifest_cases/sky_garden_min`(P4-T 견본) 메모리 사본. MT-152(저장 왕복·resting 카드 — 제품 WorldManager P4 카드·SaveData·ProgressView)·
## MT-153(간주 규칙 — 제품 UnlockEvaluator + 검증기 REF_UNLOCK_TARGET_MISSING)은 P4-A 병합 뒤 제품 코드로. 코드 표 일치(ID 없음)도 여기.
## Mock: InMemoryModuleSource·FakeTranslation(번역 등록 확인)·카운터 로거(MT-158). 실물: ModuleService·ModuleValidator·LocalizationManager·
##   WorldRegistry·Core 데이터.

const Kit := preload("res://tests/module/module_test_kit.gd")
const Runner := preload("res://tests/module/module_case_runner.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const BASE_ID: String = "sky_garden_min"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


func _base() -> InMemoryModuleSource:
	return Table.build_sources({})["modules"][0]["source"]


## 스테이지 하나만 깨져도 모듈 전체 격리 — 그 모듈의 스테이지·문장이 하나도 등록되지 않는다(I-2·I-4)
## @test-id MT-151
func test_one_broken_stage_quarantines_the_whole_module() -> void:
	var src: InMemoryModuleSource = _base()
	var r: Result = ModuleFixturePatcher.apply(src, BASE_ID, [{"op": "replace", "file": "stages/s02.json",
			"path": "/board/tiles/1", "value": "..X.."}])
	assert_bool(r.ok).is_true()
	var tr := FakeTranslation.new()
	var loc := LocalizationManager.new(tr, null, null, null, null)
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, loc, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	var rec: ModuleRecord = svc.get_record(&"sky_garden_min")
	assert_str(String(rec.report_status())).is_equal("quarantined")
	assert_bool(Kit.has_issue(rec.issues, "STAGE_UNKNOWN_LEGEND_CHAR", "stages/s02.json")).is_true()
	assert_int(worlds.world_count()).is_equal(0)
	assert_object(worlds.get_stage(&"sky_garden_min.s01")).is_null()      # 멀쩡한 s01도 올리지 않는다
	assert_int(tr.count_calls(&"add_catalog")).is_equal(0)                 # 번역 격리
	assert_bool(tr.has_key("sky_garden_min.world.name", "en")).is_false()


## 보고서 = boko.module_report v1 · 줄 번호 1부터 · 문제 정렬 P-6 · 같은 입력 두 번 → 같은 바이트(시각 제외)
## @test-id MT-154
func test_report_is_versioned_sorted_and_deterministic() -> void:
	var texts := PackedStringArray()
	for k: int in range(2):
		var src: InMemoryModuleSource = _base()
		var path: String = src.path_of(BASE_ID, "stages/s01.json")
		src.files[path] = String(src.files[path]).replace("\"kind\": \"normal\",", "\"kind\": \"normal\", \"kind\": \"tutorial\",")
		ModuleFixturePatcher.apply(src, BASE_ID, [{"op": "replace", "file": "stages/s02.json", "path": "/palette/max_blocks",
				"value": 1}])
		var sources: Array[ModuleSourcePort] = [src]
		var so := ModuleServiceOptions.new()
		so.validation = Kit.opts(true)   # FULL — 끝까지 모아 여러 파일의 문제(어휘 검사 포함)가 정렬되는지 본다
		var svc := ModuleService.new(sources, Kit.validator(null, false), WorldRegistry.new(), null, null, null, null, so)
		var rep: ModuleLoadReport = svc.discover_all()
		var d: Dictionary = rep.to_dict()
		assert_str(String(d["format"])).is_equal("boko.module_report")
		assert_int(int(d["schema_version"])).is_equal(1)
		var issues: Array = ((d["modules"] as Array)[0] as Dictionary)["issues"]
		assert_int(issues.size()).is_greater(1)
		var dup: Dictionary = {}
		for i: Variant in issues:
			if String((i as Dictionary)["code"]) == "JSON_DUPLICATE_KEY":
				dup = i
		assert_bool(not dup.is_empty() and int(dup["line"]) >= 1).override_failure_message(str(issues)).is_true()
		var keys := PackedStringArray()
		for i2: Variant in issues:
			var e: Dictionary = i2
			keys.append("%s|%08d|%s|%s" % [e["file"], int(e["line"]) if e["line"] != null else 0, e["json_path"], e["code"]])
		var sorted_keys: PackedStringArray = keys.duplicate()
		sorted_keys.sort()
		assert_array(Array(keys)).is_equal(Array(sorted_keys))
		d.erase("generated_at")
		texts.append(JSON.stringify(d, "", false))
	assert_str(texts[1]).is_equal(texts[0])


## 미설치 모듈(ghost_world)의 진행·초안·꾸미기·업적 → 부팅(그 모듈 없음) → 저장 왕복 뒤 바이트 보존(SV-1) · 월드맵 resting 카드(SV-2) ·
## 별 총계에 주인 없는 기록 포함(SV-3). 저장 왕복 = 제품 SaveData.from_dict/to_dict(SaveManager가 쓰는 길), 진행 보기 = StubSave(진행 사전 → ProgressView).
## @test-id MT-152
func test_orphan_progress_is_kept_and_shown_resting() -> void:
	var s := SaveData.new()
	s.worlds["ghost_world"] = {"unlocked": true, "completed": false}
	s.stages["ghost_world.s01"] = {"completed": true, "best_stars": 3}
	s.stages["ghost_world.s02"] = {"completed": true, "best_stars": 2}
	s.stages["sky_garden_min.s01"] = {"completed": true, "best_stars": 1}
	s.drafts["ghost_world.s03"] = {"saved_at": 5, "program": {"format": "boko.program", "schema_version": 1, "next_node_seq": 1,
			"variables": [], "functions": [], "main": []}}
	s.cosmetics_owned.append("ghost_world.cos_cap")
	s.achievements["ghost_world.ach_done"] = {"unlocked_at": 7}
	# 저장 파일 꼴 = 한 번 읽어 정규화한 문서(빠진 칸을 기본값으로 채운다) — 그 바이트가 부팅·왕복 뒤에도 같아야 한다
	var before: String = JSON.stringify((SaveData.from_dict(s.to_dict()).value as SaveData).to_dict(), "", true)
	var src: InMemoryModuleSource = _base()
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	assert_bool(worlds.has_world(&"ghost_world")).is_false()
	var back: Result = SaveData.from_dict(JSON.parse_string(before))
	assert_bool(back.ok).is_true()
	assert_str(JSON.stringify((back.value as SaveData).to_dict(), "", true)).is_equal(before)   # SV-1 지우지 않음
	var save := Support.StubSave.new()
	save.data = {"progress": {"worlds": s.worlds, "stages": s.stages}}
	var wm := WorldManager.new(worlds, svc, save, null, Support.tracked_logger())
	var cards: Array[WorldCard] = wm.list_world_cards()
	var states := PackedStringArray()
	for c: WorldCard in cards:
		states.append("%s=%s" % [c.world_id, c.state])
	assert_array(Array(states)).is_equal(["sky_garden_min=open", "ghost_world=resting"])
	var ghost: WorldCard = cards[1]
	assert_int(ghost.stars_earned).is_equal(5)
	assert_int(ghost.stars_total).is_equal(6)
	assert_int(ProgressView.new(back.value).total_stars()).is_equal(6)                   # SV-3 — 주인 없는 기록 포함


## W2(robo_test)가 world_completed adventure_island인데 W1 없음 → 열림 · assumed에 조건 · REF_UNLOCK_TARGET_MISSING 경고 /
## 저장에 W1 기록이 있으면 간주하지 않고 기록으로 판정(완료 아님 → 잠김)
## @test-id MT-153
func test_unlock_target_missing_is_assumed_unless_recorded() -> void:
	var src: InMemoryModuleSource = _base()
	var r: Result = ModuleFixturePatcher.apply(src, BASE_ID, [{"op": "replace", "file": "world.json", "path": "/unlock",
			"value": {"mode": "all", "requires": [{"type": "world_completed", "world_id": "adventure_island"}]}}])
	assert_bool(r.ok).is_true()
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	var rec: ModuleRecord = svc.get_record(&"sky_garden_min")
	assert_str(String(rec.report_status())).is_equal("loaded")
	var warn: bool = false
	for i: ModuleIssue in rec.issues:
		if i.code == &"REF_UNLOCK_TARGET_MISSING" and not i.is_error() and i.json_path == "$.unlock.requires[0].world_id":
			warn = true
	assert_bool(warn).override_failure_message(str(Kit.listing(rec))).is_true()
	var fresh: UnlockStatus = UnlockEvaluator.world_status(&"sky_garden_min", UnlockEvaluator.make_context(ProgressView.new(), worlds))
	assert_bool(fresh.unlocked).is_true()
	assert_int(fresh.assumed.size()).is_equal(1)
	var s := SaveData.new()
	s.worlds["adventure_island"] = {"unlocked": true, "completed": false}
	var recorded: UnlockStatus = UnlockEvaluator.world_status(&"sky_garden_min",
			UnlockEvaluator.make_context(ProgressView.new(s), worlds))
	assert_bool(recorded.unlocked).is_false()
	assert_int(recorded.assumed.size()).is_equal(0)
	# CLI --all 세트 검사(builtin)에서는 같은 조건이 오류(출시 세트 안 오타 방지)
	var so := ModuleServiceOptions.new()
	so.validation = Kit.opts(false)
	so.validation.set_mode = true
	var src2: InMemoryModuleSource = _base()
	ModuleFixturePatcher.apply(src2, BASE_ID, [{"op": "replace", "file": "world.json", "path": "/unlock",
			"value": {"mode": "all", "requires": [{"type": "world_completed", "world_id": "adventure_island"}]}}])
	var sources2: Array[ModuleSourcePort] = [src2]
	var svc2 := ModuleService.new(sources2, Kit.validator(null, false), WorldRegistry.new(), null, null, null, null, so)
	svc2.discover_all()
	var rec2: ModuleRecord = svc2.get_record(&"sky_garden_min")
	assert_str(String(rec2.report_status())).is_equal("quarantined")
	assert_bool(Kit.has_issue(rec2.issues, "REF_UNLOCK_TARGET_MISSING", "world.json", "$.unlock.requires[0].world_id")).is_true()
	# (P6-PR — MODULE_SYSTEM v0.7.18 §12.3 MT-153 덧붙임, 새 ID 아님) hub.collectibles[0].visible_when이 없는 모듈의 스테이지를 가리킴 =
	# 같은 REF_UNLOCK_TARGET_MISSING 경고 · 충족 간주 → 보임(ProgressionService.hub_collectibles와 같은 판정 — UnlockEvaluator.evaluate_dict)
	var src3: InMemoryModuleSource = _base()
	assert_bool(ModuleFixturePatcher.apply(src3, BASE_ID, [{"op": "add", "file": "world.json", "path": "/hub/collectibles", "value": [
		{"collectible_id": "sky_garden_min.bell_01", "marker": "Bells/B1", "coins": 5,
				"visible_when": {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "robo_factory.s05"}]}}]}]).ok).is_true()
	var worlds3 := WorldRegistry.new()
	var sources3: Array[ModuleSourcePort] = [src3]
	var svc3 := ModuleService.new(sources3, Kit.validator(null, false), worlds3, null, null, null, null, ModuleServiceOptions.new())
	svc3.discover_all()
	var rec3: ModuleRecord = svc3.get_record(&"sky_garden_min")
	assert_str(String(rec3.report_status())).override_failure_message(str(Kit.listing(rec3))).is_equal("loaded")
	var bell_warn: bool = false
	for i3: ModuleIssue in rec3.issues:
		if i3.code == &"REF_UNLOCK_TARGET_MISSING" and not i3.is_error() and i3.json_path.begins_with("$.hub.collectibles[0].visible_when"):
			bell_warn = true
	assert_bool(bell_warn).override_failure_message(str(Kit.listing(rec3))).is_true()
	var bell: HubCollectible = worlds3.get_world(&"sky_garden_min").world.find_collectible(&"sky_garden_min.bell_01")
	assert_object(bell).is_not_null()
	var seen: UnlockStatus = UnlockEvaluator.evaluate_dict(bell.visible_when, UnlockEvaluator.make_context(ProgressView.new(), worlds3))
	assert_bool(seen.unlocked).is_true()
	assert_int(seen.assumed.size()).is_equal(1)
	# 이 모듈 안 대상이 없음 = REF_UNKNOWN_ID 오류(§3.4.11 표 — StateProp visible_when과 같은 검사)
	var src4: InMemoryModuleSource = _base()
	ModuleFixturePatcher.apply(src4, BASE_ID, [{"op": "add", "file": "world.json", "path": "/hub/collectibles", "value": [
		{"collectible_id": "sky_garden_min.bell_01", "marker": "Bells/B1", "coins": 5,
				"visible_when": {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "sky_garden_min.s99"}]}}]}])
	var rec4: ModuleRecord = Kit.validator(null, false).validate_module(src4.path_of(BASE_ID, ""), src4, Kit.opts(false))
	assert_bool(Kit.has_issue(rec4.issues, "REF_UNKNOWN_ID", "world.json", "$.hub.collectibles[0].visible_when.requires[0].stage_id")) \
			.override_failure_message(str(Kit.listing(rec4))).is_true()


## 스테이지 잠금 순환 → WORLD_UNREACHABLE_CONTENT(F)
## @test-id MT-157
func test_stage_unlock_cycle_is_unreachable() -> void:
	var res: Dictionary = Runner.run_case({"case_id": "MT-157", "options": {"solve": false}, "patch": [
		{"op": "replace", "file": "stages/s01.json", "path": "/unlock", "value": {"mode": "all",
				"requires": [{"type": "stage_completed", "stage_id": "sky_garden_min.s02"}]}},
		{"op": "add", "file": "stages/s02.json", "path": "/unlock", "value": {"mode": "all",
				"requires": [{"type": "stage_completed", "stage_id": "sky_garden_min.s01"}]}}],
		"expect": {"status": "quarantined", "issues": [
			{"code": "WORLD_UNREACHABLE_CONTENT", "file": "stages/s01.json", "json_path": "$.unlock"},
			{"code": "WORLD_UNREACHABLE_CONTENT", "file": "stages/s02.json", "json_path": "$.unlock"},
			{"code": "WORLD_UNREACHABLE_CONTENT", "file": "world.json", "json_path": "$.missions[0]"}]}})
	assert_array(Array(res["problems"])).override_failure_message(str(res["actual"])).is_empty()
	# 대조: 순환이 없으면(기본 — 앞 스테이지 완료) 도달 가능
	var ok: Dictionary = Runner.run_case({"case_id": "MT-157", "options": {"solve": false}, "expect": {"status": "loaded"}})
	assert_bool(String(ok["actual"]).contains("WORLD_UNREACHABLE_CONTENT")).is_false()


## 검증 중 검증기 자신의 런타임 오류(엔진 오류 수 증가 — 시험 훅: 카운터 로거) → CORE_VALIDATOR_FAULT로 그 모듈만 격리, 다음 모듈 정상(I-8)
## @test-id MT-158
func test_validator_fault_isolates_only_that_module() -> void:
	var src: InMemoryModuleSource = _base()
	ModuleFixturePatcher.load_base(Table.BASE_DIR, "sky_other", src)
	Table._rename(src, "sky_other", "sky_other")
	var sink := Support.new_sink()
	var log_: BokoLog = Support.logger(sink)
	var state: Dictionary = {"n": 0, "faulty": ""}
	log_.set_engine_error_counter(func() -> int:
		return int(state["n"]))
	var probe_dir: String = src.path_of("sky_garden_min", "")
	var counting := _FaultingSource.new(src, probe_dir, state)
	var sources: Array[ModuleSourcePort] = [counting]
	var svc := ModuleService.new(sources, Kit.validator(null, false, log_), WorldRegistry.new(), null, null, log_, null,
			ModuleServiceOptions.new())
	svc.discover_all()
	var bad: ModuleRecord = svc.get_record(&"sky_garden_min")
	var good: ModuleRecord = svc.get_record(&"sky_other")
	assert_bool(Kit.has_issue(bad.issues, "CORE_VALIDATOR_FAULT")).is_true()
	assert_str(String(bad.report_status())).is_equal("quarantined")
	assert_str(String(good.report_status())).is_equal("loaded")
	assert_bool(Kit.has_issue(good.issues, "CORE_VALIDATOR_FAULT")).is_false()
	assert_int(sink.consume(BokoLog.Level.ERROR, &"module", &"CORE_VALIDATOR_FAULT")).is_equal(1)


## 코드 표(ModuleCodes — MODULE_SYSTEM §3.4 사본) = 문서 표 157개(이름·심각도·가장 이른 단계) + 런타임 5, 그리고 표의 모든 코드는
## 검증기 구현 파일 어딘가에서 낼 수 있다(공통 F_* 코드는 SchemaReader가 문서 종류 접두로 만든다) — CLI `checks`가 거짓이 되지 않게. 계획 ID 없음.
func test_code_table_matches_the_document_and_the_implementation() -> void:
	var doc: Dictionary = _doc_codes()
	assert_int(ModuleCodes.VALIDATION.size()).is_equal(ModuleCodes.CODE_COUNT)
	assert_int(doc.size()).is_equal(ModuleCodes.CODE_COUNT)
	for row: Array in ModuleCodes.VALIDATION:
		assert_bool(doc.has(String(row[0]))).override_failure_message("%s not in MODULE_SYSTEM §3.4" % row[0]).is_true()
	assert_int(ModuleCodes.RUNTIME.size()).is_equal(5)
	assert_int(ModuleCodes.count_checks(true, true, true, true, true)).is_equal(157)
	assert_int(ModuleCodes.list_lines().size()).is_equal(162)
	var src: String = ""
	for p: String in ["res://core/application/module/module_validator.gd", "res://core/application/module/stage_solution_checker.gd",
			"res://core/application/module/module_service.gd", "res://core/domain/module/schema/stage_rules.gd",
			"res://core/domain/module/schema/schema_reader.gd", "res://core/domain/module/schema/strict_json_scanner.gd",
			"res://core/domain/module/schema/script_source_scanner.gd", "res://core/domain/module/schema/scene_text_scanner.gd",
			"res://core/domain/module/module_manifest.gd", "res://core/domain/module/world_definition.gd",
			"res://core/domain/module/dependency_resolver.gd", "res://core/domain/module/mission_definition.gd",
			"res://core/domain/module/npc_definition.gd", "res://core/domain/module/learning_objective.gd",
			"res://core/domain/module/module_script_decl.gd", "res://core/domain/stage/stage_definition.gd",
			"res://core/application/localization/json_catalog_loader.gd", "res://core/infrastructure/module/godot_module_probe.gd",
			"res://core/infrastructure/module/res_module_source.gd"]:
		src += FileAccess.get_file_as_string(p)
	var missing := PackedStringArray()
	for row2: Array in ModuleCodes.VALIDATION:
		var code: String = row2[0]
		if src.contains("\"%s\"" % code):
			continue
		var fam: String = code.get_slice("_", 0)
		var suffix: String = code.substr(fam.length())
		if ["MANIFEST", "WORLD", "STAGE", "LOC"].has(fam) and src.contains("\"F%s\"" % suffix):
			continue
		if ["MANIFEST", "WORLD", "STAGE", "LOC"].has(fam) and (src.contains("code(\"%s\")" % suffix.trim_prefix("_"))
				or src.contains("\"%s\"" % suffix)):
			continue
		missing.append(code)
	# 씬 실행 데이터 6종·S-4 코드는 P4-K의 스캐너·probe 파일이 낸다(위 파일 목록에 들어 있다 — 66d8526 병합 뒤 대기 없음)
	var rest: PackedStringArray = missing
	assert_array(Array(rest)).override_failure_message("codes the implementation cannot emit: %s" % str(rest)).is_empty()


## MODULE_SYSTEM §3.4.1~§3.4.10 표의 코드(F_*는 문서 종류 4개로 펼침) → {code: true}
func _doc_codes() -> Dictionary:
	var lines: PackedStringArray = FileAccess.get_file_as_string("res://docs/module-system/MODULE_SYSTEM.md").split("\n")
	var out: Dictionary = {}
	var in_table: bool = false
	var skip: bool = false
	for l: String in lines:
		if l.begins_with("### 3.4 "):
			in_table = true
		elif l.begins_with("### 3.5 "):
			break
		if l.begins_with("#### "):
			skip = l.contains("3.4.11") or l.contains("3.4.12")
		if not in_table or skip or not l.begins_with("| `"):
			continue
		var cell: String = l.get_slice("|", 1)
		var at: int = cell.find("`")
		while at >= 0:
			var end: int = cell.find("`", at + 1)
			if end < 0:
				break
			var code: String = cell.substr(at + 1, end - at - 1)
			if code.begins_with("F_"):
				for fam: String in ["MANIFEST", "WORLD", "STAGE", "LOC"]:
					out[fam + code.substr(1)] = true
			else:
				out[code] = true
			at = cell.find("`", end + 1)
	return out


## 그 모듈 디렉터리의 파일을 읽는 동안 "엔진 오류"가 늘어난 것처럼 카운터를 올리는 출처(시험 훅 — I-8 재현)
class _FaultingSource:
	extends InMemoryModuleSource
	var _inner: InMemoryModuleSource
	var _dir: String
	var _state: Dictionary

	func _init(inner: InMemoryModuleSource, faulty_dir: String, state: Dictionary) -> void:
		super._init(inner.get_source_id(), inner.get_trust_level(), inner.get_root())
		_inner = inner
		_dir = faulty_dir
		_state = state
		files = inner.files
		resources = inner.resources

	func read_text(path: String, max_bytes: int) -> TextReadResult:
		if path.begins_with(_dir):
			_state["n"] = int(_state["n"]) + 1
		return super.read_text(path, max_bytes)
