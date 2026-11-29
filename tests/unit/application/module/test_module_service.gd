extends GdUnitTestSuite
## ModuleService.discover_all (MODULE_SYSTEM §1.4·§4.2·§5.1) + ModuleLoadReport(DATA_MODEL §13).
## 대역: InMemoryModuleSource(Mock), 이 파일 밖 공용 보조 flow_test_support.gd의 StubLocalization·StubReportSink·StubClock.
## 계획 ID 없음.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")


func _status(report: ModuleLoadReport, id: String) -> String:
	var m: Dictionary = report.get_module(StringName(id))
	return String(m.get("status", "<none>"))


func test_two_valid_modules_register_in_order() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 2})
	src.add_module("beta_world", {"order": 1})
	var b: Dictionary = Support.boot([src])
	var report: ModuleLoadReport = b["report"]
	var registry: WorldRegistry = b["registry"]
	var service: ModuleService = b["service"]
	assert_int(report.count_status(&"loaded")).is_equal(2)
	assert_bool(registry.is_frozen()).is_true()
	assert_int(registry.world_count()).is_equal(2)
	assert_str(String(registry.list_worlds()[0].module_id)).is_equal("beta_world")
	assert_bool(service.is_available(&"alpha_world")).is_true()
	assert_int(service.get_record(&"alpha_world").load_order).is_greater(0)
	assert_array((b["localization"] as Support.StubLocalization).registered).contains_exactly(["alpha_world", "beta_world"])
	assert_int((b["sink"] as Support.StubReportSink).writes.size()).is_equal(1)
	var d: Dictionary = report.to_dict()
	assert_str(String(d["format"])).is_equal("boko.module_report")
	assert_str(String(d["profile"])).is_equal("boot")
	assert_int(int(d["generated_at"])).is_equal(1795833600)
	assert_str(String((d["sources"] as Array)[0]["root"])).is_equal("mem://modules")
	var first: Dictionary = (d["modules"] as Array)[0]
	assert_int(int(first["load_order"])).is_equal(1)
	assert_str(String(first["module_version"])).is_equal("1.0.0")


func test_broken_module_is_isolated() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world")
	src.add_module("broken_world")
	src.remove("broken_world", "scenes/hub.tscn")
	var b: Dictionary = Support.boot([src])
	var report: ModuleLoadReport = b["report"]
	assert_str(_status(report, "alpha_world")).is_equal("loaded")
	assert_str(_status(report, "broken_world")).is_equal("quarantined")
	assert_array(report.issue_codes(&"broken_world")).contains(["REF_RESOURCE_NOT_FOUND"])
	assert_bool((b["registry"] as WorldRegistry).has_world(&"broken_world")).is_false()
	assert_object(report.get_module(&"broken_world")["load_order"]).is_null()
	var quarantined: Array[ModuleRecord] = (b["service"] as ModuleService).list_records(PackedStringArray(["quarantined"]))
	assert_int(quarantined.size()).is_equal(1)
	assert_int((b["log"] as Support.CollectSink).count(BokoLog.Level.ERROR)).is_equal(0)   # 콘텐츠 오류 = WARN


func test_duplicate_module_ids() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world")
	src.add_module("alpha_world", {"dir": "alpha_copy"})
	var b: Dictionary = Support.boot([src])
	var service: ModuleService = b["service"]
	assert_int(service.list_records().size()).is_equal(2)
	for rec: ModuleRecord in service.list_records():
		assert_str(String(rec.report_status())).is_equal("quarantined")
		var dup_count: int = 0
		for i0: ModuleIssue in rec.issues:
			if i0.code == &"ID_DUPLICATE_MODULE":
				dup_count += 1
		assert_int(dup_count).is_equal(1)
	assert_int((b["registry"] as WorldRegistry).world_count()).is_equal(0)
	var copy: ModuleRecord = null
	for rec2: ModuleRecord in service.list_records():
		if rec2.dir_name == "alpha_copy":
			copy = rec2
	var codes := PackedStringArray()
	for i: ModuleIssue in copy.issues:
		codes.append(String(i.code))
	assert_array(codes).contains(["ID_DUPLICATE_MODULE", "MANIFEST_ID_DIR_MISMATCH"])
	# external이 builtin과 겹치면 external만
	var builtin := InMemoryModuleSource.new(&"builtin", &"builtin", "mem://modules")
	builtin.add_module("alpha_world")
	var ext := InMemoryModuleSource.new(&"user", &"external", "mem://user_modules")
	ext.add_module("alpha_world")
	var b2: Dictionary = Support.boot([builtin, ext])
	var reg2: WorldRegistry = b2["registry"]
	assert_bool(reg2.has_world(&"alpha_world")).is_true()
	assert_str(String(reg2.get_world(&"alpha_world").trust_level)).is_equal("builtin")
	var statuses := PackedStringArray()
	for rec3: ModuleRecord in (b2["service"] as ModuleService).list_records():
		statuses.append("%s:%s" % [rec3.trust_level, rec3.report_status()])
	assert_array(statuses).contains_exactly(["builtin:loaded", "external:quarantined"])


