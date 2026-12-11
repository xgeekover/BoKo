extends GdUnitTestSuite
## 정상 모듈 로딩(MODULE_SYSTEM §12.3 A군 — 원문 §14 「정상 모듈 로딩」, REQ-TEST-013·010). P4-M.
## MT-001·004 = 기준 `manifest_cases/sky_garden_min`(P4-T 견본 — 정본 §12.2 `base/sky_garden_min`과 같은 뜻, Q-T1) 메모리 사본.
## MT-002·007 = **원형(P5-I — VR-4, PHASE5_PLAN 부록 B)**: 실제 `res://modules`(출시 4개 — 열거, 고정 목록 없음). MT-002 = 실제 4개 + `rehearsal/`
##   (G-3 리허설 실행이면 그 루트를 뺀다 — E-3) · CLI `--all --profile full`과 같은 조립(제품 GodotModuleProbe F1·F2 · StageSolutionChecker F3 · 세트
##   검사 · FileAssetStats F4). MT-007 = 실제 4개 중 하나씩 뺀 4구성(RecordingResModuleSource — 같은 실제 출처에서 그 폴더만 감춤), 허용 차이 =
##   뺀 모듈을 가리키는 REF_UNLOCK_TARGET_MISSING 경고뿐(MODULE_SYSTEM §8.3 · §12.3 — E-1). P4 변형 입력(기준 견본 + valid alpha·beta + engine_lab)은
##   허용 차이 없는 **엄격 판정**을 계속 보는 계획 ID 없는 보조로 남긴다(해금 사슬이 없는 모듈들 — 원형은 사슬 때문에 허용 차이가 있다).
##   MT-003 = `valid/`(alpha·beta·gamma). MT-009 = `p3_engine/engine_lab`(메커닉 18종을 모두 쓰는 견본 — 정본 §12.2의 `mechanic_zoo/zoo`와 같은 뜻, 메모 N-M12).
## Mock: InMemoryModuleSource(MT-001·003·004·보조). 실물: ModuleService·ModuleValidator·WorldRegistry·Core 데이터·ResModuleSource·
##   GodotModuleProbe(MT-002)·StageSolutionChecker(F3 — HeadlessRunner·StarRater) · 기록 출처 RecordingResModuleSource(제품 읽기 그대로 + 호출 기록).

const Kit := preload("res://tests/module/module_test_kit.gd")
const Runner := preload("res://tests/module/module_case_runner.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const BASE_ID: String = "sky_garden_min"


func _boot(sources: Array[ModuleSourcePort], worlds: WorldRegistry, opts: ModuleServiceOptions = null) -> ModuleService:
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null,
			opts if opts != null else ModuleServiceOptions.new())
	svc.discover_all()
	return svc


func _base_source() -> InMemoryModuleSource:
	return Table.build_sources({})["modules"][0]["source"]


## @test-id MT-001
func test_base_module_loads_boot_and_full() -> void:
	var src: InMemoryModuleSource = _base_source()
	var boot: ModuleRecord = Kit.validator(null, false).validate_module(src.path_of(BASE_ID, ""), src, Kit.opts(false))
	assert_array(Array(Kit.listing(boot))).is_empty()
	# FULL(F1 = FakeModuleProbe 허브 노드 · F3 = 제품 검사기·StarRater) — 문제·경고 0
	var full: Dictionary = Runner.run_case({"case_id": "MT-001", "expect": {"status": "loaded", "issues": [], "errors": 0,
			"warnings": 0}})
	assert_array(Array(full["problems"])).override_failure_message(str(full["actual"])).is_empty()
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	var svc: ModuleService = _boot(sources, worlds)
	assert_str(String(svc.get_record(&"sky_garden_min").report_status())).is_equal("loaded")
	assert_int(worlds.world_count()).is_equal(1)
	var ids := PackedStringArray()
	for st: StageDefinition in worlds.list_stages(&"sky_garden_min"):
		ids.append(String(st.stage_id))
	assert_array(Array(ids)).is_equal(["sky_garden_min.s01", "sky_garden_min.s02"])


