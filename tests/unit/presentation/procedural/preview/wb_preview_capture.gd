extends SceneTree
## [개발용 화면 확인 — 테스트 suite 아님, 게임 빌드에 안 들어감(tests/**)] P5-WB 숲 · 별항구 상징 소품 · NPC 액세서리 · 월드 모자 · 효과(GAME_DESIGN §9.8)를
## 실제 창(Compatibility 렌더러)으로 그려 build/evidence/P5/wb/*.png로 저장한다(아트 리뷰 A-1·A-6·A-7·A-8·A-9 — 사람 확인 대기). 창 모드로만 뜻이 있다.
## 실행: godot --path . --resolution 1280x720 -s res://tests/unit/presentation/procedural/preview/wb_preview_capture.gd
## 장면: ① 키·모양 갤러리(각 월드 팔레트 · 작은 섬 위) ② 상태 쌍 나란히 + 흑백 사본(§9.3 5 · A-7) ③ NPC 겉모습 줄(몸 + 액세서리 — 보코 옆, 흑백 사본:
## 실루엣) ④ 월드 모자를 쓴 보코 셋(흑백 사본) ⑤ 효과 셋(늘 도는 효과 — 입자가 퍼진 뒤) ⑥ 숲 구석 · 별항구 구석(배치 구도 — 버섯은 광장 둘레, 셈은 둥근 머리).
## 배치는 실물 배치기(HubProps) + 실물 자산 키 표 + 실물 RigFactory — world.json props · npcs와 같은 길.

const OUT_DIR: String = "res://build/evidence/P5/wb"
const SIZE: Vector2i = Vector2i(1280, 720)
const W3: Dictionary = {"sky_top": "#7B6FD6", "sky_bottom": "#F6C6E0", "tile_top": "#5DB88A", "tile_side": "#7A5C8C",
		"accent": "#FFE66D", "fog": "#DCD3F7"}
const W4: Dictionary = {"sky_top": "#3B3F9E", "sky_bottom": "#8A7BE0", "tile_top": "#D3DCEB", "tile_side": "#7A86A8",
		"accent": "#4DF0FF", "fog": "#5A5FB8"}
const W2: Dictionary = {"sky_top": "#7FB8E6", "sky_bottom": "#FBE3C4", "tile_top": "#9FB2C4", "tile_side": "#5B6C80",
		"accent": "#FF8C42", "fog": "#F3E6D8"}
