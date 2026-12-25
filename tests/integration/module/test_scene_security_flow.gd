extends GdUnitTestSuite
## 씬·훅 보안 흐름(MODULE_SYSTEM §3.6.2 ④·⑤ · §6.2 · S-8, AR3-101 ②). P4-K.
## MT-192 ②③ = 제품 GodotModuleProbe(로드 + SceneState 재귀) · ① = 릴리스 부팅(B* 생략) → 실제 앱 셸(P4Shell — main.tscn + App.boot) 월드 진입 →
##   SceneManager 허브 입구 검사가 **제품 GodotModuleProbe**를 거쳐 인스턴스 전에 거부(입구 경로 P4-G · probe 본문 P4-K).
## MT-188 = 같은 길로 scenes_exec/exec_world(진입 씬 = R3-E1 재현). MT-080 = 제품 HookHost·ModuleScriptLoader(P4-H)로 valid_hooks/hook_demo 허브 진입 →
##   선언·참조된 훅만 만들고(텍스트 검사 뒤 로드), 허브를 떠나 퍼즐로 가면 훅 호출 0.
## 대역: TestServices/P4Shell 기본 대역(FakeClock · FakePlatform — 릴리스 시험은 debug_build = false · InMemorySaveStorage · MemoryLogSink).
## 그 밖 실물. 표지 노드 /root/BokoFixtureVictim 의 메타는 어느 시험에서도 생기면 실패. 아무것도 견본 씬을 인스턴스하지 않는다.

const P4Shell := preload("res://tests/support/p4_shell.gd")
const NE: String = "res://tests/fixtures/modules/scenes_uid/nested_exec"
const HOOKS_ROOT: String = "res://tests/fixtures/modules/valid_hooks"
const DEMO: StringName = &"hook_demo"

var _victim: Node3D


func before_test() -> void:
	_victim = Node3D.new()
	_victim.name = "BokoFixtureVictim"
	get_tree().root.add_child(_victim)


func after_test() -> void:
	for key: StringName in [&"pwned_by_method_track", &"pwned_by_expression", &"pwned_by_uid_disguise"]:
		assert_bool(_victim.has_meta(key)).override_failure_message("victim marker %s" % key).is_false()
	_victim.free()


