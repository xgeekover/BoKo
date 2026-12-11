class_name StageRules
extends RefCounted
## G7 스테이지 규칙·메커닉(MODULE_SYSTEM §3.4.6·§3.9·§3.10, DATA_MODEL §7.3~§7.12) — domain, 파일·엔진 API 없음. P4-M.
## 스테이지 하나의 **내용 규칙을 끝까지 모아**(FULL P-5) SchemaIssue 목록으로 돌려준다(코드 = §3.4 이름, json_path = $.…).
## 규칙을 다시 구현하지 않는 곳: 프로그램 = ProgramValidator(게임과 같은 함수 — CODING_ENGINE §4.1), 한도 = ExecutionLimits.merge,
## 구름 발판 = TimedPlatformRule.is_solid(TP-8), 목표 선충족 = BoardSimulation.from_stage(…).evaluate_goals()(§2.8 — 실행 없이).
## 표현 값 목록·학습 분류는 CoreCatalogIndex(없으면 대조 생략). min_core = manifest minimum_core_version(VERSION_FEATURE_TOO_NEW).
## 배경 씬·음악 AssetRef(꼴·존재)는 G5 — ModuleValidator가 본다.

const BOARD_MAX: int = 16
const BOARD_SOFT_MAX: int = 12               # D-038 콘텐츠 기본안 — 넘으면 경고
const HEIGHT_MAX: int = 9
const ENTITY_MAX: int = 128
const LEVEL_MIN: int = 1
const LEVEL_MAX: int = 5
const INVENTORY_ITEMS: Array[String] = ["gem", "coin", "key", "package"]
const RESOURCES: Array[String] = ["fuel"]
const GOAL_ENTITY_TYPES: Dictionary = {
	"collect_all": ["gem", "coin", "key", "package", "fuel_cell"],
	"collect_count": ["gem", "coin", "key", "package", "fuel_cell"],
	"activate_all": ["device", "switch"],
}
const DELIVER_ITEMS: Array[String] = ["package", "gem", "key"]
const GOAL_EVALUATE: Array[String] = ["on_program_end", "on_goals_met"]
const ADVANCE_ON: Array[String] = ["tap", "block_added", "run_started", "run_finished", "stage_succeeded"]
const FUNCTION_BLOCKS: Array[String] = ["function_define", "function_call"]
const SOLUTION_ID_CHARS: String = "abcdefghijklmnopqrstuvwxyz0123456789_"
const FOG_MIN: int = 1
const FOG_MAX: int = 16
## StagePresentation 알려진 키(DATA_MODEL §7.12 — v0.7.12 fog_reveal)
const PRESENTATION_KEYS: Array[String] = ["camera_preset", "backdrop_scene", "music", "theme_override", "fog_radius", "fog_reveal"]

var _mechanics: MechanicRegistry
var _blocks: BlockRegistry
var _catalogs: CoreCatalogIndex
var _min_core: SemVer
var _issues: Array[SchemaIssue] = []
# 판독한 보드(다른 규칙이 쓴다)
var _size: Vector2i = Vector2i.ZERO
var _board_ok: bool = false
var _tiles: Dictionary = {}                  # Vector2i → tile id(String)
var _entities_by_id: Dictionary = {}         # id → {type, cell, state, params, def}
var _cell_entity: Dictionary = {}            # Vector2i → id
var _palette_blocks: PackedStringArray = PackedStringArray()


func _init(mechanics: MechanicRegistry, blocks: BlockRegistry, catalogs: CoreCatalogIndex, min_core: SemVer) -> void:
	_mechanics = mechanics
	_blocks = blocks
	_catalogs = catalogs
	_min_core = min_core


## 스테이지 하나 검사. 같은 객체로 여러 번 불러도 된다(부를 때마다 비운다).
func check(stage: StageDefinition) -> Array[SchemaIssue]:
	_issues = []
	_size = Vector2i.ZERO
	_board_ok = false
	_tiles = {}
	_entities_by_id = {}
	_cell_entity = {}
	_palette_blocks = PackedStringArray()
	if stage == null or _mechanics == null:
		return _issues
	var d: Dictionary = stage.to_dict()
	var level: int = _check_learning(d)
	_check_board(d)
	_check_entities(d)
	_check_actor(d)
	_check_goals(d)
	_check_palette(d, stage, level)
	_check_par(d)
	_check_hints(d, stage)
	_check_limits(stage)
	_check_resource_rules(d)
	_check_solutions(d, stage)
	_check_presentation(d)
	_check_tutorial(d)
	if SchemaIssue.count_errors(_issues) == 0:
		_check_presatisfied(stage)
	return _issues


# ---------------------------------------------------------------------------------------------- learning
func _check_learning(d: Dictionary) -> int:
	var lv: Variant = d.get("learning", null)
	if typeof(lv) != TYPE_DICTIONARY:
		return LEVEL_MAX
	var l: Dictionary = lv
	var level: int = LEVEL_MAX
	if l.has("level"):
		var v: Variant = l["level"]
		if not Ids.is_json_int(v):
			_err(&"STAGE_NOT_INTEGER", "$.learning.level", "expected integer, got %s" % str(v), {"value": v})
		elif Ids.to_json_int(v) < LEVEL_MIN or Ids.to_json_int(v) > LEVEL_MAX:
			_bad_value("$.learning.level", "level in 1..5", v)
		else:
			level = Ids.to_json_int(v)
	var cv: Variant = l.get("concepts", [])
	if typeof(cv) != TYPE_ARRAY:
		_err(&"STAGE_WRONG_TYPE", "$.learning.concepts", "expected array, got %s" % SchemaReader.json_type_name(cv))
	else:
		for i: int in range((cv as Array).size()):
			var c: Variant = (cv as Array)[i]
			if typeof(c) != TYPE_STRING or not _is_category(String(c)):
				_bad_value("$.learning.concepts[%d]" % i, "learning category", c)
	return level


func _is_category(name: String) -> bool:
	if _catalogs != null and not _catalogs.learning_categories().is_empty():
		return _catalogs.is_learning_category(name)
	return ModuleManifest.LEARNING_CATEGORIES.has(name)


