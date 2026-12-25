extends GdUnitTestSuite
## (P4-W — 계획 ID 없음) 허브 소품 배치기 HubProps(Queen D-074 Q-P4-3 · DATA_MODEL §8.2.2 HubProp {marker, asset, variant, collide}).
## 시험 안에서 만든 마커 씬 + 실물 자산 키 표(core/data/assets/asset_keys.json) + 실물 생성기. 대역: MemoryLogSink(경고 기록 — tests/support).
## 마지막 두 시험은 W1 허브 배치 제안(w1_hub_proposal.json — PHASE4_NOTES_W §6)을 실제로 놓고 물리 광선·모양 질의로 서는 자리를 본다.

const Proposal = preload("res://tests/unit/presentation/explore_props/hub_proposal_scene.gd")
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
## GAME_DESIGN §9.5 허브 섬 전체(보이는 것) 디자인 목표 — 제안 전부를 합쳐도(숨은 허브 변화 소품 포함) 넘지 않게
const HUB_TRIANGLE_TARGET: int = 60000
const SCREEN_PARTICLE_LIMIT: int = 200
const CANON_MARKERS: Array[String] = ["PlayerSpawn", "NpcLumi", "NpcBau", "NpcSol", "MissionBoard", "WindRoadGate", "RecoveryPoints",
		"FallLimit"]

var _table: AssetKeyTable
var _sink: MemoryLogSink
var _log: BokoLog


func before_test() -> void:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(KEYS_FILE))
	_table = AssetKeyTable.from_dict(j.data).value
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_log = BokoLog.new(sinks, BokoLog.Level.DEBUG)


func _scene(markers: Dictionary) -> Node3D:
	## markers = {이름: Vector3 | [Vector3(자식 자리)…]}
	var root := Node3D.new()
	root.name = "Hub"
	for n: String in markers.keys():
		var m := Marker3D.new()
		m.name = n
		var v: Variant = markers[n]
		if v is Vector3:
			m.position = v
		else:
			for k: int in range((v as Array).size()):
				var c := Marker3D.new()
				c.name = "S%d" % k
				c.position = (v as Array)[k]
				m.add_child(c)
		root.add_child(m)
	return auto_free(root)


func _placer() -> HubProps:
	return HubProps.from_key_table(_table, ProceduralAssetLibrary.new(), _log)


func test_single_marker_gets_mesh_and_child_markers_get_one_multimesh() -> void:
	var scene: Node3D = _scene({"Tower": Vector3(1, 0, 2), "Trees": [Vector3(0, 0, 0), Vector3(3, 0, 0), Vector3(0, 0, 5)]})
	var r: Dictionary = _placer().apply([
		{"marker": "Tower", "asset": "core.mesh.map_tower", "variant": null, "collide": false},
		{"marker": "Trees", "asset": "core.mesh.tree_pine", "variant": "1", "collide": false},
	], scene)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	assert_int(int(r["placed"])).is_equal(2)
	assert_int(int(r["instances"])).is_equal(4)
	var holder: Node3D = scene.get_node(^"Tower/HubProp0_map_tower") as Node3D
	assert_object(holder).is_not_null()
	assert_int(holder.get_meta(HubProps.META_PROP_INDEX)).is_equal(0)
	var mi := holder.get_node(^"Mesh") as MeshInstance3D
	assert_object(mi.mesh).is_not_null()
	assert_bool(mi.transform.is_equal_approx(Transform3D.IDENTITY)).is_true()   # 마커 자리 그대로(마커 변환은 부모가 준다)
	var mms: Array[Node] = scene.get_node(^"Trees/HubProp1_tree_pine/MultiMesh").get_children()
	var count: int = 0
	for c: Node in mms:
		count += (c as MultiMeshInstance3D).multimesh.instance_count
	assert_int(count).is_equal(3)
	var lib := ProceduralAssetLibrary.new()
	var expect: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"map_tower")) + 3 * LowPolyMeshBuilder.count_triangles(
			lib.build_mesh(&"tree_pine", 1))
	assert_int(int(r["triangles"])).is_equal(expect)


