extends GdUnitTestSuite
## CR-B3(Queen D-058) 대조 — 계획 ID 없음. P3-G 단계 3.
## 두 표가 일치한다: ① core/data/mechanics/mechanics.json 메커닉 18종의 `visual_key`(DATA_MODEL §6.2 — "asset_keys에 존재") ↔
## ② core/data/assets/asset_keys.json의 `core.visual.*` 18개(kind visual). 그리고 그 키의 source가 실제 퍼즐 표현(P3-C)과 맞는다:
## 메시 생성기로 그리는 종류는 "procedural:" + 그 종류의 대표 생성기(EntityView.primary_generator · BoardView.TILE_PIECES — 표현 코드가 쓰는 바로 그 함수·표),
## 생성기가 없는 종류(npc = 리그 core.rig.npc_basic, void = 그리지 않음)는 그 모습을 만드는 Core 스크립트(res:// — EntityView·BoardView).

const MECHANICS: String = "res://core/data/mechanics/mechanics.json"
const ASSET_KEYS: String = "res://core/data/assets/asset_keys.json"


func _mechanics() -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(MECHANICS))).is_equal(OK)
	return j.data


func _table() -> AssetKeyTable:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(ASSET_KEYS))).is_equal(OK)
	var r: Result = AssetKeyTable.from_dict(j.data)
	assert_bool(r.ok).is_true()
	return r.value


func test_mechanic_visual_keys_match_asset_key_table() -> void:
	var m: Dictionary = _mechanics()
	var table: AssetKeyTable = _table()
	var from_mechanics: Dictionary = {}      # visual_key → [kind, id]
	for t: Variant in m["tiles"]:
		from_mechanics[String((t as Dictionary)["visual_key"])] = ["tile", String((t as Dictionary)["mechanic_id"])]
	for e: Variant in m["entities"]:
		from_mechanics[String((e as Dictionary)["visual_key"])] = ["entity", String((e as Dictionary)["mechanic_id"])]
	assert_int(from_mechanics.size()).is_equal(18)
	var in_table: Array = []
	for key: String in table.keys():
		if key.begins_with("core.visual."):
			in_table.append(key)
			assert_str(table.get_kind(key)).is_equal("visual")
	assert_array(in_table).contains_exactly_in_any_order(from_mechanics.keys())   # 같은 18개 — 빠짐·남음 0
	for key2: String in from_mechanics.keys():
		var kind: String = from_mechanics[key2][0]
		var id: String = from_mechanics[key2][1]
		# DATA_MODEL §6.4 이름 규칙: core.visual.<id>(타일은 tile_<id>)
		assert_str(key2).is_equal("core.visual.%s%s" % ["tile_" if kind == "tile" else "", id])
		var source: String = table.get_source(key2)
		var gen: StringName = BoardView.TILE_PIECES.get(StringName(id), &"") if kind == "tile" \
				else EntityView.primary_generator(StringName(id))
		if gen != &"":
			assert_str(source).override_failure_message(key2).is_equal("procedural:" + String(gen))
			assert_bool(ProceduralAssetLibrary.new().has_mesh(gen)).override_failure_message(key2).is_true()
		else:
			var script: String = BoardView.SCRIPT_PATH if kind == "tile" else EntityView.SCRIPT_PATH
			assert_str(source).override_failure_message(key2).is_equal(script)
			assert_bool(ResourceLoader.exists(source)).is_true()
	# 표현 코드가 모습을 만드는 오브젝트 13종 = 메커닉 표의 오브젝트 13종
	var entity_ids: Array = []
	for e2: Variant in m["entities"]:
		entity_ids.append(StringName(String((e2 as Dictionary)["mechanic_id"])))
	assert_array(EntityView.KNOWN_TYPES).contains_exactly_in_any_order(entity_ids)


## 실제 EntityView가 그 종류를 만들 때 몸통에 붙인 메시 = 대표 생성기의 메시(같은 라이브러리 캐시 인스턴스)
func test_entity_view_body_uses_primary_generator() -> void:
	var lib := ProceduralAssetLibrary.new()
	for type: StringName in EntityView.KNOWN_TYPES:
		var gen: StringName = EntityView.primary_generator(type)
		if gen == &"":
			continue
		var ev: EntityView = auto_free(EntityView.new())
		ev.setup({"id": "e_" + String(type), "type": String(type), "cell": [0, 0]}, lib)
		var meshes: Array = []
		for n: Node in ev.find_children("*", "MeshInstance3D", true, false):
			meshes.append((n as MeshInstance3D).mesh)
		var want: Array = [lib.build_mesh(gen)]
		if type == &"gem":                                   # (P4-FP CR-FH-1) 보석 = 그 메시를 나눈 둥지·결정·손 말풍선(EntityView.gem_parts — 같은 캐시 메시에서)
			want = EntityView.gem_parts(lib.build_mesh(gen)).values()
		assert_bool(want.all(func(m: Variant) -> bool: return m == null or meshes.has(m))).override_failure_message(String(type)).is_true()
		assert_bool(want.any(func(m: Variant) -> bool: return m != null)).override_failure_message(String(type)).is_true()