# ---------------------------------------------------------------------------------------------- board
func _check_board(d: Dictionary) -> void:
	var bv: Variant = d.get("board", null)
	if typeof(bv) != TYPE_DICTIONARY:
		return   # 필수 객체 누락·타입은 G2(StageDefinition.parse)
	var b: Dictionary = bv
	var sz: Variant = b.get("size", null)
	if typeof(sz) != TYPE_ARRAY or (sz as Array).size() != 2 or not Ids.is_json_int(sz[0]) or not Ids.is_json_int(sz[1]):
		_err(&"STAGE_BOARD_SHAPE", "$.board.size", "board.size must be [w, d] integers", {"value": sz})
		return
	var w: int = Ids.to_json_int(sz[0])
	var dd: int = Ids.to_json_int(sz[1])
	if w < 1 or dd < 1 or w > BOARD_MAX or dd > BOARD_MAX:
		_bad_value("$.board.size", "board 1x1..16x16", sz)
		return
	if w > BOARD_SOFT_MAX or dd > BOARD_SOFT_MAX:
		_issues.append(SchemaIssue.warning(&"STAGE_BAD_VALUE", "$.board.size",
				"board %dx%d exceeds the content default 12x12 (D-038)" % [w, dd], {"value": sz}))
	_size = Vector2i(w, dd)
	var legend: Dictionary = _mechanics.get_default_legend()
	var lv: Variant = b.get("legend", {})
	if lv != null and typeof(lv) != TYPE_DICTIONARY:
		_err(&"STAGE_WRONG_TYPE", "$.board.legend", "expected object, got %s" % SchemaReader.json_type_name(lv))
	elif typeof(lv) == TYPE_DICTIONARY:
		var keys: Array = (lv as Dictionary).keys()
		keys.sort()
		for k: Variant in keys:
			var ks: String = String(k)
			var at: String = "$.board.legend.%s" % ks
			if ks.length() != 1 or ks.strip_edges() != ks:
				_err(&"STAGE_UNKNOWN_LEGEND_CHAR", at, "legend key \"%s\" must be one non-space character" % ks, {"char": ks})
				continue
			var tv: Variant = (lv as Dictionary)[k]
			var tdef: MechanicDefinition = _mechanics.get_mechanic(StringName(str(tv))) if typeof(tv) == TYPE_STRING else null
			if tdef == null or tdef.kind != &"tile":
				_err(&"STAGE_UNKNOWN_MECHANIC", at, "unknown tile mechanic \"%s\"" % str(tv), {"kind": "tile", "id": str(tv)})
				continue
			_check_since(tdef.mechanic_id, tdef.since_core, "mechanic", at)
			legend[ks] = String(tv)
	var rows: Variant = b.get("tiles", null)
	if typeof(rows) != TYPE_ARRAY:
		_err(&"STAGE_BOARD_SHAPE", "$.board.tiles", "board.tiles must be an array of %d rows" % dd, {"expected_rows": dd})
		return
	var shape_ok: bool = true
	if (rows as Array).size() != dd:
		_err(&"STAGE_BOARD_SHAPE", "$.board.tiles", "board has %d rows, expected %d" % [(rows as Array).size(), dd],
				{"rows": (rows as Array).size(), "expected": dd})
		shape_ok = false
	var used_tiles: Dictionary = {}
	for z: int in range((rows as Array).size()):
		var line: Variant = (rows as Array)[z]
		var at_row: String = "$.board.tiles[%d]" % z
		if typeof(line) != TYPE_STRING:
			_err(&"STAGE_WRONG_TYPE", at_row, "expected string, got %s" % SchemaReader.json_type_name(line))
			shape_ok = false
			continue
		var s: String = line
		if s.length() != w:
			_err(&"STAGE_BOARD_SHAPE", at_row, "board row %d has length %d, expected %d" % [z, s.length(), w],
					{"row": z, "length": s.length(), "expected": w})
			shape_ok = false
		for x: int in range(s.length()):
			var ch: String = s[x]
			if not legend.has(ch):
				_err(&"STAGE_UNKNOWN_LEGEND_CHAR", at_row, "tile char \"%s\" at [%d,%d] is not in legend" % [ch, x, z],
						{"char": ch, "cell": [x, z]})
				shape_ok = false
				continue
			var tid: String = String(legend[ch])
			var tdef2: MechanicDefinition = _mechanics.get_mechanic(StringName(tid))
			if tdef2 == null or tdef2.kind != &"tile":
				_err(&"STAGE_UNKNOWN_MECHANIC", at_row, "unknown tile mechanic \"%s\"" % tid, {"kind": "tile", "id": tid})
				shape_ok = false
				continue
			used_tiles[tid] = tdef2
			if x < w and z < dd:
				_tiles[Vector2i(x, z)] = tid
	for tid2: Variant in used_tiles.keys():
		var td: MechanicDefinition = used_tiles[tid2]
		_check_since(td.mechanic_id, td.since_core, "mechanic", "$.board.tiles")
	var hv: Variant = b.get("heights", null)
	if hv != null:
		if typeof(hv) != TYPE_ARRAY or (hv as Array).size() != dd:
			_err(&"STAGE_BOARD_SHAPE", "$.board.heights", "board.heights must have %d rows" % dd, {"expected": dd})
			shape_ok = false
		else:
			for z2: int in range(dd):
				var hl: Variant = (hv as Array)[z2]
				if typeof(hl) != TYPE_STRING or String(hl).length() != w:
					_err(&"STAGE_BOARD_SHAPE", "$.board.heights[%d]" % z2, "board.heights row %d must have %d digits" % [z2, w],
							{"row": z2, "expected": w})
					shape_ok = false
					continue
				for x2: int in range(w):
					var hc: String = String(hl)[x2]
					if not hc.is_valid_int() or hc.to_int() < 0 or hc.to_int() > HEIGHT_MAX:
						_err(&"STAGE_BOARD_SHAPE", "$.board.heights[%d]" % z2, "board.heights must be digits 0..9", {"row": z2})
						shape_ok = false
						break
	_board_ok = shape_ok


func _on_board(cell: Vector2i) -> bool:
	return _size != Vector2i.ZERO and GridMath.in_bounds(cell, _size)


## Cell 꼴 [x, z] 정수 둘 → Vector2i, 아니면 null
static func _cell(v: Variant) -> Variant:
	if typeof(v) != TYPE_ARRAY or (v as Array).size() != 2 or not Ids.is_json_int(v[0]) or not Ids.is_json_int(v[1]):
		return null
	return Vector2i(Ids.to_json_int(v[0]), Ids.to_json_int(v[1]))


## 칸 확인: 꼴이 틀리면 STAGE_WRONG_TYPE, 보드 밖이면 STAGE_CELL_OUT_OF_BOARD(보드 크기를 알 때만). 쓸 수 있으면 Vector2i
func _board_cell(v: Variant, at: String) -> Variant:
	var c: Variant = _cell(v)
	if c == null:
		_err(&"STAGE_WRONG_TYPE", at, "expected cell [x, z], got %s" % str(v), {"value": v})
		return null
	if _size == Vector2i.ZERO:
		return null
	if not GridMath.in_bounds(c, _size):
		var cc: Vector2i = c
		_err(&"STAGE_CELL_OUT_OF_BOARD", at, "cell [%d,%d] is outside the %dx%d board" % [cc.x, cc.y, _size.x, _size.y],
				{"cell": [cc.x, cc.y]})
		return null
	return c


