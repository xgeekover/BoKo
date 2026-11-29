class_name SaveManager
extends RefCounted
## [시그니처 골격 — 구현 P1-B] 진행 저장(slot_1)의 정책(ARCHITECTURE §5.14.7, 규칙 SM-1~SM-10).
## I/O는 SaveStoragePort(원자적, ADR-0007)만. 설정은 SettingsService가 따로 다룬다.
signal loaded(result: SaveLoadResult)
signal written(reason: StringName)
signal write_failed(error: BokoError)           # EventManager.save_failed로도 중계. presentation은 EventManager 쪽만(EV-1)
signal read_only_changed(read_only: bool)
signal conflict_detected(copy_name: String)     # 쓰기 직전 지문 불일치 → 충돌 사본(SM-8). 이름만(경로 아님)
const DOC: StringName = &"slot_1"
const DEBOUNCE_MS: int = 30000

var _storage: SaveStoragePort
var _clock: ClockPort
var _events: EventManager
var _logger: BokoLog


func _init(storage: SaveStoragePort, clock: ClockPort, events: EventManager, logger: BokoLog) -> void:
	_storage = storage
	_clock = clock
	_events = events
	_logger = logger


func load_or_create() -> SaveLoadResult:
	var r := SaveLoadResult.new()
	r.errors.append(BokoError.make(&"not_implemented", "SaveManager.load_or_create is not implemented yet"))
	return r


func get_data() -> SaveData:
	return null


func get_progress_view() -> ProgressView:
	return null


func has_progress() -> bool:
	return false


func is_loaded() -> bool:
	return false


func is_read_only() -> bool:
	return false


func has_conflict() -> bool:
	return false


func get_conflict_copy_name() -> String:
	return ""


func mark_dirty(_reason: StringName) -> void:
	pass


func save_now(_reason: StringName) -> Error:
	return ERR_UNAVAILABLE


func poll() -> void:
	pass


func flush() -> Error:
	return OK


func put_draft(_stage_id: StringName, _program: Dictionary) -> void:
	pass


func get_draft(_stage_id: StringName) -> Dictionary:
	return {}


func set_last_location(_world_id: StringName, _anchor: StringName, _stage_id: StringName = &"") -> void:
	pass


func reset_progress() -> Result:
	return Result.failure_code(&"not_implemented", "SaveManager.reset_progress is implemented in Phase 6")
