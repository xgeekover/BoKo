extends SceneTree
## [개발용 화면 확인 — 테스트 suite 아님, 게임 빌드에 안 들어감(tests/**)] 보코·NPC·소품을 실제 창(Compatibility 렌더러)으로 그려
## build/evidence/P2/rig/*.png 로 저장한다(Queen 화면 확인, PHASE2 P2-A). 창 모드로만 의미가 있다(headless = 렌더 없음).
## 실행: godot --path . --resolution 1280x720 -s res://tests/unit/presentation/characters/preview/rig_preview_capture.gd
## 자세: 한 번 재생 상태는 트윈을 멈추고 custom_step으로 정한 시각까지 진행, 반복 상태는 위상을 지정(결정적 스크린샷).

const OUT_DIR: String = "res://build/evidence/P2/rig"
const SIZE: Vector2i = Vector2i(1280, 720)

var _world: Node3D
var _cam: Camera3D
var _palette: LowPolyPalette
var _factory: RigFactory
var _shots: Array[Dictionary] = []   # {name, setup: Callable}
var _index: int = -1
var _frames: int = 0
var _sheet_cells: Dictionary = {}    # sheet name → Array[Image]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_palette = LowPolyPalette.new()
	var lib := ProceduralAssetLibrary.new(_palette)
	var table: AssetKeyTable = _read_keys()
	_factory = RigFactory.from_key_table(table, lib)
	root.size = SIZE
	_world = Node3D.new()
	_world.name = "PreviewWorld"
	root.add_child(_world)
	_add_environment()
	_cam = Camera3D.new()
	_cam.fov = 40.0
	_world.add_child(_cam)
	_cam.current = true
	_plan_shots()


func _read_keys() -> AssetKeyTable:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string("res://core/data/assets/asset_keys.json"))
	var r: Result = AssetKeyTable.from_dict(j.data)
	return r.value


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
	sun.basis = Basis.looking_at(Vector3(0.45, -0.75, 0.55), Vector3.UP)
	_world.add_child(sun)


func _process(_delta: float) -> bool:
	_frames += 1
	if _index < 0 or _frames >= 4:
		if _index >= 0:
			_capture(_shots[_index])
		_index += 1
		_frames = 0
		if _index >= _shots.size():
			_write_sheets()
			print("PREVIEW_CAPTURE DONE shots=%d dir=%s" % [_shots.size(), OUT_DIR])
			return true
		_clear_world()
		var setup: Callable = _shots[_index]["setup"]
		setup.call()
	return false


func _capture(shot: Dictionary) -> void:
	var img: Image = root.get_texture().get_image()
	var file: String = "%s/%s.png" % [OUT_DIR, shot["name"]]
	img.save_png(file)
	var sheet: String = String(shot.get("sheet", ""))
	if sheet != "":
		if not _sheet_cells.has(sheet):
			_sheet_cells[sheet] = []
		(_sheet_cells[sheet] as Array).append(img)


func _write_sheets() -> void:
	for sheet: String in _sheet_cells.keys():
		var cells: Array = _sheet_cells[sheet]
		var cols: int = 4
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


func _look(from: Vector3, at: Vector3, fov: float = 40.0) -> void:
	_cam.fov = fov
	_cam.position = from
	_cam.look_at(at, Vector3.UP)


func _ground(radius: float = 3.0) -> void:
	var lib: ProceduralAssetLibrary = _factory.library()
	var mi := MeshInstance3D.new()
	mi.mesh = lib.build_mesh(&"island_chunk")
	mi.scale = Vector3(radius / 3.0, radius / 3.0, radius / 3.0)
	_add(mi)


func _boko(loadout: Dictionary = {}) -> ProceduralRig:
	var rig: ProceduralRig = _factory.create(&"core.rig.boko", loadout) as ProceduralRig
	_add(rig)
	return rig


## 한 번 재생 상태를 t초(1.0배속) 지점 자세로 멈춤
func _freeze_oneshot(rig: ProceduralRig, state: StringName, params: Dictionary, t: float) -> void:
	rig.play_state(state, params)
	rig._gait.pause()
	rig._breath.pause()
	if rig._oneshot != null:
		rig._oneshot.pause()
		rig._oneshot.custom_step(t)


func _freeze_loop(rig: ProceduralRig, ratio: float, gait: float, breath: float) -> void:
	rig.set_locomotion(ratio)
	rig._gait.pause()
	rig._breath.pause()
	rig.pose_at(gait, breath)


