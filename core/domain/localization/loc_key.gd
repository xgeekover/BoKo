class_name LocKey
extends RefCounted
## 로컬라이즈 키·문장 규칙(DATA_MODEL §3.1·§3.2·§3.3) — 순수 함수만. 엔진 API·RegEx를 쓰지 않는다(domain 허용 목록).
## LocalizationManager(LC-1)·모듈 검증기·i18n 검사·테스트가 같은 규칙을 쓴다.

const CORE_NAMESPACE: String = "core"
const MAX_VALUE_LENGTH: int = 2000
## 번역 키가 아니라 자산 키인 접두(§3.2 예약 제외 행). Core 카탈로그에 있으면 부팅 검사 오류.
const ASSET_KEY_PREFIXES: Array[String] = ["core.mesh.", "core.rig.", "core.visual.", "core.mat.", "core.fx.", "core.sfx.",
		"core.music.", "core.tex."]
## 로케일 문장 안 웹 주소 패턴(§1.2 R-8) — 경고/오류 판단은 호출자.
const URL_MARKERS: Array[String] = ["http://", "https://", "www."]


static func _is_key_char(c: int) -> bool:
	return (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95


## ^[a-z0-9_]+(\.[a-z0-9_]+){2,}$ — 최소 3마디, 빈 마디 없음.
static func is_valid(key: String) -> bool:
	var n: int = key.length()
	if n == 0:
		return false
	var segments: int = 1
	var seg_len: int = 0
	for i: int in range(n):
		var c: int = key.unicode_at(i)
		if c == 46:   # "."
			if seg_len == 0:
				return false
			segments += 1
			seg_len = 0
		elif _is_key_char(c):
			seg_len += 1
		else:
			return false
	return seg_len > 0 and segments >= 3


## 첫 마디(네임스페이스). 형식이 틀려도 첫 "." 앞을 돌려준다.
static func namespace_of(key: String) -> String:
	var dot: int = key.find(".")
	return key if dot < 0 else key.substr(0, dot)


static func is_asset_key(key: String) -> bool:
	for p: String in ASSET_KEY_PREFIXES:
		if key.begins_with(p):
			return true
	return false


## 문장 안 `{name}` 자리표시자 이름 집합(정렬, 중복 없음). name = [a-z_]+ 만 자리표시자로 본다.
static func placeholders(text: String) -> PackedStringArray:
	var found: Dictionary = {}
	var i: int = text.find("{")
	while i >= 0:
		var j: int = text.find("}", i + 1)
		if j < 0:
			break
		var name: String = text.substr(i + 1, j - i - 1)
		if _is_placeholder_name(name):
			found[name] = true
		i = text.find("{", i + 1)
	var out: PackedStringArray = PackedStringArray(found.keys())
	out.sort()
	return out


static func _is_placeholder_name(name: String) -> bool:
	if name.is_empty():
		return false
	for k: int in range(name.length()):
		var c: int = name.unicode_at(k)
		if not ((c >= 97 and c <= 122) or c == 95):
			return false
	return true


## `{0}`처럼 숫자로 된 자리표시자가 있는가(§3.1 금지).
static func has_numeric_placeholder(text: String) -> bool:
	var i: int = text.find("{")
	while i >= 0:
		var j: int = text.find("}", i + 1)
		if j < 0:
			return false
		var inner: String = text.substr(i + 1, j - i - 1)
		if not inner.is_empty() and inner.is_valid_int():
			return true
		i = text.find("{", i + 1)
	return false


static func has_url(text: String) -> bool:
	var low: String = text.to_lower()
	for m: String in URL_MARKERS:
		if low.contains(m):
			return true
	return false


## 키 하나 + 값 하나의 규칙 위반 코드 목록(비면 통과). expected_namespace = "core" 또는 module_id.
## 코드: key_invalid · namespace_mismatch · asset_key · value_not_string · value_empty · value_too_long · numeric_placeholder
static func check_entry(key: String, value: Variant, expected_namespace: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not is_valid(key):
		out.append("key_invalid")
	elif namespace_of(key) != expected_namespace:
		out.append("namespace_mismatch")
	if expected_namespace == CORE_NAMESPACE and is_asset_key(key):
		out.append("asset_key")
	if typeof(value) != TYPE_STRING:
		out.append("value_not_string")
		return out
	var s: String = value
	if s.strip_edges().is_empty():
		out.append("value_empty")
	if s.length() > MAX_VALUE_LENGTH:
		out.append("value_too_long")
	if has_numeric_placeholder(s):
		out.append("numeric_placeholder")
	return out
