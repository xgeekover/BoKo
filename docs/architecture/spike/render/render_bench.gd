extends Node3D
## BoKo Phase 0 tech spike — Compatibility renderer micro benchmark.
## Builds a procedural low-poly island: grid tiles (one MeshInstance3D each),
## MultiMesh trees, one DirectionalLight3D (shadow on/off), simple UI.
## Runs WARMUP_S + MEASURE_S seconds, writes JSON + screenshot, then quits itself.
##
## User args (after `--`):
##   --shadows=on|off   --tiles=<grid side>   --trees=<count>
##   --out=<abs path prefix>   --label=<name>
##   --tile_mode=nodes|multimesh

const WARMUP_S := 2.0
const MEASURE_S := 5.0
const HARD_LIMIT_S := 9.5  # absolute safety net: quit no matter what

var shadows: bool = true
var grid_side: int = 24
var tree_count: int = 1500
var out_prefix: String = ""
var label: String = "run"
var tile_mode: String = "nodes"

var _t0_usec: int = 0
var _last_usec: int = 0
var _frame_times_ms: PackedFloat64Array = []
var _measuring: bool = false
var _done: bool = false
var _cam: Camera3D
var _fps_label: Label
var _samples: Array[Dictionary] = []


func _parse_args() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		if kv.size() != 2:
			continue
		match kv[0]:
			"shadows": shadows = kv[1] == "on"
			"tiles": grid_side = int(kv[1])
			"trees": tree_count = int(kv[1])
			"out": out_prefix = kv[1]
			"label": label = kv[1]
			"tile_mode": tile_mode = kv[1]


func _ready() -> void:
	_parse_args()
	_build_environment()
	_build_tiles()
	_build_trees()
	_build_ui()
	_t0_usec = Time.get_ticks_usec()
	_last_usec = _t0_usec
	# Safety net independent of _process logic.
	get_tree().create_timer(HARD_LIMIT_S, true, false, true).timeout.connect(_on_hard_limit)


func _on_hard_limit() -> void:
	if not _done:
		push_error("hard limit reached; quitting with code 3")
		get_tree().quit(3)


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	return m


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color("6ec6ff")
	psm.sky_horizon_color = Color("d8f1ff")
	psm.ground_horizon_color = Color("d8f1ff")
	psm.ground_bottom_color = Color("9fd8f0")
	sky.sky_material = psm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = shadows
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

	_cam = Camera3D.new()
	_cam.fov = 55.0
	_cam.far = 200.0
	add_child(_cam)
	_place_camera(0.0)


func _place_camera(t: float) -> void:
	var r := float(grid_side) * 0.95
	var ang := 0.6 + t * 0.15
	_cam.position = Vector3(cos(ang) * r, float(grid_side) * 0.55, sin(ang) * r)
	_cam.look_at(Vector3.ZERO, Vector3.UP)


func _build_tiles() -> void:
	var tile := BoxMesh.new()
	tile.size = Vector3(0.96, 0.4, 0.96)
	var palette: Array[StandardMaterial3D] = [
		_mat(Color("7ccf6b")), _mat(Color("68b85a")), _mat(Color("e8d28a")), _mat(Color("b0b8c4")),
	]
	var half := grid_side / 2
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	if tile_mode == "multimesh":
		for pi in palette.size():
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = tile
			var xs: Array[Transform3D] = []
			for x in grid_side:
				for z in grid_side:
					if (x * 7 + z * 13) % palette.size() == pi:
						var h := float(rng.randi_range(0, 2)) * 0.4
						xs.append(Transform3D(Basis(), Vector3(x - half, h, z - half)))
			mm.instance_count = xs.size()
			for i in xs.size():
				mm.set_instance_transform(i, xs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.material_override = palette[pi]
			add_child(mmi)
	else:
		for x in grid_side:
			for z in grid_side:
				var mi := MeshInstance3D.new()
				mi.mesh = tile
				mi.material_override = palette[(x * 7 + z * 13) % palette.size()]
				mi.position = Vector3(x - half, float(rng.randi_range(0, 2)) * 0.4, z - half)
				add_child(mi)
	# water plane
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(grid_side * 4, grid_side * 4)
	water.mesh = pm
	water.position.y = -0.6
	water.material_override = _mat(Color("4aa8e0"))
	add_child(water)


func _tree_mesh() -> ArrayMesh:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.06
	trunk.bottom_radius = 0.08
	trunk.height = 0.5
	trunk.radial_segments = 6
	trunk.rings = 1
	var crown := CylinderMesh.new()
	crown.top_radius = 0.0
	crown.bottom_radius = 0.35
	crown.height = 0.9
	crown.radial_segments = 7
	crown.rings = 1
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(trunk, 0, Transform3D(Basis(), Vector3(0, 0.25, 0)))
	st.set_material(_mat(Color("8a5a3c")))
	st.commit(am)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(crown, 0, Transform3D(Basis(), Vector3(0, 0.9, 0)))
	st.commit(am)
	am.surface_set_material(0, _mat(Color("8a5a3c")))
	am.surface_set_material(1, _mat(Color("3f9b4a")))
	return am


func _build_trees() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _tree_mesh()
	mm.instance_count = tree_count
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var span := float(grid_side) * 0.5
	for i in tree_count:
		var p := Vector3(rng.randf_range(-span, span), 0.2 + float(rng.randi_range(0, 2)) * 0.4, rng.randf_range(-span, span))
		var s := rng.randf_range(0.7, 1.3)
		mm.set_instance_transform(i, Transform3D(Basis().rotated(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), p))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mmi)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	layer.add_child(panel)
	var vb := VBoxContainer.new()
	panel.add_child(vb)
	_fps_label = Label.new()
	_fps_label.text = "FPS --"
	vb.add_child(_fps_label)
	var ko := Label.new()
	ko.text = "보코와 함께 코딩 모험! 앞으로 가기 / Boko coding adventure"
	vb.add_child(ko)
	var hb := HBoxContainer.new()
	vb.add_child(hb)
	for t: String in ["실행 Run", "한 단계 Step", "중지 Stop", "초기화 Reset"]:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(96, 64)
		hb.add_child(b)
	var info := Label.new()
	info.text = "%s | %s | shadows=%s tiles=%dx%d(%s) trees=%d" % [
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),
		"on" if shadows else "off", grid_side, grid_side, tile_mode, tree_count,
	]
	vb.add_child(info)


