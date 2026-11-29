class_name BokoLog
extends RefCounted
## BoKo 로거 (ARCHITECTURE §5.10 v0.7 — 이름 `BokoLog`: Godot 4.5+ 네이티브 `Logger`와 겹치지 않게, AR3-205).
## 수준 필터 + 싱크(LogSinkPort)로 나눠 보내기만 한다. 싱크 구현(ConsoleLogSink·FileLogSink)·EngineErrorCapture는
## infrastructure/logging(P1-C), 테스트 싱크 MemoryLogSink는 tests/support.
## 범주(category): &"boot" &"module" &"save" &"exec" &"scene" &"i18n" &"perf" &"hook" (ARCHITECTURE §8).
## 개인정보(닉네임·OS 절대 경로)를 넣지 않는 것은 호출자 책임이다(ADR-0028 결정 5).
## [P1-A가 둔 최소 구현 — P1-C가 이어받아 다듬는다]

enum Level { DEBUG, INFO, WARN, ERROR }

var _sinks: Array[LogSinkPort] = []
var _min_level: Level = Level.INFO
var _engine_error_counter: Callable = Callable()


func _init(sinks: Array[LogSinkPort], min_level: Level) -> void:
	_sinks = sinks.duplicate()
	_min_level = min_level


func debug(category: StringName, message: String, data: Dictionary = {}) -> void:
	_emit(Level.DEBUG, category, message, data)


func info(category: StringName, message: String, data: Dictionary = {}) -> void:
	_emit(Level.INFO, category, message, data)


func warn(category: StringName, message: String, data: Dictionary = {}) -> void:
	_emit(Level.WARN, category, message, data)


func error(category: StringName, message: String, data: Dictionary = {}) -> void:
	_emit(Level.ERROR, category, message, data)


## "Logger 오류 수" — 엔진 오류 포착기(EngineErrorCapture)가 센 엔진 오류 누계. 포착기가 연결되지 않았으면 0.
func engine_error_count() -> int:
	if not _engine_error_counter.is_valid():
		return 0
	var v: Variant = _engine_error_counter.call()
	if typeof(v) != TYPE_INT:
		return 0
	return v


## CompositionRoot가 조립 때 1회 — EngineErrorCapture.error_count를 Callable로 넘긴다.
func set_engine_error_counter(counter: Callable) -> void:
	_engine_error_counter = counter


func _emit(level: Level, category: StringName, message: String, data: Dictionary) -> void:
	if level < _min_level:
		return
	for sink: LogSinkPort in _sinks:
		if sink != null:
			sink.write(level, category, message, data)