func test_dependency_resolution_through_service() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("aaa_base")
	src.remove("aaa_base", "world.json")   # 자기 오류
	src.add_module("bbb_mid", {"dependencies": [{"module_id": "aaa_base", "min_version": "1.0.0"}]})
	src.add_module("ccc_top", {"dependencies": [{"module_id": "bbb_mid", "min_version": "1.0.0"}]})
	src.add_module("ddd_ok", {"dependencies": [{"module_id": "eee_lib", "min_version": "1.0.0"}]})
	src.add_module("eee_lib")
	var b: Dictionary = Support.boot([src])
	var report: ModuleLoadReport = b["report"]
	assert_str(_status(report, "aaa_base")).is_equal("quarantined")
	assert_str(_status(report, "bbb_mid")).is_equal("disabled_dependency")
	assert_str(_status(report, "ccc_top")).is_equal("disabled_dependency")
	assert_array(report.issue_codes(&"ccc_top")).contains_exactly(["DEP_FAILED"])
	var service: ModuleService = b["service"]
	assert_int(service.get_record(&"eee_lib").load_order).is_less(service.get_record(&"ddd_ok").load_order)
	assert_str(String((report.to_dict()["modules"] as Array)[0]["module_id"])).is_equal("eee_lib")


func test_module_filter_reads_only_filtered_and_dependencies() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"dependencies": [{"module_id": "beta_world", "min_version": "1.0.0"}]})
	src.add_module("beta_world")
	src.add_module("gamma_world")
	var opts := ModuleServiceOptions.new()
	opts.module_filter = PackedStringArray(["alpha_world"])
	var b: Dictionary = Support.boot([src], opts)
	assert_int(src.reads_under("gamma_world")).is_equal(0)
	assert_int(src.reads_under("beta_world")).is_greater(0)
	var reg: WorldRegistry = b["registry"]
	assert_bool(reg.has_world(&"alpha_world") and reg.has_world(&"beta_world")).is_true()
	assert_bool(reg.has_world(&"gamma_world")).is_false()
	opts = ModuleServiceOptions.new()
	opts.module_filter = PackedStringArray(["alpha_world"])
	opts.include_filter_dependencies = false
	var src2 := InMemoryModuleSource.new()
	src2.add_module("alpha_world", {"dependencies": [{"module_id": "beta_world", "min_version": "1.0.0"}]})
	src2.add_module("beta_world")
	var b2: Dictionary = Support.boot([src2], opts)
	assert_array((b2["report"] as ModuleLoadReport).issue_codes(&"alpha_world")).contains(["DEP_MISSING"])


func test_runtime_issue_and_unavailable() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world")
	var b: Dictionary = Support.boot([src])
	var service: ModuleService = b["service"]
	var seen: Array[ModuleLoadReport] = []
	service.report_updated.connect(func(r: ModuleLoadReport) -> void: seen.append(r))
	var issue := ModuleIssue.error(&"REF_ENTRY_SCENE_FAILED", "", "$", "entering world failed: load_failed", {"reason": "load_failed"})
	issue.phase = &"entry"
	service.report_runtime_issue(&"alpha_world", issue)
	service.mark_unavailable(&"alpha_world", issue)
	assert_bool(service.is_available(&"alpha_world")).is_false()
	assert_int(seen.size()).is_equal(1)
	var entry: Dictionary = service.get_report().get_module(&"alpha_world")
	assert_str(String(entry["status"])).is_equal("loaded")   # unavailable = loaded + 런타임 문제(MODULE_SYSTEM §1.3)
	assert_str(String((entry["issues"] as Array)[0]["phase"])).is_equal("entry")
	assert_int((b["sink"] as Support.StubReportSink).writes.size()).is_equal(2)
	assert_bool((b["registry"] as WorldRegistry).has_world(&"alpha_world")).is_true()   # 레지스트리는 그대로(I-7)


func test_catalog_rejection_rolls_back_module() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world")
	src.add_module("beta_world")
	var loc := Support.StubLocalization.new()
	loc.reject["beta_world"] = true
	var b: Dictionary = Support.boot([src], null, loc)
	var report: ModuleLoadReport = b["report"]
	assert_str(_status(report, "beta_world")).is_equal("quarantined")
	assert_array(report.issue_codes(&"beta_world")).contains(["CORE_VALIDATOR_FAULT"])
	assert_bool((b["registry"] as WorldRegistry).has_world(&"beta_world")).is_false()
	assert_str(_status(report, "alpha_world")).is_equal("loaded")
	assert_int((b["log"] as Support.CollectSink).count(BokoLog.Level.ERROR, &"module")).is_equal(1)


func test_discover_twice_returns_first_report() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world")
	var b: Dictionary = Support.boot([src])
	var service: ModuleService = b["service"]
	var again: ModuleLoadReport = service.discover_all()
	assert_object(again).is_same(b["report"])
	assert_int((b["registry"] as WorldRegistry).world_count()).is_equal(1)


func test_report_truncates_and_orders() -> void:
	var rec := ModuleRecord.new()
	rec.module_id = &"zzz_world"
	rec.root = "mem://modules/zzz_world"
	rec.state = ModuleRecord.State.QUARANTINED
	for i: int in range(5):
		rec.issues.append(ModuleIssue.error(&"REF_UNKNOWN_ID", "world.json", "$.x[%d]" % (4 - i), "m"))
	var ok := ModuleRecord.new()
	ok.module_id = &"aaa_world"
	ok.state = ModuleRecord.State.REGISTERED
	ok.load_order = 1
	var records: Array[ModuleRecord] = [rec, ok]
	var report := ModuleLoadReport.from_records(records, SemVer.parse("0.1.0"), 7, [], &"full", &"single", 3)
	var d: Dictionary = report.to_dict()
	assert_str(String(d["mode"])).is_equal("single")
	var mods: Array = d["modules"]
	assert_str(String(mods[0]["module_id"])).is_equal("aaa_world")
	assert_bool(bool(mods[1]["issues_truncated"])).is_true()
	assert_int((mods[1]["issues"] as Array).size()).is_equal(3)
	assert_str(String(((mods[1]["issues"] as Array)[0] as Dictionary)["json_path"])).is_equal("$.x[0]")
	assert_object(mods[1]["module_version"]).is_null()
