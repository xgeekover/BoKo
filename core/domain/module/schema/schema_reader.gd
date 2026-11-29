class_name SchemaReader
extends RefCounted
## 콘텐츠 JSON(Dictionary) 필드 읽기 + 공통 스키마 코드 7종(MODULE_SYSTEM §3.4.1 `F_*`, F = MANIFEST·WORLD·STAGE·LOC).
## Godot JSON은 숫자를 모두 float로 준다(BRIEF §8) → int 필드는 Ids.is_json_int로 검사 후 int로 바꾼다(DATA_MODEL §1.3).
## domain — 파일·엔진 API 없음. 문제는 공유 배열 `issues`에 쌓는다(호출자가 넘긴 배열을 그대로 쓴다).

const JSON_TYPE_NAMES: Dictionary = {
	TYPE_NIL: "null", TYPE_BOOL: "bool", TYPE_INT: "number", TYPE_FLOAT: "number", TYPE_STRING: "string",
	TYPE_STRING_NAME: "string", TYPE_ARRAY: "array", TYPE_DICTIONARY: "object",
}
## 모듈 데이터 AssetRef 확장자 묶음(MODULE_SYSTEM §2.1 디렉터리별 허용 확장자)
const IMAGE_EXTS: Array[String] = ["png", "webp", "jpg", "jpeg", "svg"]
const SCENE_EXTS: Array[String] = ["tscn", "scn"]
const AUDIO_EXTS: Array[String] = ["ogg", "wav", "mp3"]
const JSON_EXTS: Array[String] = ["json"]
const SCRIPT_EXTS: Array[String] = ["gd"]
const UNLOCK_MODES: Array[String] = ["all", "any"]
## DATA_MODEL §8.4 조건 종류 → 필요한 파라미터(이름 → "ns_id" | "module_id" | "count")
const UNLOCK_CONDITIONS: Dictionary = {
	"always": {},
	"stage_completed": {"stage_id": "ns_id"},
	"stage_stars_at_least": {"stage_id": "ns_id", "stars": "count"},
	"mission_completed": {"mission_id": "ns_id"},
	"world_completed": {"world_id": "module_id"},
	"world_stars_at_least": {"world_id": "module_id", "stars": "count"},
	"stages_completed_in_world": {"world_id": "module_id", "count": "count"},
	"stars_total_at_least": {"stars": "count"},
	"xp_at_least": {"xp": "count"},
}

var family: String = ""                 # "MANIFEST" | "WORLD" | "STAGE" | "LOC"
var issues: Array[SchemaIssue] = []


func _init(p_family: String, p_issues: Array[SchemaIssue]) -> void:
	family = p_family
	issues = p_issues


# --- 경로 ---
static func key_path(prefix: String, key: String) -> String:
	return prefix + "." + key


static func index_path(prefix: String, index: int) -> String:
	return "%s[%d]" % [prefix, index]


static func json_type_name(v: Variant) -> String:
	var t: int = typeof(v)
	return JSON_TYPE_NAMES[t] if JSON_TYPE_NAMES.has(t) else "value"


# --- 문제 기록 ---
func code(suffix: String) -> StringName:
	return StringName(family + "_" + suffix)


func add_error(p_code: StringName, path: String, message: String, details: Dictionary = {}) -> void:
	issues.append(SchemaIssue.error(p_code, path, message, details))


func add_warning(p_code: StringName, path: String, message: String, details: Dictionary = {}) -> void:
	issues.append(SchemaIssue.warning(p_code, path, message, details))


func missing(path: String) -> void:
	add_error(code("MISSING_FIELD"), path, "required field missing")


func wrong_type(path: String, expected: String, actual: Variant) -> void:
	var got: String = json_type_name(actual)
	add_error(code("WRONG_TYPE"), path, "expected %s, got %s" % [expected, got], {"expected": expected, "actual": got})


func bad_value(path: String, rule: String, value: Variant) -> void:
	add_error(code("BAD_VALUE"), path, "%s violated: %s" % [rule, str(value)], {"rule": rule})


func null_not_allowed(path: String) -> void:
	add_error(code("NULL_NOT_ALLOWED"), path, "null is not allowed here")


func not_integer(path: String, value: Variant) -> void:
	add_error(code("NOT_INTEGER"), path, "expected integer, got %s" % str(value))


