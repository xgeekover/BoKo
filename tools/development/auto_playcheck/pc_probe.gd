extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] 매 물리 틱 관찰과 검출기(PHASE2_AUTO_CHECK_BRIEF §2·§3). 게임 노드는 **읽기만** 한다
## (노드 경로·공개 메서드·공개 속성). 판정(몇 프레임·몇 초면 문제)은 analyze_playcheck.py가 이 기록으로 한다 — 여기서는 틱마다 값만 낸다.
##   pen  캐릭터 충돌 캡슐을 여유 TOL만큼 줄인 모양이 정적 충돌체(World·NPC 층)와 겹침 → 겹친 몸 이름(여유 = safe_margin 0.02 + 0.01 m)
##   hv   보코 중심(발밑 점)이 집 부피(시험 허브 HOUSE_MIN~HOUSE_MAX) 안
##   fx   보코 중심이 울타리 바깥 평면 너머(북쪽 z < −ISLAND_HALF · 동쪽 x > ISLAND_HALF)
##   vm   줄인 캡슐이 **보이는 메시**(나무·바위 MultiMesh 삼각형 · 집 지붕·문·창 HouseTrim)와 겹침 → 이름. 게임 물리와 따로 만든 World3D
##        (PhysicsServer3D 몸 + ConcavePolygonShape3D — 게임 장면을 바꾸지 않는다). 충돌 모양이 보이는 모양을 덮는다는 A-04 주장을 따로 확인
##   nm   줄인 캡슐이 NPC 리그의 보이는 메시(발밑 원형 그림자 제외)와 겹침 — NPC가 NPC_NEAR m 안일 때만 그 틱의 메시 위치로 다시 만든다
##   ci   카메라 위치 점이 충돌체 안 · cn 카메라 둘레 근평면 반지름 구가 충돌체와 겹침 · cv 같은 구가 보이는 메시 면에 닿음(참고)
##   os   보코 발·가슴·머리 점의 화면 가장자리까지 최소 거리(화면 높이 비율 — 음수 = 화면 밖, 카메라 뒤 = −1) · ob 카메라 뒤 점 있음
##   lp   카메라 → 보코 세 점(0.3·0.6·1.1 m) 시선 가운데 충돌체(World·NPC)에 막히지 않은 수 · lv 보이는 메시까지 봐도 막히지 않은 수
##   bd   [기록 전용 — 판정에 쓰지 않음, Phase 2 수정 라운드 2 F-9 · 정본 GAME_DESIGN §4.1.2 v0.4.1] 보코 **보이는 메시**(리그 부분마다 볼록 껍질)가
##        정적 충돌체(World·NPC 층)에 들어간 깊이(m — 접촉 점 쌍 사이 가장 먼 거리, BD_MIN 아래는 0). 팔(0.463 m)이 캡슐(0.30 m)보다 넓어
##        벽을 따라 미끄러질 때 묻혀 보이는 정도를 잰다(관례로 받아들임 — 보이는 느낌은 사람 확인). 몸 둘레에 충돌체가 있을 때만 잰다
## 고장 시험(NaN 검출기)만 기록 단계에서 값을 바꾼다(inject_nan — 게임 상태에 NaN을 넣으면 물리 엔진이 깨진다).

const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")

const MASK_WORLD: int = 1
const MASK_NPC: int = 4
const TOL: float = 0.03
const CAM_NEAR_R: float = 0.1
const ONSCREEN_HEIGHTS: Array[float] = [0.1, 0.6, 1.2]
const LOS_HEIGHTS: Array[float] = [0.3, 0.6, 1.1]
const NPC_NEAR: float = 2.5
const VIS_LAYER_PROPS: int = 1
const VIS_LAYER_NPC: int = 2
const BLOB_GROUP: StringName = &"boko_blob_shadow"
const BD_MIN: float = 0.005               # m — 이보다 얕은 접촉은 0(수치 떨림)
const BD_NEAR_PAD: float = 0.05           # m — 보이는 몸 반지름 + 이만큼 안에 충돌체가 있을 때만 잰다
const BD_FLOOR_SKIP: float = 0.08         # m — 둘레 검사는 발밑 이 높이 위부터(서 있는 바닥 제외)
const BD_FLOOR_NORMAL: float = 0.7        # 접촉 점 쌍 방향의 수직 성분이 이 비율보다 크면 바닥 접촉으로 보고 뺀다

