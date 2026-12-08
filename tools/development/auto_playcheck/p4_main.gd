extends SceneTree
## AUTO-P4-01 진입점(자동 대리 점검 — MAN-P4-01 객관 몫, Queen D-052·D-073). 런처 run_p4_flow.sh(창) 또는 고장 시험(headless 하위 프로세스)이 띄운다:
##   godot --path <저장소> [--windowed --resolution 1280x720 | --headless] --script res://tools/development/auto_playcheck/p4_main.gd --
##     --out=<절대 폴더> [--plan=p3_shell] [--fault=crash|log_error|stuck|not_found|covered|blank] [--fault-step=<걸음 id>]
##     --module-root=res://tests/fixtures/modules/p3_engine   (조립 개발 인수 — 견본 퍼즐, CompositionRoot가 같은 목록에서 읽는다)
## 하는 일: project.godot의 메인 씬(실제 셸 main.tscn — App Autoload가 부팅한다)을 루트에 붙이고 그 옆에 점검 노드(p4_driver.gd)를 붙인다.
## 게임 코드·씬은 고치지 않는다(고장 시험의 고장은 점검 노드가 실행 중에만 넣는다 — 기록에 남김). 메인 씬 경로는 ProjectSettings에서 읽는다.
## 마지막 줄: `AUTO_P4_01 RESULT: DONE|FAILED plan=<p> steps=<n>/<m> findings=<k> fault=<f>` → 종료 코드 0 | 1(그 줄이 없으면 분석기가 크래시로 본다).

const DRIVER_PATH: String = "res://tools/development/auto_playcheck/p4_driver.gd"


func _initialize() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var main_path: String = String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var packed: PackedScene = load(main_path) as PackedScene
	if packed == null:
		print("AUTO_P4_01 RESULT: FAILED reason=main_scene_not_loadable")
		quit(2)
		return
	var game_main: Node = packed.instantiate()
	root.add_child(game_main)
	current_scene = game_main
	var drv: GDScript = load(DRIVER_PATH) as GDScript      # preload가 아니라 load — 점검 도구가 컴파일되지 않으면 여기서 멈춘다
	var driver: Node = drv.new() as Node if drv != null and drv.can_instantiate() else null
	if driver == null or not driver.has_method(&"configure"):
		print("AUTO_P4_01 RESULT: FAILED reason=driver_not_compiled")
		quit(3)
		return
	driver.name = "AutoP4Flow"
	root.add_child(driver)
	driver.call(&"configure", game_main, user_args)