func test_collision_shapes_cover_the_visible_shape_by_kind() -> void:
	var scene: Node3D = _scene({"Tree": Vector3.ZERO, "Ground": Vector3.ZERO, "Board": Vector3.ZERO, "Fence": [Vector3.ZERO, Vector3(1, 0, 0)]})
	var r: Dictionary = _placer().apply([
		{"marker": "Tree", "asset": "core.mesh.tree_round", "variant": "0", "collide": true},
		{"marker": "Ground", "asset": "core.mesh.hill", "variant": "0", "collide": true},
		{"marker": "Board", "asset": "core.mesh.mission_board", "variant": "0", "collide": true},
		{"marker": "Fence", "asset": "core.mesh.fence", "variant": "0", "collide": true},
	], scene)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	# 나무 = 세운 원기둥(줄기보다 굵고 보이는 잎 아랫면을 덮는다)
	var tree_body := scene.get_node(^"Tree/HubProp0_tree_round/Body") as StaticBody3D
	assert_int(tree_body.collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
	var cyl := (tree_body.get_child(0) as CollisionShape3D).shape as CylinderShape3D
	assert_float(cyl.height).is_equal_approx(HubProps.TREE_COLLIDE_HEIGHT, 0.001)
	var lib := ProceduralAssetLibrary.new()
	var foot: float = PropCollision.footprint_radius(lib.build_mesh(&"tree_round"), Transform3D.IDENTITY, 0.0, HubProps.TREE_COLLIDE_HEIGHT)
	assert_float(cyl.radius).is_equal_approx(maxf(foot, HubProps.TREE_TRUNK_RADIUS), 0.0001)
	# 언덕 = 삼각형 그대로(양면)
	var hill_shape := (scene.get_node(^"Ground/HubProp1_hill/Body").get_child(0) as CollisionShape3D).shape as ConcavePolygonShape3D
	assert_int(hill_shape.get_faces().size()).is_equal(3 * LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"hill")))
	assert_bool(hill_shape.backface_collision).is_true()
	# 게시판 = 볼록 껍질
	var board_shape := (scene.get_node(^"Board/HubProp2_mission_board/Body").get_child(0) as CollisionShape3D).shape
	assert_bool(board_shape is ConvexPolygonShape3D).is_true()
	# 울타리 = 칸마다 껍질 + 보이지 않는 막(LAYER_BOUNDARY, 울타리 위 2.0 m 이상)
	var boundary := scene.get_node(^"Fence/HubProp3_fence/Boundary") as StaticBody3D
	assert_int(boundary.collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_BOUNDARY))
	assert_int(boundary.get_child_count()).is_equal(2)
	var box := (boundary.get_child(0) as CollisionShape3D).shape as BoxShape3D
	assert_float(box.size.y).is_greater_equal(HubProps.FENCE_POST_HEIGHT + 2.0)
	assert_int(int(r["colliders"])).is_equal(1 + 1 + 1 + 2 + 2)