# ---------------------------------------------------------------------------------------------- entities
func _check_entities(d: Dictionary) -> void:
	var ev: Variant = d.get("entities", [])
	if ev == null:
		return
	if typeof(ev) != TYPE_ARRAY:
		_err(&"STAGE_WRONG_TYPE", "$.entities", "expected array, got %s" % SchemaReader.json_type_name(ev))
		return
	var list: Array = ev
	if list.size() > ENTITY_MAX:
		_bad_value("$.entities", "at most 128 entities", list.size())
	var used_types: Dictionary = {}
	for i: int in range(list.size()):
		var at: String = "$.entities[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			_err(&"STAGE_WRONG_TYPE", at, "expected object, got %s" % SchemaReader.json_type_name(list[i]))
			continue
		var e: Dictionary = list[i]
		var eid: String = str(e.get("id", ""))
		if typeof(e.get("id", null)) != TYPE_STRING:
			_err(&"STAGE_MISSING_FIELD" if not e.has("id") else &"STAGE_WRONG_TYPE", at + ".id", "entity id must be a string")
			continue
		if not Ids.is_entity_id(eid) or eid == Ids.ACTOR_ENTITY_ID:
			_bad_value(at + ".id", "entity id ^[a-z][a-z0-9_]*$, not \"boko\"", eid)
			continue
		if _entities_by_id.has(eid):
			_err(&"ID_DUPLICATE", at + ".id", "duplicate id \"%s\" in stage entities" % eid, {"id": eid, "scope": "entities"})
			continue
		var tname: String = str(e.get("type", ""))
		var def: MechanicDefinition = _mechanics.get_mechanic(StringName(tname)) if typeof(e.get("type", null)) == TYPE_STRING else null
		if def == null or def.kind != &"entity":
			_err(&"STAGE_UNKNOWN_MECHANIC", at + ".type", "unknown entity mechanic \"%s\"" % tname, {"kind": "entity", "id": tname})
			continue
		used_types[tname] = def
		var rec: Dictionary = {"type": tname, "cell": null, "state": String(def.default_state), "params": def.param_defaults(),
				"def": def, "index": i}
		_entities_by_id[eid] = rec
		var cv: Variant = _board_cell(e.get("cell", null), at + ".cell")
		if cv != null:
			var cell: Vector2i = cv
			rec["cell"] = cell
			if _cell_entity.has(cell):
				_err(&"STAGE_CELL_OCCUPIED", at + ".cell", "cell [%d,%d] already holds \"%s\"" % [cell.x, cell.y, _cell_entity[cell]],
						{"cell": [cell.x, cell.y], "other": _cell_entity[cell]})
			else:
				_cell_entity[cell] = eid
			if _tiles.has(cell) and not def.allowed_tiles.has(StringName(String(_tiles[cell]))):
				_err(&"STAGE_ENTITY_TILE_NOT_ALLOWED", at + ".cell", "%s cannot be placed on tile \"%s\"" % [tname, _tiles[cell]],
						{"type": tname, "tile": _tiles[cell]})
		_check_entity_params(e, def, rec, at)
		if e.has("state"):
			if def.cycle != null:
				_err(&"STAGE_BAD_ENTITY_STATE", at + ".state", "state \"%s\" is not valid for %s (derived from tick)" % [
						str(e["state"]), tname], {"state": e["state"], "type": tname})
			elif typeof(e["state"]) != TYPE_STRING or not def.states.has(StringName(String(e["state"]))):
				_err(&"STAGE_BAD_ENTITY_STATE", at + ".state", "state \"%s\" is not valid for %s" % [str(e["state"]), tname],
						{"state": e["state"], "type": tname})
			else:
				rec["state"] = String(e["state"])
	for t: Variant in used_types.keys():
		var md: MechanicDefinition = used_types[t]
		_check_since(md.mechanic_id, md.since_core, "mechanic", "$.entities")
	_check_links()


## 메커닉 params(DATA_MODEL §6.2 InputParam 형식) — 없는 이름·타입·범위·값 목록. timed_platform 확정 범위(TPV-2: solid_ticks < period,
## phase < period — 퇴화 발판 거부)
func _check_entity_params(e: Dictionary, def: MechanicDefinition, rec: Dictionary, at: String) -> void:
	var pv: Variant = e.get("params", {})
	if pv == null:
		return
	if typeof(pv) != TYPE_DICTIONARY:
		_err(&"STAGE_BAD_ENTITY_PARAM", at + ".params", "param \"params\" of %s: must be an object" % def.mechanic_id,
				{"type": String(def.mechanic_id)})
		return
	var params: Dictionary = rec["params"]
	var spec_by_name: Dictionary = {}
	for p: Variant in def.params:
		if typeof(p) == TYPE_DICTIONARY:
			spec_by_name[str((p as Dictionary).get("name", ""))] = p
	var keys: Array = (pv as Dictionary).keys()
	keys.sort()
	for k: Variant in keys:
		var name: String = String(k)
		var v: Variant = (pv as Dictionary)[k]
		var pat: String = "%s.params.%s" % [at, name]
		if not spec_by_name.has(name):
			_param_err(pat, def, name, "unknown param")
			continue
		var spec: Dictionary = spec_by_name[name]
		var why: String = _param_value_error(spec, v)
		if not why.is_empty():
			_param_err(pat, def, name, why)
			continue
		params[name] = Ids.to_json_int(v) if String(spec.get("type", "")) == "int" else v
	if def.cycle != null:
		var period: int = int(params.get("period", TimedPlatformRule.DEFAULT_PERIOD))
		var on: int = int(params.get("solid_ticks", TimedPlatformRule.DEFAULT_SOLID_TICKS))
		var phase: int = int(params.get("phase", TimedPlatformRule.DEFAULT_PHASE))
		if on >= period:
			_param_err(at + ".params.solid_ticks", def, "solid_ticks", "must be 1..period-1 (got %d, period %d)" % [on, period])
		if phase >= period:
			_param_err(at + ".params.phase", def, "phase", "must be 0..period-1 (got %d, period %d)" % [phase, period])


func _param_value_error(spec: Dictionary, v: Variant) -> String:
	match String(spec.get("type", "")):
		"int":
			if not Ids.is_json_int(v):
				return "must be an integer"
			var n: int = Ids.to_json_int(v)
			if spec.has("min") and n < int(spec["min"]):
				return "must be >= %d" % int(spec["min"])
			if spec.has("max") and n > int(spec["max"]):
				return "must be <= %d" % int(spec["max"])
		"bool":
			if typeof(v) != TYPE_BOOL:
				return "must be a boolean"
		"enum":
			if typeof(v) != TYPE_STRING or not (spec.get("values", []) as Array).has(v):
				return "must be one of %s" % str(spec.get("values", []))
		"text":
			if typeof(v) != TYPE_STRING:
				return "must be a string"
		"entity_list":
			if typeof(v) != TYPE_ARRAY:
				return "must be an array of entity ids"
			for item: Variant in (v as Array):
				if typeof(item) != TYPE_STRING:
					return "must be an array of entity ids"
		"item_list":
			if typeof(v) != TYPE_ARRAY:
				return "must be an array of items"
			for item2: Variant in (v as Array):
				if typeof(item2) != TYPE_STRING or not (spec.get("values", []) as Array).has(item2):
					return "items must be one of %s" % str(spec.get("values", []))
		"ns_id":
			if typeof(v) != TYPE_STRING or (not (v as String).is_empty() and not Ids.is_ns_id(v)):
				return "must be a <module_id>.<local_id>"
		"loc_key":
			if typeof(v) != TYPE_STRING or (not (v as String).is_empty() and not SchemaReader.is_loc_key(v)):
				return "must be a localization key"
	return ""


func _param_err(at: String, def: MechanicDefinition, name: String, rule: String) -> void:
	_err(&"STAGE_BAD_ENTITY_PARAM", at, "param \"%s\" of %s: %s" % [name, def.mechanic_id, rule],
			{"type": String(def.mechanic_id), "param": name, "rule": rule})


