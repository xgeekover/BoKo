class_name FakePlatform
extends PlatformPort
## [테스트 대역 — tests/support 전용] PlatformPort 대역(ARCHITECTURE §4.5·§5.8 "대역" 행): OS·로케일 고정,
## 단일 인스턴스 잠금 결과 주입(acquired · acquired_stale · held · unavailable)과 refresh 실패 주입. 모든 호출을 센다.
## 실물 잠금 동작(디렉터리 배타 생성)은 InstanceLock 테스트가 실제 파일로 본다.

var os_family: StringName = &"macos"
var preferred_locale: String = "ko"
var debug_build: bool = true
var build_features: PackedStringArray = PackedStringArray()
var user_args: PackedStringArray = PackedStringArray()
var screen_scale: float = 1.0
var memory_usage_bytes: int = 64 * 1024 * 1024
var user_data_dir_display: String = "user://"

## 잠금 주입
var lock_status: StringName = &"acquired"
var lock_holder_started_unix: int = 0
var refresh_results: Array[bool] = []     # 차례로 돌려줄 refresh 결과(비면 refresh_default)
var refresh_default: bool = true

## 기록
var acquire_calls: Array[String] = []      # 받은 root
var refresh_calls: int = 0
var release_calls: int = 0
var apply_display_calls: Array[Dictionary] = []
var quit_calls: Array[int] = []


static func with_lock(status: StringName) -> FakePlatform:
	var p := FakePlatform.new()
	p.lock_status = status
	return p


## 다음 refresh 하나를 false로(LK-7 잠금 잃음 흉내).
func fail_next_refresh() -> void:
	refresh_results.append(false)


func get_os_family() -> StringName:
	return os_family


func get_preferred_locale() -> String:
	return preferred_locale


func is_debug_build() -> bool:
	return debug_build


func has_build_feature(tag: StringName) -> bool:
	return build_features.has(String(tag))


func get_user_args() -> PackedStringArray:
	return user_args


func apply_display(window_mode: StringName, vsync: bool, max_fps: int) -> void:
	apply_display_calls.append({"window_mode": window_mode, "vsync": vsync, "max_fps": max_fps})


func get_user_data_dir_display() -> String:
	return user_data_dir_display


func get_screen_scale() -> float:
	return screen_scale


func get_memory_usage_bytes() -> int:
	return memory_usage_bytes


func request_quit(exit_code: int) -> void:
	quit_calls.append(exit_code)


func acquire_instance_lock(root: String) -> InstanceLockResult:
	acquire_calls.append(root)
	var r := InstanceLockResult.new()
	r.status = lock_status
	if lock_status == &"held":
		r.holder_started_unix = lock_holder_started_unix
	elif lock_status == &"unavailable":
		r.error = BokoError.make(&"lock_create_failed", "injected by FakePlatform")
	return r


func refresh_instance_lock() -> bool:
	refresh_calls += 1
	if not refresh_results.is_empty():
		return refresh_results.pop_front()
	return refresh_default


func release_instance_lock() -> void:
	release_calls += 1
