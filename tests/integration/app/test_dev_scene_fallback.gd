extends GdUnitTestSuite
## 씬 단독 실행(F6) 대체 경로 회귀(수정 라운드 B-04 — ARCHITECTURE §4.3-3, App.dev_services()). 계획 표 밖 회귀라 ID 태그가 없다.
## 화면 씬을 setup 없이 트리에 붙이면(에디터 F6과 같은 상황) 루트 _ready()가 DevSceneFallback → App.dev_services()로 스스로 setup한다.
## **실물**: Autoload App · CompositionRoot(profile dev_scene) · GodotPlatformAdapter(실제 잠금 파일) · FileSaveStorage · CoreDataLoader ·
##   GodotTranslationAdapter · ConsoleLogSink(ERROR면 push_error — 이 시험이 실패한다) · FileLogSink. 저장 위치 = user://test/dev_scene/(DT-5).
## 릴리스 빌드 분기(오류 로그 후 메인 메뉴)는 시험 프로세스가 디버그 빌드라 여기서 돌지 않는다.

const ROOT: String = "user://test/dev_scene/"
const SCREENS: Array[String] = [
	"res://presentation/menus/main_menu/main_menu_screen.tscn",
	"res://presentation/menus/settings/settings_screen.tscn",
	"res://presentation/menus/pause/pause_menu.tscn",
	"res://presentation/menus/boot/boot_error_screen.tscn",
	"res://presentation/menus/boot/boot_splash.tscn",
	"res://presentation/ui/overlays/notice_dialog.tscn",
	"res://presentation/ui/overlays/confirm_dialog.tscn",
]

var _app: Node = null
var _old_root: String = ""


func before_test() -> void:
	_app = get_tree().root.get_node_or_null(^"App")
	assert_object(_app).is_not_null()
	_old_root = String(_app.get(&"dev_save_root"))
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))
	_app.set(&"dev_save_root", ROOT)


func after_test() -> void:
	_dispose_dev()
	_app.set(&"dev_save_root", _old_root)
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))
	TranslationServer.set_locale("ko")


func _dispose_dev() -> void:
	var s: AppServices = _app.get(&"_dev_services") as AppServices
	if s != null and s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()   # DT-6: 번역 등록 지우기
	_app.call(&"dispose_dev_services")


func test_screens_opened_without_setup_assemble_dev_services() -> void:
	for path: String in SCREENS:
		var screen: Node = (load(path) as PackedScene).instantiate()
		add_child(screen)   # setup 없이 — 에디터 F6과 같음
		await get_tree().process_frame
		var s: AppServices = screen.get(&"_services") as AppServices
		# 대화 상자(notice·confirm)는 서비스를 들고 있지 않는다 — 대신 자기 단추가 만들어졌는지로
		var built: bool = s != null or screen.get(&"_ok") != null or screen.get(&"_cancel") != null
		assert_bool(built).override_failure_message("%s did not set itself up" % path).is_true()
		if s != null:
			assert_object(s).is_same(_app.call(&"dev_services"))
		screen.free()
	var dev: AppServices = _app.call(&"dev_services")
	assert_str(String(dev.instance_lock.status)).is_equal("acquired")
	assert_bool(dev.settings.is_loaded()).is_true()
	assert_bool(_app.is_processing()).override_failure_message("dev lock heartbeat must run").is_true()


func test_dev_lock_released_so_next_run_is_not_refused() -> void:
	var first: AppServices = _app.call(&"dev_services")
	assert_str(String(first.instance_lock.status)).is_equal("acquired")
	_dispose_dev()
	assert_bool(first.is_disposed()).is_true()
	assert_bool(_app.is_processing()).is_false()
	# 다음 F6 실행(같은 저장 위치) — 잠금을 풀었으니 held(거부)도 stale(회수)도 아니다
	var second: AppServices = _app.call(&"dev_services")
	assert_object(second).is_not_same(first)
	assert_str(String(second.instance_lock.status)).is_equal("acquired")
