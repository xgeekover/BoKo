extends SceneTree
## 자동 대리 점검 진입점(PHASE2_AUTO_CHECK_BRIEF — D-052). 셸 런처 run_playcheck.sh가 창 모드로 띄운다:
##   godot --path <저장소> --windowed --resolution 1280x720 [--fixed-fps 60 --disable-vsync] --script res://tools/development/auto_playcheck/playcheck_main.gd -- --mode=… --out=…
## 하는 일: project.godot의 메인 씬(실제 셸 main.tscn — App Autoload가 부팅한다)을 루트에 붙이고, 그 옆에 점검 노드(playcheck_driver.gd)를
## 붙인다. 그 뒤는 사람이 하는 것과 같다 — 메인 메뉴 → 「탐험 시험」 단추 클릭 → 시험 허브(입력 = 키·마우스 이벤트).
## 게임 코드·씬은 고치지 않는다. 메인 씬 경로는 ProjectSettings에서 읽는다(tools → presentation 경로 리터럴 없음 — ARCHITECTURE R-1).

const DRIVER_PATH: String = "res://tools/development/auto_playcheck/playcheck_driver.gd"


func _initialize() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var main_path: String = String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var packed: PackedScene = load(main_path) as PackedScene
	if packed == null:
		print("AUTO_PLAYCHECK RESULT: FAILED reason=main_scene_not_loadable")
		quit(2)
		return
	var game_main: Node = packed.instantiate()
	root.add_child(game_main)
	current_scene = game_main
	var drv: GDScript = load(DRIVER_PATH) as GDScript      # preload가 아니라 load — 점검 도구가 컴파일되지 않으면 여기서 멈춘다
	var driver: Node = drv.new() as Node if drv != null and drv.can_instantiate() else null
	if driver == null or not driver.has_method(&"configure"):
		print("AUTO_PLAYCHECK RESULT: FAILED reason=driver_not_compiled")
		quit(3)          # Movie Maker 실행이 멈추지 않고 파일만 키우지 않게
		return
	driver.name = "AutoPlaycheck"
	root.add_child(driver)
	driver.call(&"configure", game_main, user_args)
