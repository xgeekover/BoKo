class_name ModuleManifest
extends RefCounted
## `boko.manifest`(DATA_MODEL §9.2 — 원문 §7의 11개 필드 + 추가). 오류 코드 이름은 MODULE_SYSTEM §3.4 표 그대로.
## parse(): 신원 필드(format·schema_version·module_id)가 틀리면 즉시 null(MODULE_SYSTEM §3.1 P-5 단락) —
## 그 밖의 오류는 기록하고 채울 수 있는 필드는 채워 돌려준다(FULL이 끝까지 모을 수 있게). 오류 여부는 issues로 판단한다.
## 디렉터리 이름 대조(MANIFEST_ID_DIR_MISMATCH)·Core 버전 호환·신뢰 상승은 출처·Core 버전을 아는 ModuleValidator가 한다.

const FORMAT: String = "boko.manifest"
const MANIFEST_FILE_NAME: String = "manifest.json"   # world_file이 될 수 없는 이름(§2.1)
const MAX_STAGES: int = 64                     # DATA_MODEL §1.5
## DATA_MODEL §8.5 학습 분류(Core 고정 — core/data/learning/categories.json과 같아야 한다, N-D08)
const LEARNING_CATEGORIES: Array[String] = ["sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"]
const CONTENT_KINDS: Array[String] = ["world"]
const TRUST_LEVELS: Array[String] = ["builtin", "external"]
const KNOWN_KEYS: Array[String] = [
	"format", "schema_version", "module_id", "module_version", "minimum_core_version", "display_name", "description",
	"thumbnail", "entry_scene", "stage_list", "dependencies", "learning_categories", "supported_locales", "content_kind",
	"world_file", "trust_level", "scripts", "authors", "license",
]

var schema_version: int = 0
var module_id: StringName = &""
var module_version: SemVer = null
var minimum_core_version: SemVer = null
var display_name: String = ""
var description: String = ""
var thumbnail: String = ""                     # AssetRef(모듈 상대)
var entry_scene: String = ""                   # AssetRef(.tscn/.scn)
var stage_list: Array[StringName] = []
var dependencies: Array[ModuleDependency] = []
var learning_categories: PackedStringArray = PackedStringArray()
var supported_locales: PackedStringArray = PackedStringArray()
var content_kind: StringName = &"world"
var world_file: String = "world.json"
var trust_level: StringName = &""              # 선언값. 비면 출처 기본(실제 신뢰 수준은 출처가 정한다 — D-008)
var scripts: Array[ModuleScriptDecl] = []
var authors: PackedStringArray = PackedStringArray()
var license: String = ""
var _source: Dictionary = {}


