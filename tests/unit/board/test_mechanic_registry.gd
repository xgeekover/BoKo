extends GdUnitTestSuite
## P3-B — 실제 core/data/mechanics/mechanics.json(DATA_MODEL §6.4 18종) · MechanicRegistry(CE §8.2, MR-1~MR-5) · MechanicDefinition(MD-1~MD-12) ·
## CompositionRoot 등록·freeze. 계획 ID 없는 확인 시험(보드 의미는 test_board_simulation.gd의 SIM-T가 맡는다).

const MECHANICS_PATH: String = "res://core/data/mechanics/mechanics.json"
const TILES: Array[String] = ["ground", "void", "water", "wall", "goal"]
const ENTITIES: Array[String] = ["gem", "coin", "key", "package", "switch", "door", "bridge", "npc", "obstacle", "conveyor", "device",
		"fuel_cell", "timed_platform"]


func _catalog() -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(MECHANICS_PATH))).is_equal(OK)
	return j.data


func test_core_catalog_has_the_18_mechanics() -> void:
	var reg := MechanicRegistry.new()
	var r: Result = reg.register_catalog(_catalog())
	assert_bool(r.ok).override_failure_message(str(r.error)).is_true()
	var tiles: Array[String] = []
	for d: MechanicDefinition in reg.get_tiles():
		tiles.append(String(d.mechanic_id))
	var ents: Array[String] = []
	for d: MechanicDefinition in reg.get_entities():
		ents.append(String(d.mechanic_id))
		assert_str(str(d.since_core)).is_equal("0.1.0")
		assert_str(d.visual_key).is_equal("core.visual." + String(d.mechanic_id))
	assert_array(tiles).is_equal(TILES)
	assert_array(ents).is_equal(ENTITIES)
	assert_dict(reg.get_default_legend()).is_equal({".": "ground", "#": "wall", "_": "void", "~": "water", "G": "goal"})
	var cloud: MechanicDefinition = reg.get_mechanic(&"timed_platform")
	assert_object(cloud.cycle).is_not_null()
	assert_str(String(cloud.cycle.state_on)).is_equal(String(TimedPlatformRule.STATE_ON))
	assert_dict(cloud.param_defaults()).is_equal({"period": TimedPlatformRule.DEFAULT_PERIOD,
			"solid_ticks": TimedPlatformRule.DEFAULT_SOLID_TICKS, "phase": TimedPlatformRule.DEFAULT_PHASE})
	assert_object(reg.get_mechanic(&"nope")).is_null()
	assert_bool(reg.has_mechanic(&"door")).is_true()
	# 정의 왕복(to_dict → from_dict → to_dict)
	for d: MechanicDefinition in reg.get_tiles() + reg.get_entities():
		var back: Result = MechanicDefinition.from_dict(d.to_dict())
		assert_bool(back.ok).override_failure_message(String(d.mechanic_id)).is_true()
		assert_str(MsgCodec.canonical((back.value as MechanicDefinition).to_dict())).is_equal(MsgCodec.canonical(d.to_dict()))


func test_registry_rules_reject_bad_catalogs_whole() -> void:
	var bad_cases: Dictionary = {}
	var dup: Dictionary = _catalog()
	(dup["entities"] as Array).append((dup["entities"] as Array)[0].duplicate(true))
	bad_cases["mechanic_duplicate"] = dup
	var wrong_section: Dictionary = _catalog()
	(wrong_section["tiles"] as Array).append((wrong_section["entities"] as Array)[0].duplicate(true))
	bad_cases["mechanic_def_invalid"] = wrong_section
	var legend: Dictionary = _catalog()
	(legend["default_legend"] as Dictionary)["D"] = "door"
	bad_cases["catalog_bad_format"] = legend
	for code: String in bad_cases.keys():
		var reg := MechanicRegistry.new()
		var r: Result = reg.register_catalog(bad_cases[code])
		assert_bool(r.ok).override_failure_message(code).is_false()
		assert_str(String(r.error.code)).is_equal(code)
		assert_int(reg.get_tiles().size() + reg.get_entities().size()).override_failure_message(code).is_equal(0)   # 전부 아니면 전무
	var unknown_tile: Dictionary = _catalog()
	((unknown_tile["entities"] as Array)[0] as Dictionary)["allowed_tiles"] = ["lava"]
	assert_str(String(MechanicRegistry.new().register_catalog(unknown_tile).error.args["rule"])).is_equal("MR-5")
	var frozen := MechanicRegistry.new()
	frozen.freeze()
	assert_str(String(frozen.register_catalog(_catalog()).error.code)).is_equal("registry_frozen")


