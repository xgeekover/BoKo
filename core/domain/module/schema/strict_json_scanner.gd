class_name StrictJsonScanner
extends RefCounted
## 문법이 맞는 JSON 바이트에서 Godot `JSON`이 놓치는 것만 찾는다(MODULE_SYSTEM §3.5.3, DATA_MODEL R-2·R-6, BRIEF §8 B2 —
## Godot는 중복 키를 뒤 값으로 조용히 덮고 끝 쉼표·앞자리 0 숫자·날 제어 문자를 받아 준다). 파일·엔진 API 없음(domain).
## 전제: Godot JSON.parse가 이미 성공한 바이트. 바이트를 한 번 훑는다 — 시간은 바이트 수(+ 문제 수)에 비례한다(I-8):
##   · 문자열은 PackedByteArray.find로 건너뛰고, 문자열 안 날 제어 문자는 "다음 제어 문자 위치" 커서로 본다(파일 앞에서 다시 훑지 않음)
##   · 줄 번호는 첫 문제가 생길 때 줄바꿈 위치 목록을 한 번 만들고 이분 탐색(문제마다 앞부분을 다시 세지 않음 — 검토 A-10)
##   · 키 이스케이프 풀기는 이스케이프 사이 구간을 잘라 이어 붙인다(글자마다 문자열 덧붙이기 없음), 서로게이트 쌍은 Godot처럼 합친다
## 코드: JSON_DUPLICATE_KEY · JSON_TRAILING_COMMA · JSON_NONSTANDARD_NUMBER · JSON_DEPTH_EXCEEDED, 그리고 날 제어 문자 =
## JSON_PARSE_ERROR(표준 JSON 파서라면 파싱 실패 — RFC 8259 §7 문자열·§2 공백. 코드 이름은 §3.4.2 표 그대로, PHASE1_NOTES_FX2 N-FX2-02).

const MAX_DEPTH: int = 64

const _QUOTE: int = 34
const _BACKSLASH: int = 92
const _LBRACE: int = 123
const _RBRACE: int = 125
const _LBRACKET: int = 91
const _RBRACKET: int = 93
const _COMMA: int = 44
const _COLON: int = 58
const _NEWLINE: int = 10
const _TAB: int = 9
const _CR: int = 13
const _SPACE: int = 32
const _HIGH_SURROGATE_FIRST: int = 0xD800
const _LOW_SURROGATE_FIRST: int = 0xDC00
const _SURROGATE_LAST: int = 0xDFFF


