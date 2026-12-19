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


## (P6-F2 BUG-0083 · RA-03) 글 안 표시 꼴(태그 꼴): `<` 다음 (`/`·`!`·`?` 하나) + 영문자로 시작하거나 `<!-`(주석)이고 다음 `<` 전에 `>`로 닫힘 — 예: `<b>` ·
## `</i>` · `<silence msec="9"/>` · `<!-- -->`. 「작다(<)」·「크기 > 4」 같은 홑 글자는 아니다. 읽어 주기(운영체제 음성 — Windows·Linux는 SSML)가
## 해석할 수 있어 모듈 글에 넣지 않는다(검증기 LOC_BAD_VALUE — 외부 오류 / builtin 경고)
static func has_markup(text: String) -> bool:
	var n: int = text.length()
	var i: int = text.find("<")
	while i >= 0 and i < n:
		var j: int = i + 1
		var bang: bool = j < n and text.unicode_at(j) == 33
		if j < n and [47, 33, 63].has(text.unicode_at(j)):
			j += 1
		if j < n and (_is_ascii_letter(text.unicode_at(j)) or (bang and text.unicode_at(j) == 45)):
			var close: int = text.find(">", j)
			var reopen: int = text.find("<", j)
			if close >= 0 and (reopen < 0 or close < reopen):
				return true
		i = text.find("<", i + 1)
	return false


## (P6-F2 BUG-0083) 제어 문자(U+0000–U+001F — 줄바꿈 포함 · U+007F · U+0080–U+009F) 또는 양방향 제어(U+202A–U+202E · U+2066–U+2069)가 있는가.
## 화면 글은 자동 줄바꿈이라 줄바꿈 글자를 쓰지 않는다(출시 글 0개).
## (P7-O3 — 조사 PB C-5) 빠른 길 · 같은 판정: 글자마다 GDScript로 돌던 것을 엔진 안 연산 몇 번으로 — 글의 코드 포인트(`to_utf32_buffer` = 글자 그대로,
##   unicode_at과 같은 값)를 정렬해 가장 작은 값 · 가장 큰 값 · 범위 시작의 이분 탐색(bsearch = 그 값 이상인 첫 자리)으로 네 범위에 드는 글자가 있는지 본다.
##   RegEx · 엔진 클래스를 쓰지 않는다(domain — String · PackedByteArray · PackedInt32Array 메서드뿐). 판정이 예전 글자 반복과 같음 = 시험
##   `tests/unit/domain/localization/test_loc_key_control_fast.gd`(경계 견본 · 코드 포인트 전수 0x1~0x2FFF · 출시 글 전부 · 무작위).
static func has_control_char(text: String) -> bool:
	var cps: PackedInt32Array = text.to_utf32_buffer().to_int32_array()
	var n: int = cps.size()
	if n == 0:
		return false
	cps.sort()
	if cps[0] < 32:                       # U+0000–U+001F
		return true
	var hi: int = cps[n - 1]
	if hi < 127:
		return false
	if cps[cps.bsearch(127)] <= 159:      # U+007F–U+009F (hi ≥ 127이라 자리가 있다)
		return true
	if hi < 0x202A:
		return false
	var c: int = cps[cps.bsearch(0x202A)]
	if c <= 0x202E:                       # U+202A–U+202E
		return true
	if c < 0x2066:
		var i: int = cps.bsearch(0x2066)
		if i >= n:
			return false
		c = cps[i]
	return c <= 0x2069                    # U+2066–U+2069


static func _is_ascii_letter(c: int) -> bool:
	return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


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
