class_name GodotPlatformAdapter
extends PlatformPort
## PlatformPort 실구현(ARCHITECTURE §5.8, 원문 §16-15, ADR-0025). **OS 종속 코드(`OS.*`·`DisplayServer.*`)는 이 폴더 안에만**(R-16).
## URL·파일 관리자 열기·외부 프로그램 실행 메서드는 두지 않는다(D-023, R-12).
## 단일 인스턴스 잠금은 InstanceLock(LK-1~LK-7)에 맡긴다.
## 종료(request_quit): infrastructure는 씬 트리에 닿을 수 없다(R-3 — Engine.get_main_loop는 presentation/app 밖 금지) →
##   조립 루트가 quit_handler(`func(code: int) -> void` — 예: Main/App 노드의 get_tree().quit(code))를 넘긴다.

var _clock: ClockPort
var _lock: InstanceLock
var _quit_handler: Callable


func _init(clock: ClockPort = null, quit_handler: Callable = Callable(), lock_sleep_ms: Callable = Callable()) -> void:
	_clock = clock if clock != null else SystemClock.new()
	_quit_handler = quit_handler
	_lock = InstanceLock.new(_clock, lock_sleep_ms)


func set_quit_handler(quit_handler: Callable) -> void:
	_quit_handler = quit_handler


func get_os_family() -> StringName:
	match OS.get_name():
		"Windows":
			return &"windows"
		"macOS":
			return &"macos"
		"Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD":
			return &"linux"
	return &"other"


## OS 언어 → "ko" | "en"(그 밖 언어는 en — DATA_MODEL §12.4).
func get_preferred_locale() -> String:
	return "ko" if OS.get_locale_language() == "ko" else "en"


func is_debug_build() -> bool:
	return OS.is_debug_build()


func has_build_feature(tag: StringName) -> bool:
	return OS.has_feature(String(tag))


func get_user_args() -> PackedStringArray:
	return OS.get_cmdline_user_args()


## window_mode ∈ {windowed, fullscreen, exclusive_fullscreen}(DATA_MODEL §12.4), max_fps 0 = 무제한.
## headless 디스플레이(테스트·CLI)에서는 창을 건드리지 않고 max_fps만 적용한다.
func get_refresh_rate() -> float:
	return maxf(DisplayServer.screen_get_refresh_rate(), 0.0)


func apply_display(window_mode: StringName, vsync: bool, max_fps: int) -> void:
	Engine.max_fps = maxi(max_fps, 0)
	if DisplayServer.get_name() == "headless":
		return
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED
	match window_mode:
		&"fullscreen":
			mode = DisplayServer.WINDOW_MODE_FULLSCREEN
		&"exclusive_fullscreen":
			mode = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	DisplayServer.window_set_mode(mode)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)


## 보호자 안내용 글자(링크·파일 관리자 열기 없음). 로그·결과 객체에는 쓰지 않는다(SM-6 — 절대 경로).
func get_user_data_dir_display() -> String:
	return OS.get_user_data_dir()


func get_screen_scale() -> float:
	if DisplayServer.get_name() == "headless":
		return 1.0
	var s: float = DisplayServer.screen_get_scale()
	return s if s > 0.0 else 1.0


func get_memory_usage_bytes() -> int:
	return OS.get_static_memory_usage()


func request_quit(exit_code: int) -> void:
	if _quit_handler.is_valid():
		_quit_handler.call(exit_code)


func acquire_instance_lock(root: String) -> InstanceLockResult:
	return _lock.acquire(root)


func refresh_instance_lock() -> bool:
	return _lock.refresh()


func release_instance_lock() -> void:
	_lock.release()


## 테스트·진단용(같은 프로세스 안에서 잠금 상태 확인).
func get_instance_lock() -> InstanceLock:
	return _lock