# --- 문서 머리(DATA_MODEL §1.1) — 둘 다 맞아야 true ---
func check_header(d: Dictionary, expected_format: String) -> bool:
	var good: bool = true
	if not d.has("format"):
		missing("$.format")
		good = false
	elif typeof(d["format"]) != TYPE_STRING or String(d["format"]) != expected_format:
		add_error(code("BAD_FORMAT"), "$.format", "format must be \"%s\", got \"%s\"" % [expected_format, str(d["format"])],
				{"expected": expected_format})
		good = false
	if not d.has("schema_version"):
		missing("$.schema_version")
		return false
	var sv: Variant = d["schema_version"]
	if typeof(sv) != TYPE_INT and typeof(sv) != TYPE_FLOAT:
		wrong_type("$.schema_version", "number", sv)
		return false
	if not Ids.is_json_int(sv):
		not_integer("$.schema_version", sv)
		return false
	var v: int = Ids.to_json_int(sv)
	if good and not CoreInfo.supports_schema(expected_format, v):
		var span: Array = CoreInfo.SUPPORTED_SCHEMAS[expected_format]
		add_error(&"VERSION_SCHEMA_UNSUPPORTED", "$.schema_version",
				"%s schema_version %d not supported (supported %d..%d)" % [expected_format, v, span[0], span[1]],
				{"actual": v, "min": span[0], "max": span[1]})
		return false
	return good


## R-4·R-5: 모르는 키 = 경고(무시), `x_`로 시작하는 키는 경고 없이 무시.
func warn_unknown(d: Dictionary, known: Array[String], prefix: String) -> void:
	var keys: Array = d.keys()
	keys.sort()
	for k: Variant in keys:
		var key: String = str(k)
		if known.has(key) or key.begins_with("x_"):
			continue
		add_warning(code("UNKNOWN_FIELD"), key_path(prefix, key), "unknown field \"%s\" ignored" % key, {"key": key})


# --- 필드 읽기: 실패면 null(문제 기록), 선택 필드가 없으면 기본값 ---
## 타입 검사 공통: 없으면 missing(필수)·기본값(선택), null이면 nullable일 때만 null.
func _fetch(d: Dictionary, key: String, prefix: String, required: bool, nullable: bool) -> Array:
	# → [state, value]: state 0 = 값 있음, 1 = 없음/기본, 2 = null 허용 null, 3 = 오류
	var path: String = key_path(prefix, key)
	if not d.has(key):
		if required:
			missing(path)
			return [3, null]
		return [1, null]
	var v: Variant = d[key]
	if v == null:
		if nullable:
			return [2, null]
		null_not_allowed(path)
		return [3, null]
	return [0, v]


func read_string(d: Dictionary, key: String, prefix: String, required: bool, default: Variant = "",
		nullable: bool = false) -> Variant:
	var f: Array = _fetch(d, key, prefix, required, nullable)
	if f[0] == 1:
		return default
	if f[0] != 0:
		return null
	var v: Variant = f[1]
	if typeof(v) != TYPE_STRING:
		wrong_type(key_path(prefix, key), "string", v)
		return null
	return v


func read_int(d: Dictionary, key: String, prefix: String, required: bool, default: Variant = 0) -> Variant:
	var f: Array = _fetch(d, key, prefix, required, false)
	if f[0] == 1:
		return default
	if f[0] != 0:
		return null
	var v: Variant = f[1]
	if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
		wrong_type(key_path(prefix, key), "number", v)
		return null
	if not Ids.is_json_int(v):
		not_integer(key_path(prefix, key), v)
		return null
	return Ids.to_json_int(v)


func read_bool(d: Dictionary, key: String, prefix: String, required: bool, default: Variant = false) -> Variant:
	var f: Array = _fetch(d, key, prefix, required, false)
	if f[0] == 1:
		return default
	if f[0] != 0:
		return null
	var v: Variant = f[1]
	if typeof(v) != TYPE_BOOL:
		wrong_type(key_path(prefix, key), "bool", v)
		return null
	return v


func read_array(d: Dictionary, key: String, prefix: String, required: bool, default: Variant = null,
		nullable: bool = false) -> Variant:
	var f: Array = _fetch(d, key, prefix, required, nullable)
	if f[0] == 1:
		return [] if default == null else default
	if f[0] != 0:
		return null
	var v: Variant = f[1]
	if typeof(v) != TYPE_ARRAY:
		wrong_type(key_path(prefix, key), "array", v)
		return null
	return v


func read_object(d: Dictionary, key: String, prefix: String, required: bool, nullable: bool = false) -> Variant:
	var f: Array = _fetch(d, key, prefix, required, nullable)
	if f[0] != 0:
		return null
	var v: Variant = f[1]
	if typeof(v) != TYPE_DICTIONARY:
		wrong_type(key_path(prefix, key), "object", v)
		return null
	return v


