extends RefCounted
## 벤치 장면 만들기(PERFORMANCE_PLAN §7.1 — BENCH-00·01·02). bench_runner.gd가 preload해서 쓴다. class_name 없음(전역 이름을 늘리지 않는다).
## 모든 장면은 결정적이다: 난수는 고정 시드, 움직임은 "측정 창 시작 뒤 경과 초"의 함수(animate(t) — §7.1 대본 결정성).
##
## **대리 장면(stand-in)**: Phase 2에는 실제 퍼즐 화면(BoardView — P3)과 조립된 허브(P2-D)가 아직 없다. 그래서 BENCH-01·02의 기본 내용은
## 예산 표(§5.1·§5.2·§5.6)의 최악 조건을 흉내 낸 절차 장면이다 — 결과 파일 settings.content = "standin"으로 표시하고, 보고서는 이 값을
## "BENCH-0x 대리 장면"으로 적는다(실제 장면 측정과 섞지 않는다). BENCH-02는 `--scene=res://…` 로 조립된 허브 씬을 대신 넣을 수 있다
## (content = "scene:<경로>").
##   BENCH-00 empty_baseline : 카메라·방향광·환경만(계측 비용 기준선)
##   BENCH-01 worst_puzzle   : 퍼즐 3D = SubViewport(own_world_3d) → TextureRect(D-037), 16×16 보드(높이 0~9, 타일 = (높이 단, 재질)별
##                             MultiMesh — MM-2), 엔티티 128(상태 없는 64 = 종류별 MultiMesh, 상태 있는 64 = 개별 노드 — MM-3),
##                             움직이는 배우 1, 왼쪽 편집기 자리 = 블록 모양 패널 300개(프로그램 300노드 흉내)
##   BENCH-02 worst_hub      : 반지름 40 m 섬 + 소품(나무 750·바위 500·풀 2,500·울타리 150 — 시험 허브 기준 + 25 %)을 16 m 덩어리마다
##                             종류별 MultiMesh(MM-4, 그룹 boko_prop), NPC 8, 정해진 길을 달리며 점프하는 보코 대리 1, 깃발 8(흔들림)

const PROP_GROUP: StringName = &"boko_prop"
const SUN_GROUP: StringName = &"boko_sun"
const CHUNK_M: float = 16.0
const ISLAND_RADIUS: float = 40.0
const SEED: int = 20261130


## → {"root": Node(트리에 붙일 것), "world": Node3D(3D 내용 뿌리 — 품질 적용 대상), "viewport": Viewport(품질 적용 대상, 없으면 null),
##    "extra_viewports": Array[Dictionary{name, viewport}](렌더 시간 측정에 더할 것), "animate": Callable(t: float), "content": String}
static func build(bench_id: String) -> Dictionary:
	match bench_id:
		"BENCH-00":
			return _empty()
		"BENCH-01":
			return _puzzle()
		"BENCH-02":
			return _hub()
	return {}


static func supported_ids() -> Array[String]:
	return ["BENCH-00", "BENCH-01", "BENCH-02"]


# ------------------------------------------------------------------------------------------------ 공통
static func _sky_env() -> WorldEnvironment:
	var we := WorldEnvironment.new()
	we.name = "Env"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_32           # TX-4: 반사광 해상도 최소
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true                             # 깊이 안개(허용 — §5.5)
	env.fog_density = 0.004
	we.environment = env
	return we


static func _sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-50.0, 35.0, 0.0)
	sun.add_to_group(SUN_GROUP)
	return sun


static func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m


static func _camera(world: Node3D) -> Camera3D:
	var cam := Camera3D.new()
	cam.name = "BenchCamera"
	cam.fov = 60.0
	world.add_child(cam)
	return cam


static func _look(cam: Camera3D, eye: Vector3, target: Vector3) -> void:
	cam.transform = Transform3D(Basis.looking_at(target - eye, Vector3.UP), eye)


# ------------------------------------------------------------------------------------------------ BENCH-00
static func _empty() -> Dictionary:
	var world := Node3D.new()
	world.name = "Bench00"
	world.add_child(_sky_env())
	world.add_child(_sun())
	var cam := _camera(world)
	cam.current = true
	_look(cam, Vector3(0.0, 4.0, 8.0), Vector3.ZERO)
	return {"root": world, "world": world, "viewport": null, "extra_viewports": [], "content": "empty",
			"animate": func(_t: float) -> void: pass}


