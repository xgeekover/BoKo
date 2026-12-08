extends SceneTree
## [개발용 화면 확인 — 테스트 suite 아님, 게임 빌드에 안 들어감(tests/**)] P4-W 허브 명소·W1 허브 배치 제안을 실제 창(Compatibility 렌더러)으로
## 그려 build/evidence/P4/hub/*.png로 저장한다(아트 리뷰 — 사람 확인 대기). 창 모드로만 의미가 있다(headless = 렌더 없음).
## 실행: godot --path . --resolution 1280x720 -s res://tests/unit/presentation/explore_props/preview/hub_preview_capture.gd
## 장면: ① 명소 하나씩(작은 섬 위 — 갤러리 시트) ② 제안 허브 전경(허브 변화 전 · 후) ③ 가까이(보코 시점 · 탑 · 정거장 · 다리 · 빵집 · 게시판).
## NPC 겉모습 = RigFactory.create_npc(겉모습 표 — 제안 world.json npcs 값과 같은 몸 색·액세서리).

const OUT_DIR: String = "res://build/evidence/P4/hub"
const SIZE: Vector2i = Vector2i(1280, 720)
const Proposal = preload("res://tests/unit/presentation/explore_props/hub_proposal_scene.gd")
const NPC_LOOKS: Dictionary = {
	"w1.npc_lumi": {"rig": "core.rig.npc_basic", "appearance": {"body_color": "#7FA7FF", "accessory": "core.mesh.acc_map_roll"}},
	"w1.npc_bau": {"rig": "core.rig.npc_basic", "appearance": {"body_color": "#E8B04A", "accessory": "core.mesh.acc_hardhat"}},
	"w1.npc_sol": {"rig": "core.rig.npc_basic", "appearance": {"body_color": "#F7A8B8", "accessory": "core.mesh.acc_bread_hat"}},
}
const NPC_MARKERS: Dictionary = {"NpcLumi": "w1.npc_lumi", "NpcBau": "w1.npc_bau", "NpcSol": "w1.npc_sol"}
const GALLERY: Array = [
	["map_tower", "0", 5.0], ["tower_map", "0", 2.2], ["mission_board", "0", 3.4], ["wind_gate", "0", 6.0], ["wind_ribbon", "0/8", 9.0],
	["boko_statue", "0", 3.0], ["bridge_span", "0/6", 6.0], ["bridge_span", "1/6", 6.0], ["fountain", "0", 3.2], ["pond", "0/1.6", 4.0],
	["flag_pole", "0", 3.8], ["flag_cloth", "0", 1.8], ["plaza", "0/2.6", 5.0], ["ground_cover", "0/2.4", 4.0], ["stepping_stone", "0", 1.4],
]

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
	_palette = LowPolyPalette.new()
	_library = ProceduralAssetLibrary.new(_palette)
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string("res://core/data/assets/asset_keys.json"))
	_table = AssetKeyTable.from_dict(j.data).value
	_factory = RigFactory.from_key_table(_table, _library)
	_factory.set_npc_looks(NPC_LOOKS)
	root.size = SIZE
	_world = Node3D.new()
	_world.name = "PreviewWorld"
	root.add_child(_world)
	_add_environment()
	_cam = Camera3D.new()
	_cam.fov = 50.0
	_world.add_child(_cam)
	_cam.current = true
	_plan()