var player: CharacterBody3D = null
var cc: Node3D = null
var camera: Camera3D = null
var hub: Node3D = null
var content: Node3D = null
var body_shape: CollisionShape3D = null
var capsule_radius: float = 0.0
var capsule_height: float = 0.0
var house_min: Vector3 = Vector3.ZERO
var house_max: Vector3 = Vector3.ZERO
var island_half: float = 20.0
var consts: Dictionary = {}
var vis_counts: Dictionary = {}
var boko_visual_radius: float = 0.0
var boko_visual_height: float = 0.0
var npc_ids: Array[String] = []
var inject_nan: bool = false

var _q_pen: PhysicsShapeQueryParameters3D = null
var _q_pen_vis: PhysicsShapeQueryParameters3D = null
var _q_cam_pt: PhysicsPointQueryParameters3D = null
var _q_cam_sph: PhysicsShapeQueryParameters3D = null
var _vis_world: World3D = null
var _vis_shapes: Array[ConcavePolygonShape3D] = []
var _vis_bodies: Array[RID] = []
var _vis_names: Dictionary = {}          # body RID id → 이름
var _npcs: Array[Dictionary] = []        # {node, meshes, shape, body, name, near}
var _face_cache: Dictionary = {}         # Mesh instance id → PackedVector3Array(메시 공간)
var _bd_parts: Array[Dictionary] = []    # {"mi": MeshInstance3D, "verts": PackedVector3Array(메시 공간, 중복 없음), "shape": ConvexPolygonShape3D}
var _q_bd: PhysicsShapeQueryParameters3D = null
var _q_bd_near: PhysicsShapeQueryParameters3D = null


func setup(p_player: CharacterBody3D, p_cc: Node3D, p_hub: Node3D) -> void:
	player = p_player
	cc = p_cc
	hub = p_hub
	camera = cc.call(&"get_camera") as Camera3D
	content = hub.call(&"get_content") as Node3D
	body_shape = player.get_node_or_null(^"Body") as CollisionShape3D
	var cap: CapsuleShape3D = (body_shape.shape as CapsuleShape3D) if body_shape != null else null
	capsule_radius = cap.radius if cap != null else 0.3
	capsule_height = cap.height if cap != null else 0.9
	var small := CapsuleShape3D.new()
	small.radius = capsule_radius - TOL
	small.height = maxf(capsule_height - 2.0 * TOL, 2.0 * small.radius)
	_q_pen = PhysicsShapeQueryParameters3D.new()
	_q_pen.shape = small
	_q_pen.collision_mask = MASK_WORLD | MASK_NPC
	_q_pen.exclude = [player.get_rid()]
	_q_pen_vis = PhysicsShapeQueryParameters3D.new()
	_q_pen_vis.shape = small
	_q_cam_pt = PhysicsPointQueryParameters3D.new()
	_q_cam_pt.collision_mask = MASK_WORLD | MASK_NPC
	_q_cam_pt.exclude = [player.get_rid()]
	_q_cam_sph = PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = CAM_NEAR_R
	_q_cam_sph.shape = sph
	_q_cam_sph.collision_mask = MASK_WORLD | MASK_NPC
	_q_cam_sph.exclude = [player.get_rid()]
	if content != null and content.get_script() != null:
		consts = (content.get_script() as Script).get_script_constant_map()
	house_min = consts.get("HOUSE_MIN", Vector3(6.0, 0.0, -6.0))
	house_max = consts.get("HOUSE_MAX", Vector3(12.0, 3.0, -1.0))
	island_half = float(consts.get("ISLAND_HALF", 20.0))
	_build_vis_world()
	_build_npcs()
	_measure_boko_visual()
	_build_boko_depth()


func teardown() -> void:
	for b: RID in _vis_bodies:
		PhysicsServer3D.free_rid(b)
	_vis_bodies.clear()
	_vis_shapes.clear()


