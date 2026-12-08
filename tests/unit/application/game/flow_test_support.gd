extends RefCounted
## P1-D 단위 테스트 공용 보조(class_name 없음 — 다른 작업자 소유 클래스의 대역은 tests/support에 만들지 않는다, WAVE1_BRIEF §2).
## SaveManager(P1-B)·PlatformPort 대역(FakePlatform = P1-B)·LocalizationManager(P1-C)·ClockPort 대역(FakeClock = P1-B)을
## 계약 시그니처만으로 흉내 낸다. 로그는 tests/support의 MemoryLogSink(추적 — 아래 DT-12 절).
## 쓰는 곳: tests/unit/application/{module,world,stage,game}/test_*.gd, tests/integration/module/test_module_boot_fixtures.gd
## preload("res://tests/unit/application/game/flow_test_support.gd")로 불러 `Support.StubSave.new()`처럼 쓴다.


## SaveManager 계약 메서드만 흉내(I/O 없음). calls에 호출을 남긴다.
## 진행은 data(boko.save 사전 꼴 — DATA_MODEL §12.3의 progress·ui_state 부분만)로 넣고 get_progress_view()로 읽힌다(F-06).
class StubSave:
	extends SaveManager
	var progress: bool = false
	var data: Dictionary = {}
	var drafts: Dictionary = {}
	var calls: PackedStringArray = PackedStringArray()
	var flush_result: Error = OK
	var last_location: Array = []

	func _init() -> void:
		super(null, null, null, null)

	func get_progress_view() -> ProgressView:
		var s := SaveData.new()
		var p: Dictionary = _dict(data.get("progress", {}))
		s.worlds = _dict(p.get("worlds", {})).duplicate(true)
		s.stages = _dict(p.get("stages", {})).duplicate(true)
		s.missions = _dict(p.get("missions", {})).duplicate(true)
		s.last_location = _dict(p.get("last_location", {})).duplicate(true)
		s.ui_state = _dict(data.get("ui_state", {})).duplicate(true)
		return ProgressView.new(s)

	static func _dict(v: Variant) -> Dictionary:
		return v if typeof(v) == TYPE_DICTIONARY else {}

	func has_progress() -> bool:
		return progress

	func get_draft(stage_id: StringName) -> Dictionary:
		return drafts.get(stage_id, {})

	func put_draft(stage_id: StringName, program: Dictionary) -> void:
		calls.append("put_draft:" + String(stage_id))
		drafts[stage_id] = program.duplicate(true)

	func save_now(reason: StringName) -> Error:
		calls.append("save_now:" + String(reason))
		return OK

	func flush() -> Error:
		calls.append("flush")
		return flush_result

	func set_last_location(world_id: StringName, anchor: StringName, stage_id: StringName = &"") -> void:
		calls.append("set_last_location:%s:%s:%s" % [world_id, anchor, stage_id])
		last_location = [world_id, anchor, stage_id]


class StubPlatform:
	extends PlatformPort
	var debug: bool = false
	var quit_codes: Array[int] = []
	var released: int = 0
	var calls: PackedStringArray = PackedStringArray()

	func get_os_family() -> StringName:
		return &"other"

	func get_preferred_locale() -> String:
		return "ko"

	func is_debug_build() -> bool:
		return debug

	func has_build_feature(_tag: StringName) -> bool:
		return false

	func get_user_args() -> PackedStringArray:
		return PackedStringArray()

	func apply_display(_window_mode: StringName, _vsync: bool, _max_fps: int) -> void:
		pass

	func get_user_data_dir_display() -> String:
		return ""

	func get_screen_scale() -> float:
		return 1.0

	func get_memory_usage_bytes() -> int:
		return 0

	func request_quit(exit_code: int) -> void:
		calls.append("request_quit:%d" % exit_code)
		quit_codes.append(exit_code)

	func acquire_instance_lock(_root: String) -> InstanceLockResult:
		return InstanceLockResult.new()

	func refresh_instance_lock() -> bool:
		return true

	func release_instance_lock() -> void:
		calls.append("release_instance_lock")
		released += 1


