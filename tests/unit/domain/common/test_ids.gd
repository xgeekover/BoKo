extends GdUnitTestSuite
## Ids (DATA_MODEL §2.1 ID 형식, §1.3 JSON 정수). 계획 ID 없음.


func test_module_id() -> void:
	for ok: String in ["adventure_island", "abc", "sky_garden2", "a" + "b".repeat(31)]:
		assert_bool(Ids.is_module_id(ok)).override_failure_message(ok).is_true()
	for bad: String in ["ab", "Sky-Garden", "1abc", "_abc", "abc-def", "a" + "b".repeat(32), "", "abc def"]:
		assert_bool(Ids.is_module_id(bad)).override_failure_message(bad).is_false()
	for reserved: String in Ids.RESERVED_MODULE_IDS:
		assert_bool(Ids.is_module_id_syntax(reserved)).is_true()
		assert_bool(Ids.is_reserved_module_id(reserved)).is_true()
		assert_bool(Ids.is_module_id(reserved)).override_failure_message(reserved).is_false()


func test_local_id() -> void:
	for ok: String in ["s01", "npc_pip", "0abc", "a"]:
		assert_bool(Ids.is_local_id(ok)).override_failure_message(ok).is_true()
	for bad: String in ["", "_a", "A1", "s-01", "a".repeat(41)]:
		assert_bool(Ids.is_local_id(bad)).override_failure_message(bad).is_false()


func test_ns_id() -> void:
	assert_bool(Ids.is_ns_id("adventure_island.s01")).is_true()
	assert_bool(Ids.is_ns_id("core.ach_first_run")).is_true()
	assert_bool(Ids.is_core_content_id("core.cos_red_scarf")).is_true()
	assert_bool(Ids.is_core_content_id("adventure_island.s01")).is_false()
	for bad: String in ["adventure_island", "a.b.c", "ab.s01", "adventure_island.", ".s01", "Adventure.s01"]:
		assert_bool(Ids.is_ns_id(bad)).override_failure_message(bad).is_false()
	var long_ok := "m" + "x".repeat(31) + "." + "y".repeat(39)   # 32 + 1 + 39 = 72
	assert_bool(Ids.is_ns_id(long_ok)).is_true()
	assert_bool(Ids.is_ns_id(long_ok + "z")).is_false()
	assert_array(Ids.split_ns_id("sky_garden.npc_poppy")).contains_exactly(["sky_garden", "npc_poppy"])
	assert_int(Ids.split_ns_id("bad").size()).is_equal(0)
	assert_str(Ids.namespace_of("sky_garden.s01")).is_equal("sky_garden")


func test_core_and_entity_ids() -> void:
	assert_bool(Ids.is_core_id("move_forward")).is_true()
	assert_bool(Ids.is_core_id("timed_platform")).is_true()
	assert_bool(Ids.is_core_id("0abc")).is_false()
	assert_bool(Ids.is_entity_id("gem_1")).is_true()
	assert_bool(Ids.is_entity_id("1door")).is_true()
	assert_bool(Ids.is_entity_id("Door")).is_false()


func test_ast_ids() -> void:
	assert_bool(Ids.is_node_id("n1")).is_true()
	assert_bool(Ids.is_node_id("n999999")).is_true()
	assert_bool(Ids.is_node_id("n0")).is_false()
	assert_bool(Ids.is_node_id("n1234567")).is_false()
	assert_bool(Ids.is_node_id("x1")).is_false()
	assert_bool(Ids.is_function_id("f1")).is_true()
	assert_bool(Ids.is_function_id("f999")).is_true()
	assert_bool(Ids.is_function_id("f1000")).is_false()
	assert_bool(Ids.is_variable_id("v2")).is_true()
	assert_bool(Ids.is_variable_id("v02")).is_false()


func test_locale() -> void:
	for ok: String in ["ko", "en", "pt_BR"]:
		assert_bool(Ids.is_locale(ok)).override_failure_message(ok).is_true()
	for bad: String in ["", "k", "KO", "en_us", "en-US", "eng", "en_USA"]:
		assert_bool(Ids.is_locale(bad)).override_failure_message(bad).is_false()
	assert_array(Ids.REQUIRED_LOCALES).contains_exactly(["ko", "en"])


func test_json_int_rule() -> void:
	assert_bool(Ids.is_json_int(3)).is_true()
	assert_bool(Ids.is_json_int(3.0)).is_true()
	assert_bool(Ids.is_json_int(3.5)).is_false()
	assert_bool(Ids.is_json_int(true)).is_false()
	assert_bool(Ids.is_json_int("3")).is_false()
	assert_bool(Ids.is_json_int(2147483647.0)).is_true()
	assert_bool(Ids.is_json_int(2147483648.0)).is_false()
	assert_bool(Ids.is_json_int(-2147483647)).is_true()
	assert_bool(Ids.is_json_int(-2147483648)).is_false()
	assert_int(Ids.to_json_int(7.0)).is_equal(7)
	assert_int(Ids.to_json_int(7.5, -1)).is_equal(-1)