func _plan() -> void:
	for g: Array in GALLERY:
		_shots.append({"name": "gallery_%s_%s" % [g[0], String(g[1]).replace("/", "-")], "sheet": "gallery",
				"setup": _gallery.bind(StringName(g[0]), String(g[1]), float(g[2]))})
	var views: Array = [
		["overview_before", Vector3(24.0, 26.0, 36.0), Vector3(-3.0, 0.0, -4.0), false, 50.0],
		["overview_after", Vector3(24.0, 26.0, 36.0), Vector3(-3.0, 0.0, -4.0), true, 50.0],
		["spawn_view_after", Vector3(0.0, 4.0, 7.0), Vector3(0.0, 1.0, -8.0), true, 60.0],
		["tower_after", Vector3(-1.0, 3.5, -5.0), Vector3(-8.5, 3.0, -15.0), true, 55.0],
		["gate_after", Vector3(5.0, 3.2, -9.0), Vector3(0.0, 4.0, -22.0), true, 60.0],
		["gate_before", Vector3(5.0, 3.2, -9.0), Vector3(0.0, 4.0, -22.0), false, 60.0],
		["bridge_before", Vector3(-13.0, 4.0, 3.0), Vector3(-26.0, 0.0, -4.0), false, 55.0],
		["bridge_after", Vector3(-13.0, 4.0, 3.0), Vector3(-26.0, 0.0, -4.0), true, 55.0],
		["bakery_after", Vector3(1.0, 4.0, -4.0), Vector3(7.0, 1.0, 8.0), true, 60.0],
		["board_after", Vector3(1.2, 1.9, 1.6), Vector3(4.0, 1.3, -2.0), true, 55.0],
		["north_edge_after", Vector3(-10.0, 9.0, 20.0), Vector3(0.0, 2.0, -18.0), true, 55.0],
	]
	for v: Array in views:
		_shots.append({"name": "hub_" + String(v[0]), "sheet": "hub", "setup": _hub.bind(v[1] as Vector3, v[2] as Vector3, bool(v[3]), float(v[4]))})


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
	if _index < 0 or _frames >= 12:
		if _index >= 0:
			_capture(_shots[_index])
		_index += 1
		_frames = 0
		if _index >= _shots.size():
			_write_sheets()
			print("HUB_PREVIEW DONE shots=%d dir=%s" % [_shots.size(), OUT_DIR])
			return true
		_clear_world()
		var setup: Callable = _shots[_index]["setup"]
		setup.call()
	return false


func _gallery(gen: StringName, variant: String, frame: float) -> void:
	var base := MeshInstance3D.new()
	base.mesh = _library.build_mesh(&"island_chunk")
	base.scale = Vector3.ONE * maxf(frame / 2.4, 1.0)
	_add(base)
	var marker := Marker3D.new()
	marker.name = "Spot"
	var holder := Node3D.new()
	holder.name = "Gallery"
	holder.add_child(marker)
	_add(holder)
	var y_off: float = 0.0
	if gen == &"tower_map" or gen == &"flag_cloth":
		y_off = 1.6
	marker.position = Vector3(0.0, y_off, 0.0)
	var placer := HubProps.from_key_table(_table, _library)
	placer.apply([{"marker": "Spot", "asset": "core.mesh." + String(gen), "variant": variant, "collide": false}], holder)
	var center := Vector3(0.0, frame * 0.35 + y_off * 0.5, 0.0)
	_look(center + Vector3(frame * 0.9, frame * 0.6, frame * 1.4), center, 45.0)


func _hub(from: Vector3, at: Vector3, after: bool, fov: float) -> void:
	var doc: Dictionary = Proposal.load_doc()
	var scene: Node3D = Proposal.build_markers(doc)
	_add(scene)
	var placer := HubProps.from_key_table(_table, _library)
	var report: Dictionary = placer.apply(doc.get("props", []), scene)
	if not (report["warnings"] as PackedStringArray).is_empty():
		push_warning(str(report["warnings"]))
	for n: String in Proposal.STATE_NODES:
		var node: Node = scene.find_child(n, true, false)
		if node != null:
			HubProps.set_subtree_enabled(node, after)
	for marker_name: String in NPC_MARKERS.keys():
		var m: Node3D = scene.find_child(marker_name, true, false) as Node3D
		var rig: CharacterRig = _factory.create_npc(StringName(NPC_MARKERS[marker_name]))
		m.add_child(rig)
	var boko: CharacterRig = _factory.create(&"core.rig.boko")
	(scene.find_child("PlayerSpawn", true, false) as Node3D).add_child(boko)
	_look(from, at, fov)


func _capture(shot: Dictionary) -> void:
	var img: Image = root.get_texture().get_image()
	img.save_png("%s/%s.png" % [OUT_DIR, shot["name"]])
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


func _look(from: Vector3, at: Vector3, fov: float) -> void:
	_cam.fov = fov
	_cam.position = from
	_cam.look_at(at, Vector3.UP)