# ------------------------------------------------------------------------------------------------ 보이는 메시 세계
func _build_vis_world() -> void:
	_vis_world = World3D.new()
	PhysicsServer3D.space_set_active(_vis_world.space, true)
	var decor: Node = content.get_node_or_null(^"Terrain/Decor") if content != null else null
	if decor == null:
		return
	var solids: Node = decor.get_node_or_null(^"TreesAndRocks")
	if solids != null:
		for c: Node in solids.get_children():
			var mmi := c as MultiMeshInstance3D
			if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
				continue
			var gen: String = gen_of(String(mmi.name))
			var cat: String = "tree" if gen.begins_with("tree") else "rock"
			var local_faces: PackedVector3Array = mmi.multimesh.mesh.get_faces()
			for i: int in range(mmi.multimesh.instance_count):
				var xf: Transform3D = mmi.global_transform * mmi.multimesh.get_instance_transform(i)
				var label: String = "%s:%s@(%.1f,%.1f)" % [cat, gen, xf.origin.x, xf.origin.z]
				_add_vis_body(xform_faces(local_faces, xf), label, VIS_LAYER_PROPS)
				vis_counts[cat] = int(vis_counts.get(cat, 0)) + 1
	var trim := decor.get_node_or_null(^"HouseTrim") as MeshInstance3D
	if trim != null and trim.mesh != null:
		_add_vis_body(xform_faces(trim.mesh.get_faces(), trim.global_transform), "house_trim", VIS_LAYER_PROPS)
		vis_counts["house_trim"] = 1


func _add_vis_body(faces: PackedVector3Array, label: String, layer: int) -> Dictionary:
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape.get_rid())
	PhysicsServer3D.body_set_collision_layer(body, layer)
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_set_space(body, _vis_world.space)
	_vis_shapes.append(shape)
	_vis_bodies.append(body)
	_vis_names[body.get_id()] = label
	return {"shape": shape, "body": body}


static func gen_of(mm_name: String) -> String:
	var s: String = mm_name.trim_prefix("MM_")
	var at: int = s.rfind("_v")
	return s.left(at) if at > 0 else s