## [이름, 팔레트, [[키 접미, variant, 위치, yaw 도]…], 화면 크기(m), 흑백 사본, 가운데 높이(0 = 자동)]
const GALLERY: Array = [
	["mushroom_giants", "w3", [["forest_mushroom_giant", "0", Vector3(-2.6, 0, 0), 0.0], ["forest_mushroom_giant", "1", Vector3(0.0, 0, 0), 0.0],
			["forest_mushroom_giant", "2", Vector3(2.6, 0, 0), 0.0]], 7.0, false, 1.3],
	["mushroom_sizes", "w3", [["forest_mushroom_giant", "0/1.2", Vector3(-2.0, 0, 0), 0.0], ["forest_mushroom_giant", "0", Vector3(0.0, 0, 0), 0.0],
			["forest_mushroom_giant", "0/4", Vector3(3.0, 0, 0.5), 0.0]], 8.0, false, 1.8],
	["mushroom_clusters", "w3", [["forest_mushroom_cluster", "0", Vector3(-1.2, 0, 0), 0.0], ["forest_mushroom_cluster", "1", Vector3(0.0, 0, 0), 0.0],
			["forest_mushroom_cluster", "2", Vector3(1.2, 0, 0), 0.0]], 3.0, false, 0.3],
	["lantern_pair", "w3", [["forest_firefly_lantern", "0", Vector3(-0.5, 0, 0), 0.0], ["forest_firefly_lantern", "1", Vector3(0.5, 0, 0), 0.0]],
			2.2, true, 0.8],
	["fog_banks", "w3", [["forest_fog_bank", "0/2.5", Vector3(-5.5, 0, 0), 0.0], ["forest_fog_bank", "1/2.5", Vector3(0.0, 0, 0), 0.0],
			["forest_fog_bank", "2/2.5", Vector3(5.5, 0, 0), 0.0]], 13.0, false, 1.5],
	["turtle_rock", "w3", [["forest_turtle_rock", "0", Vector3.ZERO, 30.0]], 5.0, false, 0.6],
	["vine_arch", "w3", [["forest_vine_arch", "0", Vector3.ZERO, 0.0]], 4.5, false, 1.5],
	["signpost_logs", "w3", [["forest_signpost", "0", Vector3(-1.2, 0, 0), 0.0], ["forest_log", "0/2.4", Vector3(1.0, 0, 0.2), 0.0]], 4.0, false, 0.7],
	["deck_panel", "w4", [["space_deck_panel", "0/3", Vector3.ZERO, 0.0]], 7.0, false, 0.2],
	["starship_pair", "w4", [["space_starship", "0", Vector3(-3.2, 0, 0), 0.0], ["space_starship", "1", Vector3(3.2, 0, 0), 0.0]], 11.0, true, 2.2],
	["telescope_antenna", "w4", [["space_telescope", "0", Vector3(-1.2, 0, 0), 20.0], ["space_antenna", "0", Vector3(1.2, 0, 0), -20.0]], 4.2, false, 1.1],
	["constellation_all", "w4", [["space_constellation", "0", Vector3(0, 0.5, 0), 0.0], ["space_constellation", "1", Vector3(0, 0.5, 0), 0.0],
			["space_constellation", "2", Vector3(0, 0.5, 0), 0.0], ["space_constellation", "3", Vector3(0, 0.5, 0), 0.0]], 4.6, false, 1.6],
	["constellation_pieces", "w4", [["space_constellation", "0", Vector3(-4.5, 0.3, 0), 0.0], ["space_constellation", "1", Vector3(-1.5, 0.3, 0), 0.0],
			["space_constellation", "2", Vector3(1.5, 0.3, 0), 0.0], ["space_constellation", "3", Vector3(4.5, 0.3, 0), 0.0]], 10.0, false, 1.3],
	["blackboard", "w4", [["space_blackboard", "0", Vector3.ZERO, 0.0]], 2.8, false, 1.1],
	["signal_pair", "w4", [["space_signal_light", "0", Vector3(-0.5, 0, 0), 0.0], ["space_signal_light", "1", Vector3(0.5, 0, 0), 0.0]], 2.4, true, 0.9],
	["planets", "w4", [["space_planet_orb", "0", Vector3(-2.2, 1.0, 0), 0.0], ["space_planet_orb", "1", Vector3(0.2, 1.0, 0), 0.0],
			["space_planet_orb", "2", Vector3(2.4, 1.0, 0), 0.0]], 6.0, false, 1.0],
	["training_ring", "w4", [["space_training_ring", "0", Vector3.ZERO, 25.0]], 4.0, false, 1.5],
]
## NPC 겉모습 줄(§9.8): [id, 리그, 몸 색, 액세서리]
const NPCS: Array = [
	["otto", "core.rig.npc_cylinder", "#7FA7FF", "core.mesh.acc_gear_top"],
	["do", "core.rig.npc_sphere", "#9FE8FF", "core.mesh.acc_antenna"],
	["bandi", "core.rig.npc_sphere", "#FFE66D", "core.mesh.acc_leaf_wings"],
	["pori", "core.rig.npc_basic", "#F7A8B8", "core.mesh.acc_mushroom_cap"],
	["sori", "core.rig.npc_basic", "#A8D8F7", "core.mesh.acc_mushroom_cap"],
	["moss", "core.rig.npc_turtle", "#5DB88A", null],
	["nova", "core.rig.npc_cone", "#B69CFF", "core.mesh.acc_round_helmet"],
	["sem", "core.rig.npc_box", "#E8B04A", "core.mesh.acc_number_screen"],
]

var _world: Node3D
var _cam: Camera3D
var _sky: ProceduralSkyMaterial
var _env: Environment
var _table: AssetKeyTable
var _shots: Array[Dictionary] = []
var _index: int = -1
var _frames: int = 0
var _started_ms: int = 0
var _sheet_cells: Dictionary = {}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string("res://core/data/assets/asset_keys.json"))
	_table = AssetKeyTable.from_dict(j.data).value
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
		_shots.append({"name": "gallery_" + String(g[0]), "sheet": "gallery_" + String(g[1]), "gray": bool(g[4]), "wait": 0.4,
				"setup": _gallery.bind(String(g[1]), g[2] as Array, float(g[3]), float(g[5]))})
	_shots.append({"name": "npc_lineup", "sheet": "people", "gray": true, "wait": 0.4, "setup": _npc_lineup})
	_shots.append({"name": "npc_lineup_back", "sheet": "people", "gray": false, "wait": 0.4, "setup": _npc_lineup.bind(true)})
	_shots.append({"name": "hats_on_boko", "sheet": "people", "gray": true, "wait": 0.4, "setup": _hats})
	for fx: Array in [["fireflies", "w3"], ["bubbles", "w2"], ["stardust", "w4"]]:
		_shots.append({"name": "fx_" + String(fx[0]), "sheet": "fx", "gray": false, "wait": 3.5, "setup": _fx.bind(String(fx[0]), String(fx[1]))})
	_shots.append({"name": "corner_forest", "sheet": "corner", "gray": false, "wait": 3.0, "setup": _forest_corner})
	_shots.append({"name": "corner_forest_boko_view", "sheet": "corner", "gray": false, "wait": 3.0, "setup": _forest_corner.bind(true)})
	_shots.append({"name": "corner_space", "sheet": "corner", "gray": false, "wait": 3.0, "setup": _space_corner})
	_shots.append({"name": "corner_space_boko_view", "sheet": "corner", "gray": false, "wait": 3.0, "setup": _space_corner.bind(true)})


