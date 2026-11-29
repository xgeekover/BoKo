class_name StrictJsonScanner
extends RefCounted
## 문법이 맞는 JSON 바이트에서 Godot `JSON`이 놓치는 것만 찾는다(MODULE_SYSTEM §3.5.3, DATA_MODEL R-2·R-6, BRIEF §8 B2 —
## Godot는 중복 키를 뒤 값으로 조용히 덮고 끝 쉼표·앞자리 0 숫자를 받아 준다). 파일·엔진 API 없음(domain).
## 전제: Godot JSON.parse가 이미 성공한 바이트. 바이트를 한 번 훑고, 줄 번호·경로는 문제가 있을 때만 계산한다.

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


static func scan(bytes: PackedByteArray, max_depth: int = MAX_DEPTH) -> Array[LexIssue]:
	var out: Array[LexIssue] = []
	var stack: Array[Dictionary] = []
	var depth_reported: bool = false
	var n: int = bytes.size()
	var i: int = 0
	while i < n:
		var c: int = bytes[i]
		if c == _QUOTE:
			var end: int = _string_end(bytes, i)
			if end < 0:
				break   # 닫히지 않은 문자열 — 전제(파싱 성공) 밖. 더 보지 않는다
			if not stack.is_empty():
				var top: Dictionary = stack[stack.size() - 1]
				top["comma"] = -1
				if top["obj"] and top["expect_key"]:
					var key: String = _decode_key(bytes, i + 1, end)
					var keys: Dictionary = top["keys"]
					if keys.has(key):
						var first_off: int = keys[key]
						out.append(LexIssue.make(&"JSON_DUPLICATE_KEY", i, _line_of(bytes, i), key,
								_path_of(stack, stack.size()) + "." + key, _line_of(bytes, first_off)))
					else:
						keys[key] = i
					top["key"] = key
					top["expect_key"] = false
			i = end + 1
			continue
		if c == _LBRACE or c == _LBRACKET:
			if not stack.is_empty():
				stack[stack.size() - 1]["comma"] = -1
			stack.append({"obj": c == _LBRACE, "keys": {}, "expect_key": c == _LBRACE, "comma": -1, "key": "", "index": 0})
			if stack.size() > max_depth and not depth_reported:
				depth_reported = true
				out.append(LexIssue.make(&"JSON_DEPTH_EXCEEDED", i, _line_of(bytes, i), str(stack.size()),
						_path_of(stack, stack.size())))
			i += 1
			continue
		if c == _RBRACE or c == _RBRACKET:
			if not stack.is_empty():
				var closing: Dictionary = stack[stack.size() - 1]
				var comma_at: int = closing["comma"]
				if comma_at >= 0:
					out.append(LexIssue.make(&"JSON_TRAILING_COMMA", comma_at, _line_of(bytes, comma_at),
							"}" if c == _RBRACE else "]", _path_of(stack, stack.size())))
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
		if c == _COLON or _is_space(c):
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
			out.append(LexIssue.make(&"JSON_NONSTANDARD_NUMBER", start, _line_of(bytes, start), token,
					_path_of(stack, stack.size() + 1)))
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
static func _decode_key(bytes: PackedByteArray, from: int, to: int) -> String:
	var raw: PackedByteArray = bytes.slice(from, to)
	var text: String = raw.get_string_from_utf8()
	if raw.find(_BACKSLASH) < 0:
		return text
	var out: String = ""
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var ch: String = text[i]
		if ch != "\\" or i + 1 >= n:
			out += ch
			i += 1
			continue
		var e: String = text[i + 1]
		i += 2
		match e:
			"n":
				out += "\n"
			"t":
				out += "\t"
			"r":
				out += "\r"
			"b":
				out += String.chr(8)
			"f":
				out += String.chr(12)
			"u":
				if i + 4 <= n:
					var cp: int = _hex4(text.substr(i, 4))
					if cp >= 0:
						out += String.chr(cp)
						i += 4
						continue
				out += "\\u"
			_:
				out += e   # \" \\ \/ 그 밖
	return out


static func _hex4(s: String) -> int:
	var v: int = 0
	for j: int in range(s.length()):
		var c: int = s.unicode_at(j)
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


static func _is_space(c: int) -> bool:
	return c == 32 or c == 9 or c == _NEWLINE or c == 13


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


## 1부터 센 줄 번호 = 그 위치 앞의 \n 수 + 1
static func _line_of(bytes: PackedByteArray, offset: int) -> int:
	if offset <= 0:
		return 1
	return bytes.slice(0, offset).count(_NEWLINE) + 1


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