## (P5-I 원형) 실제 `res://modules`(출시 4개 — 열거) + `tests/fixtures/modules/rehearsal`(sky_garden — `res://modules`에 이미 같은 id가 있으면
## 그 루트를 뺀다: G-3 리허설 실행 = 5개가 res://modules에, E-3) → CLI `--all --profile full`과 같은 조립(tools/module_validator/validate_modules.gd —
## 제품 GodotModuleProbe(씬·훅 로드 검사) · 기준 해답 검사기 · set_mode 세트 검사 · FileAssetStats · 디버그 빌드 B*) → 열거한 모듈 **모두 loaded**,
## 오류 0, 모든 스테이지의 기준 해답 통과(solved = stage_list), 출시 4개(content_rules.json release_worlds)가 모두 그 안에. 꾸미기·업적 정의 질의(§5.3)
## @test-id MT-002
func test_shipped_and_fixture_modules_all_load_full() -> void:
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	var keys: AssetKeyTable = Kit.asset_keys()
	var rules: ModuleScriptRules = Kit.script_rules()
	var probe := GodotModuleProbe.new(rules, null)
	probe.set_public_scene_dependencies(keys.module_scene_dependency_paths())
	var validator := ModuleValidator.new(b, m, keys, Kit.catalogs(), rules, probe, Kit.checker(b, m), null)
	var roots: Array[String] = TestModuleRoots.filter([TestModuleRoots.REAL_ROOT, TestModuleRoots.REHEARSAL_ROOT])
	var sources: Array[ModuleSourcePort] = []
	for r: String in roots:
		var src := ResModuleSource.new(r, &"builtin" if r == TestModuleRoots.REAL_ROOT else &"rehearsal", &"builtin")
		src.set_script_rules(rules)
		src.set_public_scene_dependencies(keys.module_scene_dependency_paths())
		sources.append(src)
	var opts := ModuleServiceOptions.new()
	opts.validation = Kit.opts(true)
	opts.validation.set_mode = true
	opts.validation.is_debug_build = true
	opts.validation.asset_stats = FileAssetStats.new()
	var worlds := WorldRegistry.new()
	var svc := ModuleService.new(sources, validator, worlds, null, null, null, null, opts)
	svc.discover_all()
	var want: PackedStringArray = TestModuleRoots.ids_of([TestModuleRoots.REAL_ROOT, TestModuleRoots.REHEARSAL_ROOT])
	var loaded := PackedStringArray()
	var bad := PackedStringArray()
	var unsolved := PackedStringArray()
	var warnings := PackedStringArray()
	var stages: int = 0
	var solved: int = 0
	for rec: ModuleRecord in svc.list_records():
		if rec.has_errors() or String(rec.report_status()) != "loaded":
			bad.append("%s %s %s" % [rec.module_id, rec.report_status(), str(Kit.listing(rec))])
		else:
			loaded.append(String(rec.module_id))
		for i: ModuleIssue in rec.issues:
			if not i.is_error():
				warnings.append("%s %s %s" % [rec.module_id, i.code, i.json_path])
		var listed: int = rec.manifest.stage_list.size() if rec.manifest != null else 0
		stages += listed
		solved += rec.solved_stages.size()
		if rec.solved_stages.size() != listed:
			unsolved.append("%s solved %d / %d" % [rec.module_id, rec.solved_stages.size(), listed])
	loaded.sort()
	probe.dispose()
	print("MT_002 roots=%s modules=%d loaded=%d stages=%d solved=%d warnings=%s" % [str(roots), svc.list_records().size(), loaded.size(),
			stages, solved, str(warnings)])
	assert_array(Array(bad)).override_failure_message("\n".join(bad)).is_empty()
	assert_array(Array(loaded)).is_equal(Array(want))
	assert_array(Array(TestModuleRoots.release_worlds())).override_failure_message("content_rules.json release_worlds is empty").is_not_empty()
	for rid: String in TestModuleRoots.release_worlds():
		assert_bool(loaded.has(rid)).override_failure_message("release world %s not loaded: %s" % [rid, str(loaded)]).is_true()
	assert_int(worlds.world_count()).is_equal(loaded.size())
	assert_array(Array(unsolved)).override_failure_message("\n".join(unsolved)).is_empty()
	assert_int(solved).is_equal(stages)
	assert_int(stages).is_greater(0)
	# WorldRegistry P4 질의(MODULE_SYSTEM §5.3): 등록 월드의 꾸미기·업적 정의가 모두 풀린다(값 객체 from_dict — P4-A)
	for w0: RegisteredWorld in worlds.list_worlds():
		for cid: StringName in w0.world.cosmetic_ids:
			assert_object(worlds.get_cosmetic(cid)).override_failure_message("cosmetic %s" % cid).is_not_null()
		for aid: StringName in w0.world.achievement_ids:
			assert_object(worlds.get_achievement(aid)).override_failure_message("achievement %s" % aid).is_not_null()