func test_bad_elements_warn_once_and_are_skipped() -> void:
	var scene: Node3D = _scene({"A": Vector3.ZERO})
	var placer: HubProps = _placer()
	var r: Dictionary = placer.apply([
		{"marker": "Nope", "asset": "core.mesh.tree_round", "variant": null, "collide": false},     # 없는 마커
		{"marker": "A", "asset": "core.mesh.no_such_mesh", "variant": null, "collide": false},     # 표에 없는 키
		{"marker": "A", "asset": "core.sfx.jump", "variant": null, "collide": false},              # 메시·효과 키가 아님
		{"marker": "A", "asset": "core.visual.npc", "variant": null, "collide": false},            # res:// 원천(리그로 그림)
		"not an object",
		{"marker": "A"},                                                                             # asset 없음
		{"marker": "A", "asset": "core.mesh.rock_small", "variant": "x/2", "collide": false},       # 꼴이 틀린 variant → 0으로 놓음
		{"marker": "A", "asset": "core.mesh.map_tower", "variant": "0/3", "collide": false},        # 크기를 받지 않음 → 크기 무시
	], scene)
	assert_int(int(r["placed"])).is_equal(2)
	assert_int(int(r["skipped"])).is_equal(6)
	var w: PackedStringArray = r["warnings"]
	assert_int(w.size()).is_equal(8)
	assert_str(w[0]).contains("hub.props[0]").contains("Nope")
	assert_str(w[6]).contains("x/2")
	assert_str(w[7]).contains("no size")
	assert_array(placer.get_warnings()).is_equal(w)
	assert_int(_sink.consume_message(BokoLog.Level.WARN, HubProps.LOG_CATEGORY, "HubProps:")).is_equal(8)
	assert_object(scene.get_node_or_null(^"A/HubProp6_rock_small")).is_not_null()


