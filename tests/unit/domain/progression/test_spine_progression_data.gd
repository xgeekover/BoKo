extends GdUnitTestSuite
## P4 척추(단계 1 P4-S) — Core 데이터 5종이 실제 CoreDataLoader로 읽히고 값 객체 from_dict·to_dict 왕복이 같다 · 값 = 정본
## (GAME_DESIGN §7.3·§7.4 · DATA_MODEL §7.12·§8.4·§8.5 · MODULE_SYSTEM §6.4) · presets 이름 집합 = 코드 상수 이름 집합(Queen D-074 Q-P4-12)
## · 조립 루트가 읽어 넣는다. 계획 ID 없는 확인 시험(`@test-id` 없음). 실물만 — 대역은 "없는 파일" 경우의 InMemoryCoreData 하나.
## 보상 계산·잠금 평가는 P4-A 몫이라 보지 않는다(RW-T18이 GAME_DESIGN 표와 값을 다시 대조한다).

const CATEGORIES: Array[String] = ["sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"]


func _read(rel: String) -> Dictionary:
	var rr: TextReadResult = CoreDataLoader.new().read_core_data(rel)
	assert_str(String(rr.status)).override_failure_message(rel).is_equal("ok")
	var j := JSON.new()
	assert_int(j.parse(rr.text)).override_failure_message(rel).is_equal(OK)
	assert_int(typeof(j.data)).is_equal(TYPE_DICTIONARY)
	return j.data


func test_reward_table_reads_game_design_values_and_round_trips() -> void:
	var r: Result = RewardTable.from_dict(_read("progression/rewards.json"))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var t: RewardTable = r.value
	# GAME_DESIGN §7.4
	assert_dict(t.first_clear).is_equal({"coins": 10, "xp": 20, "items": []})
	assert_dict(t.per_new_star).is_equal({"coins": 5, "xp": 5})
	assert_dict(t.replay).is_equal({"coins": 0, "xp": 2})
	assert_dict(t.first_clear_challenge).is_equal({"coins": 30, "xp": 50, "items": []})
	assert_dict(t.per_new_star_challenge).is_equal({"coins": 10, "xp": 10})
	assert_dict(t.mission_complete).is_equal({"coins": 20, "xp": 30, "items": []})
	assert_dict(t.world_complete).is_equal({"coins": 100, "xp": 150, "items": []})
	assert_int(t.persistence_bonus_xp).is_equal(5)   # 끈기 보너스 D-073
	assert_int(t.stage_coin_value).is_equal(1)
	var back: Result = RewardTable.from_dict(t.to_dict())
	assert_bool(back.ok).is_true()
	assert_dict((back.value as RewardTable).to_dict()).is_equal(t.to_dict())
	# 꼴 위반 = 실패 코드(빈 값을 받아들이지 않는다)
	var bad: Dictionary = t.to_dict()
	bad["replay"] = {"coins": -1, "xp": 2}
	assert_bool(RewardTable.from_dict(bad).has_error_code(&"reward_table_bad_value")).is_true()
	bad = t.to_dict()
	bad.erase("persistence_bonus")
	assert_bool(RewardTable.from_dict(bad).has_error_code(&"reward_table_bad_value")).is_true()
	assert_bool(RewardTable.from_dict({"format": "boko.presets", "schema_version": 1}).has_error_code(&"reward_table_bad_format")).is_true()