func _plan_shots() -> void:
	var front := Vector3(0.0, 0.75, -2.6)
	var at := Vector3(0.0, 0.45, 0.0)
	_shots.append({"name": "boko_front", "setup": func() -> void:
		_ground(); var r := _boko(); _freeze_loop(r, 0.0, 0.0, 0.0); _look(front, at)})
	_shots.append({"name": "boko_side_right", "setup": func() -> void:
		_ground(); var r := _boko(); _freeze_loop(r, 0.0, 0.0, 0.0); _look(Vector3(2.6, 0.75, 0.0), at)})
	_shots.append({"name": "boko_back", "setup": func() -> void:
		_ground(); var r := _boko(); _freeze_loop(r, 0.0, 0.0, 0.0); _look(Vector3(0.0, 0.75, 2.6), at)})
	_shots.append({"name": "boko_three_quarter_top", "setup": func() -> void:
		_ground(); var r := _boko(); _freeze_loop(r, 0.0, 0.0, 0.0); _look(Vector3(-1.9, 1.9, -1.9), at)})
	_shots.append({"name": "boko_top_down", "setup": func() -> void:
		_ground(); var r := _boko(); _freeze_loop(r, 0.0, 0.0, 0.0); _look(Vector3(0.0, 3.2, -0.6), at)})
	# 상태별(3/4 앞) — 시트 boko_states_sheet
	var q := Vector3(-1.7, 1.05, -2.1)
	var loops: Array = [["idle", 0.0, 0.0, 0.5], ["walk", 1.0, 0.25, 0.0], ["run", 2.0, 0.25, 0.0]]
	for l: Array in loops:
		var nm: String = l[0]
		var ratio: float = l[1]
		var gp: float = l[2]
		var bp: float = l[3]
		_shots.append({"name": "boko_state_%s" % nm, "sheet": "boko_states_sheet", "setup": func() -> void:
			_ground(); var r := _boko(); _freeze_loop(r, ratio, gp, bp); _look(q, at)})
	var ones: Array = [
		["turn", &"turn", {"direction": &"right"}, 0.12],
		["jump", &"jump", {"height_delta": 0}, 0.27],
		["interact", &"interact", {}, 0.3],
		["interact_nothing", &"interact", {"kind": &"nothing"}, 0.3],
		["success_spin", &"success", {}, 0.7],
		["success_wave", &"success", {}, 1.08],
		["fail_fall", &"fail", {"kind": &"fall"}, 0.85],
		["fail_water", &"fail", {"kind": &"water"}, 0.7],
		["fail_goals", &"fail", {}, 0.9],
		["fail_dizzy", &"fail", {"kind": &"limit"}, 0.8],
		["walk_bump", &"walk", {"bump": true}, 0.1],
	]
	for o: Array in ones:
		var nm2: String = o[0]
		var st: StringName = o[1]
		var prm: Dictionary = o[2]
		var tt: float = o[3]
		_shots.append({"name": "boko_state_%s" % nm2, "sheet": "boko_states_sheet", "setup": func() -> void:
			_ground(); var r := _boko(); _freeze_oneshot(r, st, prm, tt); _look(q, at)})
	# 꾸미기
	var looks: Array = [
		["cos_straw_scarf", {"hat": {"kind": "procedural", "key": "core.mesh.hat_straw"}, "outfit": {"kind": "procedural", "key": "core.mesh.outfit_scarf"}}],
		["cos_captain_glasses_ocean", {"hat": {"kind": "procedural", "key": "core.mesh.hat_captain"}, "accessory": {"kind": "procedural", "key": "core.mesh.outfit_glasses", "socket": "face"}, "body_color": {"kind": "procedural", "key": "", "color": "#4D8BFF"}}],
		["cos_leaf_cape_lavender", {"hat": {"kind": "procedural", "key": "core.mesh.hat_leaf", "color": "#5FBF4A"}, "accessory": {"kind": "procedural", "key": "core.mesh.acc_cape"}, "body_color": {"kind": "procedural", "key": "", "color": "#B69CFF"}}],
		["cos_flag_berry", {"accessory": {"kind": "procedural", "key": "core.mesh.acc_flag", "socket": "hand_r"}, "body_color": {"kind": "procedural", "key": "", "color": "#E05A8A"}}],
	]
	for lk: Array in looks:
		var nm3: String = lk[0]
		var lo: Dictionary = lk[1]
		_shots.append({"name": "boko_%s" % nm3, "sheet": "boko_cosmetics_sheet", "setup": func() -> void:
			_ground(); var r := _boko(lo); _freeze_loop(r, 0.0, 0.0, 0.0); _look(Vector3(-1.6, 1.0, -2.2), at)})
	_shots.append({"name": "npc_lineup", "setup": _setup_npc_lineup})
	_shots.append({"name": "props_lineup", "setup": _setup_props})
	_shots.append({"name": "hub_island_multimesh", "setup": _setup_island})


