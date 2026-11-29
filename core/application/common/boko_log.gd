class_name BokoLog
extends RefCounted
## BoKo 로거 (ARCHITECTURE §5.10 v0.7 — 이름 `BokoLog`: Godot 4.5+ 네이티브 `Logger`와 겹치지 않게, AR3-205).
## 수준 필터 + 싱크(LogSinkPort)로 나눠 보내기만 한다. 싱크 구현(ConsoleLogSink·FileLogSink)·EngineErrorCapture는
## infrastructure/logging, 테스트 싱크 MemoryLogSink는 tests/support(test 프로필의 유일한 ERROR 경로 — §8 v0.5).
## 범주(category): &"boot" &"module" &"save" &"exec" &"scene" &"i18n" &"perf" &"hook" (ARCHITECTURE §8).
##
## 개인정보(ADR-0028 결정 5, D-011·D-023): 닉네임·OS 절대 경로·OS 사용자 이름을 넣지 않는 것이 1차로 호출자 책임이다
## (경로는 `user://`·`res://` 형태로만). 2차 방어로 싱크에 넘기기 전에 메시지·data의 문자열에서 OS 홈 경로 모양
## (`/Users/<이름>`·`/home/<이름>`·`C:\Users\<이름>`·`/Volumes/<이름>`)을 `<home>`·`<volume>`으로 바꾼다(redact()).
## 엔진 오류를 옮기는 EngineErrorCapture도 같은 함수를 쓴다. 닉네임은 이 계층이 알 수 없으므로 호출자 책임으로 남는다.
## [P1-A 최소 구현을 P1-C가 이어받음]

enum Level { DEBUG, INFO, WARN, ERROR }

const LEVEL_NAMES: Array[String] = ["DEBUG", "INFO", "WARN", "ERROR"]
## 홈 경로 표지(소문자 비교) → 바꿀 글자. 표지 뒤 한 마디(사용자 이름·디스크 이름)까지 바꾼다.
const _HOME_MARKERS: Array[String] = ["/users/", "/home/"]
const _VOLUME_MARKERS: Array[String] = ["/volumes/"]
const _WIN_MARKERS: Array[String] = [":\\users\\", ":/users/"]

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
## BoKo 자신의 error() 기록은 이 수에 들어가지 않는다(ConsoleLogSink가 suppress_own으로 감싼다 — §5.10).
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


## 지금 거르는 최소 수준(보조 — 진단·테스트용).
func get_min_level() -> Level:
	return _min_level


static func level_name(level: int) -> String:
	if level < 0 or level >= LEVEL_NAMES.size():
		return "LEVEL%d" % level
	return LEVEL_NAMES[level]


## OS 홈·디스크 경로 모양을 지운다(개인정보 2차 방어). 경로가 아닌 글자는 그대로.
static func redact(text: String) -> String:
	if text.is_empty():
		return text
	var low: String = text.to_lower()
	if not (low.contains("/users/") or low.contains("/home/") or low.contains("/volumes/") or low.contains(":\\users\\")):
		return text
	var out: String = ""
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var hit: Dictionary = _marker_at(low, i)
		if hit.is_empty():
			out += text[i]
			i += 1
			continue
		var start: int = int(hit["start"])
		# 윈도 드라이브 글자는 이미 out에 들어갔으므로 지운다
		if start < i:
			out = out.substr(0, out.length() - (i - start))
		out += String(hit["replace"])
		var j: int = int(hit["end"])
		while j < n:
			var ch: String = text[j]
			if ch == "/" or ch == "\\" or ch == "\"" or ch == "'" or ch == "\n" or ch == "\t":
				break
			j += 1
		i = j
	return out


static func _marker_at(low: String, i: int) -> Dictionary:
	for m: String in _HOME_MARKERS:
		if low.substr(i, m.length()) == m:
			return {"start": i, "end": i + m.length(), "replace": "<home>"}
	for m: String in _VOLUME_MARKERS:
		if low.substr(i, m.length()) == m:
			return {"start": i, "end": i + m.length(), "replace": "<volume>"}
	# 윈도: 드라이브 글자 하나 + ":\users\"(또는 ":/users/")
	if i >= 1:
		for m: String in _WIN_MARKERS:
			if low.substr(i, m.length()) == m:
				var d: int = low.unicode_at(i - 1)
				if d >= 97 and d <= 122:
					return {"start": i - 1, "end": i + m.length(), "replace": "<home>"}
	return {}


## data 안 문자열 값(키 포함, 사전·배열 재귀)을 redact한 복사본.
static func redact_data(data: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in data.keys():
		var key: Variant = redact(k) if typeof(k) == TYPE_STRING else k
		out[key] = _redact_value(data[k])
	return out


static func _redact_value(v: Variant) -> Variant:
	match typeof(v):
		TYPE_STRING:
			return redact(v)
		TYPE_STRING_NAME:
			return StringName(redact(String(v)))
		TYPE_DICTIONARY:
			return redact_data(v)
		TYPE_ARRAY:
			var arr: Array = []
			for item: Variant in v:
				arr.append(_redact_value(item))
			return arr
		TYPE_PACKED_STRING_ARRAY:
			var ps: PackedStringArray = PackedStringArray()
			for s: String in v:
				ps.append(redact(s))
			return ps
	return v


func _emit(level: Level, category: StringName, message: String, data: Dictionary) -> void:
	if level < _min_level:
		return
	var msg: String = redact(message)
	var clean: Dictionary = redact_data(data)
	for sink: LogSinkPort in _sinks:
		if sink != null:
			sink.write(level, category, msg, clean)