func test_xp_table_follows_8L_L_minus_1_to_level_20_and_round_trips() -> void:
	var r: Result = XpTable.from_dict(_read("progression/xp_levels.json"))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var t: XpTable = r.value
	assert_int(t.max_level()).is_equal(20)
	for lv: int in range(1, 21):
		assert_int(int(t.levels[lv - 1]["xp_required"])).is_equal(8 * lv * (lv - 1))
		if lv >= 2:
			assert_int(int(t.reward_for(lv)["coins"])).override_failure_message("Lv%d" % lv).is_equal(10)
	assert_int(t.level_for(0)).is_equal(1)
	assert_int(t.level_for(15)).is_equal(1)
	assert_int(t.level_for(16)).is_equal(2)
	assert_int(t.level_for(35)).is_equal(2)     # 첫 성공 35 XP → Lv 2(GAME_DESIGN §7.3)
	assert_int(t.level_for(3040)).is_equal(20)
	assert_int(t.level_for(99999)).is_equal(20)
	assert_int(t.level_for(-5)).is_equal(1)
	assert_dict(t.reward_for(1)).is_empty()
	assert_array(t.reward_for(5)["items"]).is_equal(["core.cos_acc_flag"])
	assert_array(t.reward_for(10)["items"]).is_equal(["core.cos_acc_lantern"])
	assert_array(t.reward_for(15)["items"]).is_equal(["core.cos_acc_kite"])
	assert_array(t.reward_for(20)["items"]).is_equal(["core.cos_color_gold"])
	assert_array(t.reward_for(7)["items"]).is_empty()
	for lv: int in [1, 5, 10, 15, 20]:
		assert_str(t.title_key_for(lv)).override_failure_message("Lv%d" % lv).is_not_empty()
	assert_str(t.title_key_for(2)).is_empty()
	assert_str(t.title_key_for(21)).is_empty()
	var back: Result = XpTable.from_dict(t.to_dict())
	assert_bool(back.ok).is_true()
	assert_dict((back.value as XpTable).to_dict()).is_equal(t.to_dict())
	# 엄격 증가·1부터 빈틈없이
	var bad: Dictionary = t.to_dict()
	(bad["levels"][2] as Dictionary)["xp_required"] = 16
	assert_bool(XpTable.from_dict(bad).has_error_code(&"xp_table_bad_value")).is_true()
	bad = t.to_dict()
	(bad["levels"] as Array).remove_at(3)
	assert_bool(XpTable.from_dict(bad).has_error_code(&"xp_table_bad_value")).is_true()


func test_presets_names_match_code_constants_and_round_trip() -> void:
	var r: Result = PresentationPresets.from_dict(_read("presentation/presets.json"))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var p: PresentationPresets = r.value
	# Q-P4-12 이름 일치: 보드 카메라 이름 = CameraTuning.BOARD_PRESETS(수치는 코드), 허브 카메라 기본 = WorldDefinition 기본값
	var code_board: Array = []
	for k: Variant in CameraTuning.BOARD_PRESETS.keys():
		code_board.append(String(k))
	code_board.sort()
	var data_board: Array = Array(p.names(&"board_camera"))
	data_board.sort()
	assert_array(data_board).is_equal(code_board)
	assert_bool(p.has_value(&"board_camera", String(CameraTuning.BOARD_DEFAULT_PRESET))).is_true()
	assert_bool(p.has_value(&"hub_camera", WorldDefinition.new().hub_camera_preset)).is_true()
	# DATA_MODEL §7.12 목록 크기 · emote 8종(WF-04) · map_anchor 1~8
	assert_int(p.names(&"emote").size()).is_equal(8)
	assert_int(p.names(&"map_anchor").size()).is_equal(8)
	assert_int(p.names(&"tile_style").size()).is_equal(4)
	# tutorial_targets의 * = 그 자리 아무 ID
	assert_bool(p.has_value(&"tutorial_targets", "palette_block:move_forward")).is_true()
	assert_bool(p.has_value(&"tutorial_targets", "param_chip:n3:steps")).is_true()
	assert_bool(p.has_value(&"tutorial_targets", "param_chip:n3")).is_false()
	assert_bool(p.has_value(&"tutorial_targets", "palette_block:")).is_false()
	assert_bool(p.has_value(&"tutorial_targets", "run_button")).is_true()
	assert_bool(p.has_value(&"emote", "angry")).is_false()
	var back: Result = PresentationPresets.from_dict(p.to_dict())
	assert_bool(back.ok).is_true()
	assert_dict((back.value as PresentationPresets).to_dict()).is_equal(p.to_dict())
	var bad: Dictionary = p.to_dict()
	bad["emote"] = ["happy", "happy"]
	assert_bool(PresentationPresets.from_dict(bad).has_error_code(&"presets_bad_value")).is_true()


