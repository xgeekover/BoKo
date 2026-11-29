extends Node
## 화면 순회 스크린샷 — W2 `ui_tour`(TEST_PLAN §4.1 W2 · UI_UX_SPEC §11.2)의 **Phase 1 최소판**(N-E15). 디버그 빌드 + `--ui-tour --out=<절대 폴더>`.
## 실제 앱 부팅 경로 그대로(App.boot → 메인 메뉴) 띄운 창에서 Phase 1 화면을 공개 경로로만 돌며 찍는다:
##   메인 메뉴 ko·en(SettingsService.set_locale) → 설정 en·ko(T15 set_overlay) → 시험 씬(T13 open_test_scene) → (일시정지 — T14가 받아 주면)
##   → 메인 메뉴(T12) → T16 request_quit. 부팅이 BOOT_ERROR(held·실패)면 그 화면 하나만 찍고 끝낸다.
## 표준 출력 표식: `UI_TOUR SHOT <이름> <폭>x<높이>` · 마지막 `UI_TOUR RESULT: PASS|FAIL shots=<n> missing=<…>`.
## 흐름·저장을 직접 부르지 않는다(R-19) — GameManager 흐름 요청·SettingsService.set_locale만.

const TEST_SCENE_PATH: String = "res://presentation/app/debug/test_scene.tscn"
const SETTLE_SEC: float = 0.8
const STEP_TIMEOUT_SEC: float = 20.0

var _services: AppServices = null
var _main: Node = null
var _out: String = ""
var _shots: PackedStringArray = PackedStringArray()
var _missing: PackedStringArray = PackedStringArray()


func configure(services: AppServices, main: Node, out_dir: String) -> void:
	_services = services
	_main = main
	_out = out_dir
	name = "UiTour"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if _out.is_empty():
		print("UI_TOUR RESULT: FAIL shots=0 missing=out_dir")
		_services.game.request_quit()
		return
	DirAccess.make_dir_recursive_absolute(_out)
	var game: GameManager = _services.game
	if not await _wait_idle():
		_finish()
		return
	if game.get_state() == GameState.Flow.BOOT:
		await _shot("boot_error")
		_finish()
		return
	var ui: UIManager = _main.call(&"ui")
	ui.close_modal(&"notice")   # 불러오기 안내(D44-1)가 떠 있으면 닫고 찍는다
	for loc: String in ["ko", "en"]:
		_services.settings.set_locale(loc)
		await _settle()
		await _shot("main_menu_" + loc)
	game.set_overlay(GameState.Overlay.SETTINGS, true)
	await _settle()
	await _shot("settings_en")
	_services.settings.set_locale("ko")
	await _settle()
	await _shot("settings_ko")
	game.set_overlay(GameState.Overlay.SETTINGS, false)
	await _settle()
	var r: Result = game.open_test_scene(TEST_SCENE_PATH)
	if r.ok and await _wait_idle():
		await _settle()
		await _shot("test_scene_ko")
		if game.set_overlay(GameState.Overlay.PAUSED, true).ok:
			await _settle()
			await _shot("pause_ko")
		else:
			_missing.append("pause_ko(T14 rejects PAUSED in the test scene — Q-E1)")
		var back: Result = game.back_to_main_menu()
		if back.ok:
			await _wait_idle()
	else:
		_missing.append("test_scene_ko")
	_finish()


func _finish() -> void:
	print("UI_TOUR RESULT: %s shots=%d missing=%s" % ["PASS" if _missing.is_empty() else "FAIL", _shots.size(),
			",".join(_missing) if not _missing.is_empty() else "none"])
	_services.game.request_quit()


## 전환이 끝날 때까지(최대 STEP_TIMEOUT_SEC)
func _wait_idle() -> bool:
	var waited: float = 0.0
	var scenes: SceneManager = _main.call(&"scene_manager")
	while _services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > STEP_TIMEOUT_SEC:
			_missing.append("timeout")
			return false
	return true


func _settle() -> void:
	await get_tree().create_timer(SETTLE_SEC, true).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out.path_join(shot_name + ".png")
	if img == null or img.save_png(path) != OK:
		_missing.append(shot_name)
		return
	_shots.append(shot_name)
	print("UI_TOUR SHOT %s %dx%d" % [shot_name, img.get_width(), img.get_height()])
