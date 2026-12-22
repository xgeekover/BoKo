extends GdUnitTestSuite
## P3 척추 — 실제 core/data/blocks/blocks.json 등록·조회 · 아이콘 30개 · core.block.* 카탈로그 · 조립 루트 등록. 계획 ID 없는 확인 시험.
## 실물만(대역 없음 — TestServices 조립 시험은 real_catalogs = 실제 CoreDataLoader). 등록 규칙 REG-*는 P3-A 몫이라 여기서 보지 않는다.

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const CATALOG_DRAFT: String = "res://docs/coding-system/blocks.catalog.json"


func _catalog() -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
	return j.data


func _registry() -> BlockRegistry:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var r: Result = reg.register_catalog(_catalog())
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return reg


func test_real_catalog_registers_thirty_blocks_in_file_order() -> void:
	var cat: Dictionary = _catalog()
	var reg: BlockRegistry = _registry()
	var all: Array[BlockDefinition] = reg.get_all()
	assert_int(all.size()).is_equal(30)
	for i: int in range(all.size()):
		assert_str(String(all[i].block_id)).is_equal(String(cat["blocks"][i]["block_id"]))
	reg.freeze()
	var again: Result = reg.register(all[0])
	assert_bool(again.has_error_code(&"registry_frozen")).is_true()


func test_blocks_json_is_the_catalog_draft() -> void:
	# CODING_ENGINE §1.6: blocks.json = blocks.catalog.json(30종) — 블록 목록이 글자 그대로 같다
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(CATALOG_DRAFT))).is_equal(OK)
	var draft: Dictionary = j.data
	assert_str(JSON.stringify(_catalog()["blocks"], "", true)).is_equal(JSON.stringify(draft["blocks"], "", true))


func test_lookups_counts_and_handler_keys() -> void:
	var reg: BlockRegistry = _registry()
	assert_bool(reg.has_block(&"move_forward")).is_true()
	assert_object(reg.get_block(&"no_such_block")).is_null()
	assert_bool(reg.counts_as_block(&"value_number")).is_false()
	assert_bool(reg.counts_as_block(&"repeat_forever")).is_true()
	assert_bool(reg.counts_as_block(&"no_such_block")).is_false()
	var expect: Dictionary = {&"move_forward": "command.move", &"turn_left": "command.turn", &"repeat_times": "control.repeat_times",
			&"if": "control.if", &"if_else": "control.if", &"sense_goal": "sensor.goal", &"function_define": "function.define",
			&"function_call": "function.call", &"variable_change": "variable.change", &"value_number": "expression.literal",
			&"logic_not": "expression.not"}
	for id: StringName in expect.keys():
		assert_str(String(reg.handler_of(id))).override_failure_message(String(id)).is_equal(expect[id])
	assert_str(String(reg.handler_of(&"no_such_block"))).is_equal("")
	assert_int(reg.get_up_to_level(1).size()).is_equal(7)
	var total: int = 0
	for cat: StringName in BlockRegistry.CATEGORY_ORDER:
		total += reg.get_by_category(cat).size()
	assert_int(total).is_equal(30)


func test_catalog_registration_is_all_or_nothing() -> void:
	var cat: Dictionary = _catalog()
	var dup: Dictionary = cat.duplicate(true)
	(dup["blocks"] as Array).append((cat["blocks"] as Array)[0])
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog(dup).has_error_code(&"block_duplicate")).is_true()
	assert_int(reg.get_all().size()).is_equal(0)
	var broken: Dictionary = cat.duplicate(true)
	(broken["blocks"][5] as Dictionary).erase("execution")
	assert_bool(reg.register_catalog(broken).has_error_code(&"block_def_invalid")).is_true()
	assert_int(reg.get_all().size()).is_equal(0)
	assert_bool(reg.register_catalog({"format": "boko.mechanics", "schema_version": 1, "blocks": []})
			.has_error_code(&"catalog_bad_format")).is_true()


func test_block_definition_round_trip_is_stable() -> void:
	for item: Variant in (_catalog()["blocks"] as Array):
		var r: Result = BlockDefinition.from_dict(item)
		assert_bool(r.ok).is_true()
		var d1: Dictionary = (r.value as BlockDefinition).to_dict()
		var r2: Result = BlockDefinition.from_dict(d1)
		assert_bool(r2.ok).is_true()
		assert_str(JSON.stringify((r2.value as BlockDefinition).to_dict(), "", true)).is_equal(JSON.stringify(d1, "", true))
	var vn: BlockDefinition = BlockDefinition.from_dict(_catalog()["blocks"][19]).value
	assert_str(String(vn.block_id)).is_equal("value_number")
	assert_bool(vn.counts_as_block).is_false()
	assert_int(int(vn.inputs[0].min_value)).is_equal(-99)