func _setup_npc_lineup() -> void:
	var keys: Array = [["core.rig.boko", {}], ["core.rig.npc_basic", {}],
		["core.rig.npc_cylinder", {"body_color": "#7FA7FF", "accessory": "core.mesh.acc_map_roll"}],
		["core.rig.npc_box", {"body_color": "#E8B04A", "accessory": "core.mesh.acc_hardhat"}],
		["core.rig.npc_cone", {"body_color": "#F7A8B8", "accessory": "core.mesh.acc_bread_hat"}],
		["core.rig.npc_sphere", {}], ["core.rig.npc_turtle", {}], ["core.rig.tangly", {}]]
	var lib: ProceduralAssetLibrary = _factory.library()
	var ground := MeshInstance3D.new()
	ground.mesh = lib.build_mesh(&"island_chunk", 2)
	ground.scale = Vector3(2.2, 1.0, 1.2)
	_add(ground)
	for i: int in range(keys.size()):
		var k: Array = keys[i]
		var rig: CharacterRig = _factory.create(StringName(String(k[0])), RigFactory.loadout_from_appearance(k[1]))
		rig.position = Vector3(-4.9 + 1.4 * float(i), 0.0, 0.0)
		_add(rig)
	_look(Vector3(0.0, 2.2, -8.6), Vector3(0.0, 0.5, 0.0), 45.0)


func _setup_props() -> void:
	var lib: ProceduralAssetLibrary = _factory.library()
	var ground := MeshInstance3D.new()
	ground.mesh = lib.build_mesh(&"island_chunk", 1)
	ground.scale = Vector3(2.6, 1.0, 1.6)
	_add(ground)
	var items: Array = [["tree_round", Vector3(-5.5, 0, 1.0)], ["tree_pine", Vector3(-3.6, 0, 1.4)], ["house_small", Vector3(-0.6, 0, 1.8)],
		["rock_large", Vector3(2.6, 0, 1.0)], ["rock_small", Vector3(4.2, 0, 0.4)], ["fence", Vector3(-5.0, 0, -1.5)],
		["fence", Vector3(-4.0, 0, -1.5)], ["bridge", Vector3(-2.2, 0.0, -1.6)], ["grass_tuft", Vector3(0.4, 0, -1.6)],
		["flower", Vector3(1.0, 0, -1.8)], ["flower", Vector3(1.3, 0, -1.5)], ["tile_block", Vector3(3.0, 0.0, -1.8)],
		["hill", Vector3(5.6, -0.7, 2.6)], ["cloud", Vector3(0.0, 4.2, 4.0)]]
	for it: Array in items:
		var mi := MeshInstance3D.new()
		mi.mesh = lib.build_mesh(StringName(String(it[0])), 1)
		mi.position = it[1]
		_add(mi)
	_look(Vector3(0.0, 4.0, -11.0), Vector3(0.0, 0.8, 0.5), 45.0)


func _setup_island() -> void:
	var lib: ProceduralAssetLibrary = _factory.library()
	var island := MeshInstance3D.new()
	island.mesh = lib.build_mesh(&"island_hub")
	_add(island)
	var clear: Array[Vector3] = [Vector3(0.0, 0.0, 5.0)]
	var placements: Array[Dictionary] = PropScatter.scatter_disc({&"tree_round": 26, &"tree_pine": 18, &"rock_small": 20,
		&"rock_large": 6, &"grass_tuft": 120, &"flower": 80}, 21.0, 7, clear)
	_add(PropScatter.build(lib, placements))
	var boko := _boko()
	_freeze_loop(boko as ProceduralRig, 0.0, 0.0, 0.0)
	for i: int in range(3):
		var hill := MeshInstance3D.new()
		hill.mesh = lib.build_mesh(&"hill", i)
		hill.position = [Vector3(-10, 0, 8), Vector3(9, 0, 10), Vector3(6, 0, -12)][i]
		_add(hill)
	_look(Vector3(0.0, 26.0, -40.0), Vector3(0.0, -2.0, 0.0), 50.0)
