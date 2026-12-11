extends SceneTree
## [개발용 화면 확인 — 테스트 suite 아님, 게임 빌드에 안 들어감(tests/**)] P5-WA 공장 상징 소품(LowPolyFactory — GAME_DESIGN §9.8)을 실제 창
## (Compatibility 렌더러)으로 그려 build/evidence/P5/factory/*.png로 저장한다(아트 리뷰 A-1·A-7·A-8 — 사람 확인 대기). 창 모드로만 뜻이 있다.
## 실행: godot --path . --resolution 1280x720 -s res://tests/unit/presentation/procedural/preview/factory_preview_capture.gd
## 장면: ① 키·모양 하나씩(작은 섬 위 — 갤러리 시트) ② 상태 쌍 나란히 + 흑백 사본(색만으로 나누지 않는지 — §9.3 5 · A-7)
## ③ 공장 구석 모음(공장 팔레트 · 보코 · 원기둥 NPC · 구 NPC 셋 — 실루엣·크기 비교, R-β "로봇형 소품은 NPC와 다른 실루엣").
## 배치는 실물 배치기(HubProps) + 실물 자산 키 표 — world.json props와 같은 길. NPC 액세서리(§9.8 — P5-WB)는 아직 없어 몸만.

const OUT_DIR: String = "res://build/evidence/P5/factory"
const SIZE: Vector2i = Vector2i(1280, 720)
## 공장 월드 theme.palette(GAME_DESIGN §9.2 W2 행)
const THEME: Dictionary = {"sky_top": "#7FB8E6", "sky_bottom": "#FBE3C4", "tile_top": "#9FB2C4", "tile_side": "#5B6C80",
		"accent": "#FF8C42", "fog": "#F3E6D8"}
## [이름, [[키 접미, variant, 위치, yaw 도]…], 화면 크기(m), 흑백 사본]
const GALLERY: Array = [
	["windmill", [["factory_windmill", "0", Vector3.ZERO, 0.0], ["factory_windmill", "1", LowPolyFactory.WINDMILL_AXIS, 0.0]], 7.5, false],
	["windmill_blades", [["factory_windmill", "1", Vector3(0.0, 2.5, 0.0), 0.0]], 5.0, false],
	["hall", [["factory_hall", "0", Vector3.ZERO, 0.0]], 9.5, false],
	["lamp_pair", [["factory_lamp", "0", Vector3(-0.6, 0.0, 0.0), 0.0], ["factory_lamp", "1", Vector3(0.6, 0.0, 0.0), 0.0]], 2.6, true],
	["shelf_tidy", [["factory_shelf", "0", Vector3.ZERO, 0.0]], 3.4, false],
	["shelf_messy", [["factory_shelf", "1", Vector3.ZERO, 0.0]], 3.4, false],
	["shelf_pair", [["factory_shelf", "0", Vector3(-1.5, 0.0, 0.0), 0.0], ["factory_shelf", "1", Vector3(1.5, 0.0, 0.0), 0.0]], 5.2, true],
	["crate_stacks", [["factory_crate_stack", "0", Vector3(-1.2, 0.0, 0.0), 0.0], ["factory_crate_stack", "1", Vector3(0.0, 0.0, 0.0), 0.0],
			["factory_crate_stack", "2", Vector3(1.2, 0.0, 0.0), 0.0]], 3.6, false],
	["conveyor_pair", [["factory_conveyor", "0/4", Vector3(-0.9, 0.0, 0.0), 0.0], ["factory_conveyor", "1/4", Vector3(0.9, 0.0, 0.0), 0.0]], 4.6, true],
	["conveyor_long", [["factory_conveyor", "1/12", Vector3.ZERO, 90.0]], 9.0, false],
	["charger_pair", [["factory_charger", "0", Vector3(-1.0, 0.0, 0.0), 0.0], ["factory_charger", "1", Vector3(1.0, 0.0, 0.0), 0.0]], 3.6, true],
	["gears", [["factory_gear", "0", Vector3(-1.4, 1.4, 0.0), 0.0], ["factory_gear", "0/0.6", Vector3(0.6, 0.8, 0.0), 0.0],
			["factory_gear", "0/2.4", Vector3(3.2, 2.5, 0.6), 0.0]], 7.0, false],
	["bubble_vent", [["factory_bubble_vent", "0", Vector3.ZERO, 0.0]], 3.6, false],
]

## 키가 큰 것은 화면 가운데 높이를 따로(m)
const TALL: Dictionary = {"windmill": 3.4, "bubble_vent": 1.7}

