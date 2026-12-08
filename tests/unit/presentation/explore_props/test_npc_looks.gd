extends GdUnitTestSuite
## (P4-W — 계획 ID 없음) 월드 NPC 겉모습 표(world.json `npcs[]` rig·appearance — DATA_MODEL §8.3): RigFactory.npc_looks_from · set_npc_looks ·
## create_npc, 그리고 퍼즐 보드 NPC(EntityView)가 고정 키 대신 그 겉모습(몸 색·액세서리·리그 모양)을 쓰는지. 허브 NPC도 같은 표를 쓸 수 있다.
## (이 파일 자리: 시험 소유 경로 tests/unit/presentation/explore_props — 보드 NPC 시험이지만 P4-W 소유 경로에 둔다, 메모 N-W.)
## 실물 리그·실물 자산 키 표 — 대역 없음. NpcDefinition은 정본 형식 사전(from_dict)으로 만든다.

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"

var _factory: RigFactory


func before_test() -> void:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(KEYS_FILE))
	_factory = RigFactory.from_key_table(AssetKeyTable.from_dict(j.data).value, ProceduralAssetLibrary.new())


func _npc(id: String, rig: String, body: String, acc: Variant) -> NpcDefinition:
	var d: Dictionary = {"npc_id": id, "name_key": id + ".name", "rig": rig, "hub_anchor": "NpcA",
			"appearance": {"body_color": body, "accessory": acc}}
	var r: Result = NpcDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.error.message if not r.ok else "")).is_true()
	return r.value


func test_looks_table_from_world_npcs() -> void:
	var npcs: Array[NpcDefinition] = [_npc("wnine.npc_a", "core.rig.npc_box", "#123456", "core.mesh.acc_hardhat"),
			_npc("wnine.npc_b", "core.rig.npc_basic", "#F7A8B8", null)]
	var looks: Dictionary = RigFactory.npc_looks_from(npcs)
	assert_int(looks.size()).is_equal(2)
	assert_str(String((looks["wnine.npc_a"] as Dictionary)["rig"])).is_equal("core.rig.npc_box")
	assert_str(String(((looks["wnine.npc_a"] as Dictionary)["appearance"] as Dictionary)["body_color"])).is_equal("#123456")
	assert_dict(RigFactory.npc_looks_from([null, "x", 3])).is_empty()


func test_create_npc_uses_rig_shape_body_colour_and_accessory() -> void:
	_factory.set_npc_looks(RigFactory.npc_looks_from([_npc("wnine.npc_a", "core.rig.npc_box", "#123456", "core.mesh.acc_hardhat")]))
	var rig := _factory.create_npc(&"wnine.npc_a") as ProceduralNpcRig
	assert_object(rig).is_not_null()
	assert_str(String(rig.shape)).is_equal("box")
	assert_str(rig.get_body_color().to_html(false)).is_equal("123456")
	assert_object(rig.get_cosmetic_node(&"accessory")).is_not_null()
	rig.free()
	# 표에 없는 NPC = 기본 리그(npc_basic) 기본 모습
	var plain := _factory.create_npc(&"wnine.unknown") as ProceduralNpcRig
	assert_str(String(plain.shape)).is_equal("basic")
	assert_str(plain.get_body_color().to_html(false)).is_equal(NpcParts.default_color(&"basic").to_html(false))
	assert_object(plain.get_cosmetic_node(&"accessory")).is_null()
	plain.free()


func test_board_npc_entity_wears_the_world_npc_look() -> void:
	_factory.set_npc_looks(RigFactory.npc_looks_from([_npc("wnine.npc_sol", "core.rig.npc_basic", "#F7A8B8", "core.mesh.acc_bread_hat")]))
	var lib := ProceduralAssetLibrary.new()
	var ev: EntityView = auto_free(EntityView.new())
	ev.setup({"id": "npc_1", "type": "npc", "cell": [2, 0], "params": {"npc_id": "wnine.npc_sol", "accepts": ["package"],
			"line_key": "wnine.l"}}, lib, _factory)
	var rig := ev.get_rig() as ProceduralNpcRig
	assert_object(rig).is_not_null()
	assert_str(rig.get_body_color().to_html(false)).is_equal("f7a8b8")
	assert_object(rig.get_cosmetic_node(&"accessory")).is_not_null()
	# npc_id가 표에 없으면 예전과 같은 기본 모습(EntityView.NPC_RIG_KEY)
	var ev2: EntityView = auto_free(EntityView.new())
	ev2.setup({"id": "npc_2", "type": "npc", "cell": [0, 0], "params": {"npc_id": "wnine.other"}}, lib, _factory)
	assert_str((ev2.get_rig() as ProceduralNpcRig).get_body_color().to_html(false)).is_equal(
			NpcParts.default_color(&"basic").to_html(false))
	assert_str(String(RigFactory.NPC_RIG_KEY)).is_equal(EntityView.NPC_RIG_KEY)