## 로컬라이즈 키(DATA_MODEL §3.1) 필드. 빈 문자열·규칙 밖 = BAD_VALUE.
func read_loc_key(d: Dictionary, key: String, prefix: String, required: bool, nullable: bool = false) -> Variant:
	var v: Variant = read_string(d, key, prefix, required, null, nullable)
	if v == null:
		return null
	var s: String = v
	if not is_loc_key(s):
		bad_value(key_path(prefix, key), "localization key ^[a-z0-9_]+(\\.[a-z0-9_]+){2,}$", s)
		return null
	return s


## 문자열 배열(원소 타입만 확인). 원소 오류는 그 원소만 빼고 계속.
func read_string_array(d: Dictionary, key: String, prefix: String, required: bool) -> Variant:
	var v: Variant = read_array(d, key, prefix, required)
	if v == null:
		return null
	var arr: Array = v
	var out := PackedStringArray()
	var path: String = key_path(prefix, key)
	for i: int in range(arr.size()):
		var item: Variant = arr[i]
		if typeof(item) != TYPE_STRING:
			wrong_type(index_path(path, i), "string", item)
			continue
		out.append(item)
	return out


## 모듈 데이터 AssetRef(DATA_MODEL §1.6) — 모듈 상대 경로만(`allow_core_key`면 Core 자산 키도).
## 경로 탈출 = SECURITY_PATH_ESCAPE, 확장자 불일치 = REF_BAD_ASSET_TYPE. 통과하면 문자열, 아니면 null.
func check_asset_ref(value: String, path: String, field: String, exts: Array[String], allow_core_key: bool = false) -> Variant:
	var kind: StringName = classify_asset_ref(value)
	if kind == &"core_key" and allow_core_key:
		return value
	if kind != &"module":
		if kind == &"escape":
			add_error(&"SECURITY_PATH_ESCAPE", path, "path \"%s\" escapes the module root" % value, {"path": value})
		elif kind == &"core_key":
			bad_value(path, "module-relative path (Core asset keys are not allowed here)", value)
		else:
			bad_value(path, "normalized module-relative path", value)
		return null
	var ext: String = value.get_extension().to_lower()
	if not exts.is_empty() and not exts.has(ext):
		add_error(&"REF_BAD_ASSET_TYPE", path, "%s expects %s, got \"%s\"" % [field, ", ".join(PackedStringArray(exts)), value],
				{"field": field, "expected": exts.duplicate(), "actual": value})
		return null
	return value


# --- 콘텐츠 문서(world·stage)가 같이 쓰는 필드 꼴 ---
## 이 모듈이 정의하는 NsId(DATA_MODEL §2.3) — 형식(ID_BAD_NSID)·자기 네임스페이스(ID_FOREIGN_NAMESPACE). 실패면 &"".
func read_own_ns_id(d: Dictionary, key: String, at: String, module_id: String) -> StringName:
	var v: Variant = read_string(d, key, at, true)
	if v == null:
		return &""
	var s: String = v
	var path: String = key_path(at, key)
	if not Ids.is_ns_id(s):
		add_error(&"ID_BAD_NSID", path, "\"%s\" is not a valid <module_id>.<local_id>" % s, {"value": s})
		return &""
	if module_id != "" and Ids.namespace_of(s) != module_id:
		add_error(&"ID_FOREIGN_NAMESPACE", path, "\"%s\" must start with \"%s.\"" % [s, module_id],
				{"value": s, "module_id": module_id})
		return &""
	return StringName(s)


## 로컬라이즈 키 배열(min_count 이상).
func read_loc_key_array(d: Dictionary, key: String, at: String, required: bool, min_count: int) -> PackedStringArray:
	var out := PackedStringArray()
	var v: Variant = read_array(d, key, at, required)
	if v == null:
		return out
	var arr: Array = v
	var path: String = key_path(at, key)
	if arr.size() < min_count:
		bad_value(path, "at least %d keys" % min_count, arr.size())
	for i: int in range(arr.size()):
		var item: Variant = arr[i]
		if typeof(item) != TYPE_STRING:
			wrong_type(index_path(path, i), "string", item)
		elif not is_loc_key(item):
			bad_value(index_path(path, i), "localization key", item)
		else:
			out.append(item)
	return out


## Script Hook 참조(string|null — DATA_MODEL §9.5 S-7). 형식만 본다. 선언 여부·훅 종류 대조는 ModuleValidator.
func read_script_ref(d: Dictionary, key: String, at: String) -> StringName:
	var v: Variant = read_string(d, key, at, false, "", true)
	if v == null or v == "":
		return &""
	if not Ids.is_entity_id(v):
		bad_value(key_path(at, key), "script_id ^[a-z0-9][a-z0-9_]{0,31}$", v)
		return &""
	return StringName(v)