## valid/의 alpha(order 2)·beta(order 1) + gamma(= beta 사본, order 1) — gamma는 메모리에서 만든다(valid/에 디렉터리를 더하면 그 루트를
## 세는 기존 시험이 바뀐다 — 메모 N-M12)
## @test-id MT-003
func test_world_order_by_map_order_then_module_id() -> void:
	var src := InMemoryModuleSource.new()
	ModuleFixturePatcher.load_base("res://tests/fixtures/modules/valid/alpha_world", "alpha_world", src)
	ModuleFixturePatcher.load_base("res://tests/fixtures/modules/valid/beta_world", "beta_world", src)
	ModuleFixturePatcher.load_base("res://tests/fixtures/modules/valid/beta_world", "gamma_world", src)
	var prefix: String = src.path_of("gamma_world", "")
	for p: Variant in src.files.keys():
		if String(p).begins_with(prefix):
			src.files[p] = String(src.files[p]).replace("beta_world", "gamma_world")
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	_boot(sources, worlds)
	var order := PackedStringArray()
	for w: RegisteredWorld in worlds.list_worlds():
		order.append(String(w.module_id))
	assert_array(Array(order)).is_equal(["beta_world", "gamma_world", "alpha_world"])


## @test-id MT-004
func test_registration_follows_directories_present() -> void:
	var src: InMemoryModuleSource = _base_source()
	ModuleFixturePatcher.load_base(Table.BASE_DIR, "sky_other", src)
	Table._rename(src, "sky_other", "sky_other")
	var w1 := WorldRegistry.new()
	var both: Array[ModuleSourcePort] = [src]
	_boot(both, w1)
	assert_int(w1.world_count()).is_equal(2)
	for p: Variant in src.files.keys():
		if String(p).begins_with(src.path_of("sky_other", "")):
			src.files.erase(p)
	for p2: Variant in src.resources.keys():
		if String(p2).begins_with(src.path_of("sky_other", "")):
			src.resources.erase(p2)
	var w2 := WorldRegistry.new()
	_boot(both, w2)
	assert_int(w2.world_count()).is_equal(1)
	assert_bool(w2.has_world(&"sky_garden_min")).is_true()
	assert_bool(w2.has_world(&"sky_other")).is_false()


