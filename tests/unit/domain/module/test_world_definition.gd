extends GdUnitTestSuite
## WorldDefinition.parse (DATA_MODEL §8 — P1 world 수준 형식 검사). 계획 ID 없음.


func _valid() -> Dictionary:
	return {
		"format": "boko.world", "schema_version": 1, "world_id": "sky_garden_min",
		"tagline_key": "sky_garden_min.world.tagline",
		"map": {"order": 5, "map_anchor": "island_5", "icon": "assets/ui/world_icon.png"},
		"unlock": {"mode": "all", "requires": [{"type": "world_completed", "world_id": "adventure_island"}]},
		"completion": {"type": "all_stages"},
		"theme": {"palette": {"sky_top": "#8fd3ff", "sky_bottom": "#e9f8ff", "tile_top": "#7bd36a", "tile_side": "#b07d4f",
				"accent": "#ffcf4a", "fog": "#dff3ff"}, "tile_style": "grass", "music": "assets/audio/music.ogg", "ambience": null},
		"hub": {"player_spawn": "PlayerSpawn", "stage_board_anchor": "MissionBoard", "presentation_hook": "hub_birds"},
		"npcs": [{"npc_id": "sky_garden_min.npc_pip", "name_key": "sky_garden_min.npc.npc_pip.name", "rig": "core.rig.npc_basic",
				"appearance": {"body_color": "#ff9e6d", "accessory": "core.mesh.acc_scarf"}, "hub_anchor": "NpcPip"}],
		"missions": [{"mission_id": "sky_garden_min.m01", "npc_id": "sky_garden_min.npc_pip",
				"title_key": "sky_garden_min.mission.m01.title", "intro_keys": ["sky_garden_min.mission.m01.intro.1"],
				"stage_ids": ["sky_garden_min.s01"], "unlock": null, "rewards": {"coins": 20}}],
		"learning_objectives": [{"objective_id": "sky_garden_min.obj_sequence", "category": "sequencing", "level": 1,
				"title_key": "sky_garden_min.obj.obj_sequence.title", "description_key": "sky_garden_min.obj.obj_sequence.desc"}],
		"cosmetics": [{"cosmetic_id": "sky_garden_min.cos_hat"}],
	}


func _parse(d: Dictionary, module_id: String = "sky_garden_min") -> Array:
	var issues: Array[SchemaIssue] = []
	var w: WorldDefinition = WorldDefinition.parse(d, issues, module_id)
	return [w, issues]


func _has(issues: Array, code: String, json_path: String = "") -> bool:
	for i: SchemaIssue in issues:
		if String(i.code) == code and (json_path == "" or i.json_path == json_path):
			return true
	return false


func test_valid_world_fields() -> void:
	var r: Array = _parse(_valid())
	var w: WorldDefinition = r[0]
	assert_array(r[1]).is_empty()
	assert_int(w.map_order).is_equal(5)
	assert_str(w.map_icon).is_equal("assets/ui/world_icon.png")
	assert_str(w.music).is_equal("assets/audio/music.ogg")
	assert_str(w.ambience).is_equal("")
	assert_str(w.hub_player_spawn).is_equal("PlayerSpawn")
	assert_int(w.npcs.size()).is_equal(1)
	assert_str(w.npcs[0].rig).is_equal("core.rig.npc_basic")
	assert_int(w.missions.size()).is_equal(1)
	assert_str(String(w.missions[0].stage_ids[0])).is_equal("sky_garden_min.s01")
	assert_int(w.learning_objectives.size()).is_equal(1)
	assert_str(String(w.cosmetic_ids[0])).is_equal("sky_garden_min.cos_hat")
	assert_bool(SchemaReader.is_always_open(w.unlock)).is_false()
	var refs: Array[Dictionary] = w.script_refs()
	assert_int(refs.size()).is_equal(1)
	assert_str(String(refs[0]["hook"])).is_equal("hub_presentation")


func test_world_id_must_equal_module_id() -> void:
	assert_bool(_has(_parse(_valid(), "other_world")[1], "WORLD_ID_MISMATCH", "$.world_id")).is_true()


func test_integer_and_required_fields() -> void:
	var d := _valid()
	(d["map"] as Dictionary)["order"] = 1.5
	assert_bool(_has(_parse(d)[1], "WORLD_NOT_INTEGER", "$.map.order")).is_true()
	var d2 := _valid()
	d2.erase("missions")
	assert_bool(_has(_parse(d2)[1], "WORLD_MISSING_FIELD", "$.missions")).is_true()
	var d3 := _valid()
	d3["learning_objectives"] = []
	assert_bool(_has(_parse(d3)[1], "WORLD_BAD_VALUE", "$.learning_objectives")).is_true()