func _rules() -> ModuleScriptRules:
	return ModuleScriptRules.from_dict(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/modules/module_script_rules.json"))).value


## 릴리스 부팅(B* 생략 — 부팅은 B만) + 제품 GodotModuleProbe 로 앱 셸을 열고 월드 진입을 시도한다 → 관찰 값. 셸은 닫는다
func _release_entry(root: String, world_id: StringName) -> Dictionary:
	var plat := FakePlatform.new()
	plat.debug_build = false
	var probe := GodotModuleProbe.new()
	var p := P4Shell.new()
	await p.open(self, {"platform": plat, "module_probe": probe}, [root])
	var s: AppServices = p.services()
	var out: Dictionary = {"boot_status": String(s.modules.get_record(world_id).report_status())}
	var hubs_before: int = p.sh.content_root().find_children("*", "WorldHubController", true, false).size()
	out["world_map"] = await p.to_world_map()
	out["accepted"] = s.game.enter_world(world_id).ok
	await p.idle()
	await p.sh.frames(3)
	out["flow"] = p.flow()
	out["hubs_added"] = p.sh.content_root().find_children("*", "WorldHubController", true, false).size() - hubs_before
	out["available"] = s.modules.is_available(world_id)
	var fails: Array[Dictionary] = []
	for i: ModuleIssue in s.modules.get_record(world_id).issues:
		if String(i.code) == "REF_ENTRY_SCENE_FAILED":
			fails.append(i.details.duplicate(true))
	out["entry_failures"] = fails
	out["probed"] = probe.loaded_paths
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")   # 같은 루트의 다른 견본 모듈 격리 기록(부팅)
	out["unconsumed"] = p.sh.mem_log.unconsumed_errors()
	await p.close()
	probe.dispose()
	return out


func _assert_rejected_before_instancing(o: Dictionary, must_have: Array[String]) -> void:
	assert_str(String(o["boot_status"])).override_failure_message("release boot must pass (B only)").is_equal("loaded")
	assert_bool(bool(o["world_map"])).is_true()
	assert_bool(bool(o["accepted"])).is_true()
	assert_int(int(o["flow"])).override_failure_message("T18 fallback to the world map").is_equal(GameState.Flow.WORLD_MAP)
	assert_int(int(o["hubs_added"])).override_failure_message("hub must never be instanced").is_equal(0)
	assert_bool(bool(o["available"])).is_false()
	assert_array(o["unconsumed"] as Array).is_empty()
	var fails: Array = o["entry_failures"]
	assert_int(fails.size()).is_equal(1)
	if fails.is_empty():
		return
	var d: Dictionary = fails[0]
	assert_str(String(d.get("reason", ""))).is_equal("scene_rules")
	var codes: Array = d.get("codes", [])
	for c: String in must_have:
		assert_bool(codes.has(c)).override_failure_message("details.codes %s must include %s" % [codes, c]).is_true()


## @test-id MT-192
func test_instanced_sub_scenes_are_checked_recursively() -> void:
	var rules := _rules()
	var probe := GodotModuleProbe.new(rules)
	# ② 깨끗한 hub.tscn 이 인스턴스한 props/prop.tscn 의 method 트랙·/root 트랙 경로 → 바깥 씬 rule_issues 에 instance_path = PropA
	var hub_text: String = FileAccess.get_file_as_string(NE + "/scenes/hub.tscn")
	assert_array(SceneTextScanner.scan("scenes/hub.tscn", hub_text, rules)).override_failure_message("hub.tscn itself is clean").is_empty()
	var hub: SceneInspection = probe.probe_scene(NE + "/scenes/hub.tscn")
	assert_bool(hub.ok).is_true()
	var by_code: Dictionary = {}
	for i: ModuleIssue in hub.rule_issues:
		by_code[String(i.code)] = i
	for code: String in ["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_PATH_ESCAPE"]:
		assert_bool(by_code.has(code)).override_failure_message("%s via instance" % code).is_true()
		if by_code.has(code):
			var mi: ModuleIssue = by_code[code]
			assert_str(String(mi.details.get("instance_path", ""))).is_equal("PropA")
			assert_str(String(mi.details.get("instance_of", ""))).is_equal(NE + "/scenes/props/prop.tscn")
	# ③ 인스턴스 사슬 깊이 9 → 깊이 8 을 넘는 곳에서 멈추고 SECURITY_SCENE_FORBIDDEN_PROPERTY(what = instance depth) — 검증기는 멈추지 않는다(I-8)
	var t0: int = Time.get_ticks_msec()
	var deep: SceneInspection = probe.probe_scene(NE + "/scenes/deep.tscn")
	assert_int(Time.get_ticks_msec() - t0).is_less(5000)
	var depth_issues: Array = deep.rule_issues.filter(func(i: ModuleIssue) -> bool:
			return String(i.code) == "SECURITY_SCENE_FORBIDDEN_PROPERTY" and String(i.details.get("what", "")) == "instance depth")
	assert_int(depth_issues.size()).is_equal(1)
	assert_int(String((depth_issues[0] as ModuleIssue).details.get("instance_path", "")).split("/").size()) \
			.is_equal(GodotModuleProbe.MAX_INSTANCE_DEPTH + 1)
	probe.dispose()
	# ① 릴리스 부팅(B* 생략 — 진입 씬 hub.tscn 은 깨끗, 위반은 인스턴스된 props/prop.tscn 안) → 월드 진입 재확인(R)이 인스턴스 전에 거부.
	#   instance_path(PropA)는 ② 프로브 결과에 있다 — SceneManager 입구 오류는 codes 만 옮긴다(메모 CR-K8)
	var o: Dictionary = await _release_entry("res://tests/fixtures/modules/scenes_uid", &"nested_exec")
	_assert_rejected_before_instancing(o, ["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_PATH_ESCAPE"])


## @test-id MT-188
## 월드 진입 재확인(R — §3.6.2 ⑤): 릴리스 builtin 부팅은 B* 를 건너뛰므로 실행 가능한 데이터 씬(exec_world 진입 씬 = R3-E1 재현)이 부팅을 통과한다 →
## 월드 진입 때 SceneManager 입구 검사가 제품 GodotModuleProbe 로 인스턴스 **전에** 거부 → REF_ENTRY_SCENE_FAILED(reason scene_rules, codes ⊇
## {METHOD_TRACK, EXPRESSION}) · 월드맵 복귀 · 이번 실행 unavailable · 표지 0 · 허브 노드 0
func test_world_entry_recheck_rejects_executable_scene_before_instancing() -> void:
	var o: Dictionary = await _release_entry("res://tests/fixtures/modules/scenes_exec", &"exec_world")
	_assert_rejected_before_instancing(o, ["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_EXPRESSION"])
	# 같은 관문을 월드맵(섬 모형 — BUG-0143)이 먼저, 들어갈 때 한 번 더 지난다: 본 씬은 그 진입 씬 하나뿐
	assert_bool((o["probed"] as PackedStringArray).is_empty()).is_false()
	for path: String in (o["probed"] as PackedStringArray):
		assert_str(path).override_failure_message("the probe loaded (never instanced) only the entry scene") \
				.is_equal("res://tests/fixtures/modules/scenes_exec/exec_world/scenes/hub.tscn")


## RA-06(P4-FS — R-α): 허브 입구 "로드 전 관문"은 런타임에서도 **진입 씬 load() 전**이어야 한다 — 예전 순서는 SceneManager S3(진입 씬 request_async)가
## 먼저 로드하고 S5에서야 프로브를 불렀다. 견본 entry_exec(tests/fixtures/modules_text/entry_repo — .gdignore): 릴리스 부팅(B만)을 통과하는 진입 씬
## 루트 노드에 값 `Resource("…/load_victim.gd")`(E-K1 — 씬 로드 때 그 스크립트를 로드해 정적 초기화가 돈다). 고친 순서 = 텍스트 관문·프로브 → (통과 시)
## S3 로드 → S5 마커 확인. 정적 초기화 표지 파일이 한 번도 생기지 않고, 프로브도 그 씬을 로드하지 않으며(텍스트 관문에서 멈춤) 자원 관리자도 요청하지 않는다.
## 같은 관문이 RA-01 `.remap` 씬(remap_repo/remap_scene — 부팅이 이미 격리하므로 관문 함수를 직접)도 로드 전에 멈춘다.
func test_hub_entry_gate_runs_before_the_entry_scene_is_loaded() -> void:
	var entry_root: String = "res://tests/fixtures/modules_text/entry_repo/modules"
	var victim: String = "res://tests/fixtures/modules_text/entry_repo/load_victim.gd"
	var marker: String = "user://boko_fs_ra06_entry.marker"
	assert_bool(FileAccess.file_exists(marker)).override_failure_message("marker left from an earlier run").is_false()
	var o: Dictionary = await _release_entry(entry_root, &"entry_exec")
	assert_str(String(o["boot_status"])).override_failure_message("release boot (B only) passes this module").is_equal("loaded")
	assert_bool(bool(o["accepted"])).is_true()
	assert_int(int(o["flow"])).override_failure_message("T18 fallback to the world map").is_equal(GameState.Flow.WORLD_MAP)
	assert_int(int(o["hubs_added"])).is_equal(0)
	assert_array(o["unconsumed"] as Array).is_empty()
	var fails: Array = o["entry_failures"]
	assert_int(fails.size()).is_equal(1)
	if fails.size() == 1:
		assert_str(String((fails[0] as Dictionary).get("reason", ""))).is_equal("probe_failed")
		assert_str(String((fails[0] as Dictionary).get("probe_code", ""))).is_equal("scene_load_unsafe")
	assert_bool(FileAccess.file_exists(marker)).override_failure_message("the entry scene was loaded before the gate (static init ran)") \
			.is_false()
	assert_bool(ResourceLoader.has_cached(victim)).is_false()
	assert_array(Array(o["probed"])).override_failure_message("the probe's text gate stops before its own load").is_empty()
	# 같은 관문(SceneManager 정적 보조 — 제품 GodotModuleProbe): `.remap` 진입 씬(RA-01)도 로드 전에 거부
	var probe := GodotModuleProbe.new(_rules())
	var err: BokoError = SceneManager.check_hub_entry_before_load(
			"res://tests/fixtures/modules_text/remap_repo/modules/remap_scene/scenes/hub.tscn", probe)
	assert_object(err).is_not_null()
	if err != null:
		assert_str(String(err.code)).is_equal("probe_failed")
	assert_array(Array(probe.loaded_paths)).is_empty()
	probe.dispose()
	assert_bool(FileAccess.file_exists("user://boko_fs_ra01_scene.marker")).is_false()


## @test-id MT-080
## 훅 3종을 선언·참조하는 정상 모듈(valid_hooks/hook_demo): 제품 HookHost + ModuleScriptLoader 로 허브 진입 → 선언·참조된 허브 훅만 만든다(텍스트 검사 뒤
## 로드 — 컷신·대화 훅은 쓰일 때까지 로드 0, 선언 안 된 script_id 는 로드 0 + HOOK_LOAD_FAILED) · 허브를 떠나 퍼즐로 가면 훅 호출 0(호출 기록) ·
## 실제 앱 흐름(허브 → 퍼즐)에서 퍼즐 동안 HookHost 노드 0
func test_only_declared_hooks_are_created_and_puzzle_mode_calls_none() -> void:
	var clock := FakeClock.new()
	var sink := MemoryLogSink.new()
	var services: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": clock, "log": sink,
			"config": TestServices.default_config("user://test/k_mt080/"), "module_sources": [ResModuleSource.new(HOOKS_ROOT)]})
	services.localization.load_core_catalogs()
	services.settings.load_or_default()
	services.modules.discover_all()
	services.save.load_or_create()
	assert_bool(services.worlds.has_world(DEMO)).override_failure_message("hook_demo must register").is_true()
	var world: WorldDefinition = services.worlds.get_world(DEMO).world
	var root := Node3D.new()
	for n: String in ["PlayerSpawn", "NpcOtto", "MapTower"]:
		var m := Marker3D.new()
		m.name = n
		root.add_child(m)
	add_child(root)
	var host := HookHost.new()
	host.setup(services, null)
	add_child(host)
	host.run_hub_entered(world, root)
	var hub_fx: String = HOOKS_ROOT + "/hook_demo/scripts/hub_fx.gd"
	assert_array(Array(host.get_loader().get_loaded_paths())).override_failure_message("only the referenced hub hook is loaded") \
			.is_equal([hub_fx])
	assert_array(Array(host.get_loader().get_scanned_paths())).is_equal([hub_fx])
	var methods: Array = host.get_call_log().map(func(c: Dictionary) -> String: return "%s.%s" % [c["script_id"], c["method"]])
	assert_array(methods).is_equal(["hub_fx.on_hub_entered"])
	clock.advance(600)
	host.tick()                                   # 허브에 있는 동안 예약 콜백은 돈다(대조)
	assert_int(host.get_call_log().size()).is_greater(1)
	# 허브를 떠남(퍼즐 진입 — SceneManager가 허브를 내리며 release_all) → 예약 취소 · 이후 시간이 흘러도 호출 0
	host.release_all()
	var after_release: int = host.get_call_log().size()   # on_hub_exiting 1회까지
	clock.advance(10000)
	host.tick()
	host.tick()
	assert_int(host.get_call_log().size()).override_failure_message("no hook calls after leaving the hub").is_equal(after_release)
	# 선언 안 된 script_id 를 허브가 참조하면 로드 0 + HOOK_LOAD_FAILED(그 훅만 끄고 허브는 그대로)
	world.hub_presentation_hook = &"ghost_hook"
	var host2 := HookHost.new()
	host2.setup(services, null)
	add_child(host2)
	host2.run_hub_entered(world, root)
	assert_array(Array(host2.get_loader().get_loaded_paths())).is_empty()
	assert_array(Array(host2.get_loader().get_scanned_paths())).is_empty()
	assert_bool(host2.is_script_disabled(DEMO, &"ghost_hook")).is_true()
	world.hub_presentation_hook = &"hub_fx"
	sink.consume(BokoLog.Level.WARN, &"module")
	sink.consume(BokoLog.Level.ERROR, &"module")
	assert_array(sink.unconsumed_errors()).is_empty()
	host.free()
	host2.free()
	root.free()
	(services.translation as GodotTranslationAdapter).clear()
	services.dispose()
	# 실제 앱 흐름: 허브(훅 생성·호출) → 퍼즐 — 퍼즐 동안 HookHost 노드 0(퍼즐 모드는 어떤 훅도 부르지 않는다 — S-8)
	var p := P4Shell.new()
	await p.open(self, {}, [HOOKS_ROOT])
	assert_bool(p.services().progression.mark_world_entered(DEMO)).is_true()   # 오프닝 컷신은 이 시험 대상이 아님
	assert_bool(await p.enter_world(DEMO)).override_failure_message("hook_demo hub").is_true()
	var hosts: Array[Node] = p.sh.content_root().find_children("*", "HookHost", true, false)
	assert_int(hosts.size()).is_equal(1)
	if hosts.size() == 1:
		var live: HookHost = hosts[0] as HookHost
		assert_array(live.get_call_log().map(func(c: Dictionary) -> String: return String(c["method"]))).contains(["on_hub_entered"])
	assert_bool(await p.enter_stage(&"hook_demo.s01")).override_failure_message("puzzle").is_true()
	assert_int(p.flow()).is_equal(GameState.Flow.PUZZLE)
	await p.sh.frames(3)
	assert_int(get_tree().root.find_children("*", "HookHost", true, false).size()).override_failure_message("HookHost in puzzle mode") \
			.is_equal(0)
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	var errs: Array[Dictionary] = p.sh.mem_log.unconsumed_errors()
	await p.close()
	assert_array(errs).is_empty()