static func scan(bytes: PackedByteArray, max_depth: int = MAX_DEPTH) -> Array[LexIssue]:
	var out: Array[LexIssue] = []
	var lines := _Lines.new(bytes)
	var ctrl := _ControlCursor.new(bytes)
	var stack: Array[Dictionary] = []
	var depth_reported: bool = false
	var in_order: bool = true          # 문제가 위치 순서로 쌓였나(끝 쉼표만 뒤늦게 쌓일 수 있다)
	var last_offset: int = -1
	var n: int = bytes.size()
	var i: int = 0
	while i < n:
		var c: int = bytes[i]
		if c == _QUOTE:
			var end: int = _string_end(bytes, i)
			if end < 0:
				break   # 닫히지 않은 문자열 — 전제(파싱 성공) 밖. 더 보지 않는다
			var is_key: bool = false
			var key: String = ""
			if not stack.is_empty():
				var top: Dictionary = stack[stack.size() - 1]
				top["comma"] = -1
				if top["obj"] and top["expect_key"]:
					is_key = true
					key = _decode_key(bytes, i + 1, end)
					var keys: Dictionary = top["keys"]
					if keys.has(key):
						var first_off: int = keys[key]
						var dup := LexIssue.make(&"JSON_DUPLICATE_KEY", i, lines.line_of(i), key,
								_path_of(stack, stack.size()) + "." + key, lines.line_of(first_off))
						out.append(dup)
					else:
						keys[key] = i
					top["key"] = key
					top["expect_key"] = false
			var raw_ctrl: int = ctrl.first_inside(i, end)
			if raw_ctrl >= 0:
				var where: String = _path_of(stack, stack.size()) + "." + key if is_key else _path_of(stack, stack.size() + 1)
				out.append(LexIssue.make(&"JSON_PARSE_ERROR", raw_ctrl, lines.line_of(raw_ctrl), _code_point_name(bytes[raw_ctrl]),
						where))
			if not out.is_empty():
				in_order = in_order and out[out.size() - 1].offset >= last_offset
				last_offset = out[out.size() - 1].offset
			i = end + 1
			continue
		if c == _LBRACE or c == _LBRACKET:
			if not stack.is_empty():
				stack[stack.size() - 1]["comma"] = -1
			stack.append({"obj": c == _LBRACE, "keys": {}, "expect_key": c == _LBRACE, "comma": -1, "key": "", "index": 0})
			if stack.size() > max_depth and not depth_reported:
				depth_reported = true
				out.append(LexIssue.make(&"JSON_DEPTH_EXCEEDED", i, lines.line_of(i), str(stack.size()),
						_path_of(stack, stack.size())))
				in_order = in_order and i >= last_offset
				last_offset = i
			i += 1
			continue
		if c == _RBRACE or c == _RBRACKET:
			if not stack.is_empty():
				var closing: Dictionary = stack[stack.size() - 1]
				var comma_at: int = closing["comma"]
				if comma_at >= 0:
					out.append(LexIssue.make(&"JSON_TRAILING_COMMA", comma_at, lines.line_of(comma_at),
							"}" if c == _RBRACE else "]", _path_of(stack, stack.size())))
					in_order = in_order and comma_at >= last_offset
					last_offset = maxi(last_offset, comma_at)
				stack.pop_back()
			i += 1
			continue
		if c == _COMMA:
			if not stack.is_empty():
				var f: Dictionary = stack[stack.size() - 1]
				f["comma"] = i
				if f["obj"]:
					f["expect_key"] = true
				else:
					f["index"] = int(f["index"]) + 1
			i += 1
			continue
		if c == _COLON or c == _SPACE or c == _NEWLINE or c == _TAB or c == _CR:
			i += 1
			continue
		if c < _SPACE:
			# 문자열 밖의 공백 아닌 제어 문자 — Godot는 32 이하를 모두 공백으로 건너뛰지만 JSON 공백은 넷뿐(RFC 8259 §2)
			out.append(LexIssue.make(&"JSON_PARSE_ERROR", i, lines.line_of(i), _code_point_name(c), _path_of(stack, stack.size())))
			in_order = in_order and i >= last_offset
			last_offset = i
			i += 1
			continue
		# 숫자·리터럴 토큰
		var start: int = i
		while i < n and _is_token_char(bytes[i]):
			i += 1
		if i == start:
			i += 1   # 알 수 없는 글자 — 전제 밖. 건너뛴다
			continue
		if not stack.is_empty():
			stack[stack.size() - 1]["comma"] = -1
		var token: String = bytes.slice(start, i).get_string_from_utf8()
		if not _is_standard_scalar(token):
			out.append(LexIssue.make(&"JSON_NONSTANDARD_NUMBER", start, lines.line_of(start), token,
					_path_of(stack, stack.size() + 1)))
			in_order = in_order and start >= last_offset
			last_offset = start
	if not in_order:
		out.sort_custom(func(a: LexIssue, b: LexIssue) -> bool: return a.offset < b.offset)
	return out


## 여는 따옴표 위치 → 닫는 따옴표 위치(없으면 -1). 앞 백슬래시 개수가 홀수면 이스케이프된 따옴표다.
static func _string_end(bytes: PackedByteArray, open_at: int) -> int:
	var j: int = open_at + 1
	var k: int = bytes.find(_QUOTE, j)
	while k >= 0:
		var backslashes: int = 0
		var m: int = k - 1
		while m > open_at and bytes[m] == _BACKSLASH:
			backslashes += 1
			m -= 1
		if backslashes % 2 == 0:
			return k
		j = k + 1
		k = bytes.find(_QUOTE, j)
	return -1