func _check_links() -> void:
	var ids: Array = _entities_by_id.keys()
	ids.sort()
	for id: Variant in ids:
		var rec: Dictionary = _entities_by_id[id]
		var def: MechanicDefinition = rec["def"]
		if def.link == null or not bool((def.link as Dictionary).get("emits_links", false)):
			continue
		var links: Variant = (rec["params"] as Dictionary).get("links", [])
		if typeof(links) != TYPE_ARRAY:
			continue
		for j: int in range((links as Array).size()):
			var target: String = str((links as Array)[j])
			var at: String = "$.entities[%d].params.links[%d]" % [int(rec["index"]), j]
			if not _entities_by_id.has(target):
				_err(&"STAGE_BAD_LINK", at, "link target \"%s\" does not exist" % target, {"target": target})
				continue
			var tdef: MechanicDefinition = (_entities_by_id[target] as Dictionary)["def"]
			if tdef.link == null or not bool((tdef.link as Dictionary).get("accepts_links", false)):
				_err(&"STAGE_BAD_LINK", at, "link target \"%s\" does not accept links" % target, {"target": target})


# ---------------------------------------------------------------------------------------------- actor
func _check_actor(d: Dictionary) -> void:
	var av: Variant = d.get("actor", null)
	if typeof(av) != TYPE_DICTIONARY:
		return
	var a: Dictionary = av
	var sv: Variant = a.get("start", null)
	if typeof(sv) != TYPE_DICTIONARY:
		_err(&"STAGE_MISSING_FIELD" if sv == null else &"STAGE_WRONG_TYPE", "$.actor.start", "actor.start must be an object")
	else:
		var start: Dictionary = sv
		if not Dir.is_code(str(start.get("facing", ""))):
			_bad_value("$.actor.start.facing", "facing in N|E|S|W", start.get("facing", null))
		var cv: Variant = _board_cell(start.get("cell", null), "$.actor.start.cell")
		if cv != null:
			_check_start_cell(cv)
	var iv: Variant = a.get("inventory", {})
	if typeof(iv) == TYPE_DICTIONARY:
		for k: Variant in (iv as Dictionary).keys():
			var n: Variant = (iv as Dictionary)[k]
			if not INVENTORY_ITEMS.has(String(k)) or not Ids.is_json_int(n) or Ids.to_json_int(n) < 0:
				_bad_value("$.actor.inventory.%s" % String(k), "item in gem|coin|key|package, count >= 0", n)
	elif iv != null:
		_err(&"STAGE_WRONG_TYPE", "$.actor.inventory", "expected object, got %s" % SchemaReader.json_type_name(iv))


## 시작 칸: 틱 0 유효 속성 passable·hazard none(구름 발판은 틱 0에 solid인 것만 — TP-6), 수집형 아닌 엔티티·coin 금지
func _check_start_cell(cell: Vector2i) -> void:
	var at: String = "$.actor.start.cell"
	var tid: String = String(_tiles.get(cell, ""))
	var ent_id: String = String(_cell_entity.get(cell, ""))
	var props: Dictionary = MechanicDefinition.PROP_DEFAULTS.duplicate()
	var tdef: MechanicDefinition = _mechanics.get_mechanic(StringName(tid)) if not tid.is_empty() else null
	if tdef != null:
		props.merge(tdef.properties, true)
	if not ent_id.is_empty():
		var rec: Dictionary = _entities_by_id[ent_id]
		var def: MechanicDefinition = rec["def"]
		if def.cycle != null:
			if TimedPlatformRule.is_solid(rec["params"], 0):
				props = MechanicDefinition.PROP_DEFAULTS.duplicate()   # 틱 0 solid 발판 = 밟을 수 있는 땅
			else:
				_err(&"STAGE_ACTOR_START_INVALID", at, "actor cannot start on a gone %s at [%d,%d] (tick 0)" % [def.mechanic_id,
						cell.x, cell.y], {"tile": tid, "entity": ent_id})
				return
		elif def.collect == null or String((def.collect as Dictionary).get("mode", "")) == "enter":
			_err(&"STAGE_CELL_OCCUPIED", at, "cell [%d,%d] already holds \"%s\"" % [cell.x, cell.y, ent_id],
					{"cell": [cell.x, cell.y], "other": ent_id})
	if tdef != null and (not bool(props.get("passable", true)) or String(props.get("hazard", "none")) != "none"):
		_err(&"STAGE_ACTOR_START_INVALID", at, "actor cannot start on %s at [%d,%d]" % [tid, cell.x, cell.y], {"tile": tid})


# ---------------------------------------------------------------------------------------------- goals
func _check_goals(d: Dictionary) -> void:
	var gv: Variant = d.get("goals", null)
	if typeof(gv) != TYPE_DICTIONARY:
		return
	var g: Dictionary = gv
	if g.has("mode") and str(g["mode"]) != "all":
		_bad_value("$.goals.mode", "mode in [all]", g["mode"])
	if g.has("evaluate") and not GOAL_EVALUATE.has(str(g["evaluate"])):
		_bad_value("$.goals.evaluate", "evaluate in [on_program_end, on_goals_met]", g["evaluate"])
	var lv: Variant = g.get("list", null)
	if typeof(lv) != TYPE_ARRAY or (lv as Array).is_empty():
		_err(&"STAGE_GOAL_INVALID", "$.goals.list", "goal[0] list: at least one goal", {})
		return
	var list: Array = lv
	for i: int in range(list.size()):
		var at: String = "$.goals.list[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			_goal_err(i, at, "?", "must be an object")
			continue
		var goal: Dictionary = list[i]
		var t: String = str(goal.get("type", ""))
		if not StageEvaluator.KNOWN_GOAL_TYPES.has(StringName(t)):
			_goal_err(i, at + ".type", t, "unknown goal type")
			continue
		if goal.has("label_key") and goal["label_key"] != null and (typeof(goal["label_key"]) != TYPE_STRING
				or not SchemaReader.is_loc_key(goal["label_key"])):
			_goal_err(i, at + ".label_key", t, "label_key must be a localization key")
		match t:
			"reach":
				var cv: Variant = goal.get("cell", null)
				if cv != null:
					_board_cell(cv, at + ".cell")
			"collect_all", "collect_count":
				var et: String = str(goal.get("entity_type", ""))
				if not (GOAL_ENTITY_TYPES[t] as Array).has(et):
					_goal_err(i, at + ".entity_type", t, "entity_type must be one of %s" % str(GOAL_ENTITY_TYPES[t]))
					continue
				var n: int = _count_type(et, t)
				if t == "collect_all" and n == 0:
					_goal_err(i, at + ".entity_type", t, "no %s on the board" % et)
				if t == "collect_count":
					var c: Variant = goal.get("count", null)
					if not Ids.is_json_int(c) or Ids.to_json_int(c) < 1:
						_goal_err(i, at + ".count", t, "count must be an integer >= 1")
					elif Ids.to_json_int(c) > n:
						_goal_err(i, at + ".count", t, "count %d > %d %s on the board" % [Ids.to_json_int(c), n, et])
			"deliver":
				if not DELIVER_ITEMS.has(str(goal.get("item", ""))):
					_goal_err(i, at + ".item", t, "item must be one of %s" % str(DELIVER_ITEMS))
				var target: String = str(goal.get("to_entity_id", ""))
				if not _entities_by_id.has(target) or not _counts_for(target, "deliver"):
					_goal_err(i, at + ".to_entity_id", t, "to_entity_id \"%s\" is not an npc on the board" % target)
			"activate_all":
				var et2: String = str(goal.get("entity_type", ""))
				if not (GOAL_ENTITY_TYPES[t] as Array).has(et2):
					_goal_err(i, at + ".entity_type", t, "entity_type must be one of %s" % str(GOAL_ENTITY_TYPES[t]))
				elif _count_type(et2, t) == 0:
					_goal_err(i, at + ".entity_type", t, "no %s on the board" % et2)
				_check_goal_state(i, at, t, et2, goal)
			"entity_state":
				var eid: String = str(goal.get("entity_id", ""))
				if not _entities_by_id.has(eid) or not _counts_for(eid, "entity_state"):
					_goal_err(i, at + ".entity_id", t, "entity \"%s\" is not on the board" % eid)
				else:
					_check_goal_state(i, at, t, String((_entities_by_id[eid] as Dictionary)["type"]), goal)
			"resource_at_least":
				if str(goal.get("resource", "")) != "fuel":
					_goal_err(i, at + ".resource", t, "resource must be fuel")
				if not Ids.is_json_int(goal.get("amount", null)) or Ids.to_json_int(goal.get("amount", null)) < 0:
					_goal_err(i, at + ".amount", t, "amount must be an integer >= 0")
				var rr: Variant = d.get("resource_rules", null)
				if typeof(rr) != TYPE_DICTIONARY or typeof((rr as Dictionary).get("fuel", null)) != TYPE_DICTIONARY:
					_goal_err(i, at, t, "resource_rules.fuel is required")


