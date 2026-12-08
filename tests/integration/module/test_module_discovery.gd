extends GdUnitTestSuite
## 모듈 발견·등록 통합(MODULE_SYSTEM §12.3 A군 MT-005·006·008 · C군 MT-046 — REQ-TEST-010·013, REQ-MOD-012·015·904, REQ-L10N-901). P4-M.
## MT-006 = **P4 변형 — 원형은 P5**(실제 모듈 4개 대신 기준 견본 + valid alpha·beta + engine_lab 4개를 한 출처에, module_filter 4번 — 같은 공개 경로).
## MT-008 = 훅 3종을 선언·참조하는 정상 모듈 — 정본 견본 `valid_hooks/hook_demo`는 P4-K 소유라(브리프 §4.7) 그 병합 뒤 실제 파일로 바꾼다.
##   지금 = 기준 견본에 훅 3종 선언 + world.json 참조 + FakeModuleProbe(S-5·S-6 결과 — 제품 GodotModuleProbe는 P4-K). "허브 진입 시
##   on_hub_entered 1회"는 HookHost(P4-H, 단계 3) 몫 — 그 부분은 단계 3 뒤(메모 §5).
## MT-046 = 허브 씬 마커 없음: BOOT loaded(부팅은 마커를 안 봄) / FULL REF_MARKER_MISSING(FakeModuleProbe 노드 목록). 통합 진입 실패(MT-156)는 P4-G.
## 실물: ModuleService·ModuleValidator·LocalizationManager + GodotTranslationAdapter(MT-005 — TranslationServer에 넣고 뒤에 지운다)·Core 데이터.

const Kit := preload("res://tests/module/module_test_kit.gd")
const Runner := preload("res://tests/module/module_case_runner.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const BASE_ID: String = "sky_garden_min"

var _loc: LocalizationManager = null
var _saved_locale: String = TranslationServer.get_locale()


func after_test() -> void:
	TranslationServer.set_locale(_saved_locale)
	if _loc != null:
		_loc.unregister_source(&"sky_garden_min")
		_loc.unregister_source(&"sky_broken")
		_loc = null


func _base() -> InMemoryModuleSource:
	return Table.build_sources({})["modules"][0]["source"]


## 등록 뒤 ko·en 두 언어 문장, 격리 모듈의 키는 키 그대로(REQ-L10N-901)
## @test-id MT-005
func test_registered_module_translates_and_quarantined_keys_stay_raw() -> void:
	var src: InMemoryModuleSource = _base()
	ModuleFixturePatcher.load_base(Table.BASE_DIR, "sky_broken", src)
	Table._rename(src, "sky_broken", "sky_broken")
	ModuleFixturePatcher.apply(src, "sky_broken", [{"op": "remove", "file": "manifest.json", "path": "/stage_list"}])
	var tr := GodotTranslationAdapter.new(false)   # 없는 키 = 키 그대로(표시 괄호 없음 — 릴리스와 같게)
	_loc = LocalizationManager.new(tr, null, null, null, null)
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), WorldRegistry.new(), _loc, null, null, null,
			ModuleServiceOptions.new())
	svc.discover_all()
	assert_str(String(svc.get_record(&"sky_garden_min").report_status())).is_equal("loaded")
	assert_str(String(svc.get_record(&"sky_broken").report_status())).is_equal("quarantined")
	var ko: Dictionary = JSON.parse_string(String(src.files[src.path_of(BASE_ID, "locales/ko.json")]))
	var en: Dictionary = JSON.parse_string(String(src.files[src.path_of(BASE_ID, "locales/en.json")]))
	var key: String = "sky_garden_min.world.name"
	tr.set_locale("ko")   # Core 카탈로그 없이 조립(core_data null) — 로케일은 포트에 바로
	assert_str(_loc.translate(key)).is_equal(String((ko["messages"] as Dictionary)[key]))
	tr.set_locale("en")
	assert_str(_loc.translate(key)).is_equal(String((en["messages"] as Dictionary)[key]))
	assert_str(_loc.translate("sky_broken.world.name")).is_equal("sky_broken.world.name")


