class_name AssetKeyTable
extends RefCounted
## Core 자산 키 표 (`boko.asset_keys` — DATA_MODEL §1.6, 클래스 위치 §14 "domain/common 값 객체").
## 읽기(JSON 텍스트 → Dictionary)는 CoreDataLoader(infrastructure)가 하고, 이 클래스는 Dictionary만 검증·조회한다.
## 쓰는 곳: ResourceManager(RM-5 resolve), ModuleValidator(모듈 씬 의존 허용 목록 — module_scene_dependency).

const FORMAT: String = "boko.asset_keys"
const KINDS: Array[String] = ["mesh", "rig", "visual", "mat", "fx", "sfx", "music", "tex"]
const PROCEDURAL_PREFIX: String = "procedural:"
const RES_PREFIX: String = "res://"

var _order: PackedStringArray = PackedStringArray()
var _entries: Dictionary = {}   # key(String) → {"kind": String, "source": String, "module_scene_dependency": bool}


## 자산 키 문법: ^core\.[a-z0-9_]+(\.[a-z0-9_]+)+$ — 최소 3마디, 첫 마디 core.
static func is_asset_key(key: String) -> bool:
	var parts: PackedStringArray = key.split(".", true)
	if parts.size() < 3 or parts[0] != "core":
		return false
	for i: int in range(1, parts.size()):
		var p: String = parts[i]
		if p.is_empty():
			return false
		for j: int in range(p.length()):
			var c: int = p.unicode_at(j)
			var good: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
			if not good:
				return false
	return true


## 키의 둘째 마디(kind 후보). 키가 아니면 "".
static func kind_of_key(key: String) -> String:
	if not is_asset_key(key):
		return ""
	return key.split(".", true)[1]


static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"asset_keys_bad_format", "format must be \"boko.asset_keys\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"asset_keys_bad_schema", "unsupported schema_version"))
	var keys_v: Variant = d.get("keys", null)
	if typeof(keys_v) != TYPE_ARRAY:
		return Result.failure(BokoError.make(&"asset_keys_bad_value", "keys must be an array"))
	var table := AssetKeyTable.new()
	var keys: Array = keys_v
	for i: int in range(keys.size()):
		var item_v: Variant = keys[i]
		if typeof(item_v) != TYPE_DICTIONARY:
			return _bad(i, "entry must be an object")
		var item: Dictionary = item_v
		var key_v: Variant = item.get("key", null)
		var kind_v: Variant = item.get("kind", null)
		var source_v: Variant = item.get("source", null)
		if typeof(key_v) != TYPE_STRING or typeof(kind_v) != TYPE_STRING or typeof(source_v) != TYPE_STRING:
			return _bad(i, "key, kind and source are required strings")
		var key: String = key_v
		var kind: String = kind_v
		var source: String = source_v
		if not is_asset_key(key):
			return _bad(i, "key does not match ^core\\.[a-z0-9_]+(\\.[a-z0-9_]+)+$")
		if not KINDS.has(kind) or kind_of_key(key) != kind:
			return _bad(i, "kind must be one of KINDS and equal the second key segment")
		var is_proc: bool = source.begins_with(PROCEDURAL_PREFIX) and source.length() > PROCEDURAL_PREFIX.length()
		var is_res: bool = source.begins_with(RES_PREFIX) and source.length() > RES_PREFIX.length()
		if not is_proc and not is_res:
			return _bad(i, "source must be procedural:<key> or a res:// path")
		var msd_v: Variant = item.get("module_scene_dependency", false)
		if typeof(msd_v) != TYPE_BOOL:
			return _bad(i, "module_scene_dependency must be a bool")
		var msd: bool = msd_v
		if msd and not is_res:
			return _bad(i, "module_scene_dependency is only allowed for res:// sources")
		if table._entries.has(key):
			return Result.failure(BokoError.make(&"asset_keys_duplicate", "duplicate asset key", "", {"key": key}))
		table._order.append(key)
		table._entries[key] = {"kind": kind, "source": source, "module_scene_dependency": msd}
	return Result.success(table)


static func _bad(index: int, why: String) -> Result:
	return Result.failure(BokoError.make(&"asset_keys_bad_value", why, "", {"index": index}))


func has_key(key: String) -> bool:
	return _entries.has(key)


func size() -> int:
	return _order.size()


func keys() -> PackedStringArray:
	return _order.duplicate()


## 없으면 "".
func get_source(key: String) -> String:
	if not _entries.has(key):
		return ""
	var e: Dictionary = _entries[key]
	return e["source"]


func get_kind(key: String) -> String:
	if not _entries.has(key):
		return ""
	var e: Dictionary = _entries[key]
	return e["kind"]


func is_procedural(key: String) -> bool:
	return get_source(key).begins_with(PROCEDURAL_PREFIX)


func is_module_scene_dependency(key: String) -> bool:
	if not _entries.has(key):
		return false
	var e: Dictionary = _entries[key]
	return e["module_scene_dependency"]


## 모듈 씬이 ext_resource로 직접 참조해도 되는 Core 경로(res://) 목록 — 표 순서.
func module_scene_dependency_paths() -> PackedStringArray:
	var out := PackedStringArray()
	for key: String in _order:
		if is_module_scene_dependency(key):
			out.append(get_source(key))
	return out


func to_dict() -> Dictionary:
	var arr: Array = []
	for key: String in _order:
		var e: Dictionary = _entries[key]
		var item: Dictionary = {"key": key, "kind": e["kind"], "source": e["source"]}
		if e["module_scene_dependency"]:
			item["module_scene_dependency"] = true
		arr.append(item)
	return {"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "keys": arr}