var _world: Node3D
var _cam: Camera3D
var _palette: LowPolyPalette
var _library: ProceduralAssetLibrary
var _table: AssetKeyTable
var _factory: RigFactory
var _shots: Array[Dictionary] = []
var _index: int = -1
var _frames: int = 0
var _sheet_cells: Dictionary = {}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_palette = LowPolyPalette.from_theme(THEME)
	_library = ProceduralAssetLibrary.new(_palette)
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string("res://core/data/assets/asset_keys.json"))
	_table = AssetKeyTable.from_dict(j.data).value
	_factory = RigFactory.from_key_table(_table, _library)
	_factory.set_npc_looks({
		"preview.npc_cylinder": {"rig": "core.rig.npc_cylinder", "appearance": {"body_color": "#7FA7FF"}},
		"preview.npc_sphere_a": {"rig": "core.rig.npc_sphere", "appearance": {"body_color": "#9FE8FF"}},
		"preview.npc_sphere_b": {"rig": "core.rig.npc_sphere", "appearance": {"body_color": "#FFB0C8"}},
		"preview.npc_sphere_c": {"rig": "core.rig.npc_sphere", "appearance": {"body_color": "#C8F08A"}},
	})
	root.size = SIZE
	_world = Node3D.new()
	_world.name = "PreviewWorld"
	root.add_child(_world)
	_add_environment()
	_cam = Camera3D.new()
	_cam.fov = 50.0
	_world.add_child(_cam)
	_cam.current = true
	for g: Array in GALLERY:
		_shots.append({"name": "gallery_" + String(g[0]), "sheet": "gallery", "gray": bool(g[3]),
				"setup": _gallery.bind(g[1] as Array, float(g[2]), float(TALL.get(String(g[0]), 0.0)))})
	var corner: Array = [
		["corner_overview", Vector3(15.0, 13.0, -17.0), Vector3(0.0, 1.5, 0.0), 50.0],
		["corner_boko_view", Vector3(1.5, 2.4, -9.5), Vector3(0.0, 1.6, 2.0), 60.0],
		["corner_charger_npcs", Vector3(-3.5, 2.6, -7.0), Vector3(-5.5, 0.8, -2.0), 55.0],
	]
	for c: Array in corner:
		_shots.append({"name": String(c[0]), "sheet": "corner", "gray": false, "setup": _corner.bind(c[1] as Vector3, c[2] as Vector3, float(c[3]))})


func _add_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = _palette.sky_top
	sm.sky_horizon_color = _palette.sky_bottom
	sm.ground_horizon_color = _palette.sky_bottom
	sm.ground_bottom_color = _palette.sky_bottom.darkened(0.05)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE.lerp(_palette.sky_bottom, 0.35)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	_world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#FFF6E8")
	sun.light_energy = 0.9
	sun.shadow_enabled = false
	sun.basis = Basis.looking_at(Vector3(-0.45, -0.75, 0.55), Vector3.UP)
	_world.add_child(sun)


func _process(_delta: float) -> bool:
	_frames += 1
	if _index < 0 or _frames >= 12:
		if _index >= 0:
			_capture(_shots[_index])
		_index += 1
		_frames = 0
		if _index >= _shots.size():
			_write_sheets()
			print("FACTORY_PREVIEW DONE shots=%d dir=%s" % [_shots.size(), OUT_DIR])
			return true
		_clear_world()
		var setup: Callable = _shots[_index]["setup"]
		setup.call()
	return false


## 소품 여럿을 마커 자리에 실물 배치기로 놓는다 → 마커 씬
func _place(items: Array, collide: bool) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Props"
	var props: Array = []
	for k: int in range(items.size()):
		var it: Array = items[k]
		var m := Marker3D.new()
		m.name = "Spot%d" % k
		m.position = it[2] as Vector3
		m.rotation_degrees = Vector3(0.0, float(it[3]), 0.0)
		holder.add_child(m)
		props.append({"marker": String(m.name), "asset": "core.mesh." + String(it[0]), "variant": String(it[1]), "collide": collide})
	_add(holder)
	var report: Dictionary = HubProps.from_key_table(_table, _library).apply(props, holder)
	if not (report["warnings"] as PackedStringArray).is_empty():
		push_warning(str(report["warnings"]))
	return holder


func _gallery(items: Array, frame: float, center_y: float) -> void:
	var base := MeshInstance3D.new()
	base.mesh = _library.build_mesh(&"island_chunk")
	base.scale = Vector3.ONE * maxf(frame / 2.4, 1.0)
	_add(base)
	_place(items, false)
	var center := Vector3(0.0, center_y if center_y > 0.0 else frame * 0.3, 0.0)
	# 앞(−Z)에서 비스듬히 — 생성기 앞면이 보이게
	_look(center + Vector3(frame * 0.85, frame * 0.55, -frame * 1.35), center, 45.0)