class StubClock:
	extends ClockPort
	var msec: int = 1000
	var unix: int = 1795833600

	func now_msec() -> int:
		return msec

	func unix_now() -> int:
		return unix


## LocalizationManager 계약 메서드 중 모듈 등록 둘만 흉내(P1-C 구현과 무관하게 ModuleService 등록 순서를 본다)
class StubLocalization:
	extends LocalizationManager
	var registered: PackedStringArray = PackedStringArray()
	var unregistered: PackedStringArray = PackedStringArray()
	var reject: Dictionary = {}     # module_id(String) → true

	func _init() -> void:
		super(null, null, null, null, null)

	func register_module_catalogs(record: ModuleRecord) -> Result:
		if reject.has(String(record.module_id)):
			return Result.failure_code(&"catalog_rejected", "stub rejects this module")
		registered.append(String(record.module_id))
		return Result.success(PackedStringArray(record.catalogs.keys()))

	func unregister_source(source_id: StringName) -> void:
		unregistered.append(String(source_id))


class StubReportSink:
	extends ModuleReportSink
	var writes: Array[ModuleLoadReport] = []
	var result: Error = OK

	func write(report: ModuleLoadReport) -> Error:
		writes.append(report)
		return result


static func logger(sink: LogSinkPort) -> BokoLog:
	var sinks: Array[LogSinkPort] = [sink]
	return BokoLog.new(sinks, BokoLog.Level.DEBUG)


# --- DT-12 ② 예상 밖 ERROR 잡기(B-09, SELF-13 견본과 같은 MemoryLogSink) -------------------------------------------
## 이 보조로 만든 기록 싱크를 모아 두고, 쓰는 suite의 after_test가 assert_no_unexpected_errors()로 "소비되지 않은 ERROR 0"을
## 단언한다(의도한 ERROR는 테스트가 sink.consume(…)으로 먼저 소비). 정적 목록은 테스트 전용(core 규칙의 static var 금지 밖).
static var _sinks: Array[MemoryLogSink] = []


static func new_sink() -> MemoryLogSink:
	var s := MemoryLogSink.new()
	_sinks.append(s)
	return s


## 서비스에 null 대신 넘기는 로거(새 추적 싱크 하나)
static func tracked_logger() -> BokoLog:
	return logger(new_sink())


## 지금까지 만든 싱크들의 소비되지 않은 ERROR를 모아 돌려주고 목록을 비운다.
static func drain_unconsumed_errors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: MemoryLogSink in _sinks:
		out.append_array(s.unconsumed_errors())
	_sinks.clear()
	return out


## suite의 after_test에서 부른다: assert는 suite가 해야 하므로 suite를 받는다.
static func assert_no_unexpected_errors(suite: GdUnitTestSuite) -> void:
	var left: Array[Dictionary] = drain_unconsumed_errors()
	suite.assert_array(left).override_failure_message("unconsumed BokoLog ERROR: %s" % str(left)).is_empty()


## 모듈 소스 → 검증 → 등록까지(ModuleService.discover_all). 반환 {"registry", "service", "report", "localization", "sink", "log"}
## log = 추적되는 MemoryLogSink(after_test의 assert_no_unexpected_errors가 본다)
static func boot(sources: Array, options: ModuleServiceOptions = null, loc: LocalizationManager = null) -> Dictionary:
	var log_sink := new_sink()
	var log_ := logger(log_sink)
	var typed: Array[ModuleSourcePort] = []
	for s: ModuleSourcePort in sources:
		typed.append(s)
	var registry := WorldRegistry.new()
	var validator := ModuleValidator.new(null, null, null, null, null, null, null, log_)
	var report_sink := StubReportSink.new()
	var l10n: LocalizationManager = loc if loc != null else StubLocalization.new()
	var service := ModuleService.new(typed, validator, registry, l10n, report_sink, log_, StubClock.new(), options)
	var report: ModuleLoadReport = service.discover_all()
	return {"registry": registry, "service": service, "report": report, "localization": l10n, "sink": report_sink,
			"log": log_sink, "logger": log_}
