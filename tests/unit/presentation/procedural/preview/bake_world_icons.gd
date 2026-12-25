extends SceneTree
## 섬 그림(둥근 월드 아이콘) 굽기 — 그래픽 점검 0.5.0: 네 섬의 아이콘을 **한 벌**로. 허브와 같은 3D 명소 하나를 크게(28 px에서도 읽히게), 그 섬의 땅과 하늘 앞에 세워 찍는다.
##   tools/development/art/run_shot.sh icons --script res://tests/unit/presentation/procedural/preview/bake_world_icons.gd --shot-icons=<나갈 폴더 — 없으면 build/world_icons>
## 나오는 것: <폴더>/<module_id>.png(256 × 256, 바탕 투명). 모듈 폴더에는 쓰지 않는다 — 모듈의 world_icon.png로 옮기는 일은 그 모듈의 판올림과 함께.
## 무엇을 세우나 = 무늬(tile_style)의 명소(LANDMARKS) · 색 = 그 월드 theme.palette. 빛 = SceneLook(허브와 같은 해 · 주변광).

const SIDE: int = 256
const RENDER: int = 1024
const RING: float = 9.0
const GAP: float = 5.0
## 무늬 → [[생성기, 모양, 크기, 자리, 도는 각(도), 배율, (앞뒤 축으로 돌린 각)], …]
const LANDMARKS: Dictionary = {
	&"grass": [[&"map_tower", 0, 0.0, Vector3(0.2, 0.0, -0.3), 200.0, 0.60], [&"tree_round", 0, 0.0, Vector3(-1.75, 0.0, 0.5), 0.0, 0.85], [&"tree_pine", 1, 0.0, Vector3(1.95, 0.0, 0.35), 0.0, 0.7]],
	&"metal": [[&"factory_windmill", 0, 0.0, Vector3(0.0, 0.0, -0.4), 180.0, 0.52], [&"factory_windmill", 1, 0.0, Vector3(0.0, 2.6, 0.12), 180.0, 0.76, 45.0], [&"factory_crate_stack", 0, 0.0, Vector3(1.85, 0.0, 0.7), 160.0, 0.8],
			[&"factory_lamp", 1, 0.0, Vector3(-1.9, 0.0, 0.7), 0.0, 0.7]],
	&"forest": [[&"forest_mushroom_giant", 0, 3.2, Vector3(0.15, 0.0, -0.3), 0.0, 1.05], [&"forest_mushroom_giant", 1, 1.4, Vector3(-1.75, 0.0, 0.8), 40.0, 0.95], [&"tree_pine", 1, 0.0, Vector3(2.05, 0.0, 0.0), 0.0, 0.7]],
	&"space": [[&"space_starship", 1, 0.0, Vector3(-0.1, 0.44, 0.0), -62.0, 0.68]],
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = "res://build/world_icons"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot-icons="):
			out = a.trim_prefix("--shot-icons=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for dir: String in DirAccess.get_directories_at("res://modules"):
		var path: String = "res://modules/%s/world.json" % dir
		if FileAccess.file_exists(path):
			var theme: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary).get("theme", {})
			var img: Image = await _shoot(theme)
			img.save_png("%s/%s.png" % [out, dir])
			print("SHOT ", dir)
	quit(0)


func _shoot(theme: Dictionary) -> Image:
	var look: LowPolyPalette = LowPolyPalette.from_theme(theme.get("palette", {}) as Dictionary)
	look.tile_style = StringName(String(theme.get("tile_style", "grass")))
	var lib := ProceduralAssetLibrary.new(look)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.size = Vector2i(RENDER, RENDER)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var env := WorldEnvironment.new()
	env.environment = SceneLook.make_environment(look, look.sky_top)
	vp.add_child(env)
	vp.add_child(SceneLook.make_sun())
	vp.add_child(SceneLook.make_dome(look, 60.0))
	var ground := MeshInstance3D.new()
	ground.mesh = LowPolyTerrain.island(look, 3.05, 14, 2.6, 1).bake_light(0.0, 0.8).commit(lib.material())
	vp.add_child(ground)
	for it: Array in LANDMARKS.get(look.tile_style, LANDMARKS[&"grass"]):
		var mi := MeshInstance3D.new()
		mi.mesh = lib.build_mesh_sized(it[0], int(it[1]), float(it[2]))
		var spun: float = deg_to_rad(float(it[6])) if it.size() > 6 else 0.0
		mi.transform = Transform3D((Basis(Vector3.UP, deg_to_rad(float(it[4]))) * Basis(Vector3.BACK, spun)).scaled(Vector3.ONE * float(it[5])), it[3])
		vp.add_child(mi)
	var cam := Camera3D.new()
	cam.fov = 26.0
	vp.add_child(cam)
	root.add_child(vp)
	cam.look_at_from_position(Vector3(0.0, 3.4, 12.6), Vector3(0.0, 1.30, 0.0))
	cam.current = true
	for k: int in range(3):
		await process_frame
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	img.convert(Image.FORMAT_RGBA8)
	return _round(img, look)


## 둥글게 자르고 고리를 두른다: 바깥 = 섬의 하늘빛(짙게), 안 = 흰 틈
func _round(src: Image, look: LowPolyPalette) -> Image:
	src.resize(SIDE, SIDE, Image.INTERPOLATE_LANCZOS)
	var ring: Color = look.sky_top.darkened(0.12)
	var white := LowPolyPalette.WHITE_SOFT
	var r: float = SIDE * 0.5 - 1.0
	for y: int in range(SIDE):
		for x: int in range(SIDE):
			var d: float = Vector2(x + 0.5 - SIDE * 0.5, y + 0.5 - SIDE * 0.5).length()
			var c: Color = src.get_pixel(x, y)
			c.a = 1.0
			c = c.lerp(white, clampf(d - (r - RING - GAP) + 0.5, 0.0, 1.0))
			c = c.lerp(ring, clampf(d - (r - RING) + 0.5, 0.0, 1.0))
			c.a = clampf(r - d + 0.5, 0.0, 1.0)
			src.set_pixel(x, y, c)
	return src
