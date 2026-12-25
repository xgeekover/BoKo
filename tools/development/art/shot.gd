extends SceneTree
## 그림 찍기(그림 다듬기 — D-193): 진짜 셸을 부팅해 개발 인수로 연 화면을 여러 카메라에서 찍는다. 런처 run_shot.sh(창 없음).
##   --shot-out=<폴더> --shot-name=<이름> [--shot-quality=low|medium|high] [--shot-locale=ko|en] [--shot-wait=<초>] [--shot-ui=0](2D 숨김)
##   [--shot-keys=ENTER,ENTER,…](찍기 전에 누를 키 — 0.6초 간격, 새 블록 카드 닫기 등)
##   [--shot-cams="game;x,y,z,tx,ty,tz[,fov];…"] (game = 게임 카메라 그대로 · 나머지 = 자리와 보는 곳) [--shot-size=1280x720]
## 그 밖 인수는 게임의 개발 인수(--only-module= · --start= · --unlock-all · --dev-solve …)로 그대로 간다. 게임 코드 · 저장은 고치지 않는다(격리 HOME).

const KEYS: Dictionary = {"ENTER": KEY_ENTER, "ESCAPE": KEY_ESCAPE, "TAB": KEY_TAB, "SPACE": KEY_SPACE, "UP": KEY_UP, "DOWN": KEY_DOWN, "LEFT": KEY_LEFT, "RIGHT": KEY_RIGHT}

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
	if services != null and _opt.has("quality"):
		services.settings.set_value(&"display", &"quality", String(_opt["quality"]))
	if services != null and _opt.has("locale"):
		services.settings.set_locale(String(_opt["locale"]))
	await create_timer(float(_opt.get("wait", "3"))).timeout
	for key: String in String(_opt.get("keys", "")).split(",", false):
		for down: bool in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEYS.get(key, KEY_NONE)
			ev.physical_keycode = ev.keycode
			ev.pressed = down
			root.push_input(ev)
		await create_timer(0.6).timeout
	if _opt.get("ui", "1") == "0":
		for n: Node in root.find_children("*", "CanvasLayer", true, false):
			(n as CanvasLayer).visible = false
	var cams: PackedStringArray = String(_opt.get("cams", "game")).split(";", false)
	for i: int in range(cams.size()):
		var cam: Camera3D = null
		if cams[i] != "game":
			var f: PackedFloat64Array = cams[i].split_floats(",")
			cam = Camera3D.new()
			root.add_child(cam)
			cam.position = Vector3(f[0], f[1], f[2])
			cam.look_at(Vector3(f[3], f[4], f[5]))
			cam.fov = f[6] if f.size() > 6 else 50.0
			cam.far = 500.0
			cam.current = true
		await _snap("" if cams.size() == 1 else "_%d" % i)
		if cam != null:
			cam.current = false
			cam.queue_free()
	quit(0)


## 창이 없어도 그려지게 직접 그린다(가려진 창은 엔진이 그리기를 건너뛴다)
func _snap(suffix: String) -> void:
	for k: int in range(4):
		await process_frame
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)
	var path: String = "%s/%s%s.png" % [_opt.get("out", "."), _opt.get("name", "shot"), suffix]
	var img: Image = root.get_texture().get_image()
	img.save_png(path)
	print("SHOT %s %dx%d" % [path, img.get_width(), img.get_height()])