func test_module_script_rules_read_hook_bases_and_round_trip() -> void:
	var r: Result = ModuleScriptRules.from_dict(_read("modules/module_script_rules.json"))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var rules: ModuleScriptRules = r.value
	# hook_bases = 실제 훅 기반 스크립트(경로로 상속 사슬 비교 — ARCHITECTURE §5.12.3)
	for kind: StringName in ModuleScriptRules.HOOK_KINDS:
		var path: String = rules.hook_base_path(kind)
		assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()
	assert_str(rules.hook_base_path(&"cutscene")).is_equal("res://presentation/module_hooks/hooks/cutscene_hook.gd")
	for ident: String in ["HubFacade", "CutsceneFacade", "DialogueFacade", "HubProgressView", "CutsceneContext", "range"]:
		assert_bool(rules.is_allowed_identifier(ident)).override_failure_message(ident).is_true()
	assert_bool(rules.is_allowed_identifier("OS")).is_false()
	assert_array(Array(rules.forbidden_keywords)).contains(["while", "await", "static", "load"])
	assert_dict(rules.limits).is_equal({"max_for_nesting": 2, "max_range_constant": 1000, "allow_recursion": false})
	assert_bool(rules.scene_rules.has("allowed_node_types")).is_true()   # N-S11 — P4-K가 채웠다(= pre_import_check.py 기본값, MT-189 쪽 시험)
	var back: Result = ModuleScriptRules.from_dict(rules.to_dict())
	assert_bool(back.ok).is_true()
	assert_dict((back.value as ModuleScriptRules).to_dict()).is_equal(rules.to_dict())
	var bad: Dictionary = rules.to_dict()
	(bad["hook_bases"] as Dictionary).erase("npc_dialogue")
	assert_bool(ModuleScriptRules.from_dict(bad).has_error_code(&"script_rules_bad_value")).is_true()


func test_learning_categories_are_the_six_data_model_categories() -> void:
	var d: Dictionary = _read("learning/categories.json")
	assert_str(String(d["format"])).is_equal("boko.learning")
	assert_bool(CoreInfo.supports_schema("boko.learning", int(d["schema_version"]))).is_true()
	assert_array(d["categories"]).is_equal(CATEGORIES)   # DATA_MODEL §8.5


func test_unlock_spec_and_conditions_round_trip_all_nine_types() -> void:
	var src: Dictionary = {"mode": "any", "requires": [
		{"type": "always"},
		{"type": "stage_completed", "stage_id": "adventure_island.s10"},
		{"type": "stage_stars_at_least", "stage_id": "adventure_island.s01", "stars": 3},
		{"type": "mission_completed", "mission_id": "adventure_island.m04"},
		{"type": "world_completed", "world_id": "adventure_island"},
		{"type": "world_stars_at_least", "world_id": "robo_factory", "stars": 20.0},
		{"type": "stages_completed_in_world", "world_id": "robo_factory", "count": 5},
		{"type": "stars_total_at_least", "stars": 30},
		{"type": "xp_at_least", "xp": 100},
	]}
	var r: Result = UnlockSpec.from_dict(src)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var spec: UnlockSpec = r.value
	assert_str(String(spec.mode)).is_equal("any")
	assert_int(spec.requires.size()).is_equal(9)
	var seen: Array = []
	for c: UnlockCondition in spec.requires:
		seen.append(c.type)
	assert_array(seen).is_equal(Array(UnlockCondition.TYPES))
	assert_int(int(spec.requires[5].params["stars"])).is_equal(20)   # JSON float 20.0 → int
	assert_int(typeof(spec.requires[5].params["stars"])).is_equal(TYPE_INT)
	var back: Result = UnlockSpec.from_dict(spec.to_dict())
	assert_bool(back.ok).is_true()
	assert_dict((back.value as UnlockSpec).to_dict()).is_equal(spec.to_dict())
	assert_bool(spec.is_always_open()).is_true()   # any + always
	# 꼴 위반: 모르는 종류 · 파라미터 없음 · 음수 · requires 없음 · mode
	assert_bool(UnlockCondition.from_dict({"type": "level_at_least", "level": 2}).has_error_code(&"unlock_condition_invalid")).is_true()
	assert_bool(UnlockCondition.from_dict({"type": "stage_completed"}).has_error_code(&"unlock_condition_invalid")).is_true()
	assert_bool(UnlockCondition.from_dict({"type": "xp_at_least", "xp": -1}).has_error_code(&"unlock_condition_invalid")).is_true()
	assert_bool(UnlockCondition.from_dict({"type": "world_completed", "world_id": "core"}).has_error_code(&"unlock_condition_invalid")).is_true()
	assert_bool(UnlockSpec.from_dict({"mode": "all"}).has_error_code(&"unlock_spec_invalid")).is_true()
	assert_bool(UnlockSpec.from_dict({"mode": "most", "requires": []}).has_error_code(&"unlock_spec_invalid")).is_true()
	var nested: Result = UnlockSpec.from_dict({"requires": [{"type": "always"}, {"type": "nope"}]})
	assert_bool(nested.has_error_code(&"unlock_condition_invalid")).is_true()
	assert_int(int(nested.error.args["index"])).is_equal(1)
	# 기본 mode all · 빈 requires = 언제나 열림 · all에 always 아닌 조건이 섞이면 아님
	var empty: UnlockSpec = UnlockSpec.from_dict({"requires": []}).value
	assert_str(String(empty.mode)).is_equal("all")
	assert_bool(empty.is_always_open()).is_true()
	var gated: UnlockSpec = UnlockSpec.from_dict({"requires": [{"type": "always"}, {"type": "xp_at_least", "xp": 1}]}).value
	assert_bool(gated.is_always_open()).is_false()