## UnlockSpec 꼴(DATA_MODEL §8.4): mode ∈ {all, any}(기본 all), requires = 조건 배열. 의미(평가)는 P4(UnlockEvaluator).
func check_unlock_spec(spec: Dictionary, at: String) -> void:
	var mode: Variant = read_string(spec, "mode", at, false, "all")
	if mode != null and not UNLOCK_MODES.has(mode):
		bad_value(key_path(at, "mode"), "unlock mode in [all, any]", mode)
	var req_v: Variant = read_array(spec, "requires", at, true)
	if req_v == null:
		return
	var req: Array = req_v
	var req_at: String = key_path(at, "requires")
	for i: int in range(req.size()):
		var c_at: String = index_path(req_at, i)
		if typeof(req[i]) != TYPE_DICTIONARY:
			wrong_type(c_at, "object", req[i])
			continue
		var cond: Dictionary = req[i]
		var t: Variant = read_string(cond, "type", c_at, true)
		if t == null:
			continue
		if not UNLOCK_CONDITIONS.has(t):
			bad_value(key_path(c_at, "type"), "unlock condition type (DATA_MODEL §8.4)", t)
			continue
		var params: Dictionary = UNLOCK_CONDITIONS[t]
		for pk: String in params.keys():
			var kind: String = params[pk]
			if kind == "count":
				var n: Variant = read_int(cond, pk, c_at, true)
				if n != null and int(n) < 0:
					bad_value(key_path(c_at, pk), "value >= 0", n)
			else:
				var sv: Variant = read_string(cond, pk, c_at, true)
				if sv == null:
					continue
				var good: bool = Ids.is_ns_id(sv) if kind == "ns_id" else Ids.is_module_id(sv)
				if not good:
					bad_value(key_path(c_at, pk), kind, sv)


## UnlockSpec가 "언제나 열림"인가: 비었거나 requires가 비었거나 조건이 모두 always(any면 always 하나로 충분).
## Phase 1의 잠금 판정은 이것과 저장 기록만 쓴다 — 그 밖 조건 평가는 P4 UnlockEvaluator(PHASE1_NOTES_D N-D11).
static func is_always_open(spec: Dictionary) -> bool:
	if spec.is_empty():
		return true
	var req_v: Variant = spec.get("requires", [])
	if typeof(req_v) != TYPE_ARRAY:
		return false
	var req: Array = req_v
	if req.is_empty():
		return true
	var any_mode: bool = str(spec.get("mode", "all")) == "any"
	var n_always: int = 0
	for c: Variant in req:
		if typeof(c) == TYPE_DICTIONARY and str((c as Dictionary).get("type", "")) == "always":
			n_always += 1
	return n_always == req.size() or (any_mode and n_always > 0)


# --- 순수 판정 함수 ---
## DATA_MODEL §3.1: ^[a-z0-9_]+(\.[a-z0-9_]+){2,}$ (최소 3마디). domain/localization의 같은 규칙과 맞춘다(N-D07).
static func is_loc_key(s: String) -> bool:
	var parts: PackedStringArray = s.split(".", true)
	if parts.size() < 3:
		return false
	for p: String in parts:
		if p.is_empty():
			return false
		for j: int in range(p.length()):
			var c: int = p.unicode_at(j)
			if not ((c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95):
				return false
	return true


## HubSpec 마커 이름(DATA_MODEL §8.2.2): ^[A-Z][A-Za-z0-9]*$
static func is_marker_name(s: String) -> bool:
	if s.is_empty():
		return false
	var c0: int = s.unicode_at(0)
	if c0 < 65 or c0 > 90:
		return false
	for i: int in range(1, s.length()):
		var c: int = s.unicode_at(i)
		if not ((c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57)):
			return false
	return true


## Color(DATA_MODEL §1.3): ^#[0-9a-fA-F]{6}$
static func is_color(s: String) -> bool:
	if s.length() != 7 or s.unicode_at(0) != 35:
		return false
	for i: int in range(1, 7):
		var c: int = s.unicode_at(i)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102) or (c >= 65 and c <= 70)):
			return false
	return true


## AssetRef 분류(DATA_MODEL §1.6, MT-091): &"module"(모듈 상대 경로) | &"core_key"(core.<kind>.<name>) |
## &"escape"(`..`·앞 `/`·`res://`·`user://`·`\`·드라이브 문자) | &"invalid"(빈 마디·`.` 마디) | &"empty"
static func classify_asset_ref(value: String) -> StringName:
	if value.is_empty():
		return &"empty"
	if AssetKeyTable.is_asset_key(value):
		return &"core_key"
	if value.begins_with("/") or value.contains("\\") or value.contains(":"):
		return &"escape"
	var segs: PackedStringArray = value.split("/", true)
	for seg: String in segs:
		if seg == "..":
			return &"escape"
	for seg: String in segs:
		if seg == "." or seg.is_empty():
			return &"invalid"
	return &"module"