## P4 변형 — 원형은 P5. module_filter=[x] 4번: 그 월드만 등록, 다른 디렉터리는 read_text 0
## @test-id MT-006
func test_module_filter_registers_only_that_world_and_reads_nothing_else() -> void:
	var dirs: PackedStringArray = PackedStringArray(["sky_garden_min", "alpha_world", "beta_world", "engine_lab"])
	for only: String in dirs:
		var src: InMemoryModuleSource = _base()
		ModuleFixturePatcher.load_base("res://tests/fixtures/modules/valid/alpha_world", "alpha_world", src)
		ModuleFixturePatcher.load_base("res://tests/fixtures/modules/valid/beta_world", "beta_world", src)
		ModuleFixturePatcher.load_base("res://tests/fixtures/modules/p3_engine/engine_lab", "engine_lab", src)
		var opts := ModuleServiceOptions.new()
		opts.module_filter = PackedStringArray([only])
		var worlds := WorldRegistry.new()
		var sources: Array[ModuleSourcePort] = [src]
		var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null, opts)
		svc.discover_all()
		assert_int(worlds.world_count()).override_failure_message("filter %s" % only).is_equal(1)
		assert_bool(worlds.has_world(StringName(only))).is_true()
		for other: String in dirs:
			if other != only:
				assert_int(src.reads_under(other)).override_failure_message("%s read while filtering %s" % [other, only]).is_equal(0)


## 훅 3종 선언·참조 모듈이 FULL loaded(S-5·S-6 = probe 결과 통과) — 정본 견본 valid_hooks/hook_demo(P4-K) 병합 전 대역
## @test-id MT-008
func test_hook_module_loads_full_with_three_hook_kinds() -> void:
	var script_text: String = "extends RefCounted\n"
	var patch: Array = [
		{"op": "add", "file": "manifest.json", "path": "/scripts", "value": [
			{"script_id": "hub_fx", "hook": "hub_presentation", "path": "scripts/hub_fx.gd"},
			{"script_id": "intro", "hook": "cutscene", "path": "scripts/intro.gd"},
			{"script_id": "talk", "hook": "npc_dialogue", "path": "scripts/talk.gd"}]},
		{"op": "add", "file": "world.json", "path": "/hub/presentation_hook", "value": "hub_fx"},
		{"op": "add", "file": "world.json", "path": "/hub/intro_cutscene", "value": "intro"},
		{"op": "add", "file": "world.json", "path": "/npcs/0/dialogue_hook", "value": "talk"},
		{"op": "raw_text", "file": "scripts/hub_fx.gd", "text": script_text},
		{"op": "raw_text", "file": "scripts/intro.gd", "text": script_text},
		{"op": "raw_text", "file": "scripts/talk.gd", "text": script_text}]
	var res: Dictionary = Runner.run_case({"case_id": "MT-008", "patch": patch,
			"options": {"solve": false, "probe_scripts": true}, "expect": {"status": "loaded", "errors": 0}})
	var codes: PackedStringArray = Kit.codes(res["record"] as ModuleRecord, true)
	# S-4 스캐너(P4-K)가 이 최소 스크립트를 거부하면(허용 식별자 밖) 그 코드만 나온다 — 제품 스캐너 병합 뒤 견본을 K의 hook_demo로 바꾼다
	assert_array(Array(res["problems"])).override_failure_message(str(res["actual"]) + " " + str(codes)).is_empty()


## 허브 마커 NpcPoppy 없음: BOOT loaded / FULL REF_MARKER_MISSING
## @test-id MT-046
func test_missing_hub_marker_is_full_only() -> void:
	var nodes: Array = [[".", "Node3D"], ["Ground", "MeshInstance3D"], ["PlayerSpawn", "Marker3D"]]
	var boot: Dictionary = Runner.run_case({"case_id": "MT-046", "options": {"profile": "boot", "solve": false},
			"probe_scenes": {"scenes/hub.tscn": {"nodes": nodes}}, "expect": {"status": "loaded", "errors": 0}})
	assert_array(Array(boot["problems"])).override_failure_message(str(boot["actual"])).is_empty()
	var full: Dictionary = Runner.run_case({"case_id": "MT-046", "options": {"solve": false},
			"probe_scenes": {"scenes/hub.tscn": {"nodes": nodes}}, "expect": {"status": "quarantined", "issues": [
				{"code": "REF_MARKER_MISSING", "file": "world.json", "json_path": "$.npcs[0].hub_anchor"}]}})
	assert_array(Array(full["problems"])).override_failure_message(str(full["actual"])).is_empty()
