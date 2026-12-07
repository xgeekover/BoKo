class_name MechanicRegistry
extends RefCounted
## 타일·오브젝트 규칙 표(DATA_MODEL §6 — Core 18종, `core/data/mechanics/mechanics.json`). P3-B 구현.
## 공개 API = CODING_ENGINE v0.4.1 §8.2(Queen D-057 CR-17 — BlockRegistry와 같은 꼴). 부팅 때 CompositionRoot가 mechanics.json을
## register_catalog로 등록하고 freeze한다(실패 = boot_errors). 정의 하나의 규칙 = MechanicDefinition(MD-1~MD-12),
## 카탈로그 규칙(MR-1~MR-5 — 아래)은 여기서. 실패 코드: catalog_bad_format · mechanic_def_invalid · mechanic_duplicate · registry_frozen.
##
## MR-1 format = boko.mechanics, schema_version 지원 범위 · MR-2 tiles 원소는 kind tile, entities 원소는 kind entity ·
## MR-3 mechanic_id는 tiles·entities 합쳐 유일 · MR-4 default_legend = 한 글자(공백 아님) → 이 카탈로그의 tile ·
## MR-5 entity의 allowed_tiles는 이 카탈로그(또는 이미 등록된)의 tile.

const FORMAT: String = "boko.mechanics"

var _frozen: bool = false
var _by_id: Dictionary = {}                     # StringName → MechanicDefinition
var _tiles: Array[MechanicDefinition] = []      # 등록 순서
var _entities: Array[MechanicDefinition] = []
var _legend: Dictionary = {}                    # 글자(String) → tile id(String)


## boko.mechanics 전체 — 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무)
func register_catalog(catalog: Dictionary) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "mechanic registry is frozen")
	if catalog.get("format", null) != FORMAT:
		return Result.failure_code(&"catalog_bad_format", "format must be \"boko.mechanics\"", "", {"rule": "MR-1"})
	var sv: Variant = catalog.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"catalog_bad_format", "unsupported boko.mechanics schema_version", "", {"rule": "MR-1"})
	var parsed: Array[MechanicDefinition] = []
	var seen: Dictionary = {}
	for section: String in ["tiles", "entities"]:
		var arr: Variant = catalog.get(section, null)
		if typeof(arr) != TYPE_ARRAY:
			return Result.failure_code(&"catalog_bad_format", "%s must be an array" % section, "", {"rule": "MR-2"})
		for item: Variant in (arr as Array):
			if typeof(item) != TYPE_DICTIONARY:
				return Result.failure_code(&"mechanic_def_invalid", "%s must hold objects" % section, "", {"rule": "MR-2"})
			var r: Result = MechanicDefinition.from_dict(item)
			if not r.ok:
				return r
			var def: MechanicDefinition = r.value
			if def.kind != (&"tile" if section == "tiles" else &"entity"):
				return Result.failure_code(&"mechanic_def_invalid", "mechanic %s is listed under %s" % [def.mechanic_id, section],
						"", {"mechanic_id": String(def.mechanic_id), "rule": "MR-2"})
			if seen.has(def.mechanic_id) or _by_id.has(def.mechanic_id):
				return Result.failure_code(&"mechanic_duplicate", "mechanic %s appears twice" % def.mechanic_id, "",
						{"mechanic_id": String(def.mechanic_id), "rule": "MR-3"})
			seen[def.mechanic_id] = def
			parsed.append(def)
	var lv: Variant = catalog.get("default_legend", {})
	if typeof(lv) != TYPE_DICTIONARY:
		return Result.failure_code(&"catalog_bad_format", "default_legend must be an object", "", {"rule": "MR-4"})
	var legend: Dictionary = {}
	for ch: Variant in (lv as Dictionary).keys():
		var c: String = String(ch)
		var tid: Variant = (lv as Dictionary)[ch]
		if c.length() != 1 or c == " " or typeof(tid) != TYPE_STRING or not _is_tile(StringName(tid), seen):
			return Result.failure_code(&"catalog_bad_format", "default_legend %s must map one character to a tile" % c, "",
					{"rule": "MR-4", "char": c})
		legend[c] = String(tid)
	for def: MechanicDefinition in parsed:
		for t: StringName in def.allowed_tiles:
			if not _is_tile(t, seen):
				return Result.failure_code(&"mechanic_def_invalid", "mechanic %s allows unknown tile %s" % [def.mechanic_id, t],
						"", {"mechanic_id": String(def.mechanic_id), "rule": "MR-5"})
	for def: MechanicDefinition in parsed:
		_add(def)
	_legend.merge(legend, true)
	return Result.success(parsed.size())


## 정의 1개 등록(카탈로그 교차 규칙 MR-4·MR-5는 register_catalog만 본다)
func register(def: MechanicDefinition) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "mechanic registry is frozen")
	if def == null or def.mechanic_id == &"" or not MechanicDefinition.KINDS.has(def.kind):
		return Result.failure_code(&"mechanic_def_invalid", "mechanic definition is missing an id or kind", "", {"rule": "MD-1"})
	if _by_id.has(def.mechanic_id):
		return Result.failure_code(&"mechanic_duplicate", "mechanic %s is already registered" % def.mechanic_id, "",
				{"mechanic_id": String(def.mechanic_id), "rule": "MR-3"})
	_add(def)
	return Result.success(def)


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_mechanic(mechanic_id: StringName) -> bool:
	return _by_id.has(mechanic_id)


## 없으면 null
func get_mechanic(mechanic_id: StringName) -> MechanicDefinition:
	return _by_id.get(mechanic_id, null) as MechanicDefinition


func get_tiles() -> Array[MechanicDefinition]:
	return _tiles.duplicate()


func get_entities() -> Array[MechanicDefinition]:
	return _entities.duplicate()


## DATA_MODEL §6.1 default_legend(글자 → tile id) — 사본
func get_default_legend() -> Dictionary:
	return _legend.duplicate()


func _add(def: MechanicDefinition) -> void:
	_by_id[def.mechanic_id] = def
	if def.kind == &"tile":
		_tiles.append(def)
	else:
		_entities.append(def)


func _is_tile(tile_id: StringName, pending: Dictionary) -> bool:
	var def: MechanicDefinition = pending.get(tile_id, _by_id.get(tile_id, null)) as MechanicDefinition
	return def != null and def.kind == &"tile"
