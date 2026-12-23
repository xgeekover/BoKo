class_name Ids
extends RefCounted
## ID 형식 검사 (DATA_MODEL §2.1 정규식 표) + JSON 정수 규칙(§1.3).
## domain 계층이라 RegEx(엔진 클래스)를 쓰지 않고 글자 단위로 검사한다(ARCHITECTURE §2.3 허용 목록).
## 로컬라이즈 키 규칙(§3.1)은 domain/localization 몫이다(이 파일에 두지 않는다).

const RESERVED_MODULE_IDS: Array[String] = ["core", "boko", "test", "tests", "user", "builtin", "system", "dev", "studio"]
const REQUIRED_LOCALES: Array[String] = ["ko", "en"]
const NS_ID_MAX_LENGTH: int = 72
const CORE_NAMESPACE: String = "core"
const ACTOR_ENTITY_ID: String = "boko"   # 스테이지 엔티티 id 예약(액터)
const JSON_INT_MAX: int = 2147483647     # §1.3: -2147483647 ≤ v ≤ 2147483647


# --- 글자 분류 (ASCII만) ---
static func _is_lower(c: int) -> bool:
	return c >= 97 and c <= 122


static func _is_upper(c: int) -> bool:
	return c >= 65 and c <= 90


static func _is_digit(c: int) -> bool:
	return c >= 48 and c <= 57


static func _is_lower_digit_us(c: int) -> bool:
	return _is_lower(c) or _is_digit(c) or c == 95


## 첫 글자 규칙 + 나머지 [a-z0-9_]{min_rest,max_rest}
static func _match_head_rest(s: String, head_lower_only: bool, min_rest: int, max_rest: int) -> bool:
	var n: int = s.length()
	if n < 1 + min_rest or n > 1 + max_rest:
		return false
	var c0: int = s.unicode_at(0)
	if head_lower_only:
		if not _is_lower(c0):
			return false
	elif not (_is_lower(c0) or _is_digit(c0)):
		return false
	for i: int in range(1, n):
		if not _is_lower_digit_us(s.unicode_at(i)):
			return false
	return true


## 접두 글자 하나 + [1-9][0-9]{0,max_tail}
static func _match_prefixed_number(s: String, prefix: int, max_tail: int) -> bool:
	var n: int = s.length()
	if n < 2 or n > 2 + max_tail:
		return false
	if s.unicode_at(0) != prefix:
		return false
	var c1: int = s.unicode_at(1)
	if c1 < 49 or c1 > 57:
		return false
	for i: int in range(2, n):
		if not _is_digit(s.unicode_at(i)):
			return false
	return true


# --- module_id: ^[a-z][a-z0-9_]{2,31}$, 예약어 금지 ---
static func is_module_id_syntax(s: String) -> bool:
	return _match_head_rest(s, true, 2, 31)


static func is_reserved_module_id(s: String) -> bool:
	return RESERVED_MODULE_IDS.has(s)


static func is_module_id(s: String) -> bool:
	return is_module_id_syntax(s) and not is_reserved_module_id(s)


# --- local_id: ^[a-z0-9][a-z0-9_]{0,39}$ ---
static func is_local_id(s: String) -> bool:
	return _match_head_rest(s, false, 0, 39)


# --- NsId: <module_id>.<local_id>, 점 정확히 1개, 길이 ≤ 72 ---
## 네임스페이스 부분은 module_id 문법만 본다(예약어 검사는 하지 않음 — `core.<local_id>` Core 콘텐츠 ID도 이 꼴).
static func is_ns_id(s: String) -> bool:
	if s.length() > NS_ID_MAX_LENGTH:
		return false
	var parts: PackedStringArray = s.split(".", true)
	if parts.size() != 2:
		return false
	return (is_module_id_syntax(parts[0]) or parts[0] == CORE_NAMESPACE) and is_local_id(parts[1])


## [namespace, local_id] — NsId가 아니면 빈 배열.
static func split_ns_id(s: String) -> PackedStringArray:
	if not is_ns_id(s):
		return PackedStringArray()
	return s.split(".", true)


static func namespace_of(s: String) -> String:
	var parts: PackedStringArray = split_ns_id(s)
	return parts[0] if parts.size() == 2 else ""


## Core 콘텐츠 ID: core.<local_id>
static func is_core_content_id(s: String) -> bool:
	return is_ns_id(s) and s.begins_with(CORE_NAMESPACE + ".")


# --- CoreId: ^[a-z][a-z0-9_]{0,31}$ ---
static func is_core_id(s: String) -> bool:
	return _match_head_rest(s, true, 0, 31)


# --- 스테이지 안 엔티티 id: ^[a-z0-9][a-z0-9_]{0,31}$ (boko는 액터 예약) ---
static func is_entity_id(s: String) -> bool:
	return _match_head_rest(s, false, 0, 31)


# --- AST node_id ^n[1-9][0-9]{0,5}$ / function_id ^f[1-9][0-9]{0,2}$ / variable_id ^v[1-9][0-9]{0,2}$ ---
static func is_node_id(s: String) -> bool:
	return _match_prefixed_number(s, 110, 5)


static func is_function_id(s: String) -> bool:
	return _match_prefixed_number(s, 102, 2)


static func is_variable_id(s: String) -> bool:
	return _match_prefixed_number(s, 118, 2)


# --- locale: ^[a-z]{2}(_[A-Z]{2})?$ ---
static func is_locale(s: String) -> bool:
	var n: int = s.length()
	if n != 2 and n != 5:
		return false
	if not (_is_lower(s.unicode_at(0)) and _is_lower(s.unicode_at(1))):
		return false
	if n == 5:
		return s.unicode_at(2) == 95 and _is_upper(s.unicode_at(3)) and _is_upper(s.unicode_at(4))
	return true


# --- JSON 정수 규칙 (DATA_MODEL §1.3 `int`): Godot JSON은 숫자를 float로 읽는다(BRIEF §8) ---
## 정수 값인가: int 그대로, 또는 float인데 v == floor(v)이고 |v| ≤ 2147483647. bool은 정수가 아니다.
static func is_json_int(v: Variant) -> bool:
	var t: int = typeof(v)
	if t == TYPE_INT:
		var i: int = v
		return i >= -JSON_INT_MAX and i <= JSON_INT_MAX
	if t == TYPE_FLOAT:
		var f: float = v
		if f != floor(f):
			return false
		return f >= -float(JSON_INT_MAX) and f <= float(JSON_INT_MAX)
	return false


## is_json_int(v)일 때 int로. 아니면 fallback.
static func to_json_int(v: Variant, fallback: int = 0) -> int:
	if not is_json_int(v):
		return fallback
	if typeof(v) == TYPE_INT:
		return v
	var f: float = v
	return int(f)