static func xform_faces(faces: PackedVector3Array, xf: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(faces.size())
	for i: int in range(faces.size()):
		out[i] = xf * faces[i]
	return out


static func far_triangle() -> PackedVector3Array:
	return PackedVector3Array([Vector3(1e4, -1e4, 1e4), Vector3(1e4 + 0.01, -1e4, 1e4), Vector3(1e4, -1e4, 1e4 + 0.01)])


func _build_npcs() -> void:
	if not hub.has_method(&"get_npc_ids"):
		return
	var ids: Array = hub.call(&"get_npc_ids")
	for idv: Variant in ids:
		var npc := hub.call(&"get_npc", idv) as Node3D
		if npc == null:
			continue
		npc_ids.append(String(idv))
		var meshes: Array[MeshInstance3D] = []
		var rig: Node = (npc.call(&"get_rig") as Node) if npc.has_method(&"get_rig") else null
		if rig != null:
			for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				if mi.mesh == null or mi.is_in_group(BLOB_GROUP):
					continue
				meshes.append(mi)
		var made: Dictionary = _add_vis_body(far_triangle(), "npc:" + String(idv), VIS_LAYER_NPC)
		_npcs.append({"node": npc, "meshes": meshes, "shape": made["shape"], "body": made["body"], "name": "npc:" + String(idv), "near": false,
				"faces": 0})


func _faces_of(mesh: Mesh) -> PackedVector3Array:
	var key: int = mesh.get_instance_id()
	if not _face_cache.has(key):
		_face_cache[key] = mesh.get_faces()
	return _face_cache[key]


## NPC가 가까우면 이번 틱 리그 메시 위치로 면을 다시 만든다(멀면 먼 삼각형 하나). 하나라도 가까우면 true
func _refresh_npcs(at: Vector3) -> bool:
	var any: bool = false
	for e: Dictionary in _npcs:
		var npc: Node3D = e["node"]
		var near: bool = is_instance_valid(npc) and Vector2(npc.global_position.x - at.x, npc.global_position.z - at.z).length() < NPC_NEAR \
				and absf(npc.global_position.y - at.y) < NPC_NEAR
		if near:
			var faces := PackedVector3Array()
			for mi: MeshInstance3D in e["meshes"]:
				if is_instance_valid(mi) and mi.is_visible_in_tree():
					faces.append_array(xform_faces(_faces_of(mi.mesh), mi.global_transform))
			e["faces"] = faces.size() / 3
			_replace_npc_body(e, faces if not faces.is_empty() else far_triangle())
			any = true
		elif bool(e["near"]):
			_replace_npc_body(e, far_triangle())
		e["near"] = near
	return any


## NPC 메시 몸을 새로 만든다(옛 몸은 지운다) — 이번 틱 리그 자세의 삼각형
func _replace_npc_body(e: Dictionary, faces: PackedVector3Array) -> void:
	var old: RID = e["body"]
	_vis_names.erase(old.get_id())
	_vis_bodies.erase(old)
	PhysicsServer3D.free_rid(old)
	_vis_shapes.erase(e["shape"])
	var made: Dictionary = _add_vis_body(faces, String(e["name"]), VIS_LAYER_NPC)
	e["body"] = made["body"]
	e["shape"] = made["shape"]


## 보코 리그의 보이는 메시가 몸 세로축에서 가장 먼 수평 거리·가장 높은 점(참고 — 캡슐 반지름과 비교)
func _measure_boko_visual() -> void:
	var rig: Node = (player.call(&"get_rig") as Node) if player.has_method(&"get_rig") else null
	if rig == null:
		return
	var inv: Transform3D = player.global_transform.affine_inverse()
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.is_in_group(BLOB_GROUP) or not mi.is_visible_in_tree():
			continue
		var xf: Transform3D = inv * mi.global_transform
		for v: Vector3 in mi.mesh.get_faces():
			var p: Vector3 = xf * v
			boko_visual_radius = maxf(boko_visual_radius, Vector2(p.x, p.z).length())
			boko_visual_height = maxf(boko_visual_height, p.y)


## F-9 기록 전용: 보코 리그의 보이는 메시마다 꼭짓점(중복 없음) — 틱마다 세계 좌표 볼록 껍질로 정적 충돌체와 부딪쳐 본다
func _build_boko_depth() -> void:
	var rig: Node = (player.call(&"get_rig") as Node) if player.has_method(&"get_rig") else null
	if rig == null:
		return
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.is_in_group(BLOB_GROUP):
			continue
		var seen: Dictionary = {}
		var verts := PackedVector3Array()
		for v: Vector3 in mi.mesh.get_faces():
			var key: Vector3i = Vector3i(roundi(v.x * 1000.0), roundi(v.y * 1000.0), roundi(v.z * 1000.0))
			if not seen.has(key):
				seen[key] = true
				verts.append(v)
		if verts.size() >= 4:
			_bd_parts.append({"mi": mi, "verts": verts, "shape": ConvexPolygonShape3D.new()})
	_q_bd = PhysicsShapeQueryParameters3D.new()
	_q_bd.collision_mask = MASK_WORLD | MASK_NPC
	_q_bd.exclude = [player.get_rid()]
	_q_bd.margin = 0.0
	_q_bd_near = PhysicsShapeQueryParameters3D.new()
	var near := CylinderShape3D.new()          # 발밑 BD_FLOOR_SKIP 위부터 — 서 있는 바닥은 늘 닿으니 빼고 둘레만 본다
	near.radius = boko_visual_radius + BD_NEAR_PAD
	near.height = maxf(boko_visual_height + BD_NEAR_PAD - BD_FLOOR_SKIP, 0.1)
	_q_bd_near.shape = near
	_q_bd_near.collision_mask = MASK_WORLD | MASK_NPC
	_q_bd_near.exclude = [player.get_rid()]


## 보코 보이는 메시가 정적 충돌체에 들어간 가장 깊은 깊이(m). 둘레에 충돌체가 없으면 0
func boko_visual_depth(space: PhysicsDirectSpaceState3D) -> float:
	if _bd_parts.is_empty() or _q_bd == null:
		return 0.0
	var cyl := _q_bd_near.shape as CylinderShape3D
	_q_bd_near.transform = Transform3D(Basis.IDENTITY, player.global_position + Vector3.UP * (BD_FLOOR_SKIP + cyl.height * 0.5))
	if space.intersect_shape(_q_bd_near, 1).is_empty():
		return 0.0
	var deepest: float = 0.0
	for part: Dictionary in _bd_parts:
		var mi: MeshInstance3D = part["mi"]
		if not is_instance_valid(mi) or not mi.is_visible_in_tree():
			continue
		var xf: Transform3D = mi.global_transform
		var src: PackedVector3Array = part["verts"]
		var pts := PackedVector3Array()
		pts.resize(src.size())
		for i: int in range(src.size()):
			pts[i] = xf * src[i]
		var shape: ConvexPolygonShape3D = part["shape"]
		shape.points = pts
		_q_bd.shape = shape
		_q_bd.transform = Transform3D.IDENTITY
		var pairs: Array[Vector3] = space.collide_shape(_q_bd, 8)
		for k: int in range(0, pairs.size() - 1, 2):
			var sep: Vector3 = pairs[k + 1] - pairs[k]
			if absf(sep.y) > BD_FLOOR_NORMAL * sep.length():
				continue                     # 거의 수직 = 발이 바닥·발판 윗면에 닿은 것(벽에 묻힘이 아님)
			deepest = maxf(deepest, sep.length())
	return deepest if deepest >= BD_MIN else 0.0


# ------------------------------------------------------------------------------------------------ 틱 관찰
func sample() -> Dictionary:
	var rec: Dictionary = {}
	var p: Vector3 = player.global_position
	var v: Vector3 = player.velocity
	var rec_p: Vector3 = Vector3(NAN, p.y, p.z) if inject_nan else p     # NaN 고장 시험 = 기록 값만(계산은 실제 위치로)
	rec["p"] = PcLog.vec(rec_p)
	rec["v"] = PcLog.vec(v)
	if not (_finite(rec_p) and _finite(v)):
		rec["bad"] = 1
	rec["fl"] = 1 if player.is_on_floor() else 0
	rec["py"] = PcLog.num(player.rotation.y)
	rec["rc"] = 1 if bool(player.call(&"is_recovering")) else 0
	rec["pp"] = 1 if bool(player.call(&"is_cloud_popping")) else 0
	var cloud := player.get_node_or_null(^"CloudPuff") as Node3D
	rec["cl"] = 1 if cloud != null and cloud.visible else 0
	var rig := player.call(&"get_rig") as Node
	rec["rs"] = String(rig.call(&"get_current_state")) if rig != null and rig.has_method(&"get_current_state") else ""
	rec["fo"] = String(player.call(&"get_focus_target_id"))
	# --- 카메라
	var cxf: Transform3D = camera.global_transform
	var cpos: Vector3 = cxf.origin
	var fwd: Vector3 = -cxf.basis.z
	rec["c"] = PcLog.vec(cpos)
	rec["cf"] = PcLog.vec(fwd, 0.0001)
	rec["cy"] = PcLog.num(float(cc.call(&"get_view_yaw")), 0.0001)
	rec["cpt"] = PcLog.num(float(cc.call(&"get_pitch")), 0.0001)
	rec["cd"] = PcLog.num(float(cc.call(&"get_distance")))
	rec["cz"] = PcLog.num(float(cc.call(&"get_zoom")))
	rec["ch"] = 1 if bool(cc.call(&"is_holding")) else 0
	rec["ht"] = 1 if bool(cc.call(&"is_turning_by_hand")) else 0
	if not _finite(cpos):
		rec["bad"] = 1
	# --- 검출기: 겹침·부피·울타리
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var cap_xf: Transform3D = body_shape.global_transform
	_q_pen.transform = cap_xf
	var hits: Array[Dictionary] = space.intersect_shape(_q_pen, 4)
	rec["pen"] = _label(hits[0].get("collider")) if not hits.is_empty() else ""
	rec["hv"] = 1 if (p.x > house_min.x and p.x < house_max.x and p.z > house_min.z and p.z < house_max.z and p.y < house_max.y) else 0
	# 울타리 길이 안에서만(북 |x| ≤ 반 폭 · 동 |z| ≤ 반 폭) — 모서리 옆 열린 가장자리로 떨어진 것은 울타리와 무관
	rec["fx"] = 1 if ((p.z < -island_half and absf(p.x) <= island_half) or (p.x > island_half and absf(p.z) <= island_half)) else 0
	# --- 보이는 메시(나무·바위·집 꾸밈 / NPC)
	var vspace: PhysicsDirectSpaceState3D = _vis_world.direct_space_state
	_q_pen_vis.transform = cap_xf
	_q_pen_vis.collision_mask = VIS_LAYER_PROPS
	var vh: Array[Dictionary] = vspace.intersect_shape(_q_pen_vis, 4)
	rec["vm"] = _vis_label(vh[0]) if not vh.is_empty() else ""
	rec["nm"] = ""
	if _refresh_npcs(p):
		_q_pen_vis.collision_mask = VIS_LAYER_NPC
		var nh: Array[Dictionary] = vspace.intersect_shape(_q_pen_vis, 4)
		rec["nm"] = _vis_label(nh[0]) if not nh.is_empty() else ""
	# --- 카메라 안
	_q_cam_pt.position = cpos
	rec["ci"] = 0 if space.intersect_point(_q_cam_pt, 1).is_empty() else 1
	_q_cam_sph.transform = Transform3D(Basis.IDENTITY, cpos)
	rec["cn"] = 0 if space.intersect_shape(_q_cam_sph, 1).is_empty() else 1
	_q_cam_sph.collision_mask = VIS_LAYER_PROPS | VIS_LAYER_NPC
	rec["cv"] = 0 if vspace.intersect_shape(_q_cam_sph, 1).is_empty() else 1
	_q_cam_sph.collision_mask = MASK_WORLD | MASK_NPC
	# --- 화면 안
	var size: Vector2 = camera.get_viewport().get_visible_rect().size
	var worst: float = INF
	var worst_h: float = -1.0
	var behind: bool = false
	for h: float in ONSCREEN_HEIGHTS:
		var pt: Vector3 = p + Vector3.UP * h
		if camera.is_position_behind(pt):
			behind = true
			worst = -1.0
			continue
		var s: Vector2 = camera.unproject_position(pt)
		var edge: float = minf(minf(s.x, size.x - s.x), minf(s.y, size.y - s.y)) / maxf(size.y, 1.0)
		if edge < worst:
			worst = edge
			worst_h = h
	rec["os"] = PcLog.num(worst, 0.0001)
	rec["ob"] = 1 if behind else 0
	if worst < 0.05:
		rec["osh"] = worst_h          # 가장자리에 가장 가까운 점의 높이(0.1 발 · 0.6 가슴 · 1.2 머리)
	# --- 시선
	var clear_phys: int = 0
	var clear_vis: int = 0
	for h: float in LOS_HEIGHTS:
		var pt: Vector3 = p + Vector3.UP * h
		var rq := PhysicsRayQueryParameters3D.create(cpos, pt, MASK_WORLD | MASK_NPC, [player.get_rid()])
		var blocked: bool = not space.intersect_ray(rq).is_empty()
		if not blocked:
			clear_phys += 1
			var vq := PhysicsRayQueryParameters3D.create(cpos, pt, VIS_LAYER_PROPS | VIS_LAYER_NPC)
			if vspace.intersect_ray(vq).is_empty():
				clear_vis += 1
	rec["lp"] = clear_phys
	rec["lv"] = clear_vis
	var bd: float = boko_visual_depth(space)
	if bd > 0.0:
		rec["bd"] = PcLog.num(bd)          # F-9 기록 전용(0이면 남기지 않는다)
	return rec


static func _finite(v: Vector3) -> bool:
	return not (is_nan(v.x) or is_nan(v.y) or is_nan(v.z) or is_inf(v.x) or is_inf(v.y) or is_inf(v.z))


func _label(collider: Variant) -> String:
	var n := collider as Node
	if n == null:
		return "?"
	var nm: String = String(n.name)
	if nm.begins_with("@") or nm == "StaticBody3D":
		var par: Node = n.get_parent()
		return (String(par.name) if par != null else "?") + "/" + nm
	return nm


func _vis_label(hit: Dictionary) -> String:
	var rid: RID = hit.get("rid", RID())
	return String(_vis_names.get(rid.get_id(), "vis?"))


## 지금 보코 위치에서 이 세계 점까지 시선이 충돌체에 막혔는가(대본 보조)
func ray_blocked(from: Vector3, to: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var rq := PhysicsRayQueryParameters3D.create(from, to, MASK_WORLD | MASK_NPC, [player.get_rid()])
	return not space.intersect_ray(rq).is_empty()


func meta() -> Dictionary:
	return {"capsule_radius": capsule_radius, "capsule_height": capsule_height, "tolerance_m": TOL, "camera_near_sphere_m": CAM_NEAR_R,
			"vis_bodies": vis_counts, "boko_visual_radius_m": snappedf(boko_visual_radius, 0.001),
			"boko_visual_height_m": snappedf(boko_visual_height, 0.001), "npcs": npc_ids,
			"house_min": PcLog.vec(house_min), "house_max": PcLog.vec(house_max), "island_half": island_half,
			"camera_fov": camera.fov, "camera_near": camera.near, "npc_meshes": _npc_mesh_counts(),
			"boko_depth_parts": _bd_parts.size(), "boko_depth_min_m": BD_MIN}


func _npc_mesh_counts() -> Dictionary:
	var out: Dictionary = {}
	for e: Dictionary in _npcs:
		var npc: Node3D = e["node"]
		var br: float = float(npc.call(&"get_body_radius")) if is_instance_valid(npc) and npc.has_method(&"get_body_radius") else -1.0
		out[String(e["name"])] = {"meshes": (e["meshes"] as Array).size(), "last_faces": int(e.get("faces", 0)), "body_radius": snappedf(br, 0.001),
				"pos": PcLog.vec(npc.global_position) if is_instance_valid(npc) else []}
	return out