## 키 비교는 이스케이프를 푼 값으로("a"와 "a"도 같은 키 — MODULE_SYSTEM §3.5.3 Phase 1 추가 사항).
## 😀 같은 서로게이트 쌍은 Godot JSON처럼 글자 하나(U+1F600)로 합친다 — Godot가 두 키를 같게 보고 덮기 때문(검토 A-09).
## 짝 없는 반쪽 서로게이트는 Godot가 파싱에서 거부하므로 전제 밖이지만, 글자로 만들지 않고 이스케이프 글자 그대로 둔다(엔진 오류 줄 없음).
## 백슬래시는 UTF-8 여러 바이트 글자의 일부가 될 수 없으므로 그 위치에서 잘라도 글자가 깨지지 않는다.
static func _decode_key(bytes: PackedByteArray, from: int, to: int) -> String:
	var raw: PackedByteArray = bytes.slice(from, to)
	var b: int = raw.find(_BACKSLASH)
	if b < 0:
		return raw.get_string_from_utf8()
	var parts := PackedStringArray()
	var n: int = raw.size()
	var run_start: int = 0
	while b >= 0 and b + 1 < n:
		if b > run_start:
			parts.append(raw.slice(run_start, b).get_string_from_utf8())
		var e: int = raw[b + 1]
		var next: int = b + 2
		match e:
			110:   # n
				parts.append("\n")
			116:   # t
				parts.append("\t")
			114:   # r
				parts.append("\r")
			98:    # b
				parts.append(String.chr(8))
			102:   # f
				parts.append(String.chr(12))
			117:   # u
				var cp: int = _hex4(raw, b + 2)
				if cp < 0:
					parts.append("\\u")
				elif cp >= _HIGH_SURROGATE_FIRST and cp < _LOW_SURROGATE_FIRST:
					var lo: int = _hex4(raw, b + 8) if b + 7 < n and raw[b + 6] == _BACKSLASH and raw[b + 7] == 117 else -1
					if lo >= _LOW_SURROGATE_FIRST and lo <= _SURROGATE_LAST:
						parts.append(String.chr(0x10000 + ((cp - _HIGH_SURROGATE_FIRST) << 10) + (lo - _LOW_SURROGATE_FIRST)))
						next = b + 12
					else:
						parts.append(raw.slice(b, b + 6).get_string_from_ascii())   # 짝 없는 앞 서로게이트 — 글자로 만들지 않는다
						next = b + 6
				elif (cp >= _LOW_SURROGATE_FIRST and cp <= _SURROGATE_LAST) or cp == 0:
					parts.append(raw.slice(b, b + 6).get_string_from_ascii())       # 짝 없는 뒤 서로게이트·NUL — 그대로
					next = b + 6
				else:
					parts.append(String.chr(cp))
					next = b + 6
			_:
				parts.append(String.chr(e))   # \" \\ \/ 그 밖(ASCII)
		run_start = next
		b = raw.find(_BACKSLASH, next) if next < n else -1
	if run_start < n:
		parts.append(raw.slice(run_start, n).get_string_from_utf8())
	return "".join(parts)


## raw[at..at+3]의 16진수 4자리 → 값(아니면 -1)
static func _hex4(raw: PackedByteArray, at: int) -> int:
	if at + 4 > raw.size():
		return -1
	var v: int = 0
	for j: int in range(at, at + 4):
		var c: int = raw[j]
		var d: int = -1
		if c >= 48 and c <= 57:
			d = c - 48
		elif c >= 97 and c <= 102:
			d = c - 87
		elif c >= 65 and c <= 70:
			d = c - 55
		if d < 0:
			return -1
		v = v * 16 + d
	return v


static func _code_point_name(c: int) -> String:
	return "U+%04X" % c


