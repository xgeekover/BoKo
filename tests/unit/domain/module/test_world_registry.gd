extends GdUnitTestSuite
## WorldRegistry (MODULE_SYSTEM §5.3) — 등록·조회·중복 거부·freeze·정렬. 계획 ID 없음.


func _entry(module_id: String, order: int, n_stages: int = 2) -> RegisteredWorld:
	var src := InMemoryModuleSource.new()
	src.add_module(module_id, {"order": order, "stages": n_stages})
	var issues: Array[SchemaIssue] = []
	var e := RegisteredWorld.new()
	e.module_id = StringName(module_id)
	e.manifest = ModuleManifest.parse(src.get_json(module_id, "manifest.json"), issues)
	e.world = WorldDefinition.parse(src.get_json(module_id, "world.json"), issues, module_id)
	for sid: StringName in e.manifest.stage_list:
		e.stages.append(StageDefinition.parse(src.get_json(module_id, ModuleManifest.stage_file_of(sid)), issues, module_id))
	e.root = "mem://modules/" + module_id
	e.source_id = &"memory"
	e.trust_level = &"builtin"
	assert_int(SchemaIssue.count_errors(issues)).override_failure_message(str(issues)).is_equal(0)
	return e


func test_register_and_lookup() -> void:
	var reg := WorldRegistry.new()
	assert_bool(reg.register(_entry("alpha_world", 2)).ok).is_true()
	assert_bool(reg.has_world(&"alpha_world")).is_true()
	assert_int(reg.world_count()).is_equal(1)
	assert_object(reg.get_world(&"nope")).is_null()
	var stages: Array[StageDefinition] = reg.list_stages(&"alpha_world")
	assert_int(stages.size()).is_equal(2)
	assert_str(String(stages[0].stage_id)).is_equal("alpha_world.s01")
	assert_str(String(reg.get_stage_world_id(&"alpha_world.s02"))).is_equal("alpha_world")
	assert_int(reg.get_stage_index(&"alpha_world.s02")).is_equal(1)
	assert_int(reg.get_stage_index(&"alpha_world.s99")).is_equal(-1)
	assert_object(reg.get_mission(&"alpha_world.m01")).is_not_null()
	assert_str(String(reg.get_mission_for_stage(&"alpha_world.s02").mission_id)).is_equal("alpha_world.m01")
	assert_object(reg.get_npc(&"alpha_world.npc_pip")).is_not_null()
	assert_object(reg.get_objective(&"alpha_world.obj_sequence")).is_not_null()
	assert_int(reg.list_missions(&"alpha_world").size()).is_equal(1)
	assert_int(reg.list_objectives(&"alpha_world").size()).is_equal(1)
	assert_str(String(WorldRegistry.owner_of(&"alpha_world.s01"))).is_equal("alpha_world")
	assert_bool(reg.is_registered_namespace(&"alpha_world")).is_true()


func test_sorted_by_map_order_then_module_id() -> void:
	var reg := WorldRegistry.new()
	reg.register(_entry("alpha_world", 2))
	reg.register(_entry("gamma_world", 1))
	reg.register(_entry("beta_world", 1))
	var ids: Array[String] = []
	for w: RegisteredWorld in reg.list_worlds():
		ids.append(String(w.module_id))
	assert_array(ids).contains_exactly(["beta_world", "gamma_world", "alpha_world"])


func test_duplicates_are_rejected_atomically() -> void:
	var reg := WorldRegistry.new()
	reg.register(_entry("alpha_world", 1))
	var again: Result = reg.register(_entry("alpha_world", 1))
	assert_bool(again.has_error_code(&"duplicate_module")).is_true()
	# 다른 module_id인데 같은 NsId(버그 경로)를 가진 항목 — 아무것도 넣지 않는다
	var clash: RegisteredWorld = _entry("beta_world", 1)
	clash.manifest.stage_list.append(&"alpha_world.s01")
	var r: Result = reg.register(clash)
	assert_bool(r.has_error_code(&"duplicate_ns_id")).is_true()
	assert_bool(reg.has_world(&"beta_world")).is_false()
	assert_object(reg.get_stage(&"beta_world.s01")).is_null()


func test_freeze_blocks_register() -> void:
	var reg := WorldRegistry.new()
	reg.freeze()
	assert_bool(reg.is_frozen()).is_true()
	assert_bool(reg.register(_entry("alpha_world", 1)).has_error_code(&"registry_frozen")).is_true()
	assert_int(reg.world_count()).is_equal(0)


func test_filter() -> void:
	var reg := WorldRegistry.new()
	reg.register(_entry("alpha_world", 1))
	var f := WorldFilter.new()
	f.learning_category = &"loops"
	assert_array(reg.list_worlds(f)).is_empty()
	f.learning_category = &"sequencing"
	assert_int(reg.list_worlds(f).size()).is_equal(1)
	f.trust_level = &"external"
	assert_array(reg.list_worlds(f)).is_empty()
