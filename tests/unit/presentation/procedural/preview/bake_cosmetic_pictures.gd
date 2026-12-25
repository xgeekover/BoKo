extends SceneTree
## 꾸미기 목록 그림 굽기(D-193 검토): 옷장 · 보상 카드에 놓는 그림을 **입는 3D 물건 그대로** 찍는다 — 손으로 그린 그림은 물건이 바뀌면 달라졌다(버섯 모자 = 흰 점 갓 그림 ↔ 이끼 갓).
##   tools/development/art/run_shot.sh bake --script res://tests/unit/presentation/procedural/preview/bake_cosmetic_pictures.gd      (창 없음 · macOS · 약 20초)
## 나오는 것: Core = assets/ui/cosmetics/<이름>.png · 모듈 = 그 모듈 world.json의 꾸미기 icon 자리(그림을 바꾸면 module_version도 올린다) · 견줄 값 = cosmetic_pictures.json.
## 물건(메시 · 색)을 바꾸면 다시 굽는다 — 시험 test_cosmetic_pictures.gd가 견줄 값(삼각형 · 크기 · 평균 색)이 다르면 알려 준다.
## 꼴: 128 × 128, 바탕 투명, 잉크 테두리 OUTLINE px(흰 바탕 · 고대비에서도 또렷하게). 빛 = SceneLook(허브와 같은 해 · 주변광).

const CATALOG: String = "res://core/data/progression/cosmetics.json"
const CORE_DIR: String = "res://assets/ui/cosmetics/"
const RECORD: String = "res://tests/unit/presentation/procedural/preview/cosmetic_pictures.json"
const SIDE: int = 128
const PAD: int = 7
const OUTLINE: float = 2.6
const RENDER: int = 640
const INK := Color("#1F2A44")
## 보는 쪽(도): x = 앞에서 옆으로(180 = 뒤), y = 위에서. 없으면 DEFAULT_VIEW
const DEFAULT_VIEW := Vector2(28.0, 14.0)
const VIEWS: Dictionary = {"acc_cape": Vector2(156.0, 8.0), "acc_kite": Vector2(180.0, 0.0), "acc_pinwheel": Vector2(168.0, 4.0), "outfit_glasses": Vector2(16.0, 2.0),
		"outfit_scarf": Vector2(24.0, 6.0), "outfit_bowtie": Vector2(14.0, 6.0), "acc_flag": Vector2(8.0, 0.0), "acc_lantern": Vector2(34.0, 8.0),
		"acc_tangly": Vector2(14.0, 4.0), "outfit_star_vest": Vector2(26.0, 16.0)}
## 몸에 감겨야 알아보는 옷은 보코가 입은 모습으로(목도리만 찍으면 목걸이 같다)
const WORN: Array[String] = ["outfit_scarf", "outfit_star_vest"]
## 앞부분만 찍는 것(리본만 — 목둘레 줄은 빼고): 이 z(m)보다 뒤는 자른다
const FRONT_ONLY: Dictionary = {"outfit_bowtie": -0.262}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var library := ProceduralAssetLibrary.new()
	var factory: RigFactory = RigFactory.from_key_table(_key_table(), library)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CORE_DIR))
	var record: Dictionary = {}
	for item: Dictionary in list_items():
		var rig: ProceduralRig = factory.create(&"core.rig.boko", {StringName(item["slot"]): item["visual"]}) as ProceduralRig
		var img: Image = await _shoot(rig, item)
		img.save_png(String(item["picture"]))
		record[String(item["id"])] = {"picture": item["picture"], "of": fingerprint(rig, StringName(item["slot"]))}
		rig.free()
		print("SHOT ", item["id"], " → ", item["picture"])
	var f := FileAccess.open(RECORD, FileAccess.WRITE)
	f.store_string(JSON.stringify(record, "  ", true) + "\n")
	f.close()
	quit(0)


## 구울 꾸미기 전부(Core 카탈로그 + 모든 모듈의 world.json) [{id, slot, visual, picture}]
static func list_items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOG)) as Dictionary
	for c: Variant in (core["cosmetics"] as Array):
		var d: Dictionary = c as Dictionary
		out.append({"id": d["cosmetic_id"], "slot": d["slot"], "visual": d["visual"], "picture": CORE_DIR + String(d["cosmetic_id"]).trim_prefix("core.cos_") + ".png"})
	for dir: String in DirAccess.get_directories_at("res://modules"):
		var path: String = "res://modules/%s/world.json" % dir
		if not FileAccess.file_exists(path):
			continue
		for c2: Variant in ((JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary).get("cosmetics", []) as Array):
			var m: Dictionary = c2 as Dictionary
			out.append({"id": m["cosmetic_id"], "slot": m["slot"], "visual": m["visual"], "picture": "res://modules/%s/%s" % [dir, m["icon"]]})
	return out


## 그림이 지금 물건과 같은지 견줄 값: [삼각형 수, 상자 x · y · z(m), 평균 색 r · g · b] — 몸 색은 그 색
static func fingerprint(rig: ProceduralRig, slot: StringName) -> Array:
	if slot == &"body_color":
		var c: Color = rig.get_body_color()
		return [0, 0.0, 0.0, 0.0, snappedf(c.r, 0.001), snappedf(c.g, 0.001), snappedf(c.b, 0.001)]
	var mesh: Mesh = (rig.get_cosmetic_node(slot) as MeshInstance3D).mesh
	var sum := Vector3.ZERO
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for v: Color in colors:
		sum += Vector3(v.r, v.g, v.b)
	sum /= maxf(1.0, float(colors.size()))
	var box: Vector3 = mesh.get_aabb().size
	return [LowPolyMeshBuilder.count_triangles(mesh), snappedf(box.x, 0.001), snappedf(box.y, 0.001), snappedf(box.z, 0.001),
			snappedf(sum.x, 0.001), snappedf(sum.y, 0.001), snappedf(sum.z, 0.001)]