static func parse(d: Dictionary, issues: Array[SchemaIssue]) -> ModuleManifest:
	var r := SchemaReader.new("MANIFEST", issues)
	if not r.check_header(d, FORMAT):
		return null
	var m := ModuleManifest.new()
	m._source = d.duplicate(true)
	m.schema_version = Ids.to_json_int(d["schema_version"])
	# --- 신원: module_id ---
	var mid: Variant = r.read_string(d, "module_id", "$", true)
	if mid == null:
		return null
	var mid_s: String = mid
	if not Ids.is_module_id(mid_s):
		var why: String = "reserved" if Ids.is_reserved_module_id(mid_s) else "syntax"
		r.add_error(&"ID_BAD_MODULE_ID", "$.module_id",
				"module_id \"%s\" must match ^[a-z][a-z0-9_]{2,31}$ and not be reserved" % mid_s, {"value": mid_s, "reason": why})
		return null
	m.module_id = StringName(mid_s)
	# --- 버전 ---
	m.module_version = _semver(d, "module_version", r)
	m.minimum_core_version = _semver(d, "minimum_core_version", r)
	# --- 이름·설명(로컬라이즈 키) ---
	var dn: Variant = r.read_loc_key(d, "display_name", "$", true)
	if dn != null:
		m.display_name = dn
	var desc: Variant = r.read_loc_key(d, "description", "$", true)
	if desc != null:
		m.description = desc
	# --- 자산 참조 ---
	var th: Variant = r.read_string(d, "thumbnail", "$", true)
	if th != null:
		var th_ok: Variant = r.check_asset_ref(th, "$.thumbnail", "thumbnail", SchemaReader.IMAGE_EXTS)
		if th_ok != null:
			m.thumbnail = th_ok
	var es: Variant = r.read_string(d, "entry_scene", "$", true)
	if es != null:
		var es_ok: Variant = r.check_asset_ref(es, "$.entry_scene", "entry_scene", SchemaReader.SCENE_EXTS)
		if es_ok != null:
			m.entry_scene = es_ok
	# --- stage_list: 1~64, NsId, 자기 네임스페이스, 중복 없음 ---
	_parse_stage_list(d, m, r)
	# --- dependencies ---
	var deps_v: Variant = r.read_array(d, "dependencies", "$", true)
	if deps_v != null:
		var deps: Array = deps_v
		for i: int in range(deps.size()):
			var at: String = SchemaReader.index_path("$.dependencies", i)
			if typeof(deps[i]) != TYPE_DICTIONARY:
				r.wrong_type(at, "object", deps[i])
				continue
			var dep: ModuleDependency = ModuleDependency.parse(deps[i], at, r)
			if dep != null:
				m.dependencies.append(dep)
	# --- learning_categories: 1개 이상, §8.5 값 ---
	var cats_v: Variant = r.read_string_array(d, "learning_categories", "$", true)
	if cats_v != null:
		var cats: PackedStringArray = cats_v
		if cats.is_empty():
			r.bad_value("$.learning_categories", "at least 1 learning category", "[]")
		for i: int in range(cats.size()):
			if not LEARNING_CATEGORIES.has(cats[i]):
				r.bad_value(SchemaReader.index_path("$.learning_categories", i), "learning category (DATA_MODEL §8.5)", cats[i])
			elif not m.learning_categories.has(cats[i]):
				m.learning_categories.append(cats[i])
	# --- supported_locales: 로케일 형식, ko·en 필수(REQ-MOD-035) ---
	var locs_v: Variant = r.read_string_array(d, "supported_locales", "$", true)
	if locs_v != null:
		var locs: PackedStringArray = locs_v
		for i: int in range(locs.size()):
			var at_l: String = SchemaReader.index_path("$.supported_locales", i)
			if not Ids.is_locale(locs[i]):
				r.bad_value(at_l, "locale ^[a-z]{2}(_[A-Z]{2})?$", locs[i])
			elif m.supported_locales.has(locs[i]):
				r.bad_value(at_l, "unique locales", locs[i])
			else:
				m.supported_locales.append(locs[i])
		for req: String in Ids.REQUIRED_LOCALES:
			if not m.supported_locales.has(req):
				r.add_error(&"LOC_REQUIRED_LOCALE_MISSING", "$.supported_locales", "supported_locales must include \"%s\"" % req,
						{"locale": req})
	# --- 선택 필드 ---
	var ck: Variant = r.read_string(d, "content_kind", "$", false, "world")
	if ck != null:
		if CONTENT_KINDS.has(ck):
			m.content_kind = StringName(ck)
		else:
			r.bad_value("$.content_kind", "content_kind in %s" % str(CONTENT_KINDS), ck)
	var wf: Variant = r.read_string(d, "world_file", "$", false, "world.json")
	if wf != null:
		var wf_ok: Variant = r.check_asset_ref(wf, "$.world_file", "world_file", SchemaReader.JSON_EXTS)
		if wf_ok != null:
			# 모듈 루트의 .json 하나(MODULE_SYSTEM §2.1 최상위 허용 항목) — 하위 폴더는 내보내기 필터 `modules/*/*.json` 밖이라
			# 릴리스 빌드에서만 격리된다(P-1 어긋남, 검토 A-11). manifest 자신은 월드 파일이 될 수 없다.
			if String(wf_ok).contains("/") or wf_ok == MANIFEST_FILE_NAME:
				r.bad_value("$.world_file", "world_file is a .json file at the module root (not manifest.json)", wf_ok)
			else:
				m.world_file = wf_ok
	var tl: Variant = r.read_string(d, "trust_level", "$", false, "")
	if tl != null and tl != "":
		if TRUST_LEVELS.has(tl):
			m.trust_level = StringName(tl)
		else:
			r.bad_value("$.trust_level", "trust_level in %s" % str(TRUST_LEVELS), tl)
	_parse_scripts(d, m, r)
	var au: Variant = r.read_string_array(d, "authors", "$", false)
	if au != null:
		m.authors = au
	var lic: Variant = r.read_string(d, "license", "$", false, "", true)
	if lic != null:
		m.license = lic
	r.warn_unknown(d, KNOWN_KEYS, "$")
	return m


