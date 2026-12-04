extends GdUnitTestSuite
## 보이는 모양 = 충돌 모양(Phase 2 수정 라운드 A-04 회귀, 계획 ID 없음 — GAME_DESIGN §4.1.2 "벽·나무·바위 통과 불가", 사용자는 **보이는 것**으로
## 통과 여부를 판정한다: PHASE2_MANUAL_CHECKS MAN-P2-02 #4 "나무와 큰 바위를 밀어 보기", #12 NPC에게 E).
## 판정: 보코 몸이 닿을 수 있는 높이(땅 위 0.05 m ~ 보코 키 1.2 m, NPC는 NPC 몸 높이까지)의 **보이는 메시 꼭짓점**을 소품·NPC 세로축 쪽으로
## 3 cm 당긴 점이 모두 충돌 모양(LAYER_WORLD — 나무·바위 / LAYER_NPC — NPC) 안에 있어야 한다(물리 점 질의). 밖에 있는 꼭짓점 = 보코가 그
## 보이는 부분 속으로 들어갈 수 있다.
## **실물**: 시험 허브 씬(나무 10 · 큰 바위 2 · 곁 작은 바위 6 — ExploreTestHub.solid_placements, 같은 생성기 메시), NpcView + 절차 NPC 리그
## (ProceduralNpcRig — 모양 7가지 모두, 시험에서만 구체 이름), ProceduralAssetLibrary. **대역**: FakeRig(허브의 플레이어·NPC 리그 — 여기서는 안 씀).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const PULL_IN: float = 0.03
const MIN_Y: float = 0.05

var _d: Driver = null


func after_test() -> void:
	if _d != null:
		await _d.close()
		_d = null


## 메시 꼭짓점(xform 적용)마다 안쪽 점(세로축 위, 꼭짓점들의 평균 높이)으로 PULL_IN 당긴 점이 mask 충돌 모양 안인가 — 밖인 꼭짓점 수와
## 그 꼭짓점의 가장 먼 수평 거리(세로축 기준). 꼭짓점 자체는 볼록 껍질 경계 위라 그대로 물으면 경계 판정에 걸린다 — 그래서 3 cm 안쪽을 묻는다
static func _outside(space: PhysicsDirectSpaceState3D, mesh: Mesh, xform: Transform3D, axis_xz: Vector2, y0: float, y_max: float,
		mask: int) -> Dictionary:
	var q := PhysicsPointQueryParameters3D.new()
	q.collision_mask = mask
	var miss: int = 0
	var worst: float = 0.0
	var total: int = 0
	var sum_y: float = 0.0
	var n_y: int = 0
	for s: int in range(mesh.get_surface_count()):
		for v: Vector3 in (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			sum_y += (xform * v).y
			n_y += 1
	var inner := Vector3(axis_xz.x, sum_y / maxf(float(n_y), 1.0), axis_xz.y)
	for s: int in range(mesh.get_surface_count()):
		var verts: PackedVector3Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		for v: Vector3 in verts:
			var w: Vector3 = xform * v
			if w.y - y0 <= MIN_Y or w.y - y0 > y_max:
				continue
			total += 1
			var r: float = Vector2(w.x - axis_xz.x, w.z - axis_xz.y).length()
			var pulled: Vector3 = w
			if w.distance_to(inner) > PULL_IN:
				pulled = w + (inner - w).normalized() * PULL_IN
			q.position = pulled
			if space.intersect_point(q, 1).is_empty():
				miss += 1
				worst = maxf(worst, r)
	return {"miss": miss, "total": total, "worst_r": worst}


func test_trees_and_rocks_in_the_hub_cannot_be_entered() -> void:
	_d = Driver.new()
	await _d.open(self)
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var lib := ProceduralAssetLibrary.new()
	var bad: Array[String] = []
	var checked: int = 0
	for item: Dictionary in ExploreTestHub.solid_placements():
		var xf: Transform3D = item["transform"]
		var mesh: ArrayMesh = lib.build_mesh(item["generator"], int(item["variant"]))
		var r: Dictionary = _outside(space, mesh, xf, Vector2(xf.origin.x, xf.origin.z), 0.0, PlayerTuning.BODY_HEIGHT,
				PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
		checked += int(r["total"])
		if int(r["miss"]) > 0:
			bad.append("%s v%d at (%.1f, %.1f): %d/%d vertices outside collision, visible radius %.2f" % [item["generator"], item["variant"],
					xf.origin.x, xf.origin.z, r["miss"], r["total"], r["worst_r"]])
	assert_int(checked).is_greater(500)
	assert_array(bad).override_failure_message("visible parts without collision: %s" % str(bad)).is_empty()


func test_npc_collision_covers_the_visible_rig_for_every_shape() -> void:
	var root := Node3D.new()
	add_child(root)
	var lib := ProceduralAssetLibrary.new()
	var npcs: Array[NpcView] = []
	var i: int = 0
	for shape: StringName in NpcParts.SHAPES:
		var npc := NpcView.new()
		npc.npc_id = StringName("probe_%s" % shape)
		npc.position = Vector3(float(i) * 4.0, 0.0, 0.0)
		npc.rotation.y = 0.3 * float(i)
		root.add_child(npc)
		var rig := ProceduralNpcRig.new(shape)
		rig.configure(lib)
		npc.set_rig(rig)
		npcs.append(npc)
		i += 1
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = root.get_world_3d().direct_space_state
	var bad: Array[String] = []
	for npc: NpcView in npcs:
		var rig: CharacterRig = npc.get_rig()
		var total: int = 0
		var miss: int = 0
		var worst: float = 0.0
		for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.is_visible_in_tree() or mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP) or mi.mesh == null:
				continue
			var r: Dictionary = _outside(space, mi.mesh, mi.global_transform, Vector2(npc.global_position.x, npc.global_position.z),
					npc.global_position.y, NpcView.BODY_HEIGHT, PlayerTuning.bit(PlayerTuning.LAYER_NPC))
			total += int(r["total"])
			miss += int(r["miss"])
			worst = maxf(worst, float(r["worst_r"]))
		if miss > 0 or total == 0:
			bad.append("%s: %d/%d vertices outside collision, visible radius %.2f" % [npc.npc_id, miss, total, worst])
	root.queue_free()
	await get_tree().process_frame
	assert_array(bad).override_failure_message("NPC visible parts without collision: %s" % str(bad)).is_empty()
