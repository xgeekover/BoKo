extends GdUnitTestSuite
## 정상 모듈 로딩(MODULE_SYSTEM §12.3 A군 — 원문 §14 「정상 모듈 로딩」, REQ-TEST-013·010). P4-M.
## MT-001·004 = 기준 `manifest_cases/sky_garden_min`(P4-T 견본 — 정본 §12.2 `base/sky_garden_min`과 같은 뜻, Q-T1) 메모리 사본.
## MT-002·007 = **P4 변형 — 원형은 P5**(PHASE4_PLAN 부록 B-2: 실제 모듈 4개 대신 실제 `res://modules` + `tests/fixtures/modules/valid/*`
##   + `p3_engine/engine_lab` + 기준 견본을 더한 구성, 같은 공개 경로). MT-003 = `valid/`(alpha·beta·gamma). MT-009 = `p3_engine/engine_lab`
##   (메커닉 18종을 모두 쓰는 견본 — 정본 §12.2의 `mechanic_zoo/zoo`와 같은 뜻, 메모 N-M12).
## Mock: InMemoryModuleSource·FakeModuleProbe(F1 — GodotModuleProbe는 P4-K). 실물: ModuleService·ModuleValidator·WorldRegistry·Core 데이터·
##   StageSolutionChecker(F3 — 별은 StarRater, P4-A 병합 전에는 pending 줄).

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
	# FULL(F1 = FakeModuleProbe 허브 노드 · F3 = 제품 검사기) — 별 대조는 StarRater(P4-A) 병합 뒤 통과(표 pending)
	var full: Dictionary = Runner.run_case({"case_id": "MT-001", "expect": {"status": "loaded", "issues": [], "errors": 0,
			"warnings": 0}})
	var full_rec: ModuleRecord = full["record"]
	var others := PackedStringArray()
	for issue: ModuleIssue in full_rec.issues:
		if issue.code != &"STAGE_SOLUTION_STARS_MISMATCH":
			others.append("%s %s %s" % [issue.code, issue.file, issue.json_path])
	assert_array(Array(others)).override_failure_message(str(others)).is_empty()   # 별 대조 말고는 FULL 문제·경고 0
	if not Array(full["problems"]).is_empty():
		print("MT_TABLE loading case=MT-001[FULL stars] PENDING(StarRater P4-A) %s" % str(full["actual"]))
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [src]
	var svc: ModuleService = _boot(sources, worlds)
	assert_str(String(svc.get_record(&"sky_garden_min").report_status())).is_equal("loaded")
	assert_int(worlds.world_count()).is_equal(1)
	var ids := PackedStringArray()
	for st: StageDefinition in worlds.list_stages(&"sky_garden_min"):
		ids.append(String(st.stage_id))
	assert_array(Array(ids)).is_equal(["sky_garden_min.s01", "sky_garden_min.s02"])


## P4 변형 — 원형은 P5(실제 모듈 4개 + rehearsal). 같은 공개 경로(ModuleService FULL 세트 검사 + 모든 기준 해답)
## @test-id MT-002
func test_shipped_and_fixture_modules_all_load_full() -> void:
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	# F1(씬 로드·마커)은 제품 GodotModuleProbe(P4-K) 병합 뒤 여기에 넣는다 — 지금은 null(F1 묶음 꺼짐 — 대역 노드 목록을 꾸며 넣지 않는다)
	var validator := ModuleValidator.new(b, m, Kit.asset_keys(), Kit.catalogs(), Kit.script_rules(), null, null, null)
	var sources: Array[ModuleSourcePort] = [ResModuleSource.new("res://modules"),
			ResModuleSource.new("res://tests/fixtures/modules/valid", &"valid", &"builtin"),
			ResModuleSource.new("res://tests/fixtures/modules/p3_engine", &"p3", &"builtin")]
	var opts := ModuleServiceOptions.new()
	opts.validation = Kit.opts(true)
	opts.validation.set_mode = true
	var worlds := WorldRegistry.new()
	var svc := ModuleService.new(sources, validator, worlds, null, null, null, null, opts)
	svc.discover_all()
	var bad := PackedStringArray()
	var stages: int = 0
	for rec: ModuleRecord in svc.list_records():
		if rec.has_errors():
			bad.append("%s %s" % [rec.module_id, str(Kit.listing(rec))])
		stages += rec.manifest.stage_list.size() if rec.manifest != null else 0
	assert_array(Array(bad)).override_failure_message("\n".join(bad)).is_empty()
	assert_int(worlds.world_count()).is_equal(svc.list_records().size())
	# 기준 해답(F3 — 같은 검사기를 스테이지마다): 별 대조는 StarRater(P4-A) 병합 전 pending 줄
	var checker: StageSolutionChecker = Kit.checker(b, m)
	var failed := PackedStringArray()      # 별 대조 말고 다른 오류가 난 스테이지 — 실패
	var star_only := PackedStringArray()   # 별 대조만 어긋난 스테이지 — StarRater(P4-A) 병합 전 pending 줄
	var solved: int = 0
	for w: RegisteredWorld in worlds.list_worlds():
		for st: StageDefinition in worlds.list_stages(w.module_id):
			var errs := PackedStringArray()
			var other: bool = false
			for issue: ModuleIssue in checker.check(st):
				if issue.is_error():
					errs.append(String(issue.code))
					other = other or issue.code != &"STAGE_SOLUTION_STARS_MISMATCH"
			if errs.is_empty():
				solved += 1
			elif other:
				failed.append("%s %s" % [st.stage_id, str(errs)])
			else:
				star_only.append(String(st.stage_id))
	assert_array(Array(failed)).override_failure_message("\n".join(failed)).is_empty()
	if star_only.is_empty():
		assert_int(solved).is_equal(stages)
	else:
		print("MT_TABLE loading case=MT-002[F3 stars] PENDING(StarRater P4-A) %s" % ", ".join(star_only))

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


## P4 변형 — 원형은 P5(실제 4개 모듈 중 하나씩 뺀 4구성). 지금 = 기준 견본 + valid 둘(alpha·beta) + engine_lab, 하나씩 뺀 구성
## @test-id MT-007
func test_removing_one_module_leaves_the_others_identical() -> void:
	var dirs: PackedStringArray = PackedStringArray(["sky_garden_min", "alpha_world", "beta_world", "engine_lab"])
	var full: Dictionary = _reports_without("")
	for drop: String in dirs:
		var part: Dictionary = _reports_without(drop)
		for id: Variant in part.keys():
			assert_str(str(part[id])).override_failure_message("%s changed when %s was removed" % [id, drop]) \
					.is_equal(str(full[id]))
		assert_bool(part.has(drop)).is_false()


## 모듈마다 보고 항목(load_order 제외) — drop 디렉터리는 출처에서 뺀다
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
			if issue.is_error() and issue.code != &"STAGE_SOLUTION_STARS_MISMATCH":
				errs.append("%s %s" % [sid2, issue.code])
			elif issue.is_error():
				print("MT_TABLE loading case=MT-009[%s] PENDING(StarRater P4-A) %s" % [sid2, issue.message])
	assert_array(Array(errs)).override_failure_message(str(errs)).is_empty()