func test_every_block_has_an_icon_and_ko_en_texts() -> void:
	var loader := CoreDataLoader.new()
	var msgs: Dictionary = {}
	for loc: String in ["ko", "en"]:
		var merged: Dictionary = {}
		for path: String in loader.list_catalog_files(loc):
			var read := loader.read_catalog(path)
			var r := JsonCatalogLoader.parse(read.text, path, loc, "core")
			assert_bool(r.ok).override_failure_message(path).is_true()
			merged.merge((r.value as Dictionary)["messages"])
		msgs[loc] = merged
	for def: BlockDefinition in _registry().get_all():
		assert_bool(ResourceLoader.exists(def.icon)).override_failure_message(def.icon).is_true()
		var keys: Array[String] = [def.name_key, def.description_key, def.help_key]
		for p: BlockDefinition.BlockInputParam in def.inputs:
			if not p.label_key.is_empty():
				keys.append(p.label_key)
		for loc: String in ["ko", "en"]:
			for k: String in keys:
				assert_bool((msgs[loc] as Dictionary).has(k)).override_failure_message("%s %s" % [loc, k]).is_true()
	# 블록 아이콘은 자체 제작 목록(경로 접두어)에 있다(TEST_PLAN PS-T08 규칙 — Queen D-056 C-13)
	assert_str(FileAccess.get_file_as_string("res://assets/THIRD_PARTY.md")).contains("`assets/ui/icons/blocks/`")


func test_composition_root_registers_and_freezes_core_blocks() -> void:
	var s: AppServices = TestServices.build({"real_catalogs": true})
	assert_array(s.boot_errors).is_empty()
	assert_bool(s.blocks.is_frozen()).is_true()
	assert_int(s.blocks.get_all().size()).is_equal(30)
	(s.translation as GodotTranslationAdapter).clear()   # DT-6
	s.dispose()
	# blocks.json이 없으면 Core 버그 → boot_errors, 레지스트리는 비어 있는 채로 언다
	var empty: AppServices = TestServices.build({"core_data": InMemoryCoreData.new()})
	var codes: Array[String] = []
	for e: BokoError in empty.boot_errors:
		codes.append("%s:%s" % [String(e.code), String(e.args.get("file", ""))])
	assert_array(codes).contains(["core_data_missing:blocks/blocks.json"])
	assert_bool(empty.blocks.is_frozen()).is_true()
	assert_int(empty.blocks.get_all().size()).is_equal(0)
	empty.dispose()


## REG-04(REQ-BLOCK-030 Must — P8-K): 부팅이 블록을 읽을 때 아이콘 리소스가 있는지 확인한다 — 없는 파일 · res://가 아닌 경로면 부팅 오류(정본 CODING_ENGINE
## §2.3)이고 어느 블록인지 적는다. 고치기 전에는 그대로 부팅해 블록이 빈 그림으로 나왔다. 멀쩡한 표 30개 = 오류 0 · 걸린 시간은 무시할 만함
func test_missing_block_icon_is_a_boot_error() -> void:
	var cat: Dictionary = _catalog()
	(cat["blocks"][0] as Dictionary)["icon"] = "res://assets/ui/icons/blocks/no_such_icon.svg"
	(cat["blocks"][5] as Dictionary)["icon"] = "assets/ui/icons/blocks/jump.svg"
	var data := InMemoryCoreData.new()
	data.put_text(InMemoryCoreData.DATA_ROOT + "blocks/blocks.json", JSON.stringify(cat))
	var s: AppServices = TestServices.build({"core_data": data})
	var hits: Array[BokoError] = []
	for e: BokoError in s.boot_errors:
		if String(e.args.get("rule", "")) == "REG-04":
			hits.append(e)
	assert_int(hits.size()).override_failure_message("a missing block icon did not reach boot_errors").is_equal(1)
	if hits.size() == 1:
		assert_str(String(hits[0].code)).is_equal("core_data_invalid")
		assert_str(hits[0].user_message_key).is_equal("core.ui.notice.boot_failed")
		assert_str(String(hits[0].args["blocks"])).is_equal("%s, %s" % [cat["blocks"][0]["block_id"], cat["blocks"][5]["block_id"]])
	assert_bool(s.blocks.is_frozen()).is_true()
	s.dispose()


func test_block_icon_check_costs_nothing_noticeable() -> void:
	var reg: BlockRegistry = _registry()
	var t0: int = Time.get_ticks_usec()
	var missing: PackedStringArray = CompositionRoot.missing_block_icons(reg)
	var usec: int = Time.get_ticks_usec() - t0
	assert_array(Array(missing)).is_empty()
	print("REG-04 icon check: %d blocks in %d us" % [reg.get_all().size(), usec])
	assert_int(usec).override_failure_message("%d us for 30 icons" % usec).is_less(50000)   # 실측 1 ms 아래 — 부하가 높은 기계에서도 넉넉한 상한