func _check_goal_state(i: int, at: String, t: String, mechanic: String, goal: Dictionary) -> void:
	if not goal.has("state"):
		if t == "entity_state":
			_goal_err(i, at + ".state", t, "state is required")
		return
	var def: MechanicDefinition = _mechanics.get_mechanic(StringName(mechanic))
	if def != null and not def.states.has(StringName(str(goal["state"]))):
		_goal_err(i, at + ".state", t, "state \"%s\" is not a state of %s" % [str(goal["state"]), mechanic])


func _count_type(entity_type: String, goal_type: String) -> int:
	var n: int = 0
	for id: Variant in _entities_by_id.keys():
		var rec: Dictionary = _entities_by_id[id]
		if String(rec["type"]) == entity_type and (rec["def"] as MechanicDefinition).counts_for_goals.has(StringName(goal_type)):
			n += 1
	return n


func _counts_for(entity_id: String, goal_type: String) -> bool:
	var def: MechanicDefinition = (_entities_by_id[entity_id] as Dictionary)["def"]
	return def.counts_for_goals.has(StringName(goal_type))


func _goal_err(i: int, at: String, t: String, rule: String) -> void:
	_err(&"STAGE_GOAL_INVALID", at, "goal[%d] %s: %s" % [i, t, rule], {"goal_index": i, "type": t, "rule": rule})


# ---------------------------------------------------------------------------------------------- palette
func _check_palette(d: Dictionary, stage: StageDefinition, level: int) -> void:
	var pv: Variant = d.get("palette", null)
	if typeof(pv) != TYPE_DICTIONARY:
		return
	var p: Dictionary = pv
	var bv: Variant = p.get("blocks", null)
	if typeof(bv) != TYPE_ARRAY or (bv as Array).is_empty():
		_pal_err("$.palette.blocks", "blocks must be a non-empty array")
		return
	var seen: Dictionary = {}
	for i: int in range((bv as Array).size()):
		var at: String = "$.palette.blocks[%d]" % i
		var item: Variant = (bv as Array)[i]
		var bid: String = str(item)
		if typeof(item) != TYPE_STRING:
			_pal_err(at, "block id must be a string")
			continue
		if seen.has(bid):
			_pal_err(at, "duplicate block \"%s\"" % bid)
			continue
		seen[bid] = true
		_palette_blocks.append(bid)
		var def: BlockDefinition = _blocks.get_block(StringName(bid)) if _blocks != null else null
		if _blocks == null:
			continue
		if def == null:
			_pal_err(at, "unknown block \"%s\"" % bid)
			continue
		if not def.availability_enabled:
			_pal_err(at, "block \"%s\" is not enabled" % bid)
			continue
		_check_since(def.block_id, def.availability_since_core, "block", at)
		if def.level > level:
			_pal_err(at, "block \"%s\" level %d > stage learning.level %d" % [bid, def.level, level])
	var par_b: int = stage.par_blocks()
	var mb: Variant = p.get("max_blocks", null)
	if mb != null:
		if not Ids.is_json_int(mb):
			_err(&"STAGE_NOT_INTEGER", "$.palette.max_blocks", "expected integer, got %s" % str(mb), {"value": mb})
		elif Ids.to_json_int(mb) < par_b:
			_pal_err("$.palette.max_blocks", "max_blocks %d < par.blocks %d" % [Ids.to_json_int(mb), par_b])
	var bl: Variant = p.get("block_limits", {})
	if typeof(bl) == TYPE_DICTIONARY:
		for k: Variant in (bl as Dictionary).keys():
			if not seen.has(String(k)):
				_pal_err("$.palette.block_limits.%s" % String(k), "block_limits key \"%s\" is not in blocks" % String(k))
			elif not Ids.is_json_int((bl as Dictionary)[k]) or Ids.to_json_int((bl as Dictionary)[k]) < 0:
				_pal_err("$.palette.block_limits.%s" % String(k), "block limit must be an integer >= 0")
	var has_func: bool = seen.has("function_define") or seen.has("function_call")
	var has_var: bool = false
	for vb: String in PaletteSpec.VARIABLE_BLOCKS:
		if seen.has(vb):
			has_var = true
	for key: String in ["max_functions", "max_variables"]:
		var v: Variant = p.get(key, null)
		if v == null:
			continue
		if not Ids.is_json_int(v) or Ids.to_json_int(v) < 0 or Ids.to_json_int(v) > 8:
			_pal_err("$.palette.%s" % key, "%s must be 0..8" % key)
			continue
		var n: int = Ids.to_json_int(v)
		if key == "max_functions" and n > 0 and not (seen.has("function_define") and seen.has("function_call")):
			_pal_warn("$.palette.max_functions", "max_functions > 0 but function blocks are not in the palette")
		if key == "max_variables" and n > 0 and not has_var:
			_pal_warn("$.palette.max_variables", "max_variables > 0 but variable blocks are not in the palette")
	var pres: Variant = p.get("preset_variables", [])
	if typeof(pres) == TYPE_ARRAY:
		var maxv: int = Ids.to_json_int(p.get("max_variables", 2 if has_var else 0), 0)
		if (pres as Array).size() > maxv:
			_pal_warn("$.palette.preset_variables", "preset_variables %d > max_variables %d" % [(pres as Array).size(), maxv])
	var il: Variant = p.get("input_limits", {})
	if typeof(il) == TYPE_DICTIONARY:
		for k2: Variant in (il as Dictionary).keys():
			_check_input_limit(String(k2), (il as Dictionary)[k2], seen)
	if has_func and not (seen.has("function_define") and seen.has("function_call")):
		pass   # 정의만·호출만 있는 팔레트는 ProgramValidator가 프로그램 단위로 본다
	var pr: Result = PaletteSpec.from_dict(p)
	if not pr.ok and SchemaIssue.count_errors(_issues) == 0:
		_pal_err("$.palette", "palette: %s" % (pr.error.message if pr.error != null else "invalid"))


