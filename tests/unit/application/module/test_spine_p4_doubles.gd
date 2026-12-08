extends GdUnitTestSuite
## P4 척추(단계 1 P4-S) — Script Hook 기반 클래스(ARCHITECTURE §5.12.1·§5.12.2 완성본)와 새 시험 도우미(MODULE_SYSTEM §12.2:
## FakeModuleProbe · FlakyHeadlessRunner · ModuleFixturePatcher · raw_dir_module_source)의 단순 동작 확인. 계획 ID 없음(`@test-id` 없음).
## 대역 자체를 시험한다 — 제품 경로 통과로 세지 않는다. HeadlessRunner·BoardSimulation·블록 표·메커닉 표는 실물.

const P := preload("res://tests/support/program_builder.gd")
const RawDir := preload("res://tests/support/raw_dir_module_source.gd")
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const VALID_ROOT: String = "res://tests/fixtures/modules/valid"


func _blocks() -> BlockRegistry:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog(j.data).ok).is_true()
	return reg


func test_hook_bases_are_abstract_and_report_their_kind() -> void:
	var bases: Dictionary = {
		"res://presentation/module_hooks/hooks/module_script_hook.gd": "",
		"res://presentation/module_hooks/hooks/hub_presentation_hook.gd": "hub_presentation",
		"res://presentation/module_hooks/hooks/cutscene_hook.gd": "cutscene",
		"res://presentation/module_hooks/hooks/npc_dialogue_hook.gd": "npc_dialogue",
		"res://presentation/module_hooks/facades/hub_facade.gd": "",
		"res://presentation/module_hooks/facades/cutscene_facade.gd": "",
		"res://presentation/module_hooks/facades/dialogue_facade.gd": "",
	}
	for path: String in bases.keys():
		var sc: GDScript = load(path)
		assert_object(sc).override_failure_message(path).is_not_null()
		assert_bool(sc.is_abstract()).override_failure_message(path).is_true()   # 모듈 스크립트·HookHost 구현이 상속해야 쓴다
	# 3종 기반은 ModuleScriptHook을 잇고 get_hook_kind만 구현(경로 사슬 — S-5가 비교하는 것)
	for path2: String in bases.keys():
		var kind: String = bases[path2]
		if kind.is_empty():
			continue
		var sc2: GDScript = load(path2)
		assert_str(sc2.get_base_script().resource_path).is_equal("res://presentation/module_hooks/hooks/module_script_hook.gd")
		var m: Array = sc2.get_script_method_list().filter(func(d: Dictionary) -> bool: return d["name"] == "get_hook_kind")
		assert_bool(m.is_empty()).is_false()
	# 기본 구현(빈 메서드)이 있는 훅 메서드 — 모듈 스크립트가 덮어쓰지 않아도 된다
	var hub_methods: Array = (load("res://presentation/module_hooks/hooks/hub_presentation_hook.gd") as GDScript).get_script_method_list().map(
			func(d: Dictionary) -> String: return String(d["name"]))
	assert_array(hub_methods).contains(["on_hub_entered", "on_progress_changed", "on_hub_exiting"])


func test_views_are_plain_values() -> void:
	var v := HubProgressView.new()
	assert_str(String(v.world_id)).is_empty()
	assert_bool(v.world_completed).is_false()
	assert_int(v.stages_completed + v.stages_total).is_equal(0)
	assert_int(v.missions_completed.size()).is_equal(0)
	var c := CutsceneContext.new()
	c.trigger = &"world_intro"
	assert_str(String(c.trigger)).is_equal("world_intro")


func test_fake_module_probe_returns_injected_results_and_records_calls() -> void:
	var probe := FakeModuleProbe.new()
	assert_bool(probe.probe_scene("mem://modules/x/scenes/hub.tscn").ok).is_true()   # 기본 = 통과
	probe.set_scene("mem://modules/x/scenes/bad.tscn", false)
	assert_bool(probe.probe_scene("mem://modules/x/scenes/bad.tscn").ok).is_false()
	var ok_script: HookScriptProbe = probe.probe_hook_script("mem://modules/x/scripts/a.gd", "res://b.gd")
	assert_bool(ok_script.loaded and ok_script.extends_base and ok_script.can_instantiate and not ok_script.is_abstract).is_true()
	probe.set_hook_script("mem://modules/x/scripts/bad.gd", true, false)
	assert_bool(probe.probe_hook_script("mem://modules/x/scripts/bad.gd", "res://b.gd").extends_base).is_false()
	assert_int(probe.count(&"probe_scene")).is_equal(2)
	assert_int(probe.count(&"probe_hook_script")).is_equal(2)
	assert_str(String(probe.calls[1]["base_path"])).is_equal("")
	assert_str(String(probe.calls[2]["base_path"])).is_equal("res://b.gd")


