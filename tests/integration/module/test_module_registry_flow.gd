extends GdUnitTestSuite
## IT-MR(TEST_PLAN §3.6 — REQ-TEST-010 「모듈 스캔 → 검증 → 등록 → 월드 선택 표시 → 로드」) + MODULE_SYSTEM §12.3 L군 흐름 MT-150·155·156 — P4-G 단계 3.
## **실물**: 셸 전부(main.tscn·App.boot·SceneManager WORLD_MAP·HUB(입구 검사 — SceneState 마커)·UIManager·WorldHubController·HookHost 스텁) ·
##   ModuleService·ModuleValidator(부팅 BOOT — 디버그 빌드라 텍스트 B* 검사, D-082 CoreCatalogIndex)·ResModuleSource(**실제 res://modules = 출시 4개 — P5-I 원형: MT-150 · IT-MR-01·02·03이 실제 W2~W4 포함**)·
##   WorldRegistry·WorldManager·GameManager·제품 ResourceManager(instrument)·CoreDataLoader·GodotTranslationAdapter.
## **대역**: TestServices(FakeClock·FakePlatform(디버그 빌드)·InMemorySaveStorage·MemoryLogSink) · module_probe = null(입구 검사는 SceneState
##   마커 확인만 — 실제 GodotModuleProbe 입구 경로는 MT-188(P4-K)) · MT-150의 격리 모듈 하나 = InMemoryModuleSource(견본 sky_garden_min에서
##   썸네일만 뺀 사본 — MT-040 사례) · MT-156의 마커 없는 W1 = InMemoryModuleSource(실제 W1 파일 사본 + world.json NPC 앵커 한 칸 바꿈, 씬은 실제 파일).
## **화면 단언은 늘 한다**(P4-FT — Queen D-086 · 반박 검토 RA-04): 월드맵 화면(P4-U)이 생겼으니 예전 "화면 대기(PENDING) — 줄을 찍고 건너뜀" 갈래를
##   지웠다. 맨 위 화면이 `world_map`이 아니거나 카드 질의가 없거나 **그려진 이름표**(보이는 `Tag_<world_id>` 단추 — 왼쪽부터)가 질의·데이터 카드와
##   다르면 실패다(판정기 V12도 C6 로그의 PENDING 표식 줄을 FAIL로 센다). 흐름·데이터(WorldManager 카드)도 늘 단언.

const P4Shell := preload("res://tests/support/p4_shell.gd")
const VALID_ROOT: String = "res://tests/fixtures/modules/valid"
const EMPTY_ROOT: String = "res://tests/fixtures/modules/p4_empty"
const EXEC_ROOT: String = "res://tests/fixtures/modules/p4_exec"
const BASE_MIN: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const SAVE_S10: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"
const MT150_ROOT: String = "user://test/mt150/"
const W1_ENTRY: String = "res://modules/adventure_island/scenes/hub.tscn"
## (P5-T) W2 허브 경로는 상수가 아니라 레지스트리 entry_scene에서 읽는다(WorldManager.get_entry_scene_path — 견본 sample_w2 또는 실제 robo_factory)
## MT-180 기대 코드 집합(MODULE_SYSTEM §12.3 — R3-E1 원본)
const MT180_CODES: Array[String] = ["SECURITY_SCENE_EXPRESSION", "SECURITY_SCENE_FORBIDDEN_TYPE", "SECURITY_SCENE_METHOD_TRACK",
		"SECURITY_SCENE_PATH_ESCAPE"]

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(MT150_ROOT))


func _open(roots: Array, overrides: Dictionary = {}, save_text: String = "") -> P4Shell:
	_p = P4Shell.new()
	await _p.open(self, overrides, roots, save_text)
	return _p


func _card_ids() -> Array[String]:
	var out: Array[String] = []
	for c: WorldCard in _p.services().world_manager.list_world_cards():
		out.append(String(c.world_id))
	return out