func _check_input_limit(key: String, v: Variant, seen: Dictionary) -> void:
	var at: String = "$.palette.input_limits.%s" % key
	var parts: PackedStringArray = key.split(".")
	if parts.size() != 2 or not seen.has(parts[0]):
		_pal_err(at, "input_limits key \"%s\" must be <block_id in blocks>.<input>" % key)
		return
	if _blocks == null:
		return
	var def: BlockDefinition = _blocks.get_block(StringName(parts[0]))
	var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(def, StringName(parts[1])) if def != null else null
	if ip == null or ip.type != &"int":
		_pal_err(at, "input \"%s\" is not an int input of %s" % [parts[1], parts[0]])
		return
	if typeof(v) != TYPE_DICTIONARY or not Ids.is_json_int((v as Dictionary).get("min", null)) \
			or not Ids.is_json_int((v as Dictionary).get("max", null)):
		_pal_err(at, "input limit must be {min:int, max:int}")
		return
	var lo: int = Ids.to_json_int((v as Dictionary)["min"])
	var hi: int = Ids.to_json_int((v as Dictionary)["max"])
	if lo > hi or (ip.min_value != null and lo < int(ip.min_value)) or (ip.max_value != null and hi > int(ip.max_value)):
		_pal_err(at, "input limit %d..%d outside the block range or min > max" % [lo, hi])


func _pal_err(at: String, rule: String) -> void:
	_err(&"STAGE_PALETTE_INVALID", at, "palette: %s" % rule, {"rule": rule})


func _pal_warn(at: String, rule: String) -> void:
	_issues.append(SchemaIssue.warning(&"STAGE_PALETTE_INCONSISTENT", at, "palette: %s" % rule, {"rule": rule}))


# ---------------------------------------------------------------------------------------------- par · hints
func _check_par(d: Dictionary) -> void:
	var pv: Variant = d.get("par", null)
	if typeof(pv) != TYPE_DICTIONARY:
		return
	var p: Dictionary = pv
	var b: Variant = p.get("blocks", null)
	if b == null:
		_err(&"STAGE_MISSING_FIELD", "$.par.blocks", "required field missing")
	elif not Ids.is_json_int(b):
		_err(&"STAGE_NOT_INTEGER", "$.par.blocks", "expected integer, got %s" % str(b), {"value": b})
	elif Ids.to_json_int(b) < 1:
		_bad_value("$.par.blocks", "par.blocks >= 1", b)
	var c: Variant = p.get("commands", null)
	if c != null and not Ids.is_json_int(c):
		_err(&"STAGE_NOT_INTEGER", "$.par.commands", "expected integer, got %s" % str(c), {"value": c})
	elif c != null and Ids.to_json_int(c) < 1:
		_bad_value("$.par.commands", "par.commands >= 1 or null", c)


func _check_hints(d: Dictionary, stage: StageDefinition) -> void:
	var hv: Variant = d.get("hints", null)
	if typeof(hv) != TYPE_ARRAY:
		return
	var list: Array = hv
	if list.is_empty() or list.size() > 3:
		_hint_err("$.hints", "1..3 hints required")
	var par_half: int = int(floor(stage.par_blocks() / 2.0))
	for i: int in range(list.size()):
		var at: String = "$.hints[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			_hint_err(at, "hint must be an object")
			continue
		var h: Dictionary = list[i]
		var lv: Variant = h.get("level", null)
		if not Ids.is_json_int(lv) or Ids.to_json_int(lv) != i + 1:
			_hint_err(at + ".level", "levels must be 1..n in order without gaps (got %s at index %d)" % [str(lv), i])
		if typeof(h.get("text_key", null)) != TYPE_STRING or not SchemaReader.is_loc_key(h["text_key"]):
			_hint_err(at + ".text_key", "text_key must be a localization key")
		var cells: Variant = h.get("highlight_cells", [])
		if typeof(cells) == TYPE_ARRAY:
			for j: int in range((cells as Array).size()):
				_board_cell((cells as Array)[j], "%s.highlight_cells[%d]" % [at, j])
		var hb: Variant = h.get("highlight_blocks", [])
		if typeof(hb) == TYPE_ARRAY:
			for j2: int in range((hb as Array).size()):
				if not _palette_blocks.has(str((hb as Array)[j2])):
					_hint_err("%s.highlight_blocks[%d]" % [at, j2], "highlight block \"%s\" is not in the palette" % str((hb as Array)[j2]))
		var rp: Variant = h.get("reveal_solution_prefix", 0)
		if not Ids.is_json_int(rp) or Ids.to_json_int(rp) < 0:
			_hint_err(at + ".reveal_solution_prefix", "reveal_solution_prefix must be an integer >= 0")
		elif Ids.to_json_int(rp) > 0 and (Ids.to_json_int(lv) != 3 or Ids.to_json_int(rp) > par_half):
			_hint_err(at + ".reveal_solution_prefix", "reveal_solution_prefix only on level 3 and <= floor(par.blocks/2) = %d" % par_half)
		var fc: Variant = h.get("for_failure_codes", [])
		if typeof(fc) == TYPE_ARRAY:
			for j3: int in range((fc as Array).size()):
				if not FailureCodes.is_known(StringName(str((fc as Array)[j3]))):
					_hint_err("%s.for_failure_codes[%d]" % [at, j3], "unknown failure code \"%s\"" % str((fc as Array)[j3]))


func _hint_err(at: String, rule: String) -> void:
	_err(&"STAGE_HINTS_INVALID", at, "hints: %s" % rule, {"rule": rule})


# ---------------------------------------------------------------------------------------------- limits · resources
func _check_limits(stage: StageDefinition) -> void:
	var r: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), stage.execution_limits)
	if not r.ok:
		var field: String = str(r.error.args.get("field", "")) if r.error != null else ""
		_err(&"STAGE_LIMITS_INVALID", "$.execution_limits.%s" % field if not field.is_empty() else "$.execution_limits",
				"execution_limits.%s %s" % [field, r.error.message if r.error != null else "invalid"],
				r.error.args.duplicate() if r.error != null else {})