## 공장 구석 모음: 섬 + 홀 · 언덕 위 바람개비 · 램프 쌍 · 선반 · 상자 더미 · 컨베이어 · 충전기 + NPC · 톱니 · 통풍구 · 보코
func _corner(from: Vector3, at: Vector3, fov: float) -> void:
	var island := MeshInstance3D.new()
	island.mesh = _library.build_mesh_sized(&"island_hub", 0, 14.0)
	_add(island)
	var hill := MeshInstance3D.new()
	hill.mesh = _library.build_mesh(&"hill")
	hill.position = Vector3(6.5, 0.0, 6.0)
	_add(hill)
	var mill_at := Vector3(6.5, 1.0, 6.0)
	var mill_yaw: float = 20.0
	var axis_world: Vector3 = mill_at + Basis(Vector3.UP, deg_to_rad(mill_yaw)) * LowPolyFactory.WINDMILL_AXIS
	_place([
		["factory_hall", "0", Vector3(0.0, 0.0, 6.5), 0.0],
		["factory_windmill", "0", mill_at, mill_yaw],
		["factory_windmill", "1", axis_world, mill_yaw],
		["factory_lamp", "1", Vector3(-2.2, 0.0, 2.6), 0.0],
		["factory_lamp", "0", Vector3(2.4, 0.0, 2.6), 0.0],
		["factory_shelf", "1", Vector3(6.0, 0.0, -2.0), 90.0],
		["factory_crate_stack", "2", Vector3(6.3, 0.0, -4.4), 10.0],
		["factory_crate_stack", "0", Vector3(5.2, 0.0, -4.9), -15.0],
		["factory_conveyor", "1/7", Vector3(1.6, 0.0, -1.2), 90.0],
		["factory_charger", "1", Vector3(-5.5, 0.0, -1.5), -66.0],
		["factory_charger", "0", Vector3(-6.4, 0.0, 1.2), -51.0],
		["factory_gear", "0/1.0", Vector3(3.8, 1.0, 1.4), 30.0],
		["factory_bubble_vent", "0", Vector3(-6.0, 0.0, 5.5), 0.0],
		["plaza", "0/2.6", Vector3(0.0, 0.0, -4.0), 0.0],
	], true)
	var boko: CharacterRig = _factory.create(&"core.rig.boko")
	boko.position = Vector3(0.6, 0.0, -4.5)
	boko.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	_add(boko)
	var npcs: Array = [["preview.npc_cylinder", Vector3(-1.2, 0.0, 2.0), 0.0], ["preview.npc_sphere_a", Vector3(-4.3, 0.0, -2.6), -40.0],
			["preview.npc_sphere_b", Vector3(-5.4, 0.0, -3.2), -20.0], ["preview.npc_sphere_c", Vector3(-6.5, 0.0, -2.6), 0.0]]
	for n: Array in npcs:
		var rig: CharacterRig = _factory.create_npc(StringName(n[0]))
		rig.position = n[1] as Vector3
		rig.rotation_degrees = Vector3(0.0, float(n[2]), 0.0)
		_add(rig)
	_look(from, at, fov)


func _capture(shot: Dictionary) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [OUT_DIR, shot["name"]])
	if bool(shot.get("gray", false)):
		var g: Image = img.duplicate()
		g.convert(Image.FORMAT_RGBA8)
		for y: int in range(g.get_height()):
			for x: int in range(g.get_width()):
				var c: Color = g.get_pixel(x, y)
				var l: float = c.get_luminance()
				g.set_pixel(x, y, Color(l, l, l, 1.0))
		g.save_png("%s/%s_gray.png" % [OUT_DIR, shot["name"]])
	var sheet: String = String(shot.get("sheet", ""))
	if sheet != "":
		if not _sheet_cells.has(sheet):
			_sheet_cells[sheet] = []
		(_sheet_cells[sheet] as Array).append(img)


func _write_sheets() -> void:
	for sheet: String in _sheet_cells.keys():
		var cells: Array = _sheet_cells[sheet]
		var cols: int = 4 if cells.size() > 3 else cells.size()
		var rows: int = int(ceil(float(cells.size()) / float(cols)))
		var cw: int = int(SIZE.x / 2.0)
		var ch: int = int(SIZE.y / 2.0)
		var out := Image.create(cw * cols, ch * rows, false, Image.FORMAT_RGBA8)
		out.fill(Color.WHITE)
		for i: int in range(cells.size()):
			var c: Image = (cells[i] as Image).duplicate()
			c.convert(Image.FORMAT_RGBA8)
			c.resize(cw, ch, Image.INTERPOLATE_BILINEAR)
			out.blit_rect(c, Rect2i(0, 0, cw, ch), Vector2i((i % cols) * cw, int(i / float(cols)) * ch))
		out.save_png("%s/%s.png" % [OUT_DIR, sheet])


func _clear_world() -> void:
	for c: Node in _world.get_children():
		if c.has_meta("shot"):
			_world.remove_child(c)
			c.free()


func _add(n: Node3D) -> Node3D:
	n.set_meta("shot", true)
	_world.add_child(n)
	return n


func _look(from: Vector3, at: Vector3, fov: float) -> void:
	_cam.fov = fov
	_cam.position = from
	_cam.look_at(at, Vector3.UP)