func test_density_group_only_for_small_props_without_collision() -> void:
	var lawn: Array[Vector3] = []                                             # 솎을 만큼 많은 풀(PERFORMANCE_PLAN MM-8 — 삼각형 SMALL_SCATTER 넘게)
	for i: int in range(600):
		lawn.append(Vector3(float(i % 30) * 0.5, 0.0, float(i / 30) * 0.5))
	var scene: Node3D = _scene({"G": lawn, "T": [Vector3.ZERO, Vector3(4, 0, 0)], "M": Vector3.ZERO,
			"C": Vector3.ZERO, "Few": [Vector3.ZERO, Vector3(2, 0, 0)]})
	_placer().apply([
		{"marker": "G", "asset": "core.mesh.grass_tuft", "variant": null, "collide": false},
		{"marker": "T", "asset": "core.mesh.tree_round", "variant": null, "collide": true},
		{"marker": "M", "asset": "core.mesh.map_tower", "variant": null, "collide": false},
		{"marker": "C", "asset": "core.mesh.ground_cover", "variant": "0/3", "collide": false},
		{"marker": "Few", "asset": "core.mesh.grass_tuft", "variant": null, "collide": false},
	], scene)
	for few: Node in scene.get_node(^"Few/HubProp4_grass_tuft/MultiMesh").get_children():
		assert_bool(few.is_in_group(QualityPresets.PROP_GROUP)).is_false()    # 몇 안 되는 흩뿌림은 솎지 않는다(MM-8)
	for c: Node in scene.get_node(^"G/HubProp0_grass_tuft/MultiMesh").get_children():
		assert_bool(c.is_in_group(QualityPresets.PROP_GROUP)).is_true()
		assert_int((c as GeometryInstance3D).cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	for c2: Node in scene.get_node(^"T/HubProp1_tree_round/MultiMesh").get_children():
		assert_bool(c2.is_in_group(QualityPresets.PROP_GROUP)).is_false()     # 충돌 있는 나무를 밀도로 숨기지 않는다
	assert_bool(scene.get_node(^"M/HubProp2_map_tower/Mesh").is_in_group(QualityPresets.PROP_GROUP)).is_false()
	assert_bool(scene.get_node(^"C/HubProp3_ground_cover/Mesh").is_in_group(QualityPresets.PROP_GROUP)).is_true()
	# 품질 적용이 그룹 소품의 밀도를 바꾼다(QualityPresets — low 0.6)
	var rep: Dictionary = QualityPresets.apply(&"low", scene)
	assert_int(int(rep["props"])).is_greater_equal(2)
	var mm: MultiMesh = (scene.get_node(^"G/HubProp0_grass_tuft/MultiMesh").get_child(0) as MultiMeshInstance3D).multimesh
	assert_int(mm.visible_instance_count).is_less_equal(mm.instance_count)


func test_fx_prop_attaches_a_looping_effect_and_ignores_collide() -> void:
	var scene: Node3D = _scene({"Chimney": Vector3(0, 3, 0), "Spots": [Vector3.ZERO, Vector3(1, 0, 0)]})
	var placer: HubProps = _placer()
	placer.set_fx_amount_ratio(0.5)
	var r: Dictionary = placer.apply([
		{"marker": "Chimney", "asset": "core.fx.smoke", "variant": null, "collide": true},
		{"marker": "Spots", "asset": "core.fx.sparkle", "variant": null, "collide": false},
	], scene)
	assert_int(int(r["placed"])).is_equal(2)
	assert_int((r["warnings"] as PackedStringArray).size()).is_equal(1)
	assert_str((r["warnings"] as PackedStringArray)[0]).contains("collide ignored")
	var fx: Node3D = scene.get_node(^"Chimney/HubProp0_fx_smoke/Fx0") as Node3D
	assert_object(fx.get_node_or_null(^"Expire")).is_null()                     # 늘 도는 효과는 스스로 지우지 않는다
	var e := fx.get_child(0) as GPUParticles3D
	assert_bool(e.one_shot).is_false()
	assert_float(e.amount_ratio).is_equal_approx(0.5, 0.001)
	assert_object(scene.get_node_or_null(^"Chimney/HubProp0_fx_smoke/Body")).is_null()
	assert_int(scene.get_node(^"Spots/HubProp1_fx_sparkle").get_child_count()).is_equal(2)
	assert_int(int(r["particles"])).is_equal(ProceduralFx.particle_total(scene.get_node(^"Chimney")) +
			ProceduralFx.particle_total(scene.get_node(^"Spots")))


func test_apply_again_replaces_what_it_made_before() -> void:
	var scene: Node3D = _scene({"A": Vector3.ZERO})
	var props: Array = [{"marker": "A", "asset": "core.mesh.rock_large", "variant": null, "collide": true}]
	var placer: HubProps = _placer()
	placer.apply(props, scene)
	placer.apply(props, scene)
	var made: int = 0
	for c: Node in scene.get_node(^"A").get_children():
		if c.has_meta(HubProps.META_PROP_INDEX):
			made += 1
	assert_int(made).is_equal(1)


func test_subtree_enable_toggles_visibility_and_collision_together() -> void:
	var scene: Node3D = _scene({"BridgeFixed": Vector3.ZERO})
	_placer().apply([{"marker": "BridgeFixed", "asset": "core.mesh.bridge_span", "variant": "2/9", "collide": true}], scene)
	var marker := scene.get_node(^"BridgeFixed") as Node3D
	var shape := scene.get_node(^"BridgeFixed/HubProp0_bridge_span/Body").get_child(0) as CollisionShape3D
	HubProps.set_subtree_enabled(marker, false)
	assert_bool(marker.visible).is_false()
	assert_bool(shape.disabled).is_true()
	HubProps.set_subtree_enabled(marker, true)
	assert_bool(marker.visible).is_true()
	assert_bool(shape.disabled).is_false()


func test_variant_grammar() -> void:
	var cases: Array = [
		[null, true, 0, 0.0], ["", true, 0, 0.0], ["3", true, 3, 0.0], ["12/9", true, 12, 9.0], ["0/2.5", true, 0, 2.5],
		["999", true, 999, 0.0], ["1000", false, 0, 0.0], ["-1", false, 0, 0.0], ["a", false, 0, 0.0], ["1/0", false, 0, 0.0],
		["1/-2", false, 0, 0.0], ["1/x", false, 0, 0.0], ["1/2/3", false, 0, 0.0], [2, false, 0, 0.0],
	]
	for c: Array in cases:
		var r: Dictionary = HubProps.parse_variant(c[0])
		assert_bool(bool(r["ok"])).override_failure_message(str(c[0])).is_equal(bool(c[1]))
		assert_int(int(r["shape"])).override_failure_message(str(c[0])).is_equal(int(c[2]))
		assert_float(float(r["size"])).override_failure_message(str(c[0])).is_equal_approx(float(c[3]), 0.0001)


func test_size_variant_reaches_the_generator_and_meshes_are_shared() -> void:
	var scene: Node3D = _scene({"B1": Vector3.ZERO, "B2": Vector3(0, 0, 20)})
	var placer: HubProps = _placer()
	placer.apply([
		{"marker": "B1", "asset": "core.mesh.bridge_span", "variant": "0/12", "collide": false},
		{"marker": "B2", "asset": "core.mesh.bridge_span", "variant": "0/12", "collide": false},
	], scene)
	var m1: Mesh = (scene.get_node(^"B1/HubProp0_bridge_span/Mesh") as MeshInstance3D).mesh
	var m2: Mesh = (scene.get_node(^"B2/HubProp1_bridge_span/Mesh") as MeshInstance3D).mesh
	assert_float(m1.get_aabb().size.z).is_equal_approx(12.0, 0.01)
	assert_object(m1).is_same(m2)


func test_world_palette_colours_the_props() -> void:
	var world := WorldDefinition.new()
	world.theme = {"palette": {"sky_top": "#3B3F9E", "sky_bottom": "#8A7BE0", "tile_top": "#D3DCEB", "tile_side": "#7A86A8",
			"accent": "#4DF0FF", "fog": "#5A5FB8"}}
	world.hub_props = [{"marker": "Gate", "asset": "core.mesh.wind_gate", "variant": null, "collide": false}]
	var scene: Node3D = _scene({"Gate": Vector3.ZERO})
	var lib: ProceduralAssetLibrary = HubProps.library_for(world)
	lib.baked = false   # 팔레트 역할 색 그대로(구운 빛 끔 — D-193)
	assert_str(lib.palette.accent.to_html(false)).is_equal("4df0ff")
	var r: Dictionary = HubProps.from_key_table(_table, lib).apply_world(world, scene)
	assert_int(int(r["placed"])).is_equal(1)
	var colors: PackedColorArray = (scene.get_node(^"Gate/HubProp0_wind_gate/Mesh") as MeshInstance3D).mesh.surface_get_arrays(0)[
			Mesh.ARRAY_COLOR]
	var found: bool = false
	for c: Color in colors:
		found = found or (absf(c.r - 0x4D / 255.0) < 0.01 and absf(c.g - 0xF0 / 255.0) < 0.01 and absf(c.b - 1.0) < 0.01)
	assert_bool(found).override_failure_message("wind_gate arch does not use the world accent").is_true()   # 아치 = 그 월드 accent


func test_w1_proposal_places_cleanly_within_budgets() -> void:
	var doc: Dictionary = Proposal.load_doc()
	assert_bool(doc.is_empty()).is_false()
	var scene: Node3D = auto_free(Proposal.build_markers(doc))
	var r: Dictionary = HubProps.from_key_table(_table, ProceduralAssetLibrary.new(), _log).apply(doc["props"], scene)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	assert_int(int(r["placed"])).is_equal((doc["props"] as Array).size())
	assert_int(int(r["triangles"])).override_failure_message("hub triangles %d" % int(r["triangles"])).is_less_equal(HUB_TRIANGLE_TARGET)
	assert_int(int(r["particles"])).is_less_equal(SCREEN_PARTICLE_LIMIT)
	for n: String in CANON_MARKERS + Proposal.STATE_NODES:
		assert_object(scene.find_child(n, true, false)).override_failure_message(n).is_not_null()
	# 모든 마커 이름은 마커 규칙(^[A-Z][A-Za-z0-9]*$ — DATA_MODEL §8.2.2)이고 씬 안에서 유일
	var names: Dictionary = {}
	var re := RegEx.create_from_string("^[A-Z][A-Za-z0-9]*$")
	for m: Variant in doc["markers"]:
		var nm: String = String((m as Dictionary)["name"])
		assert_object(re.search(nm)).override_failure_message(nm).is_not_null()
		assert_bool(names.has(nm)).override_failure_message("duplicate " + nm).is_false()
		names[nm] = true
	# NPC 서로 10 m 이상(GAME_DESIGN §4.1.1 "탐험해서 찾아가는")
	var npcs: Array[Vector3] = []
	for n2: String in ["NpcLumi", "NpcBau", "NpcSol"]:
		npcs.append((scene.find_child(n2, true, false) as Node3D).position)
	for i: int in range(npcs.size()):
		for k: int in range(i + 1, npcs.size()):
			assert_float(npcs[i].distance_to(npcs[k])).is_greater_equal(10.0)


func test_w1_proposal_standing_spots_are_on_clear_ground() -> void:
	var doc: Dictionary = Proposal.load_doc()
	var scene: Node3D = Proposal.build_markers(doc)
	add_child(scene)
	HubProps.from_key_table(_table, ProceduralAssetLibrary.new()).apply(doc["props"], scene)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var spots: Array[Vector3] = []
	for n: String in ["PlayerSpawn", "NpcLumi", "NpcBau", "NpcSol"]:
		spots.append((scene.find_child(n, true, false) as Node3D).global_position)
	for c: Node in scene.find_child("RecoveryPoints", true, false).get_children():
		spots.append((c as Node3D).global_position)
	var board := scene.find_child("MissionBoard", true, false) as Node3D
	spots.append(board.global_transform * Vector3(0.0, 0.0, -1.4))          # 게시판 앞 1.4 m(상호작용 자리)
	for p: Vector3 in spots:
		var y: float = _ground_y(space, p)
		assert_float(y).override_failure_message("no ground under %s" % p).is_between(-0.05, 1.2)
		assert_int(_blockers(space, Vector3(p.x, y, p.z))).override_failure_message("blocked at %s" % p).is_equal(0)
	# 다리: 고친 가운데가 있으면 건널 수 있고, 없으면(끊긴 다리) 가운데가 빈다
	# 다리 가운데 판자 하나 위(가운데 z = 0은 판자 사이 틈 0.06 m — 판자 중심 0.24 m 옆, 다리 길이 축 = 마커 로컬 Z)
	var bridge := scene.find_child("BridgeBroken", true, false) as Node3D
	var mid: Vector3 = bridge.global_transform * Vector3(0.0, 0.0, 0.24)
	assert_float(_ground_y(space, mid)).is_equal_approx(mid.y, 0.05)
	HubProps.set_subtree_enabled(scene.find_child("BridgeFixed", true, false), false)
	await get_tree().physics_frame
	assert_float(_ground_y(space, mid)).is_equal(-INF)
	scene.queue_free()


## 위에서 아래로 광선(LAYER_WORLD) — 처음 닿은 y, 없으면 −INF
static func _ground_y(space: PhysicsDirectSpaceState3D, p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 12.0, p.z), Vector3(p.x, -12.0, p.z), PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
	var hit: Dictionary = space.intersect_ray(q)
	return float((hit["position"] as Vector3).y) if not hit.is_empty() else -INF


## 서 있는 보코 캡슐(반지름 0.3 + 여유 0.05, 키 1.2 — 바닥에서 5 cm 띄움)과 겹치는 LAYER_WORLD 모양 수
static func _blockers(space: PhysicsDirectSpaceState3D, foot: Vector3) -> int:
	var cap := CapsuleShape3D.new()
	cap.radius = PlayerTuning.BODY_RADIUS + 0.05
	cap.height = PlayerTuning.BODY_HEIGHT
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis(), foot + Vector3(0.0, cap.height * 0.5 + 0.05, 0.0))
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	return space.intersect_shape(q, 8).size()