func _add_environment() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky = ProceduralSkyMaterial.new()
	sky.sky_material = _sky
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_energy = 0.62
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = _env
	_world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#FFF6E8")
	sun.light_energy = 0.9
	sun.shadow_enabled = false
	sun.basis = Basis.looking_at(Vector3(-0.45, -0.75, 0.55), Vector3.UP)
	_world.add_child(sun)


func _palette(name: String) -> LowPolyPalette:
	var theme: Dictionary = W3 if name == "w3" else (W4 if name == "w4" else W2)
	var p := LowPolyPalette.from_theme(theme)
	_sky.sky_top_color = p.sky_top
	_sky.sky_horizon_color = p.sky_bottom
	_sky.ground_horizon_color = p.sky_bottom
	_sky.ground_bottom_color = p.sky_bottom.darkened(0.05)
	_env.ambient_light_color = Color.WHITE.lerp(p.sky_bottom, 0.35)
	return p


## 장면마다 실제 시간(초)을 기다린다 — 창 실행은 프레임이 빨라서 프레임 수로 기다리면 입자(고정 30 fps 시뮬레이션)가 거의 나오지 않는다
func _process(_delta: float) -> bool:
	_frames += 1
	var wait_ms: int = int(float(_shots[_index].get("wait", 0.4)) * 1000.0) if _index >= 0 else 0
	if _index < 0 or (_frames >= 8 and Time.get_ticks_msec() - _started_ms >= wait_ms):
		if _index >= 0:
			_capture(_shots[_index])
		_index += 1
		_frames = 0
		if _index >= _shots.size():
			_write_sheets()
			print("WB_PREVIEW DONE shots=%d dir=%s" % [_shots.size(), OUT_DIR])
			return true
		_clear_world()
		var setup: Callable = _shots[_index]["setup"]
		setup.call()
		_started_ms = Time.get_ticks_msec()
	return false


func _place(lib: ProceduralAssetLibrary, items: Array, collide: bool) -> Node3D:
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
		var key: String = String(it[0])
		props.append({"marker": String(m.name), "asset": key if key.begins_with("core.") else "core.mesh." + key,
				"variant": null if it[1] == null else String(it[1]), "collide": collide})
	_add(holder)
	var report: Dictionary = HubProps.from_key_table(_table, lib).apply(props, holder)
	if not (report["warnings"] as PackedStringArray).is_empty():
		push_warning(str(report["warnings"]))
	return holder


func _gallery(pal: String, items: Array, frame: float, center_y: float) -> void:
	var lib := ProceduralAssetLibrary.new(_palette(pal))
	var base := MeshInstance3D.new()
	base.mesh = lib.build_mesh(&"island_chunk")
	base.scale = Vector3.ONE * maxf(frame / 2.4, 1.0)
	_add(base)
	_place(lib, items, false)
	var center := Vector3(0.0, center_y if center_y > 0.0 else frame * 0.3, 0.0)
	_look(center + Vector3(frame * 0.6, frame * 0.4, -frame * 1.3), center, 45.0)


func _factory(lib: ProceduralAssetLibrary) -> RigFactory:
	var f := RigFactory.from_key_table(_table, lib)
	var looks: Dictionary = {}
	for n: Array in NPCS:
		looks["preview." + String(n[0])] = {"rig": n[1], "appearance": {"body_color": n[2], "accessory": n[3]}}
	f.set_npc_looks(looks)
	return f


