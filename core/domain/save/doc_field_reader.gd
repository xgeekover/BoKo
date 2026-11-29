class_name DocFieldReader
extends RefCounted
## 저장·설정 문서(Dictionary — JSON 파싱 결과)의 필드를 타입·범위 검사하며 읽는 도우미(domain, DATA_MODEL §1.3·§12).
## JSON 숫자는 float로 온다(BRIEF §8, DATA_MODEL F-1) → int 필드는 Ids.is_json_int로 확인 후 int로 바꾼다. 소수면 오류.
## 문제는 issues에 {"field": 경로, "code": 코드, "detail": 설명}으로 모은다(SaveData = 오류, SettingsData = 기본값 대체 경고).
## 코드: missing_field · bad_type · out_of_range · too_long · duplicate · bad_value · not_owned · too_many

var issues: Array[Dictionary] = []


func add(field: String, code: String, detail: String = "") -> void:
	issues.append({"field": field, "code": code, "detail": detail})


func ok() -> bool:
	return issues.is_empty()


func first_field() -> String:
	return "" if issues.is_empty() else String(issues[0]["field"])


static func join(path: String, key: String) -> String:
	return key if path == "" else path + "." + key


## JSON 숫자 정규화: 정수 값인 float(|v| ≤ 2147483647)을 int로 — 깊게. 그 밖 값은 그대로(문자열·bool·null·소수).
## 모르는 키·초안 프로그램을 다시 쓸 때 `2`가 `2.0`이 되지 않게 한다(JSON에는 정수·실수 구분이 없다 — 같은 수).
static func normalize_ints(v: Variant) -> Variant:
	var t: int = typeof(v)
	if t == TYPE_FLOAT:
		if Ids.is_json_int(v):
			return Ids.to_json_int(v)
		return v
	if t == TYPE_DICTIONARY:
		var out: Dictionary = {}
		var src: Dictionary = v
		for k: Variant in src.keys():
			out[k] = normalize_ints(src[k])
		return out
	if t == TYPE_ARRAY:
		var arr: Array = []
		for item: Variant in (v as Array):
			arr.append(normalize_ints(item))
		return arr
	return v


## 키가 없으면 required일 때 missing_field. 있으면 true.
func _present(d: Dictionary, key: String, path: String, required: bool) -> bool:
	if d.has(key):
		return true
	if required:
		add(join(path, key), "missing_field")
	return false


func int_field(d: Dictionary, key: String, path: String, required: bool, default_value: int,
		min_value: int, max_value: int) -> int:
	if not _present(d, key, path, required):
		return default_value
	var v: Variant = d[key]
	if not Ids.is_json_int(v):
		add(join(path, key), "bad_type", "int expected")
		return default_value
	var i: int = Ids.to_json_int(v)
	if i < min_value or i > max_value:
		add(join(path, key), "out_of_range", "%d not in [%d, %d]" % [i, min_value, max_value])
		return default_value
	return i


## int 또는 null. 없으면 null(선택 필드).
func nullable_int(d: Dictionary, key: String, path: String, min_value: int, max_value: int) -> Variant:
	if not d.has(key) or d[key] == null:
		return null
	var v: Variant = d[key]
	if not Ids.is_json_int(v):
		add(join(path, key), "bad_type", "int or null expected")
		return null
	var i: int = Ids.to_json_int(v)
	if i < min_value or i > max_value:
		add(join(path, key), "out_of_range", "%d not in [%d, %d]" % [i, min_value, max_value])
		return null
	return i


func number_field(d: Dictionary, key: String, path: String, required: bool, default_value: float,
		min_value: float, max_value: float) -> float:
	if not _present(d, key, path, required):
		return default_value
	var v: Variant = d[key]
	var t: int = typeof(v)
	if t != TYPE_FLOAT and t != TYPE_INT:
		add(join(path, key), "bad_type", "number expected")
		return default_value
	var f: float = float(v)
	if f < min_value or f > max_value:
		add(join(path, key), "out_of_range", "%s not in [%s, %s]" % [str(f), str(min_value), str(max_value)])
		return default_value
	return f


func bool_field(d: Dictionary, key: String, path: String, required: bool, default_value: bool) -> bool:
	if not _present(d, key, path, required):
		return default_value
	var v: Variant = d[key]
	if typeof(v) != TYPE_BOOL:
		add(join(path, key), "bad_type", "bool expected")
		return default_value
	return v


func string_field(d: Dictionary, key: String, path: String, required: bool, default_value: String,
		max_length: int = -1) -> String:
	if not _present(d, key, path, required):
		return default_value
	var v: Variant = d[key]
	if typeof(v) != TYPE_STRING:
		add(join(path, key), "bad_type", "string expected")
		return default_value
	var s: String = v
	if max_length >= 0 and s.length() > max_length:
		add(join(path, key), "too_long", "%d > %d chars" % [s.length(), max_length])
		return default_value
	return s


## string 또는 null. 없으면 null.
func nullable_string(d: Dictionary, key: String, path: String) -> Variant:
	if not d.has(key) or d[key] == null:
		return null
	var v: Variant = d[key]
	if typeof(v) != TYPE_STRING:
		add(join(path, key), "bad_type", "string or null expected")
		return null
	return v


func enum_field(d: Dictionary, key: String, path: String, required: bool, default_value: String,
		allowed: Array) -> String:
	var s: String = string_field(d, key, path, required, default_value)
	if d.has(key) and typeof(d[key]) == TYPE_STRING and not allowed.has(s):
		add(join(path, key), "bad_value", "'%s' not allowed" % s)
		return default_value
	return s


func dict_field(d: Dictionary, key: String, path: String, required: bool) -> Dictionary:
	if not _present(d, key, path, required):
		return {}
	var v: Variant = d[key]
	if typeof(v) != TYPE_DICTIONARY:
		add(join(path, key), "bad_type", "object expected")
		return {}
	var out: Dictionary = v
	return out


## 문자열 목록. unique면 중복 = duplicate, max_count ≥ 0이면 개수 상한. 없으면 [](required면 missing_field).
func string_list(d: Dictionary, key: String, path: String, required: bool, unique: bool,
		max_count: int = -1) -> Array:
	if not _present(d, key, path, required):
		return []
	return string_list_value(d[key], join(path, key), unique, max_count)


func string_list_value(v: Variant, field: String, unique: bool, max_count: int = -1) -> Array:
	var out: Array = []
	if typeof(v) != TYPE_ARRAY:
		add(field, "bad_type", "array expected")
		return out
	var arr: Array = v
	if max_count >= 0 and arr.size() > max_count:
		add(field, "too_many", "%d > %d" % [arr.size(), max_count])
	for item: Variant in arr:
		if typeof(item) != TYPE_STRING:
			add(field, "bad_type", "string items expected")
			return []
		if unique and out.has(item):
			add(field, "duplicate", String(item))
			continue
		out.append(item)
	return out
