extends SceneTree
## AUTO-P4-01 진입점(자동 대리 점검 — MAN-P4-01 객관 몫, Queen D-052·D-073). 런처 run_p4_flow.sh(창) 또는 고장 시험(headless 하위 프로세스)이 띄운다:
##   godot --path <저장소> [--windowed --resolution 1280x720 | --headless] --script res://tools/development/auto_playcheck/p4_main.gd --
##     --out=<절대 폴더> [--plan=p3_shell] [--fault=crash|log_error|stuck|not_found|covered|blank] [--fault-step=<걸음 id>]
##     --module-root=res://tests/fixtures/modules/p3_engine   (조립 개발 인수 — 견본 퍼즐, CompositionRoot가 같은 목록에서 읽는다)
## 하는 일: project.godot의 메인 씬(실제 셸 main.tscn — App Autoload가 부팅한다)을 루트에 붙이고 그 옆에 점검 노드(p4_driver.gd)를 붙인다.
## 게임 코드·씬은 고치지 않는다(고장 시험의 고장은 점검 노드가 실행 중에만 넣는다 — 기록에 남김). 메인 씬 경로는 ProjectSettings에서 읽는다.
## 마지막 줄: `AUTO_P4_01 RESULT: DONE|FAILED plan=<p> steps=<n>/<m> findings=<k> fault=<f>` → 종료 코드 0 | 1(그 줄이 없으면 분석기가 크래시로 본다).
## **시작 저장**(P4-I1 — Queen D-084 묶음 A, 도구 셸 기본 = "첫 실행을 마친 저장"): `--save=first_run_done`(기본) = 셸을 붙이기 전에 저장 루트(user://)에
##   저장 문서가 없으면 진행 없는 저장 하나(ui_state.tutorial_done = true)를 둔다 — 첫 실행 화면이 메인 메뉴를 덮지 않는다. `--save=empty` = 아무것도
##   두지 않음(첫 실행 화면부터 — 그 화면을 밟는 대본). 런처는 언제나 격리 HOME으로 띄운다(진짜 사용자 저장을 건드리지 않는다). 이미 저장이 있으면 그대로.

const DRIVER_PATH: String = "res://tools/development/auto_playcheck/p4_driver.gd"
const SAVE_ARG: String = "--save="
const SAVE_MODES: PackedStringArray = ["first_run_done", "empty"]
const SAVE_ROOT: String = "user://"


func _initialize() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var save_mode: String = "first_run_done"
	for a: String in user_args:
		if a.begins_with(SAVE_ARG):
			save_mode = a.substr(SAVE_ARG.length())
	if not SAVE_MODES.has(save_mode):
		print("AUTO_P4_01 RESULT: FAILED reason=bad_args save=%s" % save_mode)
		quit(2)
		return
	if save_mode == "first_run_done":
		seed_first_run_done(SAVE_ROOT, int(Time.get_unix_time_from_system()))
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


## 저장 루트에 저장 문서(PRIMARY·BACKUP·TEMP)가 하나도 없으면 "첫 실행을 마친 저장"(진행 없음 + ui_state.tutorial_done = true, 그 밖 DATA_MODEL §12.3
## 기본값)을 제품 저장소(FileSaveStorage — 없을 때만 만드는 쓰기)로 둔다. 두었으면 true
static func seed_first_run_done(save_root: String, now_unix: int) -> bool:
	var storage := FileSaveStorage.new(save_root, SystemClock.delay_msec)
	for copy: int in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.BACKUP, SaveStoragePort.Copy.TEMP]:
		if storage.exists(SaveManager.DOC, copy):
			return false
	var d: SaveData = SaveData.create_default(now_unix)
	d.ui_state = {"tutorial_done": true}
	return storage.write_text_atomic(SaveManager.DOC, JSON.stringify(d.to_dict(), "  "), SaveStoragePort.FP_ABSENT) == OK