## NPC 겉모습 줄 + 보코(앞 또는 뒤에서)
func _npc_lineup(from_back: bool = false) -> void:
	var lib := ProceduralAssetLibrary.new(_palette("w3"))
	var base := MeshInstance3D.new()
	base.mesh = lib.build_mesh_sized(&"island_hub", 0, 8.0)
	_add(base)
	var f: RigFactory = _factory(lib)
	var x: float = -4.0
	var boko: CharacterRig = f.create(&"core.rig.boko")
	boko.position = Vector3(x, 0.0, 0.0)
	_add(boko)
	for n: Array in NPCS:
		x += 1.0
		var rig: CharacterRig = f.create_npc(StringName("preview." + String(n[0])))
		rig.position = Vector3(x, 0.0, 0.0)
		_add(rig)
	var at := Vector3(0.0, 0.7, 0.0)
	_look(at + Vector3(0.0, 1.2, 7.5 if from_back else -7.5), at, 50.0)


## 월드 모자 셋을 쓴 보코(앞에서 비스듬히) + 기본 모자 보코
func _hats() -> void:
	var lib := ProceduralAssetLibrary.new(_palette("w4"))
	var base := MeshInstance3D.new()
	base.mesh = lib.build_mesh(&"island_chunk")
	_add(base)
	var f: RigFactory = _factory(lib)
	var keys: Array = [null, "core.mesh.hat_gear", "core.mesh.hat_mushroom", "core.mesh.hat_bubble"]
	for k: int in range(keys.size()):
		var loadout: Dictionary = {} if keys[k] == null else {&"hat": {"kind": "procedural", "key": keys[k]}}
		var boko: CharacterRig = f.create(&"core.rig.boko", loadout)
		boko.position = Vector3(-1.5 + float(k), 0.0, 0.0)
		boko.rotation_degrees = Vector3(0.0, 180.0 - 20.0, 0.0)
		_add(boko)
	var at := Vector3(0.0, 0.55, 0.0)
	_look(at + Vector3(0.8, 0.9, 3.2), at, 45.0)


func _fx(name: String, pal: String) -> void:
	var lib := ProceduralAssetLibrary.new(_palette(pal))
	var base := MeshInstance3D.new()
	base.mesh = lib.build_mesh(&"island_chunk")
	base.scale = Vector3.ONE * 1.6
	_add(base)
	var items: Array = [["core.fx." + name, null, Vector3(0.0, 1.0, 0.0), 0.0]]
	if name == "bubbles":
		items = [["factory_bubble_vent", "0", Vector3.ZERO, 0.0], ["core.fx.bubbles", null, LowPolyFactory.BUBBLE_VENT_MOUTH, 0.0]]
	elif name == "fireflies":
		items.append(["forest_firefly_lantern", "1", Vector3(1.2, 0.0, 0.4), 0.0])
	elif name == "stardust":
		items[0][2] = Vector3(0.0, 2.6, 0.0)
		items.append(["space_signal_light", "1", Vector3(0.8, 0.0, 0.3), 0.0])
	_place(lib, items, false)
	var at := Vector3(0.0, 1.3, 0.0)
	_look(at + Vector3(1.5, 1.4, -5.0), at, 50.0)


## 숲 구석: 버섯 광장(바닥은 가운데 비우고 큰 버섯은 둘레) · 반딧불 등불 · 안개 덩어리 · 거북 바위 + 모스 · 덩굴 아치 · 갈림길 + 쌍둥이 · 반디
func _forest_corner(boko_view: bool = false) -> void:
	var lib := ProceduralAssetLibrary.new(_palette("w3"))
	var island := MeshInstance3D.new()
	island.mesh = lib.build_mesh_sized(&"island_hub", 0, 15.0)
	_add(island)
	var items: Array = [["plaza", "0/4", Vector3.ZERO, 0.0]]
	for k: int in range(6):
		var a: float = TAU * float(k) / 6.0 + 0.4
		items.append(["forest_mushroom_giant", "%d/%s" % [k % 3, 2.0 + 0.5 * float(k % 3)], Vector3(cos(a) * 6.0, 0.0, sin(a) * 6.0), rad_to_deg(a)])
	items.append_array([
		["forest_mushroom_cluster", "0", Vector3(2.6, 0, -3.2), 0.0], ["forest_mushroom_cluster", "1", Vector3(-3.0, 0, -2.6), 0.0],
		["forest_firefly_lantern", "1", Vector3(-1.8, 0, -4.4), 0.0], ["forest_firefly_lantern", "0", Vector3(1.8, 0, -4.4), 0.0],
		["forest_fog_bank", "1/3.5", Vector3(0.0, 0, 11.0), 0.0], ["forest_fog_bank", "0/2.5", Vector3(-9.0, 0, 6.0), 0.0],
		["forest_turtle_rock", "0", Vector3(8.5, 0, 3.0), -60.0], ["forest_vine_arch", "0", Vector3(0.0, 0, 8.0), 0.0],
		["forest_signpost", "0", Vector3(-6.5, 0, -6.5), 40.0], ["forest_log", "0/3", Vector3(5.5, 0, -6.5), 30.0],
		["core.fx.fireflies", null, Vector3(-1.8, 1.4, -4.4), 0.0],
	])
	_place(lib, items, true)
	var f: RigFactory = _factory(lib)
	var people: Array = [["preview.bandi", Vector3(-1.0, 0, -2.0), 20.0], ["preview.pori", Vector3(-6.0, 0, -5.0), 40.0],
			["preview.sori", Vector3(-5.2, 0, -6.2), 50.0], ["preview.moss", Vector3(7.0, 0, 1.2), -60.0]]
	for n: Array in people:
		var rig: CharacterRig = f.create_npc(StringName(n[0]))
		rig.position = n[1] as Vector3
		rig.rotation_degrees = Vector3(0.0, float(n[2]), 0.0)
		_add(rig)
	var boko: CharacterRig = f.create(&"core.rig.boko", {&"hat": {"kind": "procedural", "key": "core.mesh.hat_mushroom"}})
	boko.position = Vector3(0.6, 0.0, -3.0)
	boko.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	_add(boko)
	if boko_view:
		_look(Vector3(0.8, 2.3, -9.5), Vector3(0.0, 1.4, 2.0), 60.0)
	else:
		_look(Vector3(14.0, 12.0, -16.0), Vector3(0.0, 1.0, 1.0), 50.0)


