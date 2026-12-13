extends GdUnitTestSuite
## 포트 계약(ARCHITECTURE §5.1~§5.10·§5.8.1·§5.13·§5.14.8): 추상 여부 · 메서드 이름 · 결과 DTO 기본값. 계획 ID 없음.

const PORTS: Dictionary = {
	"res://core/domain/coding/ports/program_world_port.gd": ["sense", "apply_command", "evaluate_goals", "snapshot", "restore", "state_key"],
	"res://core/application/ports/command_presenter_port.gd": ["present", "present_outcome", "sync_to", "cancel", "set_speed", "is_alive"],
	"res://core/application/ports/save_storage_port.gd": ["read_text", "write_text_atomic", "get_fingerprint", "write_aside", "preserve_copy", "exists"],
	"res://core/application/ports/module_source_port.gd": ["get_source_id", "get_trust_level", "get_root", "list_module_dirs", "read_text", "raw_file_exists", "resource_exists", "list_files", "inspect_scene"],
	"res://core/application/ports/clock_port.gd": ["now_msec", "unix_now"],
	"res://core/application/ports/translation_port.gd": ["add_catalog", "remove_catalogs", "set_locale", "get_locale", "translate", "has_key", "loaded_locales"],
	"res://core/application/ports/platform_port.gd": ["get_os_family", "get_preferred_locale", "is_debug_build", "has_build_feature", "get_user_args", "apply_display", "get_user_data_dir_display", "get_screen_scale", "get_memory_usage_bytes", "request_quit", "acquire_instance_lock", "refresh_instance_lock", "release_instance_lock"],
	"res://core/application/ports/asset_loader_port.gd": ["resolve", "load_now", "request_async", "poll", "get_loaded", "release_scope", "list_scope", "get_load_counts", "world_scope"],
	"res://core/application/ports/log_sink_port.gd": ["write"],
	"res://core/application/ports/module_probe_port.gd": ["probe_scene", "probe_hook_script"],
	"res://core/application/ports/core_data_port.gd": ["read_core_data", "list_catalog_locales", "list_catalog_files", "read_catalog"],
	"res://core/application/ports/speech_port.gd": ["list_voices", "speak", "stop", "is_speaking"],   # P6 §5.8.1(P6-S 단계 0 — P6-AX가 더함)
}


func _method_names(script: Script) -> PackedStringArray:
	var names := PackedStringArray()
	for m: Dictionary in script.get_script_method_list():
		names.append(String(m["name"]))
	return names


func test_ports_are_abstract_with_contract_methods() -> void:
	for path: String in PORTS.keys():
		var s: GDScript = load(path)
		assert_object(s).override_failure_message(path).is_not_null()
		assert_bool(s.is_abstract()).override_failure_message("not abstract: " + path).is_true()
		var have := _method_names(s)
		for m: String in PORTS[path]:
			assert_bool(have.has(m)).override_failure_message("%s missing %s" % [path, m]).is_true()


func test_board_simulation_stub_implements_world_port() -> void:
	var sim := BoardSimulation.new()
	assert_bool(sim is ProgramWorldPort).is_true()
	assert_str(sim.state_key()).is_equal("")
	assert_int(sim.evaluate_goals().size()).is_equal(0)


func test_result_dtos_have_safe_defaults() -> void:
	assert_str(String(StorageReadResult.new().status)).is_equal("not_found")
	assert_str(String(TextReadResult.new().status)).is_equal("not_found")
	assert_str(String(InstanceLockResult.new().status)).is_equal("unavailable")
	assert_bool(SceneInspection.new().ok).is_false()
	assert_bool(HookScriptProbe.new().loaded).is_false()


func test_storage_constants_and_world_scope() -> void:
	assert_str(SaveStoragePort.FP_ABSENT).is_equal("absent")
	assert_str(SaveStoragePort.FP_UNCHECKED).is_equal("unchecked")
	assert_str(SaveStoragePort.FP_UNREADABLE).is_equal("unreadable")
	assert_int(SaveStoragePort.Copy.PRIMARY).is_equal(0)
	assert_str(String(AssetLoaderPort.SCOPE_CORE)).is_equal("core")
	assert_str(String(AssetLoaderPort.SCOPE_STAGE)).is_equal("stage")
	assert_str(String(AssetLoaderPort.world_scope(&"adventure_island"))).is_equal("world:adventure_island")


func test_program_model_stub_round_trips_draft() -> void:
	var draft := {"format": "boko.program", "schema_version": 1.0, "main": [{"node_id": "n1", "block_id": "move_forward"}]}
	var r := ProgramModel.from_dict(draft)
	assert_bool(r.ok).is_true()
	var back: Dictionary = (r.value as ProgramModel).to_dict()
	assert_dict(back).is_equal(draft)
	draft["main"] = []
	assert_int(((r.value as ProgramModel).to_dict()["main"] as Array).size()).is_equal(1)
	assert_bool(ProgramModel.from_dict({"format": "boko.save", "schema_version": 1}).ok).is_false()
	assert_bool(ProgramModel.from_dict({"format": "boko.program", "schema_version": 2}).ok).is_false()


func test_p1_stub_types_reject_empty_input() -> void:
	# StageDefinition.from_dict는 P1-D가 실제 구현(§13.0 — Queen Q-D1 승인): 빈 사전은 필드 누락으로 거부
	var sd: Result = StageDefinition.from_dict({})
	assert_bool(sd.ok).is_false()
	assert_bool(sd.has_error_code(&"STAGE_MISSING_FIELD")).is_true()
	assert_bool(sd.has_error_code(&"not_implemented")).is_false()
	# P3 척추부터 실제: 빈 한도 사전·빈 카탈로그는 형식 오류(P1에서는 not_implemented였다)
	assert_bool(ExecutionLimits.from_dict({}).has_error_code(&"limits_invalid")).is_true()
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog({}).has_error_code(&"catalog_bad_format")).is_true()
	reg.freeze()
	assert_bool(reg.is_frozen()).is_true()
