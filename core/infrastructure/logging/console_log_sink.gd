class_name ConsoleLogSink
extends LogSinkPort
## 콘솔 로그 싱크(ARCHITECTURE §8, ADR-0028): DEBUG·INFO → print, WARN → push_warning, ERROR → push_error.
## push_* 호출은 EngineErrorCapture.suppress_own(true/false)로 감싼다 — BoKo 자신의 기록이 "Logger 오류 수"에 들어가거나
## 파일 로그로 두 번 옮겨지지 않게(§5.10).
## **test 프로필에서는 쓰지 않는다**(§4.2·§8 v0.5, TEST_PLAN DT-12): GdUnit4 `report/godot/push_error=true`가 push_error를
## 테스트 실패로 센다 → test 프로필의 ERROR 경로는 MemoryLogSink(tests/support)뿐이다.

var _capture: EngineErrorCapture = null


func _init(capture: EngineErrorCapture = null) -> void:
	_capture = capture


func write(level: int, category: StringName, message: String, data: Dictionary) -> void:
	var line: String = format_line(level, category, message, data)
	if level >= BokoLog.Level.ERROR:
		_suppress(true)
		push_error(line)
		_suppress(false)
	elif level == BokoLog.Level.WARN:
		_suppress(true)
		push_warning(line)
		_suppress(false)
	else:
		print(line)


static func format_line(level: int, category: StringName, message: String, data: Dictionary) -> String:
	var line: String = "[BoKo %s] %s: %s" % [BokoLog.level_name(level), String(category), message]
	if not data.is_empty():
		line += " " + JSON.stringify(data, "", true)
	return line


func _suppress(active: bool) -> void:
	if _capture != null:
		_capture.suppress_own(active)