func _process(_delta: float) -> void:
	if _done:
		return
	var now := Time.get_ticks_usec()
	var elapsed := float(now - _t0_usec) / 1e6
	_place_camera(elapsed)
	if _measuring:
		_frame_times_ms.append(float(now - _last_usec) / 1000.0)
		if _frame_times_ms.size() % 60 == 0:
			_samples.append(_monitors())
	_last_usec = now
	_fps_label.text = "FPS %d" % Engine.get_frames_per_second()
	if not _measuring and elapsed >= WARMUP_S:
		_measuring = true
		_last_usec = Time.get_ticks_usec()
	elif _measuring and elapsed >= WARMUP_S + MEASURE_S:
		_finish()


func _monitors() -> Dictionary:
	return {
		"fps_monitor": Performance.get_monitor(Performance.TIME_FPS),
		"memory_static_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"memory_static_max_mb": Performance.get_monitor(Performance.MEMORY_STATIC_MAX) / 1048576.0,
		"video_mem_used_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"texture_mem_mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		"buffer_mem_mb": Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0,
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"objects_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"primitives_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"object_count": Performance.get_monitor(Performance.OBJECT_COUNT),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"process_time_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
	}


func _finish() -> void:
	_done = true
	var sorted := _frame_times_ms.duplicate()
	sorted.sort()
	var n := sorted.size()
	var total := 0.0
	for v in sorted:
		total += v
	var avg_ms := total / float(max(n, 1))
	var result := {
		"label": label,
		"engine": Engine.get_version_info()["string"],
		"rendering_method": RenderingServer.get_current_rendering_method(),
		"rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"adapter_name": RenderingServer.get_video_adapter_name(),
		"adapter_vendor": RenderingServer.get_video_adapter_vendor(),
		"adapter_api_version": RenderingServer.get_video_adapter_api_version(),
		"vsync_mode": DisplayServer.window_get_vsync_mode(),
		"window_size": DisplayServer.window_get_size(),
		"shadows": shadows,
		"tile_mode": tile_mode,
		"tiles": grid_side * grid_side,
		"trees": tree_count,
		"frames_measured": n,
		"measure_seconds": MEASURE_S,
		"avg_fps": 1000.0 / avg_ms if avg_ms > 0.0 else 0.0,
		"frame_ms_avg": avg_ms,
		"frame_ms_p50": sorted[n / 2] if n > 0 else 0.0,
		"frame_ms_p95": sorted[int(n * 0.95)] if n > 0 else 0.0,
		"frame_ms_p99": sorted[int(n * 0.99)] if n > 0 else 0.0,
		"frame_ms_max": sorted[n - 1] if n > 0 else 0.0,
		"monitors_final": _monitors(),
	}
	# median of per-60-frame monitor samples (single final snapshot can be a hiccup frame)
	var med := {}
	if not _samples.is_empty():
		for k: String in _samples[0].keys():
			var vals: Array[float] = []
			for s: Dictionary in _samples:
				vals.append(float(s[k]))
			vals.sort()
			med[k] = vals[vals.size() / 2]
	result["monitors_median"] = med
	result["monitor_samples"] = _samples.size()
	result["screen_scale"] = DisplayServer.screen_get_scale()
	result["static_memory_usage_mb"] = OS.get_static_memory_usage() / 1048576.0
	# process resident set size, measured by the OS (macOS/Linux `ps`)
	var out: Array = []
	if OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], out) == 0 and not out.is_empty():
		result["process_rss_mb"] = float(str(out[0]).strip_edges()) / 1024.0
	var js := JSON.stringify(result, "  ")
	print("BENCH_RESULT ", JSON.stringify(result))
	if out_prefix != "":
		var f := FileAccess.open(out_prefix + ".json", FileAccess.WRITE)
		f.store_string(js)
		f.close()
		var img := get_viewport().get_texture().get_image()
		var err := img.save_png(out_prefix + ".png")
		print("screenshot save err=", err)
	get_tree().quit(0)