# ------------------------------------------------------------------------------------------------ BENCH-01 (대리)
static func _puzzle() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var ui := CanvasLayer.new()
	ui.name = "Bench01"
	var screen := Control.new()
	screen.name = "PuzzleScreen"
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(screen)
	# 왼쪽 편집기 자리: 블록 모양 패널 300개(스크롤 영역 안 — 프로그램 300노드 흉내)
	var editor := ScrollContainer.new()
	editor.name = "Editor"
	editor.anchor_right = 0.42
	editor.anchor_bottom = 1.0
	screen.add_child(editor)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor.add_child(col)
	var palette: Array[Color] = [Color("#1F6FE0"), Color("#FFC83D"), Color("#3DDC84"), Color("#FFA24C")]
	for i: int in range(300):
		var block := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = palette[i % palette.size()]
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 12.0 + 24.0 * float(i % 6)
		block.add_theme_stylebox_override(&"panel", sb)
		block.custom_minimum_size = Vector2(0.0, 44.0)
		col.add_child(block)
	# 오른쪽 보드 = SubViewport(own_world_3d) → TextureRect(D-037·ADR-0020)
	var view := TextureRect.new()
	view.name = "BoardView"
	view.anchor_left = 0.42
	view.anchor_right = 1.0
	view.anchor_bottom = 1.0
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	screen.add_child(view)
	var svp := SubViewport.new()
	svp.name = "BoardViewport"
	svp.own_world_3d = true
	svp.size = Vector2i(1120, 1080)
	svp.render_target_update_mode = SubViewport.UPDATE_ALWAYS   # SV-2 ① 실행 중 = 매 프레임
	screen.add_child(svp)
	view.texture = svp.get_texture()
	var world := Node3D.new()
	world.name = "Board"
	svp.add_child(world)
	world.add_child(_sky_env())
	world.add_child(_sun())
	# 16×16 타일: (높이 0~9, 재질 4종)별 MultiMesh — 같은 (모양, 재질) 조합 하나에 MultiMesh 하나
	var tile_mats: Array[StandardMaterial3D] = [_mat(Color("#7BD389")), _mat(Color("#C9B38A")), _mat(Color("#8FA3B8")),
			_mat(Color("#E6D7A8"))]
	var buckets: Dictionary = {}   # "h:m" → Array[Transform3D]
	for x: int in range(16):
		for z: int in range(16):
			var h := rng.randi_range(0, 9)
			var m := rng.randi_range(0, 3)
			var key := "%d:%d" % [h, m]
			if not buckets.has(key):
				buckets[key] = _new_xforms()
			var height := 0.4 + 0.25 * float(h)
			(buckets[key] as Array[Transform3D]).append(Transform3D(Basis.from_scale(Vector3(0.96, height, 0.96)),
					Vector3(float(x) - 7.5, height * 0.5, float(z) - 7.5)))
	for key: String in buckets.keys():
		var mi := MultiMeshInstance3D.new()
		mi.name = "Tiles_" + key.replace(":", "_")
		mi.multimesh = _multimesh(BoxMesh.new(), buckets[key] as Array[Transform3D])
		mi.material_override = tile_mats[int(key.split(":")[1])]
		world.add_child(mi)
	# 엔티티 128: 상태 없는 64(종류 4 × 16 — MultiMesh), 상태 있는 64(개별 노드)
	var gem_mesh := SphereMesh.new()
	gem_mesh.radial_segments = 12
	gem_mesh.rings = 6
	gem_mesh.radius = 0.2
	gem_mesh.height = 0.4
	for kind: int in range(4):
		var xs: Array[Transform3D] = []
		for i: int in range(16):
			xs.append(Transform3D(Basis(), Vector3(rng.randf_range(-7.5, 7.5), 3.0, rng.randf_range(-7.5, 7.5))))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Entities_%d" % kind
		mmi.multimesh = _multimesh(gem_mesh, xs)
		mmi.material_override = _mat(palette[kind])
		world.add_child(mmi)
	var stateful: Array[Node3D] = []
	for i: int in range(64):
		var e := MeshInstance3D.new()
		e.name = "Entity_%02d" % i
		var bm := BoxMesh.new()
		bm.size = Vector3(0.6, 0.8, 0.2)
		e.mesh = bm
		e.material_override = tile_mats[i % tile_mats.size()]
		e.position = Vector3(rng.randf_range(-7.5, 7.5), 3.2, rng.randf_range(-7.5, 7.5))
		world.add_child(e)
		stateful.append(e)
	var actor := MeshInstance3D.new()
	actor.name = "Actor"
	var cap := CapsuleMesh.new()
	cap.radius = 0.3
	cap.height = 1.0
	actor.mesh = cap
	actor.material_override = _mat(Color("#FFC83D"))
	world.add_child(actor)
	var cam := _camera(world)
	cam.current = true
	_look(cam, Vector3(0.0, 14.0, 13.0), Vector3(0.0, 1.5, 0.0))
	var animate := func(t: float) -> void:
		# 3배속 실행 흉내: 배우가 보드 둘레를 돌고, 상태 있는 엔티티가 돌거나 오르내린다
		var a := t * 1.2
		actor.position = Vector3(6.5 * cos(a), 3.4 + 0.3 * absf(sin(a * 3.0)), 6.5 * sin(a))
		for i: int in range(stateful.size()):
			stateful[i].rotation.y = t * 2.0 + float(i)
			stateful[i].position.y = 3.2 + 0.15 * sin(t * 4.0 + float(i))
		_look(cam, Vector3(13.0 * sin(t * 0.1), 14.0, 13.0 * cos(t * 0.1)), Vector3(0.0, 1.5, 0.0))
	return {"root": ui, "world": world, "viewport": svp, "extra_viewports": [{"name": "puzzle_board", "viewport": svp}],
			"content": "standin", "animate": animate}


