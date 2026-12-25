@abstract
class_name PlatformPort
extends RefCounted
## 플랫폼 (ARCHITECTURE §5.8, 원문 §16-15, ADR-0025). URL·파일 관리자 열기 메서드는 두지 않는다(D-023).
## 실구현: core/infrastructure/platform/godot_platform_adapter.gd — OS별 분기는 이 폴더 안에만.
@abstract func get_os_family() -> StringName            # &"windows" | &"macos" | &"linux" | &"other"
@abstract func get_preferred_locale() -> String         # OS 언어 → "ko" | "en"
@abstract func is_debug_build() -> bool
@abstract func has_build_feature(tag: StringName) -> bool   # 내보내기 기능 태그(예: &"bench")
@abstract func get_user_args() -> PackedStringArray     # 명령줄 "--" 뒤 인수
@abstract func apply_display(window_mode: StringName, vsync: bool, max_fps: int) -> void
@abstract func get_user_data_dir_display() -> String    # 보호자 안내용(저장 위치 표시 — 글자만, 링크·파일 관리자 열기 없음)
@abstract func get_screen_scale() -> float              # HiDPI 배율(macOS Retina 2.0 등, 그 밖 1.0)
## (0.5.0 — D-194) 모니터 주사율(Hz). 모르면 0 — 자동 화질이 "모니터가 느린 것"과 "컴퓨터가 느린 것"을 가른다
func get_refresh_rate() -> float:
	return 0.0
@abstract func get_memory_usage_bytes() -> int          # 성능 표시
@abstract func request_quit(exit_code: int) -> void
## --- 단일 인스턴스 잠금(규칙 LK-1~LK-7, §5.8 표) ---
## App.boot()가 어떤 user:// 읽기·쓰기보다 먼저 1회. root = AppConfig.save_root("user://" 또는 "user://dev/")
@abstract func acquire_instance_lock(root: String) -> InstanceLockResult
## Main._process가 5 s마다. 잠금의 token이 이제 내 것이 아니면 false(LK-7)
@abstract func refresh_instance_lock() -> bool
## T16 마지막. 내 token일 때만 지운다(남의 잠금은 건드리지 않는다)
@abstract func release_instance_lock() -> void
