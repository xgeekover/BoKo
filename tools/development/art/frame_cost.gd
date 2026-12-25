extends SceneTree
## 화면마다 한 틀을 그리는 데 걸리는 시간(ms)을 창 없이 잰다(그림 다듬기 — D-193). 두 판을 같은 기기에서 견주는 참고 값이다 — 성능 판정(PERFORMANCE_PLAN)을 대신하지 않는다.
## 재는 법: RenderingServer.force_draw를 REPS × DRAWS번 부르고 묶음 끝에 화면을 읽어 GPU가 끝날 때까지 기다린다 → 묶음 다섯의 가운데 · 가장 작은 · 가장 큰 값.
## 스크립트 · 물리 시간은 들어 있지 않다. 퍼즐 판은 편집 중에 두 틀에 한 번만 그리므로 매 틀 그리게 바꾸고 잰다(실행 중과 같음).
## 실행: run_shot.sh와 같은 창 없는 길에 `--disable-vsync --script <이 파일> -- --shot-name=<이름> --shot-quality=low|high [--shot-stage=<섬>]`.
##   진행 저장이 있는 HOME이 필요하다(네 섬을 끝낸 저장 = run_p4_flow.sh --save worlds_done:all --home <폴더>).

const DRAWS: int = 240
const REPS: int = 5
const WORLDS: PackedStringArray = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]

var _opt: Dictionary = {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot-") and a.contains("="):
			_opt[a.substr(7, a.find("=") - 7)] = a.substr(a.find("=") + 1)
	var main: Node = (load(String(ProjectSettings.get_setting("application/run/main_scene"))) as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _run() -> void:
	await create_timer(1.0).timeout
	var services: AppServices = root.get_node("App").call(&"get_services") as AppServices
	services.settings.set_value("display", "quality", String(_opt.get("quality", "low")))
	await create_timer(6.0).timeout
	_measure("menu")
	services.game.open_world_map()
	await create_timer(5.0).timeout
	_measure("map")
	var last: String = String(_opt.get("stage", "space_adventure"))      # 이 섬의 s12까지 재고 끝낸다(퍼즐에서는 바로 월드맵으로 못 간다)
	for w: String in WORLDS:
		services.game.enter_world(StringName(w))
		await create_timer(7.0).timeout
		_measure("hub_" + w)
		if w == last:
			services.game.enter_stage(StringName(w + ".s12"))
			await create_timer(6.0).timeout
			_draw_board_every_frame()
			_measure("puzzle_" + w + "_s12")
			break
		services.game.open_world_map()
		await create_timer(4.0).timeout
	quit(0)


func _draw_board_every_frame() -> void:
	for n: Node in root.find_children("*", "SubViewport", true, false):
		var v: SubViewport = n as SubViewport
		if v.size.x > 400:                                     # 판(초상 같은 작은 그림은 그대로)
			v.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _measure(screen: String) -> void:
	RenderingServer.force_draw(false)
	root.get_texture().get_image()
	var ms: Array[float] = []
	for rep: int in REPS:
		var t0: int = Time.get_ticks_usec()
		for i: int in DRAWS:
			RenderingServer.force_draw(false)
		root.get_texture().get_image()
		ms.append(float(Time.get_ticks_usec() - t0) / 1000.0 / float(DRAWS))
	ms.sort()
	if _opt.has("out"):
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [_opt["out"], _opt.get("name", "cost"), screen])
	print("PERF %s %s q=%s size=%dx%d ms_med=%.3f ms_min=%.3f ms_max=%.3f draws=%d prims=%d vmem=%.0f" % [_opt.get("name", "cost"), screen, _opt.get("quality", "low"),
			root.size.x, root.size.y, ms[REPS / 2], ms[0], ms[REPS - 1],
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0])