func test_definition_rules() -> void:
	var cloud: Dictionary = {}
	for e: Variant in _catalog()["entities"]:
		if String((e as Dictionary)["mechanic_id"]) == "timed_platform":
			cloud = e
	var with_link: Dictionary = cloud.duplicate(true)
	with_link["link"] = {"accepts_links": true, "state_when_on": "solid", "state_when_off": "gone"}
	assert_str(String(MechanicDefinition.from_dict(with_link).error.args["rule"])).is_equal("MD-12")   # cycle + link 금지
	var bad_prop: Dictionary = cloud.duplicate(true)
	(bad_prop["properties_by_state"] as Dictionary)["solid"] = {"hazard": "lava"}
	assert_str(String(MechanicDefinition.from_dict(bad_prop).error.args["rule"])).is_equal("MD-7")
	var bad_state: Dictionary = cloud.duplicate(true)
	bad_state["default_state"] = "floating"
	assert_str(String(MechanicDefinition.from_dict(bad_state).error.args["rule"])).is_equal("MD-6")
	var bad_key: Dictionary = cloud.duplicate(true)
	bad_key["name_key"] = "mod.x.name"
	assert_str(String(MechanicDefinition.from_dict(bad_key).error.args["rule"])).is_equal("MD-3")


func test_board_from_stage_rejects_unplayable_stages() -> void:
	var cases: Dictionary = {
		"STAGE_UNKNOWN_MECHANIC": BoardFixtures.stage(PackedStringArray(["E→ ."]), [], {"entities": [{"id": "x1", "type": "lava", "cell": [1, 0]}]}),
		"STAGE_CELL_OCCUPIED": BoardFixtures.stage(PackedStringArray(["E→ ."]), [], {"entities": [{"id": "g1", "type": "gem", "cell": [1, 0]},
				{"id": "g2", "type": "gem", "cell": [1, 0]}]}),
		"STAGE_ENTITY_TILE_NOT_ALLOWED": BoardFixtures.stage(PackedStringArray(["E→ _"]), [], {"entities": [{"id": "g1", "type": "gem", "cell": [1, 0]}]}),
		"STAGE_BAD_ENTITY_STATE": BoardFixtures.stage(PackedStringArray(["E→ _"]), [], {"entities": [{"id": "c1", "type": "timed_platform",
				"cell": [1, 0], "state": "solid"}]}),
		"STAGE_ACTOR_START_INVALID": BoardFixtures.stage(PackedStringArray(["E→ _"]), [], {"start": {"cell": [1, 0], "facing": "E"}}),
		"STAGE_BAD_LINK": BoardFixtures.stage(PackedStringArray(["E→ ."]), [], {"entities": [{"id": "sw", "type": "switch", "cell": [0, 0],
				"params": {"links": ["g1"]}}, {"id": "g1", "type": "gem", "cell": [1, 0]}]}),
		"STAGE_GOAL_INVALID": BoardFixtures.stage(PackedStringArray(["E→ ."]), [{"type": "fly"}]),
	}
	for code: String in cases.keys():
		var st: StageDefinition = cases[code]
		assert_object(st).override_failure_message(code).is_not_null()
		var r: Result = BoardSimulation.from_stage(st, BoardFixtures.core_mechanics())
		assert_bool(r.ok).override_failure_message(code).is_false()
		assert_str(String(r.error.code)).is_equal(code)
	# 빈 보드(from_stage 없이 new — P1 StageManager 골격): 열쇠 "" · 목표 없음 · 명령 = internal_error
	var empty := BoardSimulation.new()
	assert_str(empty.state_key()).is_equal("")
	assert_int(empty.evaluate_goals().size()).is_equal(0)
	var c := Command.new()
	c.command = &"wait"
	assert_str(String(empty.apply_command(c).failure.code)).is_equal("internal_error")


func test_composition_root_registers_and_freezes_core_mechanics() -> void:
	var s: AppServices = TestServices.build({"real_catalogs": true})
	assert_array(s.boot_errors).is_empty()
	assert_bool(s.mechanics.is_frozen()).is_true()
	assert_int(s.mechanics.get_tiles().size()).is_equal(5)
	assert_int(s.mechanics.get_entities().size()).is_equal(13)
	(s.translation as GodotTranslationAdapter).clear()   # DT-6
	s.dispose()
	# mechanics.json이 없으면 Core 버그 → boot_errors, 빈 레지스트리가 언다
	var empty: AppServices = TestServices.build({"core_data": InMemoryCoreData.new()})
	var codes: Array[String] = []
	for e: BokoError in empty.boot_errors:
		codes.append("%s:%s" % [String(e.code), String(e.args.get("file", ""))])
	assert_array(codes).contains(["core_data_missing:mechanics/mechanics.json"])
	assert_bool(empty.mechanics.is_frozen()).is_true()
	assert_int(empty.mechanics.get_tiles().size()).is_equal(0)
	empty.dispose()