static func _semver(d: Dictionary, key: String, r: SchemaReader) -> SemVer:
	var v: Variant = r.read_string(d, key, "$", true)
	if v == null:
		return null
	var s: SemVer = SemVer.parse(v)
	if s == null:
		r.add_error(&"VERSION_BAD_SEMVER", SchemaReader.key_path("$", key), "\"%s\" is not MAJOR.MINOR.PATCH" % str(v),
				{"value": v})
	return s


static func _parse_stage_list(d: Dictionary, m: ModuleManifest, r: SchemaReader) -> void:
	var sl_v: Variant = r.read_array(d, "stage_list", "$", true)
	if sl_v == null:
		return
	var sl: Array = sl_v
	if sl.is_empty():
		r.bad_value("$.stage_list", "1..64 stages", "[]")
		return
	if sl.size() > MAX_STAGES:
		r.add_error(&"SIZE_TOO_MANY_STAGES", "$.stage_list", "stage_list has %d stages (limit %d)" % [sl.size(), MAX_STAGES],
				{"count": sl.size(), "limit": MAX_STAGES})
	var seen: Dictionary = {}
	for i: int in range(sl.size()):
		var at: String = SchemaReader.index_path("$.stage_list", i)
		var item: Variant = sl[i]
		if typeof(item) != TYPE_STRING:
			r.wrong_type(at, "string", item)
			continue
		var sid: String = item
		if not Ids.is_ns_id(sid):
			r.add_error(&"ID_BAD_NSID", at, "\"%s\" is not a valid <module_id>.<local_id>" % sid, {"value": sid})
			continue
		if Ids.namespace_of(sid) != String(m.module_id):
			r.add_error(&"ID_FOREIGN_NAMESPACE", at, "\"%s\" must start with \"%s.\"" % [sid, m.module_id],
					{"value": sid, "module_id": String(m.module_id)})
			continue
		if seen.has(sid):
			r.add_error(&"ID_DUPLICATE_STAGE", at, "stage \"%s\" is listed/defined more than once" % sid,
					{"stage_id": sid, "first_index": seen[sid]})
			continue
		seen[sid] = i
		m.stage_list.append(StringName(sid))


static func _parse_scripts(d: Dictionary, m: ModuleManifest, r: SchemaReader) -> void:
	var sc_v: Variant = r.read_array(d, "scripts", "$", false)
	if sc_v == null:
		return
	var sc: Array = sc_v
	var ids: Dictionary = {}
	for i: int in range(sc.size()):
		var at: String = SchemaReader.index_path("$.scripts", i)
		if typeof(sc[i]) != TYPE_DICTIONARY:
			r.wrong_type(at, "object", sc[i])
			continue
		var decl: ModuleScriptDecl = ModuleScriptDecl.parse(sc[i], at, r)
		if decl == null:
			continue
		if ids.has(decl.script_id):
			r.add_error(&"ID_DUPLICATE", SchemaReader.key_path(at, "script_id"),
					"duplicate id \"%s\" in manifest.scripts" % decl.script_id, {"id": String(decl.script_id), "scope": "scripts"})
			continue
		ids[decl.script_id] = true
		m.scripts.append(decl)


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var m: ModuleManifest = parse(d, issues)
	return SchemaIssue.to_result(m, issues)


func find_script(script_id: StringName) -> ModuleScriptDecl:
	for decl: ModuleScriptDecl in scripts:
		if decl.script_id == script_id:
			return decl
	return null


## 필수 의존(optional == false) 모듈 ID 목록
func required_dependency_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for dep: ModuleDependency in dependencies:
		if not dep.optional and dep.module_id != &"":
			out.append(dep.module_id)
	return out


## stages/<local_id>.json (모듈 루트 기준)
static func stage_file_of(stage_id: StringName) -> String:
	var parts: PackedStringArray = Ids.split_ns_id(String(stage_id))
	return "stages/%s.json" % (parts[1] if parts.size() == 2 else String(stage_id))


func to_dict() -> Dictionary:
	return _source.duplicate(true)
