extends GdUnitTestSuite
## (P8-N N3 — 계획 ID 없음, 회귀 시험) REQ-BLOCK-031 "열거 밖 값은 등록 거부" = CODING_ENGINE 2.3절 REG-05. REG-T05 시험은 이름과 달리 REG-06
## (유형과 output이 안 맞음)만 보아서, 목록 밖 블록 종류를 받아도 알아챌 시험이 없었다(R-γ 2차 5절).
## 두 목록은 정본 DATA_MODEL 4.3절 표에서 **손으로** 옮겼다 — 제품 상수에서 읽으면 상수가 넓어져도 시험이 같이 넓어진다.
## 실물: BlockRegistry · 실제 blocks.json(30개 전부) · 부팅 길 = 제품 CompositionRoot(TestServices). 대역: InMemoryCoreData(blocks.json 글만 바꿈).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const TYPES: Array[String] = ["command", "control", "sensor", "function_define", "function_call", "variable", "value", "operator",
		"compare", "logic"]
const CATEGORIES: Array[String] = ["motion", "action", "loop", "condition", "function", "variable", "math", "logic"]
## 목록 밖 값: 없는 낱말 · 대소문자 · 뒤 빈칸 · 다른 열거(분류 · 출력 · 놓는 곳)의 낱말
const BAD_TYPES: Array[String] = ["decoration", "Command", "command ", "motion", "loop", "boolean", "statement"]
const BAD_CATEGORIES: Array[String] = ["music", "Motion", "motion ", "command", "sensor", "number"]


func _catalog() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(BLOCKS_PATH))


## 블록 하나를 제품 길(from_dict → register)로 등록 → 거부 규칙 이름("" = 등록됨)
func _rule_for(block: Dictionary) -> String:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var parsed: Result = BlockDefinition.from_dict(block)
	if not parsed.ok:
		return "from_dict:%s" % parsed.error.code
	var r: Result = reg.register(parsed.value)
	if r.ok:
		return ""
	assert_bool(reg.has_block(StringName(String(block["block_id"])))).override_failure_message("refused but present: %s" % block["block_id"]).is_false()
	assert_str(String(r.error.code)).is_equal("block_def_invalid")
	assert_str(String(r.error.args.get("block_id", ""))).is_equal(String(block["block_id"]))
	return String(r.error.args.get("rule", "?"))


## 정본 목록 = 제품이 받는 목록이고, 실제 블록 30개가 그 유형 10개를 모두 쓴다(원본 그대로는 전부 등록된다)
func test_the_accepted_types_and_categories_are_exactly_the_documented_ones() -> void:
	var used: Dictionary = {}
	for b: Dictionary in _catalog()["blocks"]:
		assert_str(_rule_for(b)).override_failure_message("%s was refused as shipped" % b["block_id"]).is_empty()
		used[String(b["block_type"])] = true
	assert_array(used.keys()).contains_exactly_in_any_order(TYPES)
	var types: Array = []
	for t: StringName in BlockRegistry.TYPE_OUTPUT.keys():
		types.append(String(t))
	assert_array(types).contains_exactly_in_any_order(TYPES)
	var cats: Array = []
	for c: StringName in BlockRegistry.CATEGORY_ORDER:
		cats.append(String(c))
	assert_array(cats).contains_exactly_in_any_order(CATEGORIES)


## 실제 블록 30개 × 목록 밖 값: 유형 하나 · 분류 하나만 바꾸면 REG-05로 거부된다(다른 규칙에 우연히 걸리는 것이 아니라)
func test_every_block_is_refused_when_its_type_or_category_is_outside_the_list() -> void:
	for b: Dictionary in _catalog()["blocks"]:
		for bad: String in BAD_TYPES:
			var d: Dictionary = b.duplicate(true)
			d["block_type"] = bad
			assert_str(_rule_for(d)).override_failure_message("%s with type \"%s\" → %s" % [b["block_id"], bad, _rule_for(d)]).is_equal("REG-05")
		for bad_c: String in BAD_CATEGORIES:
			var dc: Dictionary = b.duplicate(true)
			dc["category"] = bad_c
			assert_str(_rule_for(dc)).override_failure_message("%s with category \"%s\" → %s" % [b["block_id"], bad_c, _rule_for(dc)]).is_equal("REG-05")


## 부팅: blocks.json의 블록 하나가 목록 밖 유형이면 게임이 부팅 오류를 알리고(어느 규칙 · 블록인지) 블록을 하나도 등록하지 않는다
func test_a_block_of_an_unknown_type_stops_the_boot() -> void:
	for field: String in ["block_type", "category"]:
		var cat: Dictionary = _catalog()
		var last: Dictionary = (cat["blocks"] as Array).back()   # 맨 뒤 — 앞의 29개를 등록해 버리고 멈추지 않는지도 본다
		last[field] = "decoration"
		var data := InMemoryCoreData.new()
		data.put_text(InMemoryCoreData.DATA_ROOT + "blocks/blocks.json", JSON.stringify(cat))
		var s: AppServices = TestServices.build({"core_data": data})
		var hits: PackedStringArray = PackedStringArray()
		for e: BokoError in s.boot_errors:
			if String(e.args.get("file", "")) == "blocks/blocks.json":
				hits.append("%s %s %s" % [e.code, e.user_message_key, e.message])
		assert_int(hits.size()).override_failure_message("%s: boot errors about the block file = %s" % [field, hits]).is_equal(1)
		if hits.size() == 1:
			assert_str(hits[0]).starts_with("core_data_invalid core.ui.notice.boot_failed ")
			assert_str(hits[0]).contains(String(last["block_id"])).contains("REG-05")
		assert_int(s.blocks.get_all().size()).override_failure_message(field).is_equal(0)
		s.dispose()