# ------------------------------------------------------------------------------------------------ BENCH-02 (대리)
static func _hub() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED + 2
	var world := Node3D.new()
	world.name = "Bench02"
	world.add_child(_sky_env())
	world.add_child(_sun())
	# 섬: 낮은 원기둥(지형 상한 40,000 삼각형 안) + 물
	var island := MeshInstance3D.new()
	island.name = "Island"
	var cyl := CylinderMesh.new()
	cyl.top_radius = ISLAND_RADIUS
	cyl.bottom_radius = ISLAND_RADIUS * 0.85
	cyl.height = 4.0
	cyl.radial_segments = 96
	cyl.rings = 4
	island.mesh = cyl
	island.position = Vector3(0.0, -2.0, 0.0)
	island.material_override = _mat(Color("#7BD389"))
	world.add_child(island)
	var water := MeshInstance3D.new()
	water.name = "Water"
	var plane := PlaneMesh.new()
	plane.size = Vector2(400.0, 400.0)
	water.mesh = plane
	water.position = Vector3(0.0, -1.5, 0.0)
	water.material_override = _mat(Color("#5DB7E8"))
	world.add_child(water)
	# 소품: 종류별 메시(§5.2 상한 안의 로우폴리) × 16 m 덩어리별 MultiMesh(MM-4)
	var tree := CylinderMesh.new()   # 원뿔 나무 — 삼각형 ≈ 2 × 12 × 2
	tree.top_radius = 0.0
	tree.bottom_radius = 1.2
	tree.height = 3.5
	tree.radial_segments = 12
	tree.rings = 1
	var rock := SphereMesh.new()     # 바위 ≈ 8 × 4 × 2 = 64
	rock.radial_segments = 8
	rock.rings = 4
	rock.radius = 0.6
	rock.height = 0.8
	var grass := BoxMesh.new()       # 풀 12
	grass.size = Vector3(0.3, 0.4, 0.05)
	var fence := BoxMesh.new()       # 울타리 12
	fence.size = Vector3(1.8, 0.8, 0.12)
	var kinds: Array[Dictionary] = [
		{"name": "Trees", "mesh": tree, "count": 750, "color": Color("#2E8B57"), "y": 1.75},
		{"name": "Rocks", "mesh": rock, "count": 500, "color": Color("#8FA3B8"), "y": 0.2},
		{"name": "Grass", "mesh": grass, "count": 2500, "color": Color("#5FBF4F"), "y": 0.2},
		{"name": "Fences", "mesh": fence, "count": 150, "color": Color("#C9A26B"), "y": 0.4},
	]
	for k: Dictionary in kinds:
		var chunks: Dictionary = {}   # Vector2i → Array[Transform3D]
		for i: int in range(int(k["count"])):
			var r := ISLAND_RADIUS * 0.92 * sqrt(rng.randf())
			var a := rng.randf() * TAU
			var p := Vector3(r * cos(a), float(k["y"]), r * sin(a))
			var c := Vector2i(floori(p.x / CHUNK_M), floori(p.z / CHUNK_M))
			if not chunks.has(c):
				chunks[c] = _new_xforms()
			(chunks[c] as Array[Transform3D]).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p))
		var mat := _mat(k["color"] as Color)
		for c: Vector2i in chunks.keys():
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_%d_%d" % [String(k["name"]), c.x, c.y]
			mmi.multimesh = _multimesh(k["mesh"] as Mesh, chunks[c] as Array[Transform3D])
			mmi.material_override = mat
			mmi.add_to_group(PROP_GROUP)
			world.add_child(mmi)
	# NPC 8(캡슐 + 머리), 깃발 8
	var npcs: Array[Node3D] = []
	for i: int in range(8):
		var npc := Node3D.new()
		npc.name = "Npc_%d" % i
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.4
		cap.height = 1.4
		body.mesh = cap
		body.position = Vector3(0.0, 0.7, 0.0)
		body.material_override = _mat(Color.from_hsv(float(i) / 8.0, 0.5, 0.95))
		npc.add_child(body)
		var a := TAU * float(i) / 8.0
		npc.position = Vector3(18.0 * cos(a), 0.0, 18.0 * sin(a))
		world.add_child(npc)
		npcs.append(npc)
	var flags: Array[Node3D] = []
	for i: int in range(8):
		var flag := MeshInstance3D.new()
		flag.name = "Flag_%d" % i
		var q := QuadMesh.new()
		q.size = Vector2(1.2, 0.7)
		flag.mesh = q
		flag.material_override = _mat(Color("#FFA24C"))
		var a := TAU * (float(i) + 0.5) / 8.0
		flag.position = Vector3(30.0 * cos(a), 3.0, 30.0 * sin(a))
		world.add_child(flag)
		flags.append(flag)
	# 보코 대리: 정해진 길(8자)을 달리며 2 s마다 점프
	var boko := MeshInstance3D.new()
	boko.name = "BokoStandIn"
	var bcap := CapsuleMesh.new()
	bcap.radius = 0.35
	bcap.height = 1.0
	boko.mesh = bcap
	boko.material_override = _mat(Color("#FFC83D"))
	world.add_child(boko)
	var cam := _camera(world)
	cam.current = true
	var animate := func(t: float) -> void:
		var a := t * 0.35
		var pos := Vector3(22.0 * sin(a), 0.5, 14.0 * sin(2.0 * a))
		var phase := fmod(t, 2.0)
		if phase < 0.6:
			pos.y += 1.2 * sin(phase / 0.6 * PI)
		boko.position = pos
		for i: int in range(npcs.size()):
			npcs[i].rotation.y = t * 0.5 + float(i)
		for i: int in range(flags.size()):
			flags[i].rotation = Vector3(0.0, TAU * float(i) / 8.0, 0.15 * sin(t * 5.0 + float(i)))
		# 카메라 고정 경로: 보코 뒤 위에서 따라감
		var back := Vector3(-cos(a), 0.0, -sin(a)) * 9.0
		_look(cam, pos + back + Vector3(0.0, 6.0, 0.0), pos + Vector3(0.0, 1.0, 0.0))
	return {"root": world, "world": world, "viewport": null, "extra_viewports": [], "content": "standin", "animate": animate}


static func _multimesh(mesh: Mesh, xforms: Array[Transform3D]) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	return mm


static func _new_xforms() -> Array[Transform3D]:
	var xs: Array[Transform3D] = []
	return xs