static func _is_token_char(c: int) -> bool:
	return (c >= 48 and c <= 57) or (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or c == 45 or c == 43 or c == 46


## 표준 JSON 숫자(-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?) 또는 true·false·null인가.
static func _is_standard_scalar(t: String) -> bool:
	if t == "true" or t == "false" or t == "null":
		return true
	var i: int = 0
	var n: int = t.length()
	if i < n and t.unicode_at(i) == 45:
		i += 1
	if i >= n:
		return false
	var c: int = t.unicode_at(i)
	if c == 48:
		i += 1
	elif c >= 49 and c <= 57:
		while i < n and _is_digit(t.unicode_at(i)):
			i += 1
	else:
		return false
	if i < n and t.unicode_at(i) == 46:
		i += 1
		var frac_start: int = i
		while i < n and _is_digit(t.unicode_at(i)):
			i += 1
		if i == frac_start:
			return false
	if i < n and (t.unicode_at(i) == 101 or t.unicode_at(i) == 69):
		i += 1
		if i < n and (t.unicode_at(i) == 43 or t.unicode_at(i) == 45):
			i += 1
		var exp_start: int = i
		while i < n and _is_digit(t.unicode_at(i)):
			i += 1
		if i == exp_start:
			return false
	return i == n


static func _is_digit(c: int) -> bool:
	return c >= 48 and c <= 57


## stack[0..upto-1] 프레임의 현재 위치로 만든 JSONPath(`$.a.b[2]`). upto = 그 프레임 자신까지 포함할 개수.
static func _path_of(stack: Array[Dictionary], upto: int) -> String:
	var p: String = "$"
	for j: int in range(maxi(upto - 1, 0)):
		var f: Dictionary = stack[j]
		if f["obj"]:
			p += "." + String(f["key"])
		else:
			p += "[%d]" % int(f["index"])
	return p


# ------------------------------------------------------------------------------------------------
## 1부터 센 줄 번호 = 그 위치 앞의 \n 수 + 1. 줄바꿈 위치 목록은 처음 물을 때 한 번 만든다(깨끗한 파일에는 비용 0).
class _Lines:
	extends RefCounted
	var _bytes: PackedByteArray
	var _newlines: PackedInt32Array = PackedInt32Array()
	var _built: bool = false

	func _init(p_bytes: PackedByteArray) -> void:
		_bytes = p_bytes

	func line_of(offset: int) -> int:
		if offset <= 0:
			return 1
		if not _built:
			_built = true
			var k: int = _bytes.find(_NEWLINE)
			while k >= 0:
				_newlines.append(k)
				k = _bytes.find(_NEWLINE, k + 1)
		return _newlines.bsearch(offset, true) + 1


## 문자열 (open, close) 사이의 첫 날 제어 문자(U+0000–U+001F) 위치. 파일에 있는 제어 문자 값마다 "다음 위치"를 기억해 두고,
## 문자열 시작이 그 위치를 지나쳤을 때만 그 시작에서 다시 찾는다 — 찾는 구간이 겹치지 않아 전체가 선형이다.
class _ControlCursor:
	extends RefCounted
	var _bytes: PackedByteArray
	var _values: PackedInt32Array = PackedInt32Array()   # 파일에 한 번이라도 나오는 제어 문자 값
	var _next: PackedInt32Array = PackedInt32Array()     # 값마다 다음 위치(-1 = 더 없음)

	func _init(p_bytes: PackedByteArray) -> void:
		_bytes = p_bytes
		for c: int in range(_SPACE):
			var at: int = _bytes.find(c)
			if at >= 0:
				_values.append(c)
				_next.append(at)

	func first_inside(open_at: int, close_at: int) -> int:
		var best: int = -1
		for k: int in range(_values.size()):
			var at: int = _next[k]
			if at < 0:
				continue
			if at <= open_at:
				at = _bytes.find(_values[k], open_at + 1)
				_next[k] = at
				if at < 0:
					continue
			if at < close_at and (best < 0 or at < best):
				best = at
		return best
