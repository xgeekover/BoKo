class_name MsgCodec
extends RefCounted
## 런타임 메시지(DATA_MODEL §10) to_dict/from_dict 공용 변환 — P3 척추(단계 1).
## 비교 규칙(§10 머리): 정수 = int, Cell = [x, z] int 배열, 열거 = 소문자 String, null인 선택 필드는 넣지 않는다.
## 정규 직렬화(canonical) = 키 정렬·정수 그대로의 결정적 문자열 — domain은 JSON 클래스를 쓸 수 없어(계층 규칙 allowed_globals) 직접 만든다.


## Vector2i → [x, z]
static func cell_to_json(c: Vector2i) -> Array:
	return [c.x, c.y]


## [x, z](JSON 숫자는 float) → Vector2i. 꼴이 아니면 null
static func cell_from_json(v: Variant) -> Variant:
	if typeof(v) == TYPE_VECTOR2I:
		return v
	if typeof(v) != TYPE_ARRAY:
		return null
	var a: Array = v
	if a.size() != 2 or not Ids.is_json_int(a[0]) or not Ids.is_json_int(a[1]):
		return null
	return Vector2i(Ids.to_json_int(a[0]), Ids.to_json_int(a[1]))


## 값 안의 Vector2i를 [x, z]로, 정수 float를 int로 바꾼 깊은 사본(to_dict 정규화)
static func to_json_value(v: Variant) -> Variant:
	match typeof(v):
		TYPE_VECTOR2I:
			var c: Vector2i = v
			return [c.x, c.y]
		TYPE_FLOAT:
			var f: float = v
			if is_equal_approx(f, float(roundi(f))) and abs(f) < 1.0e15:
				return roundi(f)
			return f
		TYPE_STRING_NAME:
			return String(v)
		TYPE_PACKED_STRING_ARRAY:
			var out_s: Array = []
			for s: String in (v as PackedStringArray):
				out_s.append(s)
			return out_s
		TYPE_ARRAY:
			var out: Array = []
			for item: Variant in (v as Array):
				out.append(to_json_value(item))
			return out
		TYPE_DICTIONARY:
			var d: Dictionary = {}
			var src: Dictionary = v
			for k: Variant in src.keys():
				d[String(k)] = to_json_value(src[k])
			return d
	return v


## JSON에서 읽은 값의 정수 float를 int로 바꾼 깊은 사본(from_dict 정규화 — Cell은 그대로 배열)
static func from_json_value(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT:
			if Ids.is_json_int(v):
				return Ids.to_json_int(v)
			return v
		TYPE_ARRAY:
			var out: Array = []
			for item: Variant in (v as Array):
				out.append(from_json_value(item))
			return out
		TYPE_DICTIONARY:
			var d: Dictionary = {}
			var src: Dictionary = v
			for k: Variant in src.keys():
				d[String(k)] = from_json_value(src[k])
			return d
	return v


static func get_int(d: Dictionary, key: String, fallback: int = 0) -> int:
	var v: Variant = d.get(key, null)
	return Ids.to_json_int(v, fallback) if Ids.is_json_int(v) else fallback


static func get_str(d: Dictionary, key: String, fallback: String = "") -> String:
	var v: Variant = d.get(key, null)
	return String(v) if typeof(v) == TYPE_STRING or typeof(v) == TYPE_STRING_NAME else fallback


static func get_bool(d: Dictionary, key: String, fallback: bool = false) -> bool:
	var v: Variant = d.get(key, null)
	return bool(v) if typeof(v) == TYPE_BOOL else fallback


static func get_dict(d: Dictionary, key: String) -> Dictionary:
	var v: Variant = d.get(key, null)
	return (v as Dictionary).duplicate(true) if typeof(v) == TYPE_DICTIONARY else {}


static func get_str_array(d: Dictionary, key: String) -> PackedStringArray:
	var out := PackedStringArray()
	var v: Variant = d.get(key, null)
	if typeof(v) == TYPE_ARRAY or typeof(v) == TYPE_PACKED_STRING_ARRAY:
		for item: Variant in v:
			if typeof(item) == TYPE_STRING or typeof(item) == TYPE_STRING_NAME:
				out.append(String(item))
	return out


## 정규 직렬화 — 사전 키는 정렬, 정수는 그대로, 정수인 float도 정수로 적는다(JSON.stringify(d, "", true)와 같은 순서·꼴).
static func canonical(v: Variant) -> String:
	match typeof(v):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if bool(v) else "false"
		TYPE_INT:
			return str(v)
		TYPE_FLOAT:
			var f: float = v
			if is_equal_approx(f, float(roundi(f))) and abs(f) < 1.0e15:
				return str(roundi(f))
			return str(f)
		TYPE_STRING, TYPE_STRING_NAME:
			return "\"" + String(v).json_escape() + "\""
		TYPE_VECTOR2I:
			var c: Vector2i = v
			return "[%d,%d]" % [c.x, c.y]
		TYPE_ARRAY, TYPE_PACKED_STRING_ARRAY:
			var parts := PackedStringArray()
			for item: Variant in v:
				parts.append(canonical(item))
			return "[" + ",".join(parts) + "]"
		TYPE_DICTIONARY:
			var src: Dictionary = v
			var keys := PackedStringArray()
			for k: Variant in src.keys():
				keys.append(String(k))
			keys.sort()
			var parts := PackedStringArray()
			for k: String in keys:
				var val: Variant = src[k] if src.has(k) else src[StringName(k)]
				parts.append("\"" + k.json_escape() + "\":" + canonical(val))
			return "{" + ",".join(parts) + "}"
	return "\"" + str(v).json_escape() + "\""