## (P5-I 원형 — REQ-PROC-153) 실제 `res://modules`(출시 4개 — 열거)에서 하나씩 뺀 4구성(같은 실제 출처 RecordingResModuleSource에서 그 폴더만
## 감춤 — "그 모듈 폴더가 없는 설치") → 부팅 경로(BOOT — ModuleService.discover_all)의 보고 항목(load_order 제외)이 전체 구성과 같다.
## 허용 차이 = **뺀 모듈을 가리키는 REF_UNLOCK_TARGET_MISSING 경고**(reason not_loaded — 다음 월드 해금이 앞 월드 스테이지를 가리키는 사슬,
## MODULE_SYSTEM §8.3 · §12.3 E-1)뿐: 그 경고를 덜어 낸 나머지가 문자 그대로 같고 상태 loaded 그대로. 뺀 모듈 폴더 아래 호출 0(읽기·확인·나열).
## 허용이 공허하지 않게: 뺀 모듈을 가리키는 world.json 해금 조건이 있는 월드(데이터에서 셈)는 그 경고가 ≥ 1이어야 한다
## @test-id MT-007
func test_removing_one_module_leaves_the_others_identical() -> void:
	var dirs: PackedStringArray = RecordingResModuleSource.new().all_dir_names()
	assert_array(Array(TestModuleRoots.release_worlds())).override_failure_message("content_rules.json release_worlds is empty").is_not_empty()
	for rid: String in TestModuleRoots.release_worlds():
		assert_bool(dirs.has(rid)).override_failure_message("release world %s is not in res://modules %s" % [rid, str(dirs)]).is_true()
	var full: Dictionary = _real_reports_without("")["entries"]
	assert_int(full.size()).is_equal(dirs.size())
	for id0: Variant in full.keys():
		assert_str(String((full[id0] as Dictionary)["status"])).override_failure_message("%s in the full set" % id0).is_equal("loaded")
	var allowed_used: int = 0
	var lines := PackedStringArray()
	for drop: String in dirs:
		var r: Dictionary = _real_reports_without(drop)
		var part: Dictionary = r["entries"]
		var src: RecordingResModuleSource = r["source"]
		assert_bool(part.has(drop)).override_failure_message("%s still reported after it was removed" % drop).is_false()
		assert_int(part.size()).is_equal(dirs.size() - 1)
		assert_int(src.calls_under(drop)).override_failure_message("%s folder touched while removed" % drop).is_equal(0)
		var chained: PackedStringArray = _worlds_unlocked_from(drop, dirs)
		for id: Variant in part.keys():
			var e: Dictionary = (part[id] as Dictionary).duplicate(true)
			var kept: Array = []
			var extra: int = 0
			for iss: Variant in e["issues"] as Array:
				var d: Dictionary = iss
				var det: Dictionary = d.get("details", {}) as Dictionary
				if String(d["code"]) == "REF_UNLOCK_TARGET_MISSING" and String(d["severity"]) == "warning" \
						and String(det.get("module_id", "")) == drop and String(det.get("reason", "")) == "not_loaded":
					extra += 1
				else:
					kept.append(d)
			e["issues"] = kept
			assert_str(String(e["status"])).override_failure_message("%s status when %s was removed" % [id, drop]).is_equal("loaded")
			assert_str(JSON.stringify(e, "", true)).override_failure_message("%s changed when %s was removed" % [id, drop]) \
					.is_equal(JSON.stringify(full[id], "", true))
			if chained.has(String(id)):
				assert_int(extra).override_failure_message("%s unlocks from %s but got no REF_UNLOCK_TARGET_MISSING" % [id, drop]).is_greater(0)
			allowed_used += extra
			if extra > 0:
				lines.append("%s→%s:%d" % [drop, id, extra])
	print("MT_007 modules=%d configs=%d allowed_warnings=%d %s" % [dirs.size(), dirs.size(), allowed_used, ",".join(lines)])
	assert_int(allowed_used).override_failure_message("the unlock-chain allowance was never exercised").is_greater(0)


## 실제 res://modules에서 drop 폴더를 감춘 출처로 부팅(BOOT) — {entries: {module_id: 보고 항목(load_order 제외)}, source}
func _real_reports_without(drop: String) -> Dictionary:
	var hidden_dirs := PackedStringArray() if drop.is_empty() else PackedStringArray([drop])
	var src := RecordingResModuleSource.new(TestModuleRoots.REAL_ROOT, &"builtin", &"builtin", hidden_dirs)
	var sources: Array[ModuleSourcePort] = [src]
	var svc: ModuleService = _boot(sources, WorldRegistry.new())
	var out: Dictionary = {}
	for m: Dictionary in svc.get_report().modules:
		var e: Dictionary = m.duplicate(true)
		e.erase("load_order")
		out[String(e["module_id"])] = e
	return {"entries": out, "source": src}


