class_name EngineErrorCapture
extends Logger
## 엔진 오류 포착기(ARCHITECTURE §5.10 v0.7, ADR-0028): Godot 네이티브 `Logger`(4.5+)를 상속한 BoKo의 유일한 클래스.
## - OS.add_logger/OS.remove_logger는 install()/uninstall() 안에서만(R-16 허용 목록 = core/infrastructure/logging/**).
##   CompositionRoot가 조립 때 `logger` 다음으로 install, uninstall은 테스트 조립 해제용.
## - _log_error의 ERROR(0)·SCRIPT(2)·SHADER(3)마다 누계 +1, WARNING(1)은 세지 않는다(TECH_SPIKE_REPORT §2) — "Logger 오류 수".
## - 엔진 경고·오류 줄은 파일 싱크(있을 때만 — held·test 프로필은 없음)로 옮긴다(§8). 옮길 때 BokoLog.redact()로 홈 경로를 지운다.
##   print 줄(_log_message)은 옮기지 않는다(BoKo 자신의 ConsoleLogSink 출력이 되돌아오지 않게).
## - BoKo 자신의 ConsoleLogSink가 부른 push_error·push_warning은 세지도 옮기지도 않는다: ConsoleLogSink가 suppress_own(true/false)로 감싼다.
##   (안 그러면 BokoLog.error → push_error → 포착 → 다시 기록, 그리고 검증기·훅의 정상 오류 기록이 CORE_VALIDATOR_FAULT·HOOK_RUNTIME_ERROR로
##   오판된다.) 한계: suppress 동안 다른 스레드가 낸 엔진 오류도 함께 빠진다(창이 push_error 한 번 길이로 좁다 — N-C08).
## - 다른 스레드에서도 불리므로 상태는 Mutex로 지킨다.

const TYPE_ERROR: int = 0
const TYPE_WARNING: int = 1
const TYPE_SCRIPT: int = 2
const TYPE_SHADER: int = 3
const CATEGORY: StringName = &"engine"

var _mutex: Mutex = Mutex.new()
var _count: int = 0
var _suppress_depth: int = 0
var _installed: bool = false
var _file_sink: LogSinkPort = null
var _forwarding: bool = false   # 옮기는 중 생긴 엔진 오류(파일 쓰기 실패 등)로 다시 들어오지 않게


func install() -> void:
	if _installed:
		return
	OS.add_logger(self)
	_installed = true


func uninstall() -> void:
	if not _installed:
		return
	OS.remove_logger(self)
	_installed = false


func is_installed() -> bool:
	return _installed


func error_count() -> int:
	_mutex.lock()
	var n: int = _count
	_mutex.unlock()
	return n


## true/false 짝으로 부른다(중첩 허용).
func suppress_own(active: bool) -> void:
	_mutex.lock()
	if active:
		_suppress_depth += 1
	else:
		_suppress_depth = maxi(0, _suppress_depth - 1)
	_mutex.unlock()


## 엔진 경고·오류 줄을 옮길 싱크(보통 FileLogSink). null = 옮기지 않음.
func set_file_sink(sink: LogSinkPort) -> void:
	_mutex.lock()
	_file_sink = sink
	_mutex.unlock()


func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool,
		error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	_mutex.lock()
	if _suppress_depth > 0:
		_mutex.unlock()
		return
	if error_type != TYPE_WARNING:
		_count += 1
	var sink: LogSinkPort = _file_sink
	if sink == null or _forwarding:
		_mutex.unlock()
		return
	_forwarding = true
	_mutex.unlock()
	var level: int = BokoLog.Level.WARN if error_type == TYPE_WARNING else BokoLog.Level.ERROR
	var text: String = rationale if not rationale.is_empty() else code
	sink.write(level, CATEGORY, BokoLog.redact(text), {
		"type": _type_name(error_type),
		"code": BokoLog.redact(code),
		"where": "%s:%d" % [BokoLog.redact(file), line],
		"function": function,
	})
	_mutex.lock()
	_forwarding = false
	_mutex.unlock()


func _log_message(_message: String, _error: bool) -> void:
	pass


static func _type_name(error_type: int) -> String:
	match error_type:
		TYPE_ERROR:
			return "error"
		TYPE_WARNING:
			return "warning"
		TYPE_SCRIPT:
			return "script"
		TYPE_SHADER:
			return "shader"
	return "type%d" % error_type