## BUG-0143: 월드맵의 섬 모형은 허브 씬에서 자리를 읽는다 — 그 전에 허브 입구와 같은 관문을 지난다. 로드만 해도 코드가 도는 씬(entry_exec)을 가진 섬이
## 등록된 채 월드맵을 열어도 그 코드가 돌지 않고, 섬은 자리 없이 꾸며져 지도에 선다
## @test-id BUG-0143
func test_world_map_models_pass_the_entry_gate_before_reading_a_hub_scene() -> void:
	var victim: String = "res://tests/fixtures/modules_text/entry_repo/load_victim.gd"
	var marker: String = "user://boko_fs_ra06_entry.marker"
	assert_bool(FileAccess.file_exists(marker)).override_failure_message("marker left from an earlier run").is_false()
	var plat := FakePlatform.new()
	plat.debug_build = false
	var probe := GodotModuleProbe.new()
	var p := P4Shell.new()
	await p.open(self, {"platform": plat, "module_probe": probe}, ["res://tests/fixtures/modules_text/entry_repo/modules"])
	assert_bool(await p.to_world_map()).is_true()
	await p.sh.frames(3)
	var maps: Array[Node] = get_tree().get_nodes_in_group(WorldMap3D.GROUP)
	assert_int(maps.size()).is_equal(1)
	assert_object((maps[0] as WorldMap3D).get_island(&"entry_exec")).override_failure_message("the island still stands on the map").is_not_null()
	assert_bool(FileAccess.file_exists(marker)).override_failure_message("opening the map ran the module's code").is_false()
	assert_bool(ResourceLoader.has_cached(victim)).is_false()
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")
	await p.close()
	probe.dispose()