## 월드맵 화면이 **그린** 섬 이름표(왼쪽부터 — 보이는 `Tag_<world_id>` 단추). 맨 위 = world_map · 카드 질의(get_card_world_ids)가 그린 이름표와
## 같은지 함께 단언한다(P4-FT — RA-04: 화면이 없으면 건너뛰던 PENDING 갈래 대신 늘 단언)
func _screen_card_ids(tag: String) -> Array[String]:
	var ui: UIManager = _p.sh.ui()
	var top: Control = ui.get_top_screen()
	var drawn: Array[String] = []
	assert_str(String(ui.top_screen_id())).override_failure_message("%s: top screen is %s, not world_map" % [tag, ui.top_screen_id()]) \
			.is_equal("world_map")
	assert_bool(top != null and top.has_method(&"get_card_world_ids")).override_failure_message(
			"%s: the world map screen has no get_card_world_ids" % tag).is_true()
	if top == null or not top.has_method(&"get_card_world_ids"):
		return drawn
	var tags: Array[Control] = []
	for n: Node in top.find_children("Tag_*", "Button", true, false):
		if (n as Control).is_visible_in_tree():
			tags.append(n as Control)
	tags.sort_custom(func(a: Control, b: Control) -> bool: return a.get_global_rect().position.x < b.get_global_rect().position.x)
	for c: Control in tags:
		drawn.append(String(c.name).trim_prefix("Tag_"))
	var queried: Array[String] = []
	for v: Variant in top.call(&"get_card_world_ids"):
		queried.append(String(v))
	assert_array(drawn).override_failure_message("%s: drawn tags %s != card query %s" % [tag, str(drawn), str(queried)]).is_equal(queried)
	return drawn


## (P5-I) 쪽마다 그린 이름표를 모아 왼쪽부터(첫 쪽 → 「▶」 실제 단추를 눌러 다음 쪽 …). 한 쪽 섬 수(Compact 4 · Regular 6 — UI_UX_SPEC 월드맵)보다
## 등록이 많으면(G-3 리허설 = 출시 4 + 1) 넘겨 가며 본다 — 쪽마다 _screen_card_ids의 "그린 것 = 카드 질의" 단언 그대로. 끝나면 첫 쪽으로 되돌린다
func _drawn_on_all_pages(tag: String) -> Array[String]:
	var all: Array[String] = []
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	assert_object(map).override_failure_message("%s: not on the world map" % tag).is_not_null()
	if map == null:
		return all
	var pages: int = 0
	while pages < 8:
		var page_ids: Array[String] = _screen_card_ids("%s page %d" % [tag, map.get_page()])
		all.append_array(page_ids)
		pages += 1
		var nxt: Button = map.find_child("TagBand", true, false).find_child("Next", false, false) as Button
		var before: int = map.get_page()
		if nxt == null or not nxt.is_visible_in_tree() or nxt.disabled:
			break
		nxt.pressed.emit()
		await _p.sh.frames(2)
		if map.get_page() == before:
			break
	while map.get_page() > 0:
		var prv: Button = map.find_child("TagBand", true, false).find_child("Prev", false, false) as Button
		var at: int = map.get_page()
		prv.pressed.emit()
		await _p.sh.frames(2)
		if map.get_page() == at:
			break
	return all


## 데이터 차례(DATA_MODEL §8.2 — world.json map.order → module_id): res://modules 파일을 직접 읽어 정렬(제품 정렬과 따로 센 기대값)
static func _by_map_order(ids: Array[String]) -> Array[String]:
	var keyed: Array = []
	for id: String in ids:
		var w: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/world.json" % [P4Shell.W1_ROOT, id]))
		var order: int = int(((w as Dictionary).get("map", {}) as Dictionary).get("order", 0)) if w is Dictionary else 0
		keyed.append([order, id])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and String(a[1]) < String(b[1])))
	var out: Array[String] = []
	for e: Array in keyed:
		out.append(String(e[1]))
	return out


func _record_codes(module_id: StringName) -> Array[String]:
	var codes: Array[String] = []
	var rec: ModuleRecord = _p.services().modules.get_record(module_id)
	if rec == null:
		return codes
	for i: ModuleIssue in rec.issues:
		if i.is_error() and not codes.has(String(i.code)):
			codes.append(String(i.code))
	codes.sort()
	return codes


# ================================================================================================ MT (L군 흐름)