func test_flaky_runner_changes_events_from_the_second_world_only() -> void:
	var mech: MechanicRegistry = BoardFixtures.core_mechanics()
	var stage: StageDefinition = BoardFixtures.stage(["E→ . G"], [{"type": "reach"}])
	assert_object(stage).is_not_null()
	var runner := FlakyHeadlessRunner.new(_blocks(), mech)
	var move := Command.new()
	move.seq = 1
	move.command = &"move"
	move.args = {"direction": &"forward"}
	var w1: ProgramWorldPort = runner._make_world(stage).value
	var w2: ProgramWorldPort = runner._make_world(stage).value
	var e1: Array = w1.apply_command(move).events
	var e2: Array = w2.apply_command(move).events
	assert_int(e2.size()).is_equal(e1.size() + 1)
	assert_str(JSON.stringify((e2[e2.size() - 1] as SimulationEvent).to_dict())).is_not_equal(
			JSON.stringify((e2[e2.size() - 2] as SimulationEvent).to_dict()))   # seq + 1
	assert_dict(w2.snapshot().to_dict()).is_equal(w1.snapshot().to_dict())   # 보드 상태는 같다 — 이벤트 열만 다르다
	# 제품 run 경로도 그대로 돈다(두 번째 run = 감싼 월드)
	var flaky := FlakyHeadlessRunner.new(_blocks(), mech)
	var prog: ProgramModel = P.program(P.main([P.move(2)]))
	var r1: RunReport = flaky.run(stage, prog, null)
	var r2: RunReport = flaky.run(stage, prog, null)
	assert_int(flaky.run_count).is_equal(2)
	assert_str(String(r1.ended_by)).is_equal(String(r2.ended_by))
	assert_int(r2.commands_executed).is_equal(r1.commands_executed)


func test_fixture_patcher_loads_a_module_and_applies_rfc6902_patches() -> void:
	var base: String = VALID_ROOT + "/alpha_world"
	var src: InMemoryModuleSource = ModuleFixturePatcher.load_base(base)
	assert_bool(src.raw_file_exists(src.path_of("alpha_world", "manifest.json"))).is_true()
	assert_bool(src.raw_file_exists(src.path_of("alpha_world", "stages/s01.json"))).is_true()
	assert_bool(src.resource_exists(src.path_of("alpha_world", "assets/ui/thumbnail.png"))).is_true()
	assert_bool(src.resource_exists(src.path_of("alpha_world", "scenes/hub.tscn"))).is_true()
	assert_bool(src.raw_file_exists(src.path_of("alpha_world", "assets/ui/thumbnail.png.import"))).is_false()
	var r: Result = ModuleFixturePatcher.apply(src, "alpha_world", [
		{"op": "replace", "file": "world.json", "path": "/hub/player_spawn", "value": "Start"},
		{"op": "add", "file": "world.json", "path": "/hub/props", "value": []},
		{"op": "add", "file": "world.json", "path": "/hub/props/-", "value": {"marker": "Tower", "asset": "core.mesh.rock", "collide": true}},
		{"op": "remove", "file": "world.json", "path": "/hub/stage_board_anchor"},
		{"op": "raw_text", "file": "locales/ko.json", "text": "{ \"broken\": "},
	])
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var w: Dictionary = src.get_json("alpha_world", "world.json")
	assert_str(String(w["hub"]["player_spawn"])).is_equal("Start")
	assert_bool((w["hub"] as Dictionary).has("stage_board_anchor")).is_false()
	assert_int((w["hub"]["props"] as Array).size()).is_equal(1)
	assert_str(src.files[src.path_of("alpha_world", "locales/ko.json")]).is_equal("{ \"broken\": ")
	assert_bool(String(src.files[src.path_of("alpha_world", "world.json")]).contains("\"schema_version\": 1,")).is_true()   # 정수 그대로(1.0 아님)
	# 없는 대상·틀린 연산 = 실패(패치 차례 args.index)
	var bad: Result = ModuleFixturePatcher.apply(src, "alpha_world", [
		{"op": "replace", "file": "world.json", "path": "/hub/no_such_key", "value": 1}])
	assert_bool(bad.has_error_code(&"patch_invalid")).is_true()
	assert_bool(ModuleFixturePatcher.apply(src, "alpha_world", [{"op": "move", "file": "world.json"}]).ok).is_false()
	assert_object(ModuleFixturePatcher.patched(base, [{"op": "remove", "file": "nope.json", "path": "/a"}])).is_null()
	assert_object(ModuleFixturePatcher.patched(base, [], "renamed")).is_not_null()


func test_raw_dir_source_lists_and_reads_without_the_resource_loader() -> void:
	var src: ModuleSourcePort = RawDir.new(VALID_ROOT)
	assert_str(src.get_root()).is_equal(VALID_ROOT)
	assert_array(Array(src.list_module_dirs())).is_equal([VALID_ROOT + "/alpha_world", VALID_ROOT + "/beta_world"])
	var jsons: PackedStringArray = src.list_files(VALID_ROOT + "/alpha_world", PackedStringArray(["json"]), true)
	assert_array(Array(jsons)).contains([VALID_ROOT + "/alpha_world/manifest.json", VALID_ROOT + "/alpha_world/stages/s01.json"])
	for p: String in jsons:
		assert_bool(p.ends_with(".json")).is_true()
	var all_top: PackedStringArray = src.list_files(VALID_ROOT + "/alpha_world", PackedStringArray(), false)
	assert_array(Array(all_top)).is_equal([VALID_ROOT + "/alpha_world/manifest.json", VALID_ROOT + "/alpha_world/world.json"])
	var rr: TextReadResult = src.read_text(VALID_ROOT + "/alpha_world/manifest.json", 262144)
	assert_str(String(rr.status)).is_equal("ok")
	assert_bool(rr.text.contains("\"format\"")).is_true()
	assert_bool(src.resource_exists(VALID_ROOT + "/alpha_world/assets/ui/thumbnail.png")).is_true()
	assert_str(String(src.read_text("res://project.godot", 1000).status)).is_equal("not_found")   # 루트 밖
	assert_array(Array(src.list_files("res://core", PackedStringArray(), true))).is_empty()       # 루트 밖