func test_namespaces_and_ids() -> void:
	var d := _valid()
	((d["npcs"] as Array)[0] as Dictionary)["npc_id"] = "robo_factory.npc_x"
	assert_bool(_has(_parse(d)[1], "ID_FOREIGN_NAMESPACE", "$.npcs[0].npc_id")).is_true()
	var d2 := _valid()
	((d2["missions"] as Array)[0] as Dictionary)["mission_id"] = "m01"
	assert_bool(_has(_parse(d2)[1], "ID_BAD_NSID", "$.missions[0].mission_id")).is_true()


func test_unlock_spec_shape() -> void:
	var d := _valid()
	d["unlock"] = {"mode": "some", "requires": [{"type": "magic"}, {"type": "stars_total_at_least", "stars": -1}]}
	var issues: Array = _parse(d)[1]
	assert_bool(_has(issues, "WORLD_BAD_VALUE", "$.unlock.mode")).is_true()
	assert_bool(_has(issues, "WORLD_BAD_VALUE", "$.unlock.requires[0].type")).is_true()
	assert_bool(_has(issues, "WORLD_BAD_VALUE", "$.unlock.requires[1].stars")).is_true()
	var d2 := _valid()
	d2["unlock"] = {"requires": [{"type": "stage_completed"}]}
	assert_bool(_has(_parse(d2)[1], "WORLD_MISSING_FIELD", "$.unlock.requires[0].stage_id")).is_true()


func test_always_open_rule() -> void:
	assert_bool(SchemaReader.is_always_open({})).is_true()
	assert_bool(SchemaReader.is_always_open({"mode": "all", "requires": []})).is_true()
	assert_bool(SchemaReader.is_always_open({"requires": [{"type": "always"}]})).is_true()
	assert_bool(SchemaReader.is_always_open({"mode": "any", "requires": [{"type": "xp_at_least", "xp": 9}, {"type": "always"}]})).is_true()
	assert_bool(SchemaReader.is_always_open({"mode": "all", "requires": [{"type": "xp_at_least", "xp": 9}, {"type": "always"}]})).is_false()


func test_theme_and_hub_values() -> void:
	var d := _valid()
	(((d["theme"] as Dictionary)["palette"]) as Dictionary)["fog"] = "blue"
	assert_bool(_has(_parse(d)[1], "WORLD_BAD_VALUE", "$.theme.palette.fog")).is_true()
	var d2 := _valid()
	(d2["hub"] as Dictionary)["player_spawn"] = "player_spawn"
	assert_bool(_has(_parse(d2)[1], "WORLD_BAD_VALUE", "$.hub.player_spawn")).is_true()
	var d3 := _valid()
	(d3["theme"] as Dictionary)["music"] = "../x.ogg"
	assert_bool(_has(_parse(d3)[1], "SECURITY_PATH_ESCAPE", "$.theme.music")).is_true()
	var d4 := _valid()
	((d4["npcs"] as Array)[0] as Dictionary)["rig"] = "core.mesh.not_a_rig"
	assert_bool(_has(_parse(d4)[1], "WORLD_BAD_VALUE", "$.npcs[0].rig")).is_true()


## @test-id BUG-0065
## (P6-I0) theme.music = Core 음악 키 `core.music.<이름>`도 받는다(DATA_MODEL v0.7.15 §1.6 · GAME_DESIGN §9.9 — 모듈 폴더에 음악 파일 없이).
## 다른 종류의 Core 키는 전처럼 WORLD_BAD_VALUE(theme.music은 음악만). 키가 표에 있는지는 검증기(test_module_validator BUG-0065)
func test_theme_music_accepts_core_music_keys_only() -> void:
	var d := _valid()
	(d["theme"] as Dictionary)["music"] = "core.music.island"
	var got: Array = _parse(d)
	assert_bool(_has(got[1], "WORLD_BAD_VALUE", "$.theme.music")).override_failure_message(str(got[1])).is_false()
	assert_str((got[0] as WorldDefinition).music).is_equal("core.music.island")
	for bad: String in ["core.mesh.wind_bell", "core.sfx.coin"]:
		var d2 := _valid()
		(d2["theme"] as Dictionary)["music"] = bad
		var got2: Array = _parse(d2)
		assert_bool(_has(got2[1], "WORLD_BAD_VALUE", "$.theme.music")).override_failure_message(bad).is_true()
	var d3 := _valid()
	(d3["theme"] as Dictionary)["ambience"] = "core.music.island"      # ambience는 모듈 파일만(바뀌지 않음)
	assert_bool(_has(_parse(d3)[1], "WORLD_BAD_VALUE", "$.theme.ambience")).is_true()
