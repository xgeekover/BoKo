extends RefCounted
## [시험 도우미 — tests/module 전용, class_name 없음(preload)] MT-165 ③의 **최소 JSON Schema 해석기**(draft 2020-12 부분집합).
## 내보낸 스키마(tools/module_validator/module_schema_export.gd)가 쓰는 키워드만 판정한다 — 모르는 키워드를 만나면 조용히 넘기지 않고
## 문제로 적는다("unsupported keyword" — 스키마가 해석기보다 앞서 나가면 시험이 실패해 이 파일을 함께 고치게).
## 지원: $ref(#/$defs/<이름>) · type(문자열·배열) · const · enum · pattern(RegEx — ECMA 부분집합 = PCRE2와 같은 꼴만 씀) ·
## minLength·maxLength · minimum·maximum · properties · required · additionalProperties(bool·스키마) · propertyNames ·
## items · minItems·maxItems · uniqueItems · contains · allOf · anyOf · not · if/then/else. 주석 키워드($schema·$comment·title·$defs) = 무시.
## Godot JSON은 숫자를 float로 준다 — integer = 소수부 0인 수(draft 2020-12 정의와 같다).

const ANNOTATIONS: Array[String] = ["$schema", "$comment", "title", "description", "$defs"]
const SUPPORTED: Array[String] = ["$ref", "type", "const", "enum", "pattern", "minLength", "maxLength", "minimum", "maximum",
		"properties", "required", "additionalProperties", "propertyNames", "items", "minItems", "maxItems", "uniqueItems",
		"contains", "allOf", "anyOf", "not", "if", "then", "else"]

var _root: Dictionary
var _regex: Dictionary = {}   # 패턴 → RegEx(캐시)


func _init(root: Dictionary) -> void:
	_root = root