## @test-id MT-150
## (P5-I 원형 — VR-4) 실제 모듈 4개(`res://modules` — 열거, 출시 4개 = content_rules.json release_worlds ⊆ 그것 · G-3 리허설이면 +1) +
## resources_missing 사례 하나(썸네일 없음 — MT-040 꼴: 기준 견본 sky_garden_min 사본에서 썸네일만 뺌) → 실제 4개 = loaded, 그 하나 = quarantined,
## 부팅이 메인 메뉴까지 감, 보고 파일(boko.module_report — 실제 FileModuleReportSink) 생성(REQ-MOD-046). (P4 변형 입력의 valid 둘은 뺐다 — 원형 입력)
func test_quarantine_one_and_boot_to_main_menu() -> void:
	var broken: InMemoryModuleSource = ModuleFixturePatcher.load_base(BASE_MIN, "sky_garden_min")
	broken.remove("sky_garden_min", "assets/ui/thumbnail.png")
	var report_path: String = MT150_ROOT + "logs/module_report.json"
	SubprocessRunner.fresh_dir("test/mt150")
	await _open([], {"module_sources": [ResModuleSource.new(P4Shell.W1_ROOT), broken],
			"report_sink": FileModuleReportSink.new(report_path)})
	var s: AppServices = _p.services()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("main_menu")
	var loaded: Array[String] = []
	for rec: ModuleRecord in s.modules.list_records():
		if rec.is_registered():
			loaded.append(String(rec.module_id))
	loaded.sort()
	# 열거 — 실제 res://modules의 모든 모듈(P5 = 출시 4개 · G-3 리허설 = +1)
	var want: Array = Array(TestModuleRoots.real_ids())
	want.sort()
	assert_array(loaded).override_failure_message(str(s.modules.get_report().to_dict())).is_equal(want)
	var release: PackedStringArray = TestModuleRoots.release_worlds()
	assert_array(Array(release)).override_failure_message("content_rules.json release_worlds is empty").is_not_empty()
	for rid: String in release:
		assert_bool(loaded.has(rid)).override_failure_message("release world %s not loaded: %s" % [rid, str(loaded)]).is_true()
	print("MT_150 loaded=%s quarantined=sky_garden_min" % str(loaded))
	assert_str(String(s.modules.get_record(&"sky_garden_min").report_status())).is_equal("quarantined")
	assert_array(_record_codes(&"sky_garden_min")).contains(["REF_RESOURCE_NOT_FOUND"])
	assert_bool(s.worlds.has_world(&"sky_garden_min")).is_false()
	# 보고 파일 — 모듈 4개, 상태 그대로
	assert_bool(FileAccess.file_exists(report_path)).is_true()
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(report_path))
	assert_bool(typeof(doc) == TYPE_DICTIONARY).is_true()
	var by_id: Dictionary = {}
	for m: Variant in (doc as Dictionary).get("modules", []):
		by_id[String((m as Dictionary).get("module_id", ""))] = String((m as Dictionary).get("status", ""))
	var want_status: Dictionary = {"sky_garden_min": "quarantined"}
	for id: Variant in want:
		want_status[String(id)] = "loaded"
	assert_dict(by_id).is_equal(want_status)