## world.json 해금 조건(`unlock.requires`의 stage_id·world_id)이 drop 모듈을 가리키는 다른 모듈(데이터에서 셈 — 허용 경고가 꼭 나와야 하는 곳)
static func _worlds_unlocked_from(drop: String, dirs: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for d: String in dirs:
		if d == drop:
			continue
		var base: String = TestModuleRoots.REAL_ROOT.path_join(d)
		var man: Variant = JSON.parse_string(FileAccess.get_file_as_string(base.path_join("manifest.json")))
		var wf: String = String((man as Dictionary).get("world_file", "world.json")) if man is Dictionary else "world.json"
		var w: Variant = JSON.parse_string(FileAccess.get_file_as_string(base.path_join(wf)))
		if not (w is Dictionary):
			continue
		var unlock: Variant = (w as Dictionary).get("unlock", null)
		if not (unlock is Dictionary):
			continue
		for c: Variant in (unlock as Dictionary).get("requires", []):
			var cd: Dictionary = c
			var ref: String = String(cd.get("stage_id", cd.get("world_id", "")))
			if ref.get_slice(".", 0) == drop and not out.has(d):
				out.append(d)
	return out


# (계획 ID 없음 — P4 변형 입력 그대로 남긴 엄격 판정) 기준 견본 + valid 둘(alpha·beta) + engine_lab(서로 가리키는 해금 조건 없음)에서 하나씩 뺀 구성 →
# 남은 모듈 보고 항목이 **허용 차이 없이** 같다(원형 MT-007은 실제 월드의 해금 사슬 때문에 허용 차이가 있다 — 사슬 없는 모듈의 독립성은 여기서 본다)
func test_removing_one_fixture_module_leaves_the_others_identical() -> void:
	var dirs: PackedStringArray = PackedStringArray(["sky_garden_min", "alpha_world", "beta_world", "engine_lab"])
	var full: Dictionary = _reports_without("")
	for drop: String in dirs:
		var part: Dictionary = _reports_without(drop)
		for id: Variant in part.keys():
			assert_str(str(part[id])).override_failure_message("%s changed when %s was removed" % [id, drop]) \
					.is_equal(str(full[id]))
		assert_bool(part.has(drop)).is_false()


## 모듈마다 보고 항목(load_order 제외) — drop 디렉터리는 출처에서 뺀다(견본 — 보조 시험)
func _reports_without(drop: String) -> Dictionary:
	var src: InMemoryModuleSource = _base_source()
	for spec: Array in [["res://tests/fixtures/modules/valid/alpha_world", "alpha_world"],
			["res://tests/fixtures/modules/valid/beta_world", "beta_world"],
			["res://tests/fixtures/modules/p3_engine/engine_lab", "engine_lab"]]:
		ModuleFixturePatcher.load_base(String(spec[0]), String(spec[1]), src)
	if not drop.is_empty():
		for p: Variant in src.files.keys():
			if String(p).begins_with(src.path_of(drop, "")):
				src.files.erase(p)
		for p2: Variant in src.resources.keys():
			if String(p2).begins_with(src.path_of(drop, "")):
				src.resources.erase(p2)
	var sources: Array[ModuleSourcePort] = [src]
	var svc: ModuleService = _boot(sources, WorldRegistry.new())
	var out: Dictionary = {}
	for m: Dictionary in svc.get_report().modules:
		var e: Dictionary = m.duplicate(true)
		e.erase("load_order")
		out[String(e["module_id"])] = JSON.stringify(e, "", true)
	return out


## 메커닉 18종(BRIEF §5)을 모두 쓰는 견본이 FULL에서 loaded(구름 발판은 wait로 때를 맞추는 해답 포함)
## @test-id MT-009
func test_all_eighteen_mechanics_are_used_and_solved() -> void:
	var src := ResModuleSource.new("res://tests/fixtures/modules/p3_engine", &"p3", &"builtin")
	var used: Dictionary = {}
	var waits: bool = false
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	var rec: ModuleRecord = Kit.validator(null, false).validate_module(
			"res://tests/fixtures/modules/p3_engine/engine_lab", src, Kit.opts(true))
	assert_array(Array(Kit.listing(rec))).override_failure_message(str(Kit.listing(rec))).is_empty()
	for sid: StringName in rec.manifest.stage_list:
		var d: Dictionary = (rec.stages[sid] as StageDefinition).to_dict()
		var legend: Dictionary = m.get_default_legend()
		var lv: Variant = (d["board"] as Dictionary).get("legend", {})
		if typeof(lv) == TYPE_DICTIONARY:
			legend.merge(lv, true)
		for row: Variant in (d["board"] as Dictionary)["tiles"]:
			for ch: String in String(row):
				used[String(legend.get(ch, ""))] = true
		for e: Variant in d.get("entities", []):
			used[String((e as Dictionary)["type"])] = true
			if String((e as Dictionary)["type"]) == "timed_platform" \
					and JSON.stringify(d["reference_solutions"]).contains("\"wait\""):
				waits = true
	var all_ids := PackedStringArray()
	for md: MechanicDefinition in m.get_tiles() + m.get_entities():
		all_ids.append(String(md.mechanic_id))
	assert_int(all_ids.size()).is_equal(18)
	for id: String in all_ids:
		assert_bool(used.has(id)).override_failure_message("mechanic %s is not used by engine_lab" % id).is_true()
	assert_bool(waits).override_failure_message("no timed_platform stage solves with wait").is_true()
	var checker: StageSolutionChecker = Kit.checker(b, m)
	var errs := PackedStringArray()
	for sid2: StringName in rec.manifest.stage_list:
		for issue: ModuleIssue in checker.check(rec.stages[sid2]):
			if issue.is_error():
				errs.append("%s %s %s" % [sid2, issue.code, issue.message])
	assert_array(Array(errs)).override_failure_message(str(errs)).is_empty()