## 별항구 구석: 착륙 데크 · 별돛배(고친) · 관측대(망원경 · 안테나 · 별자리 네 조각) · 계산 교실(칠판 + 셈) · 훈련장(고리 · 신호등 + 노바) · 작은 행성
func _space_corner(boko_view: bool = false) -> void:
	var lib := ProceduralAssetLibrary.new(_palette("w4"))
	var island := MeshInstance3D.new()
	island.mesh = lib.build_mesh_sized(&"island_hub", 0, 15.0)
	_add(island)
	var items: Array = [
		["space_deck_panel", "0/4", Vector3.ZERO, 0.0], ["space_starship", "1", Vector3(8.0, 0, 6.0), -30.0],
		["space_telescope", "0", Vector3(-7.0, 0, 5.0), 20.0], ["space_antenna", "0", Vector3(-9.0, 0, 3.0), 40.0],
		["space_blackboard", "0", Vector3(-6.0, 0, -5.0), 60.0], ["space_training_ring", "0", Vector3(6.0, 0, -5.0), -40.0],
		["space_signal_light", "1", Vector3(4.5, 0, -6.8), 0.0], ["space_signal_light", "0", Vector3(7.5, 0, -3.2), 0.0],
		["space_planet_orb", "1", Vector3(-3.0, 5.0, 9.0), 0.0], ["space_planet_orb", "2/0.6", Vector3(4.0, 4.0, 10.0), 0.0],
		["core.fx.stardust", null, Vector3(0.0, 3.0, 0.0), 0.0],
	]
	for k: int in range(4):
		items.append(["space_constellation", str(k), Vector3(-7.5, 3.2, 6.5), 20.0])
	_place(lib, items, true)
	var f: RigFactory = _factory(lib)
	var people: Array = [["preview.nova", Vector3(4.8, 0, -4.0), -60.0], ["preview.sem", Vector3(-5.0, 0, -3.6), 120.0]]
	for n: Array in people:
		var rig: CharacterRig = f.create_npc(StringName(n[0]))
		rig.position = n[1] as Vector3
		rig.rotation_degrees = Vector3(0.0, float(n[2]), 0.0)
		_add(rig)
	var boko: CharacterRig = f.create(&"core.rig.boko", {&"hat": {"kind": "procedural", "key": "core.mesh.hat_bubble"}})
	boko.position = Vector3(0.5, LowPolySpace.DECK_TOP, -2.0)
	boko.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	_add(boko)
	if boko_view:
		_look(Vector3(0.8, 2.4, -9.0), Vector3(0.0, 1.6, 3.0), 60.0)
	else:
		_look(Vector3(-14.0, 12.0, -16.0), Vector3(0.0, 1.5, 1.0), 50.0)


func _capture(shot: Dictionary) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [OUT_DIR, shot["name"]])
	if bool(shot.get("gray", false)):
		var g: Image = img.duplicate()
		g.convert(Image.FORMAT_RGBA8)
		for y: int in range(g.get_height()):
			for x: int in range(g.get_width()):
				var l: float = g.get_pixel(x, y).get_luminance()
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
		out.save_png("%s/sheet_%s.png" % [OUT_DIR, sheet])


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