## @test-id MT-155
## 빈 modules/ 루트 → 부팅 성공(메인 메뉴), 월드 0, 월드맵 = 빈 상태(카드 0). 첫 실행 마침(T4)은 no_world(메인 메뉴 유지)
func test_empty_modules_root_boots_to_an_empty_world_map() -> void:
	await _open([EMPTY_ROOT])
	var s: AppServices = _p.services()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_int(s.worlds.world_count()).is_equal(0)
	assert_int(s.modules.list_records().size()).is_equal(0)
	assert_bool(s.game.finish_first_run().has_error_code(&"no_world")).is_true()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(await _p.to_world_map()).override_failure_message(str(_p.transitions)).is_true()
	assert_array(_card_ids()).is_empty()
	assert_array(_screen_card_ids("MT-155")).is_empty()
	# 돌아가기(T12)
	assert_bool(s.game.back_to_main_menu().ok).is_true()
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id MT-156
## 진입 때 마커 없음(MT-046 — 실제 W1 사본의 NPC 앵커 하나를 씬에 없는 "NpcPoppy"로): 부팅은 loaded(부팅은 마커를 안 봄) → 월드맵 → 그 섬 →
## SceneManager 입구 검사 실패(인스턴스 0) → T18: 월드맵 복귀(안내 키) · 이번 실행 unavailable · 보고서에 REF_ENTRY_SCENE_FAILED(phase entry,
## reason marker_missing) · 저장 쓰기 0 · 그 씬 경로 캐시 놓음
func test_entry_marker_missing_returns_to_world_map() -> void:
	var src := InMemoryModuleSource.new(&"memory", &"builtin", P4Shell.W1_ROOT)
	ModuleFixturePatcher.load_base(P4Shell.W1_ROOT + "/adventure_island", "adventure_island", src)
	var patched: Result = ModuleFixturePatcher.apply(src, "adventure_island",
			[{"op": "replace", "file": "world.json", "path": "/npcs/0/hub_anchor", "value": "NpcPoppy"}])
	assert_bool(patched.ok).is_true()
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	await _open([], {"module_sources": [src], "clock": clock, "save_storage": storage})
	var s: AppServices = _p.services()
	assert_str(String(s.modules.get_record(P4Shell.W1).report_status())).override_failure_message(
			str(_record_codes(P4Shell.W1))).is_equal("loaded")
	assert_bool(await _p.to_world_map()).is_true()
	var writes: int = storage.write_ops_for(SaveManager.DOC)
	var hubs_before: int = _p.sh.content_root().find_children("*", "WorldHubController", true, false).size()
	assert_bool(s.game.enter_world(P4Shell.W1).ok).is_true()                       # T6 요청은 받아들여진다(검사는 SceneManager S5)
	await _p.idle()
	await _p.sh.frames(3)
	assert_int(_p.flow()).is_equal(GameState.Flow.WORLD_MAP)                       # T18 대체 경로
	var fail: Array = _p.transitions.filter(func(t: Dictionary) -> bool: return not bool(t["ok"]))
	assert_array(fail).is_equal([{"kind": "hub", "world_id": "adventure_island", "ok": false, "code": "marker_missing"}])
	assert_dict(_p.sh.scenes().get_current_route().args).is_equal({"notice_key": "core.module.resting.title", "world_id": P4Shell.W1})
	assert_int(_p.sh.content_root().find_children("*", "WorldHubController", true, false).size()).is_equal(hubs_before)   # 인스턴스 0
	assert_bool(s.modules.is_available(P4Shell.W1)).is_false()
	assert_bool(s.world_manager.check_enter(P4Shell.W1).has_error_code(&"world_unavailable")).is_true()
	var entry: Array = s.modules.get_record(P4Shell.W1).issues.filter(func(i: ModuleIssue) -> bool:
		return i.code == &"REF_ENTRY_SCENE_FAILED")
	assert_int(entry.size()).is_equal(1)
	var issue: ModuleIssue = entry[0]
	assert_str(String(issue.phase)).is_equal("entry")
	assert_str(String(issue.details.get("reason", ""))).is_equal("marker_missing")
	assert_array(issue.details.get("missing", []) as Array).is_equal(["NpcPoppy"])
	assert_int(storage.write_ops_for(SaveManager.DOC)).is_equal(writes)            # 저장 쓰기 0(I-7)
	assert_bool(ResourceLoader.has_cached(W1_ENTRY)).override_failure_message("failed entry scene still cached").is_false()
	assert_array(Array(s.assets.list_scope(AssetLoaderPort.world_scope(P4Shell.W1)))).is_empty()
	# 다시 들어가려 하면 GameManager가 막는다(이번 실행 unavailable)
	assert_bool(s.game.enter_world(P4Shell.W1).has_error_code(&"world_unavailable")).is_true()
	assert_int(_p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")).is_greater_equal(1)
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


# 입구 검사의 probe 갈래(계획 표 밖 — MT-156 보조): probe가 씬 규칙 위반(rule_issues)을 내면 인스턴스하지 않고 같은 T18(reason scene_rules) ·
# probe가 실패하면 reason probe_failed. 대역 FakeModuleProbe(실제 GodotModuleProbe 입구 경로 = MT-188, P4-K)
## (P4-I1 — P4-K CR-K8) 위반 둘 = 진입 씬 자신(instance_path 없음) → 인스턴스된 하위 씬(instance_path PropA): REF_ENTRY_SCENE_FAILED details에
## codes 둘(차례대로) + 첫 하위 씬 위반의 instance_path·instance_of
func test_entry_probe_rejections_return_to_world_map() -> void:
	var probe := FakeModuleProbe.new()
	var issue := ModuleIssue.error(&"SECURITY_SCENE_METHOD_TRACK", "scenes/hub.tscn", "$", "method track")
	var sub_issue := ModuleIssue.error(&"SECURITY_SCENE_PATH_ESCAPE", "scenes/hub.tscn", "$", "root track in an instanced prop",
			{"instance_path": "PropA", "instance_of": "res://modules/x/scenes/props/prop.tscn"})
	var issues: Array[ModuleIssue] = [issue, sub_issue]
	probe.set_scene(W1_ENTRY, true, PackedStringArray(), PackedStringArray(), issues)
	await _open([P4Shell.W1_ROOT], {"module_probe": probe})
	assert_bool(await _p.to_world_map()).is_true()
	assert_bool(_p.game().enter_world(P4Shell.W1).ok).is_true()
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.WORLD_MAP)
	assert_int(probe.count(&"probe_scene")).is_equal(1)
	var rec: ModuleRecord = _p.services().modules.get_record(P4Shell.W1)
	var reasons: Array = rec.issues.filter(func(i: ModuleIssue) -> bool: return i.code == &"REF_ENTRY_SCENE_FAILED") \
			.map(func(i: ModuleIssue) -> String: return String(i.details.get("reason", "")))
	assert_array(reasons).is_equal(["scene_rules"])
	var details: Dictionary = (rec.issues.filter(func(i: ModuleIssue) -> bool: return i.code == &"REF_ENTRY_SCENE_FAILED")[0] as ModuleIssue).details
	assert_array(Array(details.get("codes", []))).is_equal(["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_PATH_ESCAPE"])
	assert_str(String(details.get("instance_path", ""))).is_equal("PropA")
	assert_str(String(details.get("instance_of", ""))).is_equal("res://modules/x/scenes/props/prop.tscn")
	assert_bool(ResourceLoader.has_cached(W1_ENTRY)).is_false()
	# 정적 검사 함수 — probe 실패 · 마커 중복
	var w: WorldDefinition = _p.services().worlds.get_world(P4Shell.W1).world
	var failing := FakeModuleProbe.new()
	failing.set_scene(W1_ENTRY, false)
	var packed := load(W1_ENTRY) as PackedScene
	assert_str(String(SceneManager.check_hub_entry(w, W1_ENTRY, packed, failing).code)).is_equal("probe_failed")
	assert_object(SceneManager.check_hub_entry(w, W1_ENTRY, packed, null)).is_null()
	var own_only := FakeModuleProbe.new()                                          # 진입 씬 자신의 위반뿐 = instance_path 없음
	var own: Array[ModuleIssue] = [issue]
	own_only.set_scene(W1_ENTRY, true, PackedStringArray(), PackedStringArray(), own)
	var e: BokoError = SceneManager.check_hub_entry(w, W1_ENTRY, packed, own_only)
	assert_str(String(e.code)).is_equal("scene_rules")
	assert_bool(e.args.has("instance_path")).is_false()
	packed = null
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