func _check_resource_rules(d: Dictionary) -> void:
	var rr: Variant = d.get("resource_rules", null)
	var has_fuel_rule: bool = typeof(rr) == TYPE_DICTIONARY and typeof((rr as Dictionary).get("fuel", null)) == TYPE_DICTIONARY
	if rr != null and typeof(rr) != TYPE_DICTIONARY:
		_res_err("$.resource_rules", "resource_rules must be an object or null")
	elif typeof(rr) == TYPE_DICTIONARY:
		for k: Variant in (rr as Dictionary).keys():
			if not RESOURCES.has(String(k)):
				_res_err("$.resource_rules.%s" % String(k), "unknown resource \"%s\"" % String(k))
		if has_fuel_rule:
			var f: Dictionary = (rr as Dictionary)["fuel"]
			for key: String in ["cost_per_move", "cost_per_jump", "max"]:
				var v: Variant = f.get(key, null)
				if v != null and (not Ids.is_json_int(v) or Ids.to_json_int(v) < 0):
					_res_err("$.resource_rules.fuel.%s" % key, "fuel.%s must be an integer >= 0" % key)
	var av: Variant = d.get("actor", {})
	var res: Variant = (av as Dictionary).get("resources", {}) if typeof(av) == TYPE_DICTIONARY else {}
	var has_actor_fuel: bool = typeof(res) == TYPE_DICTIONARY and (res as Dictionary).has("fuel")
	if has_fuel_rule and not has_actor_fuel:
		_res_err("$.actor.resources", "resource_rules.fuel needs actor.resources.fuel")
	if typeof(res) == TYPE_DICTIONARY:
		for k2: Variant in (res as Dictionary).keys():
			if not RESOURCES.has(String(k2)) or (String(k2) == "fuel" and not has_fuel_rule):
				_res_err("$.actor.resources.%s" % String(k2), "resource \"%s\" is not defined in resource_rules" % String(k2))
			elif not Ids.is_json_int((res as Dictionary)[k2]) or Ids.to_json_int((res as Dictionary)[k2]) < 0:
				_res_err("$.actor.resources.%s" % String(k2), "resource value must be an integer >= 0")
	if not has_fuel_rule:
		for id: Variant in _entities_by_id.keys():
			if String((_entities_by_id[id] as Dictionary)["type"]) == "fuel_cell":
				_res_err("$.entities[%d]" % int((_entities_by_id[id] as Dictionary)["index"]), "fuel_cell needs resource_rules.fuel")
				break


func _res_err(at: String, rule: String) -> void:
	_err(&"STAGE_RESOURCE_RULES_INVALID", at, "resource_rules: %s" % rule, {"rule": rule})


# ---------------------------------------------------------------------------------------------- programs · solutions
func _check_solutions(d: Dictionary, stage: StageDefinition) -> void:
	var lr: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), stage.execution_limits)
	var limits: ExecutionLimits = lr.value if lr.ok else ExecutionLimits.core_defaults()
	var validator: ProgramValidator = ProgramValidator.new(_blocks) if _blocks != null else null
	var sp: Variant = d.get("starter_program", null)
	if typeof(sp) == TYPE_DICTIONARY and validator != null:
		_program_errors(validator, sp, stage, limits, "$.starter_program", "starter_program")
	var sv: Variant = d.get("reference_solutions", null)
	if typeof(sv) != TYPE_ARRAY:
		return
	var list: Array = sv
	var seen: Dictionary = {}
	var three_star: bool = false
	for i: int in range(list.size()):
		var at: String = "$.reference_solutions[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			_err(&"STAGE_WRONG_TYPE", at, "expected object, got %s" % SchemaReader.json_type_name(list[i]))
			continue
		var s: Dictionary = list[i]
		var sid: Variant = s.get("solution_id", null)
		if typeof(sid) != TYPE_STRING or not _is_solution_id(sid):
			_bad_value(at + ".solution_id", "solution_id ^[a-z0-9_]+$", sid)
		elif seen.has(sid):
			_err(&"ID_DUPLICATE", at + ".solution_id", "duplicate id \"%s\" in reference_solutions" % sid,
					{"id": sid, "scope": "reference_solutions"})
		else:
			seen[sid] = true
		if typeof(s.get("program", null)) != TYPE_DICTIONARY:
			_err(&"STAGE_MISSING_FIELD" if not s.has("program") else &"STAGE_WRONG_TYPE", at + ".program", "program must be an object")
		elif i == 0 and validator != null:
			_program_errors(validator, s["program"], stage, limits, at + ".program", "solution \"%s\"" % str(sid))
		var ev: Variant = s.get("expect", null)
		if typeof(ev) != TYPE_DICTIONARY:
			_err(&"STAGE_MISSING_FIELD" if ev == null else &"STAGE_WRONG_TYPE", at + ".expect", "expect must be an object")
			continue
		var e: Dictionary = ev
		if typeof(e.get("success", null)) != TYPE_BOOL:
			_err(&"STAGE_MISSING_FIELD" if not e.has("success") else &"STAGE_WRONG_TYPE", at + ".expect.success",
					"expect.success must be a boolean")
		for key: String in ["stars", "blocks_used", "commands_executed"]:
			var v: Variant = e.get(key, null)
			if v != null and not Ids.is_json_int(v):
				_err(&"STAGE_NOT_INTEGER", "%s.expect.%s" % [at, key], "expected integer, got %s" % str(v), {"value": v})
		var fc: Variant = e.get("failure_code", null)
		if fc != null and (typeof(fc) != TYPE_STRING or not FailureCodes.is_known(StringName(String(fc)))):
			_bad_value(at + ".expect.failure_code", "failure code (DATA_MODEL §10.6)", fc)
		if e.get("success", false) == true and Ids.is_json_int(e.get("stars", null)) and Ids.to_json_int(e["stars"]) == 3:
			three_star = true
	if not three_star:
		_err(&"STAGE_NO_THREE_STAR_SOLUTION", "$.reference_solutions", "no reference solution expects success with 3 stars")


func _program_errors(validator: ProgramValidator, program: Dictionary, stage: StageDefinition, limits: ExecutionLimits,
		at: String, where: String) -> void:
	var model: ProgramModel = ProgramModel.from_raw(program)
	for vi: ValidationIssue in validator.validate(model, ValidationContext.for_stage(stage, limits)):
		if vi.severity == &"error":
			_err(&"STAGE_PROGRAM_INVALID", at, "%s: program invalid (%s at %s)" % [where, vi.code, vi.node_id],
					{"issue_code": String(vi.code), "node_id": vi.node_id})
			return


static func _is_solution_id(s: String) -> bool:
	if s.is_empty():
		return false
	for i: int in range(s.length()):
		if SOLUTION_ID_CHARS.find(s[i]) < 0:
			return false
	return true


# ---------------------------------------------------------------------------------------------- presentation · tutorial
func _check_presentation(d: Dictionary) -> void:
	var pv: Variant = d.get("presentation", null)
	if pv == null:
		return
	if typeof(pv) != TYPE_DICTIONARY:
		_err(&"STAGE_WRONG_TYPE", "$.presentation", "expected object, got %s" % SchemaReader.json_type_name(pv))
		return
	var p: Dictionary = pv
	var presets: PresentationPresets = _catalogs.presets() if _catalogs != null else null
	if p.has("camera_preset") and p["camera_preset"] != null:
		var cp: Variant = p["camera_preset"]
		if typeof(cp) != TYPE_STRING:
			_err(&"STAGE_WRONG_TYPE", "$.presentation.camera_preset", "expected string, got %s" % SchemaReader.json_type_name(cp))
		elif presets != null and not presets.has_value(&"board_camera", cp):
			_bad_value("$.presentation.camera_preset", "camera_preset in presets.json board_camera", cp)
	var to: Variant = p.get("theme_override", null)
	if typeof(to) == TYPE_DICTIONARY and (to as Dictionary).has("tile_style") and presets != null:
		var ts: Variant = (to as Dictionary)["tile_style"]
		if typeof(ts) != TYPE_STRING or not presets.has_value(&"tile_style", ts):
			_bad_value("$.presentation.theme_override.tile_style", "tile_style in presets.json tile_style", ts)
	var fog: Variant = p.get("fog_radius", null)
	if fog != null and (not Ids.is_json_int(fog) or Ids.to_json_int(fog) < FOG_MIN or Ids.to_json_int(fog) > FOG_MAX):
		_bad_value("$.presentation.fog_radius", "fog_radius 1..16 or null", fog)
	_check_fog_reveal(p.get("fog_reveal", null))
	# (P5-I0) 모르는 키 = 경고(DATA_MODEL R-5 "콘텐츠 파일의 알 수 없는 키 = 경고" — 오타가 조용히 지나가지 않게. `x_` 확장 키는 그대로 허용)
	var keys: Array = p.keys()
	keys.sort()
	for k: Variant in keys:
		var key: String = str(k)
		if not PRESENTATION_KEYS.has(key) and not key.begins_with("x_"):
			_issues.append(SchemaIssue.warning(&"STAGE_UNKNOWN_FIELD", "$.presentation." + key, "unknown field \"%s\" ignored" % key,
					{"key": key}))
	# backdrop_scene·music(AssetRef 꼴·존재)은 G5 — ModuleValidator가 본다(같은 문제를 두 번 내지 않게)