## 문서 하나 → 위반 목록("<경로> <이유>"). 비면 통과
func validate(doc: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	_check(_root, doc, "$", out)
	return out


func _check(s: Dictionary, v: Variant, at: String, out: PackedStringArray) -> void:
	for k: Variant in s.keys():
		var key: String = String(k)
		if not SUPPORTED.has(key) and not ANNOTATIONS.has(key):
			out.append("%s unsupported keyword %s" % [at, key])
	if s.has("$ref"):
		var target: Variant = _resolve(String(s["$ref"]))
		if target == null:
			out.append("%s unresolved $ref %s" % [at, s["$ref"]])
		else:
			_check(target, v, at, out)
	if s.has("type") and not _type_ok(s["type"], v):
		out.append("%s type %s expected, got %s" % [at, str(s["type"]), _type_name(v)])
		return
	if s.has("const") and not _eq(s["const"], v):
		out.append("%s const %s expected, got %s" % [at, JSON.stringify(s["const"]), JSON.stringify(v)])
	if s.has("enum"):
		var hit: bool = false
		for e: Variant in (s["enum"] as Array):
			if _eq(e, v):
				hit = true
				break
		if not hit:
			out.append("%s enum %s, got %s" % [at, JSON.stringify(s["enum"]), JSON.stringify(v)])
	if typeof(v) == TYPE_STRING:
		_check_string(s, String(v), at, out)
	if _is_number(v):
		if s.has("minimum") and float(v) < float(s["minimum"]):
			out.append("%s minimum %s, got %s" % [at, str(s["minimum"]), str(v)])
		if s.has("maximum") and float(v) > float(s["maximum"]):
			out.append("%s maximum %s, got %s" % [at, str(s["maximum"]), str(v)])
	if typeof(v) == TYPE_DICTIONARY:
		_check_object(s, v, at, out)
	if typeof(v) == TYPE_ARRAY:
		_check_array(s, v, at, out)
	for sub: Variant in (s.get("allOf", []) as Array):
		_check(sub, v, at, out)
	if s.has("anyOf"):
		var any_ok: bool = false
		for sub2: Variant in (s["anyOf"] as Array):
			if _passes(sub2, v, at):
				any_ok = true
				break
		if not any_ok:
			out.append("%s anyOf: no branch matches %s" % [at, JSON.stringify(v).left(80)])
	if s.has("not") and _passes(s["not"], v, at):
		out.append("%s not: value must not match %s" % [at, JSON.stringify(s["not"])])
	if s.has("if"):
		var branch: String = "then" if _passes(s["if"], v, at) else "else"
		if s.has(branch):
			_check(s[branch], v, at, out)


func _check_string(s: Dictionary, v: String, at: String, out: PackedStringArray) -> void:
	if s.has("minLength") and v.length() < int(s["minLength"]):
		out.append("%s minLength %d, got %d" % [at, int(s["minLength"]), v.length()])
	if s.has("maxLength") and v.length() > int(s["maxLength"]):
		out.append("%s maxLength %d, got %d" % [at, int(s["maxLength"]), v.length()])
	if s.has("pattern"):
		var re: RegEx = _re(String(s["pattern"]))
		if re == null:
			out.append("%s pattern does not compile: %s" % [at, s["pattern"]])
		elif re.search(v) == null:
			out.append("%s pattern %s, got \"%s\"" % [at, s["pattern"], v])


func _check_object(s: Dictionary, v: Dictionary, at: String, out: PackedStringArray) -> void:
	for r: Variant in (s.get("required", []) as Array):
		if not v.has(r):
			out.append("%s required %s" % [at, r])
	var props: Dictionary = s.get("properties", {})
	var keys: Array = v.keys()
	keys.sort()
	for k: Variant in keys:
		var key: String = String(k)
		var child: String = "%s.%s" % [at, key]
		if s.has("propertyNames"):
			_check(s["propertyNames"], key, child + "(name)", out)
		if props.has(key):
			_check(props[key], v[k], child, out)
		elif s.has("additionalProperties"):
			var ap: Variant = s["additionalProperties"]
			if typeof(ap) == TYPE_BOOL:
				if not bool(ap):
					out.append("%s additional property not allowed" % child)
			else:
				_check(ap, v[k], child, out)


func _check_array(s: Dictionary, v: Array, at: String, out: PackedStringArray) -> void:
	if s.has("minItems") and v.size() < int(s["minItems"]):
		out.append("%s minItems %d, got %d" % [at, int(s["minItems"]), v.size()])
	if s.has("maxItems") and v.size() > int(s["maxItems"]):
		out.append("%s maxItems %d, got %d" % [at, int(s["maxItems"]), v.size()])
	if s.has("items"):
		for i: int in range(v.size()):
			_check(s["items"], v[i], "%s[%d]" % [at, i], out)
	if bool(s.get("uniqueItems", false)):
		for i2: int in range(v.size()):
			for j: int in range(i2 + 1, v.size()):
				if _eq(v[i2], v[j]):
					out.append("%s uniqueItems: [%d] == [%d]" % [at, i2, j])
	if s.has("contains"):
		var found: bool = false
		for item: Variant in v:
			if _passes(s["contains"], item, at):
				found = true
				break
		if not found:
			out.append("%s contains: no item matches %s" % [at, JSON.stringify(s["contains"])])


func _passes(s: Variant, v: Variant, at: String) -> bool:
	var tmp := PackedStringArray()
	_check(s, v, at, tmp)
	return tmp.is_empty()


func _resolve(ref: String) -> Variant:
	if not ref.begins_with("#/$defs/"):
		return null
	var defs: Dictionary = _root.get("$defs", {})
	var name: String = ref.trim_prefix("#/$defs/")
	return defs.get(name, null)


func _re(p: String) -> RegEx:
	if not _regex.has(p):
		var re := RegEx.new()
		_regex[p] = re if re.compile(p) == OK else null
	return _regex[p]


static func _is_number(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT


static func _type_ok(t: Variant, v: Variant) -> bool:
	if typeof(t) == TYPE_ARRAY:
		for one: Variant in (t as Array):
			if _type_ok(one, v):
				return true
		return false
	match String(t):
		"null":
			return v == null
		"boolean":
			return typeof(v) == TYPE_BOOL
		"integer":
			return _is_number(v) and float(v) == floorf(float(v))
		"number":
			return _is_number(v)
		"string":
			return typeof(v) == TYPE_STRING
		"array":
			return typeof(v) == TYPE_ARRAY
		"object":
			return typeof(v) == TYPE_DICTIONARY
	return false


static func _type_name(v: Variant) -> String:
	match typeof(v):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "boolean"
		TYPE_INT, TYPE_FLOAT:
			return "number"
		TYPE_STRING:
			return "string"
		TYPE_ARRAY:
			return "array"
		TYPE_DICTIONARY:
			return "object"
	return "value"


## JSON 값 같음(수 = 값으로, 배열·객체 = 깊이, bool ≠ 수)
static func _eq(a: Variant, b: Variant) -> bool:
	if _is_number(a) and _is_number(b):
		return float(a) == float(b)
	if typeof(a) != typeof(b):
		return false
	if typeof(a) == TYPE_ARRAY:
		if (a as Array).size() != (b as Array).size():
			return false
		for i: int in range((a as Array).size()):
			if not _eq(a[i], b[i]):
				return false
		return true
	if typeof(a) == TYPE_DICTIONARY:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for k: Variant in (a as Dictionary).keys():
			if not (b as Dictionary).has(k) or not _eq(a[k], b[k]):
				return false
		return true
	return a == b