func test_composition_root_reads_new_core_data_into_services() -> void:
	var s: AppServices = TestServices.build({"real_catalogs": true})
	assert_array(s.boot_errors).is_empty()
	assert_object(s.presets).is_not_null()
	assert_bool(s.presets.has_value(&"board_camera", "iso_default")).is_true()
	assert_object(s.script_rules).is_not_null()
	assert_str(s.script_rules.hook_base_path(&"hub_presentation")).is_equal(
			"res://presentation/module_hooks/hooks/hub_presentation_hook.gd")
	(s.translation as GodotTranslationAdapter).clear()   # DT-6
	s.dispose()
	# 없으면 Core 버그 → boot_errors(파일마다), 빈 값 객체
	var empty: AppServices = TestServices.build({"core_data": InMemoryCoreData.new()})
	var codes: Array[String] = []
	for e: BokoError in empty.boot_errors:
		codes.append("%s:%s" % [String(e.code), String(e.args.get("file", ""))])
	assert_array(codes).contains(["core_data_missing:progression/rewards.json", "core_data_missing:progression/xp_levels.json",
			"core_data_missing:presentation/presets.json", "core_data_missing:modules/module_script_rules.json"])
	assert_object(empty.presets).is_not_null()
	assert_array(Array(empty.presets.names(&"emote"))).is_empty()
	empty.dispose()
	# 깨진 값 = core_data_invalid(args.code = 값 객체 코드)
	var data := InMemoryCoreData.new()
	data.put_text("res://core/data/progression/rewards.json", "{\"format\": \"boko.progression\", \"schema_version\": 1}")
	var broken: AppServices = TestServices.build({"core_data": data})
	var invalid: Array[String] = []
	for e2: BokoError in broken.boot_errors:
		if e2.code == &"core_data_invalid":
			invalid.append("%s:%s" % [String(e2.args.get("file", "")), String(e2.args.get("code", ""))])
	assert_array(invalid).contains(["progression/rewards.json:reward_table_bad_value"])
	broken.dispose()


func test_level_title_keys_are_in_core_catalogs() -> void:
	# xp_levels.json title_key = Core 카탈로그 키(ko·en) — L10N-T03과 같은 규칙을 이 파일에 대해 바로 확인
	var t: XpTable = XpTable.from_dict(_read("progression/xp_levels.json")).value
	var loader := CoreDataLoader.new()
	for loc: String in ["ko", "en"]:
		var msgs: Dictionary = {}
		for path: String in loader.list_catalog_files(loc):
			var j := JSON.new()
			assert_int(j.parse(loader.read_catalog(path).text)).is_equal(OK)
			msgs.merge((j.data as Dictionary).get("messages", {}))
		for lv: int in [1, 5, 10, 15, 20]:
			var key: String = t.title_key_for(lv)
			assert_bool(msgs.has(key)).override_failure_message("%s %s" % [loc, key]).is_true()