static func _key_table() -> AssetKeyTable:
	return AssetKeyTable.from_dict(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/assets/asset_keys.json")) as Dictionary).value as AssetKeyTable


func _shoot(rig: ProceduralRig, item: Dictionary) -> Image:
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.size = Vector2i(RENDER, RENDER)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var pal := LowPolyPalette.new()
	var env := WorldEnvironment.new()
	env.environment = SceneLook.make_environment(pal, Color.WHITE)
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	vp.add_child(env)
	var sun: DirectionalLight3D = SceneLook.make_sun()
	vp.add_child(sun)
	root.add_child(vp)
	var turn := Node3D.new()
	vp.add_child(turn)
	var local: String = String(item["picture"]).get_file().get_basename()
	var subject: Node3D = rig
	if StringName(item["slot"]) != &"body_color" and not WORN.has(local):
		subject = rig.get_cosmetic_node(StringName(item["slot"]))
		subject = subject.duplicate() as Node3D
		subject.transform = Transform3D.IDENTITY
		turn.add_child(subject)
	else:
		vp.add_child(rig)
		rig.reparent(turn, false)
		(rig.get_cosmetic_node(&"hat") as Node3D).visible = false
		for n: Node in rig.find_children("*", "Node3D", true, false):
			if n.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
				(n as Node3D).visible = false
		rig.set_reduce_motion(true)
	var view: Vector2 = VIEWS.get(local, DEFAULT_VIEW)
	turn.rotation.y = PI + deg_to_rad(view.x)                     # 앞(−Z)이 카메라(+Z) 쪽
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.basis = Basis(Vector3.RIGHT, -deg_to_rad(view.y))
	vp.add_child(cam)
	for k: int in range(2):
		await process_frame
	var cut: float = float(FRONT_ONLY.get(local, INF))
	var lo := Vector3.INF
	var hi := -Vector3.INF
	var inv: Basis = cam.basis.inverse()
	for n: Node in ([subject] as Array[Node]) + subject.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		for s: int in range(mi.mesh.get_surface_count()):
			for v: Vector3 in (mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				if v.z > cut:
					continue
				var q: Vector3 = inv * (mi.global_transform * v)
				lo = lo.min(q)
				hi = hi.max(q)
	var mid: Vector3 = (lo + hi) * 0.5
	cam.position = cam.basis * Vector3(mid.x, mid.y, hi.z + 1.0)
	cam.size = maxf(hi.x - lo.x, hi.y - lo.y) * 1.04
	cam.near = 0.05
	cam.far = 1.0 + (hi.z - lo.z) + (0.02 if cut == INF else 0.0)
	cam.current = true
	for k: int in range(3):
		await process_frame
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)
	var img: Image = vp.get_texture().get_image()
	if rig.get_parent() != null:
		rig.get_parent().remove_child(rig)
	vp.queue_free()
	img.convert(Image.FORMAT_RGBA8)
	return _frame(img)


## 물건만 잘라 가운데에 맞추고(여백 PAD) 잉크 테두리를 두른다
func _frame(src: Image) -> Image:
	for y: int in range(src.get_height()):                          # 투명한 바탕에 그린 색은 투명도가 곱해져 어둡다(유리 구) — 되돌린다
		for x: int in range(src.get_width()):
			var c: Color = src.get_pixel(x, y)
			if c.a > 0.0 and c.a < 1.0:
				src.set_pixel(x, y, Color(minf(1.0, c.r / c.a), minf(1.0, c.g / c.a), minf(1.0, c.b / c.a), c.a))
	var used: Rect2i = src.get_used_rect()
	var cut: Image = src.get_region(used)
	var room: int = SIDE - 2 * PAD
	var k: float = float(room) / float(maxi(used.size.x, used.size.y))
	cut.resize(maxi(1, roundi(used.size.x * k)), maxi(1, roundi(used.size.y * k)), Image.INTERPOLATE_LANCZOS)
	var pic := Image.create(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	pic.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()), (Vector2i(SIDE, SIDE) - cut.get_size()) / 2)
	var out := Image.create(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	var reach: int = ceili(OUTLINE)
	for y: int in range(SIDE):
		for x: int in range(SIDE):
			var near: float = 0.0                                   # 가장 가까운 물건 칸의 짙기(테두리 가장자리는 부드럽게)
			for dy: int in range(-reach, reach + 1):
				for dx: int in range(-reach, reach + 1):
					var gap: float = Vector2(dx, dy).length()
					if gap > OUTLINE + 0.5 or x + dx < 0 or y + dy < 0 or x + dx >= SIDE or y + dy >= SIDE:
						continue
					near = maxf(near, (1.0 if pic.get_pixel(x + dx, y + dy).a > 0.18 else 0.0) * clampf(OUTLINE + 0.5 - gap, 0.0, 1.0))
			var top: Color = pic.get_pixel(x, y)
			var line := Color(INK, near if top.a <= 0.18 else 0.0)
			out.set_pixel(x, y, line.blend(top) if top.a > 0.0 else line)
	return out