# ================================================================================================ IT-MR

## @test-id IT-MR-01
## 실제 res://modules로 부팅 → 메인 메뉴 → 월드맵(T5): 카드 수 = 등록 수, 순서 = map.order → module_id. 등록 = res://modules **열거**
## (고정 목록 없음 — G-3 리허설 루트면 +1: 콘텐츠 병합 때 시험을 고치지 않는다 — G-1). (P5-I 원형 — "Phase 5부터 4개", REQ-PROC-151 ④)
## 출시 4개(content_rules.json release_worlds)가 모두 등록·카드·**그려진 이름표**(보이는 Tag_<id>)에 있다 · 차례 = 데이터(world.json map.order →
## module_id — 시험이 따로 정렬해 대조).
## (보조) 루트를 더한 구성(W1 + 실제 W2 + valid 둘 — module_filter로 그 넷만)에서 순서 규칙 — order 1: adventure_island·beta_world,
## order 2: alpha_world·robo_factory(같은 order면 module_id 사전순)
func test_boot_to_world_map_cards() -> void:
	await _open([P4Shell.W1_ROOT])
	var registered: Array[String] = []
	for w: RegisteredWorld in _p.services().worlds.list_worlds():
		registered.append(String(w.module_id))
	assert_array(registered).override_failure_message(str(_p.services().modules.get_report().to_dict())) \
			.contains_exactly_in_any_order(Array(TestModuleRoots.real_ids()))
	var release: PackedStringArray = TestModuleRoots.release_worlds()
	assert_array(Array(release)).override_failure_message("content_rules.json release_worlds is empty").is_not_empty()
	assert_array(registered).contains(Array(release))
	assert_array(registered).is_equal(_by_map_order(registered))
	assert_bool(await _p.to_world_map()).override_failure_message(str(_p.transitions)).is_true()
	assert_array(_card_ids()).is_equal(registered)
	var drawn: Array[String] = await _drawn_on_all_pages("IT-MR-01")
	assert_array(drawn).is_equal(registered)
	print("IT_MR_01 registered=%s drawn=%s" % [str(registered), str(drawn)])
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).is_empty()
	# 순서 규칙(여러 루트)
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	var w2_id: String = String(P4Shell.w2())
	await _open([P4Shell.W1_ROOT, VALID_ROOT], {"module_filter": ["adventure_island", w2_id, "alpha_world", "beta_world"]},
			FileAccess.get_file_as_string(SAVE_S10))
	var ordered: Array[String] = []
	for w2: RegisteredWorld in _p.services().worlds.list_worlds():
		ordered.append(String(w2.module_id))
	assert_array(ordered).override_failure_message(str(_p.services().modules.get_report().to_dict())).is_equal(
			["adventure_island", "beta_world", "alpha_world", w2_id])
	assert_bool(await _p.to_world_map()).is_true()
	assert_array(_card_ids()).is_equal(ordered)
	assert_array(_screen_card_ids("IT-MR-01 ordered")).is_equal(ordered)
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id IT-MR-02
## (P5-I 원형 — VR-4) 실제 W1 ↔ **실제 W2**(res://modules/robo_factory — 해금 = 저장 견본 p4_w1_through_s10: W1 s10 완료). W1 진입 → 허브 인스턴스·마커 확인 →
## W2 진입: W2 허브 = 그 모듈 manifest entry_scene(파일에서 읽은 경로 — 레지스트리 값과 같음) · W2 world.json NPC 앵커 마커가 모두 그 허브에 ·
## W1 entry_scene 경로 ResourceLoader.has_cached = false(B5-E6), ResourceManager world:adventure_island 범위 비어 있음
func test_enter_world_loads_hub_then_releases() -> void:
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	await _open([P4Shell.W1_ROOT], {}, FileAccess.get_file_as_string(SAVE_S10))
	var s: AppServices = _p.services()
	assert_bool(s.world_manager.can_enter(P4Shell.w2())).override_failure_message(str(s.world_manager.check_enter(P4Shell.w2()).to_dict())).is_true()
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	var hub: WorldHubController = _p.hub()
	var content: Node3D = hub.get_content()
	assert_object(content).is_not_null()
	assert_str(content.scene_file_path).is_equal(W1_ENTRY)
	for m: String in ["PlayerSpawn", "NpcLumi", "NpcBau", "NpcSol", "MissionBoard"]:
		assert_object(content.find_child(m, true, false)).override_failure_message("marker %s" % m).is_not_null()
	var spawn: Node3D = content.find_child("PlayerSpawn", true, false) as Node3D
	assert_vector(hub.get_spawn_transform().origin).is_equal_approx(spawn.global_position, Vector3.ONE * 0.001)   # Core 노드가 마커에
	assert_vector(hub.get_player().global_position).is_equal_approx(spawn.global_position, Vector3.ONE * 0.05)
	assert_object(hub.get_node_or_null(^"HookHost") as HookHost).is_not_null()                         # §7.2 HookHost — 허브마다
	assert_array(Array(s.assets.list_scope(AssetLoaderPort.world_scope(P4Shell.W1)))).contains([W1_ENTRY])
	assert_str(String(s.game.get_current_world_id())).is_equal(String(P4Shell.W1))
	assert_dict(s.save.get_progress_view().get_last_location()).contains_key_value("world_id", "adventure_island")   # GM-5
	# → 월드맵 → W2
	var w2_entry: String = s.world_manager.get_entry_scene_path(P4Shell.w2())   # 레지스트리 entry_scene(P5-T — 상수 경로 아님)
	var w2_dir: String = TestModuleRoots.REAL_ROOT.path_join(String(P4Shell.w2()))
	var w2_man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(w2_dir.path_join("manifest.json"))) as Dictionary
	assert_str(w2_entry).is_equal(w2_dir.path_join(String(w2_man.get("entry_scene", ""))))           # 원형 = 실제 W2 모듈 파일
	assert_bool(await _p.enter_world(P4Shell.w2())).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	assert_str(_p.hub().get_content().scene_file_path).is_equal(w2_entry)
	var w2_world: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(w2_dir.path_join(String(w2_man.get("world_file", "world.json"))))) as Dictionary
	var anchors: Array[String] = []
	for npc: Variant in w2_world.get("npcs", []):
		anchors.append(String((npc as Dictionary).get("hub_anchor", "")))
	assert_array(anchors).override_failure_message("W2 world.json has no NPC anchors").is_not_empty()
	for a: String in anchors:
		assert_object(_p.hub().get_content().find_child(a, true, false)).override_failure_message("W2 marker %s" % a).is_not_null()
	print("IT_MR_02 w2=%s entry=%s anchors=%s" % [P4Shell.w2(), w2_entry, str(anchors)])
	assert_bool(is_instance_valid(hub)).is_false()
	assert_array(Array(s.assets.list_scope(AssetLoaderPort.world_scope(P4Shell.W1)))).is_empty()
	assert_bool(ResourceLoader.has_cached(W1_ENTRY)).override_failure_message("W1 hub scene still cached after entering W2").is_false()
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id IT-MR-03
## (P5-I 원형 — VR-4) 실제 W1 ↔ **실제 W2** 왕복 10회(headless, 월드맵 경유 T5·T6): W1 허브 검사점 node_count 같음(2회차부터), 고아 0,
## static_mem 증가 ≤ 8 MiB(PERFORMANCE_PLAN §1.1 — 한도 그대로. 실제 W2 허브는 견본보다 무겁다: 소품 생성기·컨베이어 — 값은 IT_MR_03 줄)
func test_world_round_trips_stable() -> void:
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	await _open([P4Shell.W1_ROOT], {}, FileAccess.get_file_as_string(SAVE_S10))
	var nodes: Array[int] = []
	var orphans: Array[int] = []
	var mem: Array[int] = []
	var orphans0: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for rnd: int in range(10):
		assert_bool(await _p.enter_world(P4Shell.w2())).override_failure_message("round %d W2 %s" % [rnd, _p.transitions]).is_true()
		assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message("round %d W1 %s" % [rnd, _p.transitions]).is_true()
		await _p.sh.frames(3)
		nodes.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		orphans.append(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)))
		mem.append(int(Performance.get_monitor(Performance.MEMORY_STATIC)))
	print("IT_MR_03 nodes=%s orphans=%s static_mem=%s" % [nodes, orphans, mem])
	for i: int in range(2, nodes.size()):
		assert_int(nodes[i]).override_failure_message("round %d node_count %s" % [i + 1, nodes]).is_equal(nodes[1])
	for o: int in orphans:
		assert_int(o).override_failure_message("orphans %s (start %d)" % [orphans, orphans0]).is_less_equal(orphans0)
	assert_int(mem[-1] - mem[1]).override_failure_message("static_mem grew %d bytes" % (mem[-1] - mem[1])).is_less_equal(8 * 1024 * 1024)
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id IT-MR-04
## 부팅 뒤 레지스트리는 얼어 있다: register() = registry_frozen(아무것도 바뀌지 않음) · discover_all 두 번째 = 첫 보고(WARN) · 조회는 그대로.
## 화면은 읽기 전용 조회만: presentation(조립·App 밖)에 등록·동결·발견 호출 0(정적 — 메서드 이름 기준, R-19와 같은 잡는 법)
func test_registry_frozen_after_boot() -> void:
	await _open([P4Shell.W1_ROOT])
	var s: AppServices = _p.services()
	assert_bool(s.worlds.is_frozen()).is_true()
	var before: int = s.worlds.world_count()
	var copy := RegisteredWorld.new()
	copy.module_id = &"intruder_world"
	copy.manifest = s.worlds.get_world(P4Shell.W1).manifest
	copy.world = s.worlds.get_world(P4Shell.W1).world
	assert_bool(s.worlds.register(copy).has_error_code(&"registry_frozen")).is_true()
	assert_int(s.worlds.world_count()).is_equal(before)
	assert_bool(s.worlds.has_world(&"intruder_world")).is_false()
	var first: ModuleLoadReport = s.modules.get_report()
	assert_object(s.modules.discover_all()).is_same(first)
	assert_int(_p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")).is_equal(1)
	assert_object(s.worlds.get_world(P4Shell.W1)).is_not_null()
	assert_int(s.worlds.list_stages(P4Shell.W1).size()).is_equal(12)
	# 정적: 화면·허브·월드맵 코드가 레지스트리를 바꾸지 않는다
	var re := RegEx.create_from_string("\\b(worlds\\.register|worlds\\.freeze|discover_all)\\s*\\(")
	var hits: Array[String] = []
	for path: String in _gd_files("res://presentation"):
		if path.begins_with("res://presentation/app/"):
			continue                                             # 조립 루트·App(부팅) — R-2 예외 자리
		var text: String = FileAccess.get_file_as_string(path)
		for m: RegExMatch in re.search_all(text):
			hits.append("%s: %s" % [path, m.get_string()])
	assert_array(hits).override_failure_message("\n".join(hits)).is_empty()


## @test-id IT-MR-05
## R3-E1 원본(AnimationPlayer autoplay + method 트랙 /root/BokoFixtureVictim · AnimationTree advance_expression — MT-180과 같은 내용, 씬 텍스트 =
## P4-K 견본 scenes_exec/exec_world/scenes/hub.tscn)을 엔트리 씬으로 가진 **고정 견본 모듈 루트**(tests/fixtures/modules/p4_exec — 씬 밖은 깨끗한 모듈:
## 견본 W2를 이름만 바꾼 것, 메모 N-G09) + **실제 /root에 표지 노드**를 둔 채 디버그 프로필로 부팅 → 메인 메뉴 → 월드맵: 그 모듈 quarantined ·
## 월드맵 카드 0 · 보고서 코드 집합 = MT-180 기대 코드 집합 · 표지 메타 0 · 그 씬 경로 has_cached false(로드 0) · BokoLog ERROR = 격리 기록만
func test_r3_scriptless_scene_never_executes_on_real_tree() -> void:
	var victim := Node3D.new()
	victim.name = "BokoFixtureVictim"
	get_tree().root.add_child(victim)
	var hub_path: String = EXEC_ROOT + "/exec_world/scenes/hub.tscn"
	await _open([EXEC_ROOT])
	var s: AppServices = _p.services()
	assert_bool((s.platform as FakePlatform).debug_build).is_true()
	assert_str(String(s.modules.get_record(&"exec_world").report_status())).is_equal("quarantined")
	assert_array(_record_codes(&"exec_world")).is_equal(MT180_CODES)
	assert_bool(s.worlds.has_world(&"exec_world")).is_false()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(await _p.to_world_map()).is_true()
	assert_array(_card_ids()).is_empty()
	assert_array(_screen_card_ids("IT-MR-05")).is_empty()
	await _p.sh.frames(5)
	for key: StringName in [&"pwned_by_method_track", &"pwned_by_expression"]:
		assert_bool(victim.has_meta(key)).override_failure_message("code ran outside the scene: %s" % key).is_false()
	assert_bool(ResourceLoader.has_cached(hub_path)).override_failure_message("quarantined scene was loaded").is_false()
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	for e: Dictionary in errs:
		assert_str(String(e.get("category", ""))).override_failure_message(str(e)).is_equal("module")   # 격리 기록만
	_p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")
	victim.free()


# (계획 표 밖 — P4-G 흐름) 첫 실행: 저장 없음 → T1 메인 메뉴(args first_run = true — `first_run` 화면이 등록되면 그 위에 push, P4-U) →
# 첫 실행 마침(T4 — 화면이 부르는 흐름 요청) → 첫 등록 월드(W1) 허브. 오프닝 재생 판단(첫 진입)은 허브 쪽(P4-H — 메모 N-G16)
# (P4-I1 — Queen D-084 묶음 A) 셸 기본 저장이 "첫 실행을 마친 저장"이 되어 이 시험은 빈 저장을 명시한다("first_run": true). first_run 화면이
# 화면 표에 올랐으니(P4-U) 맨 위 = first_run을 조건 없이 단언한다
func test_first_run_goes_to_first_world_hub() -> void:
	await _open([P4Shell.W1_ROOT], {"first_run": true})
	var s: AppServices = _p.services()
	assert_bool(s.game.is_first_run()).is_true()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_dict(_p.sh.scenes().get_current_route().args).is_equal({"first_run": true})
	assert_bool(_p.sh.ui().has_screen(&"first_run")).is_true()
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("first_run")
	var r: Result = s.game.finish_first_run()
	assert_bool(r.ok).is_true()
	assert_str(String((r.value as Route).world_id)).is_equal("adventure_island")
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_str(_p.hub().get_content().scene_file_path).is_equal(W1_ENTRY)
	assert_str(String(s.save.get_progress_view().get_last_location().get("world_id", ""))).is_equal("adventure_island")   # GM-5
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


func _gd_files(root: String) -> PackedStringArray:
	var out := PackedStringArray()
	var dir := DirAccess.open(root)
	if dir == null:
		return out
	for f: String in dir.get_files():
		if f.ends_with(".gd"):
			out.append(root.path_join(f))
	for d: String in dir.get_directories():
		out.append_array(_gd_files(root.path_join(d)))
	return out
