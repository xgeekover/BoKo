extends GdUnitTestSuite
## 부팅 모듈 단계 통합(ARCHITECTURE §6.1의 모듈 부분): ResModuleSource(실물 — 고정 견본 tests/fixtures/modules/valid) →
## ModuleValidator(BOOT) → DependencyResolver → WorldRegistry·번역 등록 → 보고, 이어서 WorldManager·ResourceManager로
## 월드 자산을 world 범위에 올리고 내린다. 대역: flow_test_support.gd의 StubLocalization·StubReportSink·StubClock·StubSave
## (LocalizationManager·SaveManager는 P1-B·C 몫). 계획 ID 없음 — 모듈 레지스트리 통합 계획 케이스(IT-MR)는 P4.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const ROOT: String = "res://tests/fixtures/modules/valid"


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


func test_boot_registers_fixture_worlds_and_loads_world_scope() -> void:
	var src := ResModuleSource.new(ROOT)
	var b: Dictionary = Support.boot([src])
	var report: ModuleLoadReport = b["report"]
	assert_int(report.count_status(&"loaded")).override_failure_message(str(report.to_dict())).is_equal(2)
	var registry: WorldRegistry = b["registry"]
	var order := PackedStringArray()
	for w: RegisteredWorld in registry.list_worlds():
		order.append(String(w.module_id))
	assert_array(order).contains_exactly(["beta_world", "alpha_world"])   # map.order 1 → 2
	assert_int(registry.list_stages(&"alpha_world").size()).is_equal(2)
	assert_str(String(registry.get_stage(&"alpha_world.s01").kind)).is_equal("tutorial")
	assert_str(String((report.to_dict()["sources"] as Array)[0]["root"])).is_equal(ROOT)
	var service: ModuleService = b["service"]
	assert_bool(service.get_record(&"alpha_world").catalogs.has("ko")).is_true()
	# 월드 진입 자산: entry_scene 해석 → world 범위 로드 → 다른 월드로 가면 해제(§7.4 SC-4)
	var rm := ResourceManager.new(null, Support.tracked_logger(), true)
	var wm := WorldManager.new(registry, service, Support.StubSave.new(), rm, Support.tracked_logger())
	var entry: String = wm.get_entry_scene_path(&"alpha_world")
	assert_str(entry).is_equal(ROOT + "/alpha_world/scenes/hub.tscn")
	var scope: StringName = AssetLoaderPort.world_scope(&"alpha_world")
	assert_bool(rm.load_now(entry, scope) is PackedScene).is_true()
	assert_array(rm.list_scope(scope)).contains_exactly([entry])
	rm.release_scope(scope)
	assert_array(rm.list_scope(scope)).is_empty()
	assert_bool(ResourceLoader.has_cached(entry)).is_false()
	# 카드
	var cards: Array[WorldCard] = wm.list_world_cards()
	assert_int(cards.size()).is_equal(2)
	assert_str(cards[1].thumbnail_ref).is_equal(ROOT + "/alpha_world/assets/ui/thumbnail.png")
	assert_str(String(wm.get_first_world_id())).is_equal("beta_world")


## 고정 견본은 정본 형식 그대로여야 한다 — FULL(CLI·CI) 검증이 경고까지 0(견본이 틀린 형식을 "정상"으로 굳히지 않게 — 검토 A-07)
func test_fixture_modules_are_canonical_with_zero_issues() -> void:
	var src := ResModuleSource.new(ROOT)
	var validator := ModuleValidator.new(null, null, null, null, null, null, null, Support.tracked_logger())
	var opts := ValidationOptions.new()
	opts.profile = ValidationOptions.Profile.FULL
	var dirs: PackedStringArray = src.list_module_dirs()
	assert_int(dirs.size()).is_equal(2)
	for dir: String in dirs:
		var rec: ModuleRecord = validator.validate_module(dir, src, opts)
		var listing := PackedStringArray()
		for i: ModuleIssue in rec.issues:
			listing.append("%s %s %s %s" % [i.severity, i.code, i.file, i.json_path])
		assert_array(listing).override_failure_message("%s: %s" % [dir, str(listing)]).is_empty()


func test_release_build_boot_skips_lexical_but_debug_boot_runs_it() -> void:
	# 같은 견본을 BOOT로 — 오류 0이면 어휘 검사 켜기/끄기 모두 loaded(오탐 없음)
	for debug: bool in [false, true]:
		var opts := ModuleServiceOptions.new()
		opts.validation.is_debug_build = debug
		var b: Dictionary = Support.boot([ResModuleSource.new(ROOT)], opts)
		assert_int((b["report"] as ModuleLoadReport).count_status(&"loaded")).is_equal(2)