## (P5-I0 — Queen D-098 CR-C3-5) presentation.fog_reveal(DATA_MODEL §7.12): 엔티티 id 배열 또는 null. 배열·문자열이 아님 = STAGE_WRONG_TYPE ·
## 이 스테이지 entities에 없는 id = REF_UNKNOWN_ID(새 코드 없음 — MODULE_SYSTEM §3.4 "P5 새 선택 필드" 표)
func _check_fog_reveal(v: Variant) -> void:
	if v == null:
		return
	if typeof(v) != TYPE_ARRAY:
		_err(&"STAGE_WRONG_TYPE", "$.presentation.fog_reveal", "expected array or null, got %s" % SchemaReader.json_type_name(v))
		return
	var list: Array = v
	for i: int in range(list.size()):
		var at: String = "$.presentation.fog_reveal[%d]" % i
		if typeof(list[i]) != TYPE_STRING:
			_err(&"STAGE_WRONG_TYPE", at, "expected string, got %s" % SchemaReader.json_type_name(list[i]))
		elif not _entities_by_id.has(String(list[i])):
			_err(&"REF_UNKNOWN_ID", at, "entity \"%s\" is not defined in this stage" % String(list[i]),
					{"kind": "entity", "id": String(list[i])})


func _check_tutorial(d: Dictionary) -> void:
	var tv: Variant = d.get("tutorial", null)
	if tv == null:
		return
	if typeof(tv) != TYPE_ARRAY:
		_tut_err("$.tutorial", -1, "tutorial must be an array or null")
		return
	var presets: PresentationPresets = _catalogs.presets() if _catalogs != null else null
	var list: Array = tv
	var seen: Dictionary = {}
	for i: int in range(list.size()):
		var at: String = "$.tutorial[%d]" % i
		if typeof(list[i]) != TYPE_DICTIONARY:
			_tut_err(at, i, "step must be an object")
			continue
		var s: Dictionary = list[i]
		var sid: Variant = s.get("step_id", null)
		if typeof(sid) != TYPE_STRING or String(sid).is_empty():
			_tut_err(at + ".step_id", i, "step_id must be a non-empty string")
		elif seen.has(sid):
			_err(&"ID_DUPLICATE", at + ".step_id", "duplicate id \"%s\" in tutorial" % sid, {"id": sid, "scope": "tutorial"})
		else:
			seen[sid] = true
		if typeof(s.get("text_key", null)) != TYPE_STRING or not SchemaReader.is_loc_key(s["text_key"]):
			_tut_err(at + ".text_key", i, "text_key must be a localization key")
		if not ADVANCE_ON.has(str(s.get("advance_on", ""))):
			_tut_err(at + ".advance_on", i, "advance_on must be one of %s" % str(ADVANCE_ON))
		var hv: Variant = s.get("highlight", null)
		if hv == null:
			continue
		if typeof(hv) != TYPE_DICTIONARY:
			_tut_err(at + ".highlight", i, "highlight must be an object")
			continue
		var ui: Variant = (hv as Dictionary).get("ui", null)
		if ui != null:
			if typeof(ui) != TYPE_STRING or not _is_ui_target(ui):
				_tut_err(at + ".highlight.ui", i, "highlight.ui must match ^[a-z_]+(:[a-z0-9_]+){0,2}$")
			elif presets != null and not presets.has_value(&"tutorial_targets", ui):
				_issues.append(SchemaIssue.warning(&"STAGE_TUTORIAL_INVALID", at + ".highlight.ui",
						"tutorial[%d]: highlight.ui \"%s\" is not in presets.json tutorial_targets" % [i, ui], {"value": ui}))
		var cells: Variant = (hv as Dictionary).get("cells", [])
		if typeof(cells) == TYPE_ARRAY:
			for j: int in range((cells as Array).size()):
				var c: Variant = _cell((cells as Array)[j])
				if c == null or (_size != Vector2i.ZERO and not GridMath.in_bounds(c, _size)):
					_tut_err("%s.highlight.cells[%d]" % [at, j], i, "highlight cell must be on the board")


static func _is_ui_target(s: String) -> bool:
	var parts: PackedStringArray = s.split(":")
	if parts.size() < 1 or parts.size() > 3:
		return false
	for k: int in range(parts.size()):
		var seg: String = parts[k]
		if seg.is_empty():
			return false
		for ci: int in range(seg.length()):
			var ch: String = seg[ci]
			var ok: bool = (ch >= "a" and ch <= "z") or ch == "_" or (k > 0 and ch >= "0" and ch <= "9")
			if not ok:
				return false
	return true


func _tut_err(at: String, i: int, rule: String) -> void:
	_err(&"STAGE_TUTORIAL_INVALID", at, "tutorial[%d]: %s" % [maxi(i, 0), rule], {"rule": rule})


# ---------------------------------------------------------------------------------------------- presatisfied · since
## 시작 상태에서 목표가 이미 모두 충족(§2.8 — 보드를 만들기만 하고 실행하지 않는다). 다른 오류가 없을 때만.
func _check_presatisfied(stage: StageDefinition) -> void:
	var r: Result = BoardSimulation.from_stage(stage, _mechanics)
	if not r.ok or r.value == null:
		return
	var sim: BoardSimulation = r.value
	var goals: Array[GoalStatus] = sim.evaluate_goals()
	if goals.is_empty():
		return
	for g: GoalStatus in goals:
		if g == null or not g.satisfied:
			return
	_err(&"STAGE_GOALS_PRESATISFIED", "$.goals", "all goals are already met at the start", {})


func _check_since(id: StringName, since: SemVer, kind: String, at: String) -> void:
	if _min_core == null or since == null:
		return
	if since.compare(_min_core) > 0:
		_err(&"VERSION_FEATURE_TOO_NEW", at, "%s \"%s\" needs Core %s but minimum_core_version is %s" % [kind, id, since, _min_core],
				{"kind": kind, "id": String(id), "since": str(since), "min": str(_min_core)})


func _bad_value(at: String, rule: String, value: Variant) -> void:
	_err(&"STAGE_BAD_VALUE", at, "%s violated: %s" % [rule, str(value)], {"rule": rule, "value": value})


func _err(code: StringName, at: String, message: String, details: Dictionary = {}) -> void:
	_issues.append(SchemaIssue.error(code, at, message, details))
