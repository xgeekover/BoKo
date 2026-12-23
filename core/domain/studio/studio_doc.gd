class_name StudioDoc
extends RefCounted
## 스튜디오 파일 하나(`boko.studio_stage` — STUDIO.md 5절): 판 + 이름 + 만든 사람의 풀이 + 최고 기록. 글(JSON) 읽기 · 크기 한도는 StudioService 몫.

const FORMAT: String = "boko.studio_stage"
const SCHEMA_VERSION: int = 1
const DRAFT: StringName = &"draft"          # 만드는 중
const READY: StringName = &"ready"          # 완성(풀이 + 이름)
const ID_PREFIX: String = "st_"
const ID_HEX: int = 8

var studio_id: String = ""
var status: StringName = DRAFT
var look: StringName = &""
var place: StringName = &""
var updated_at: int = 0
var best: Dictionary = {}                   # {stars, blocks, commands} — 해 본 적 없으면 {}
var solution: Dictionary = {}               # {program, blocks, commands} — 만든 사람의 풀이(별 3 기준). 없으면 {}
var palette: Array[String] = []
var work: Dictionary = {}                   # 퍼즐에서 하던 블록(boko.program — 나갔다 와도 그대로). 없으면 {}
var last_good: Dictionary = {}              # (파일에 쓰지 않음) 마지막으로 통한 풀이 {solution, status, best} — 판을 되돌리면 되살린다
var board: StudioBoard = null


static func is_id(s: String) -> bool:
	return s.length() == ID_PREFIX.length() + ID_HEX and s.begins_with(ID_PREFIX) and s.substr(ID_PREFIX.length()).is_valid_hex_number() \
			and s == s.to_lower()


func is_ready() -> bool:
	return status == READY


func title_key() -> String:
	return StudioWords.title_key(look, place)


func title_args() -> Dictionary:
	return StudioWords.title_args(look, place)


func stage_dict() -> Dictionary:
	return StudioStageBuilder.build(board, studio_id, look, place, palette, solution)


func to_dict() -> Dictionary:
	return {"format": FORMAT, "schema_version": SCHEMA_VERSION, "studio_id": studio_id, "status": String(status),
			"title": {"look": String(look), "place": String(place)}, "updated_at": updated_at, "best": best if not best.is_empty() else null, "work": work if not work.is_empty() else null,
			"stage": stage_dict()}


## 스튜디오 파일의 머리인가(형식 · 버전 · 이름 · 판)
static func has_head(d: Dictionary, file_id: String) -> bool:
	return str(d.get("format", "")) == FORMAT and CoreInfo.supports_schema(FORMAT, Ids.to_json_int(d.get("schema_version", null), -1)) \
			and str(d.get("studio_id", "")) == file_id and d.get("stage", null) is Dictionary


## 사전 → 문서(스튜디오가 만드는 꼴이 아니면 null). file_id = 파일 이름의 id(안에 적힌 것과 같아야 한다). 완성인데 이름이나 풀이가 없으면 '만드는 중'
static func from_dict(d: Dictionary, file_id: String, mechanics: MechanicRegistry, blocks: BlockRegistry) -> StudioDoc:
	if not has_head(d, file_id):
		return null
	var stage: Dictionary = d["stage"]
	var out := StudioDoc.new()
	out.studio_id = file_id
	out.board = StudioStageBuilder.read_board(stage, mechanics, blocks)
	if out.board == null:
		return null
	for id: Variant in ((stage["palette"] as Dictionary)["blocks"] as Array):
		if not out.palette.has(String(id)):
			out.palette.append(String(id))
	out.updated_at = maxi(0, Ids.to_json_int(d.get("updated_at", null), 0))
	var t: Variant = d.get("title", null)
	if t is Dictionary and StudioWords.is_title(StringName(str((t as Dictionary).get("look", ""))), StringName(str((t as Dictionary).get("place", "")))):
		out.look = StringName(str((t as Dictionary)["look"]))
		out.place = StringName(str((t as Dictionary)["place"]))
	out.solution = _read_solution(stage)
	out.work = _read_program(d.get("work", null))
	if str(d.get("status", "")) == String(READY) and not out.solution.is_empty() and out.look != &"":
		out.status = READY
		out.best = _read_best(d.get("best", null))
	return out


static func _read_solution(stage: Dictionary) -> Dictionary:
	var list: Variant = stage.get("reference_solutions", null)
	if not (list is Array) or (list as Array).is_empty() or not ((list as Array)[0] is Dictionary):
		return {}
	var s: Dictionary = (list as Array)[0]
	var par: Variant = stage.get("par", null)
	var program: Dictionary = _read_program(s.get("program", null))
	if program.is_empty() or not (par is Dictionary):
		return {}
	var blocks: int = Ids.to_json_int((par as Dictionary).get("blocks", null), 0)
	var commands: int = Ids.to_json_int((par as Dictionary).get("commands", null), 0)
	return {"program": program, "blocks": blocks, "commands": commands} if blocks > 0 and commands > 0 else {}


static func _read_best(v: Variant) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var out: Dictionary = {}
	for k: String in ["stars", "blocks", "commands"]:
		out[k] = Ids.to_json_int((v as Dictionary).get(k, null), 0)
	return out if out["stars"] >= 1 and out["stars"] <= 3 and out["blocks"] > 0 and out["commands"] > 0 else {}


## 블록 조립(boko.program) → 사전. 손으로 고쳐 자료형이 어긋난 것은 {} — ProgramModel은 자료형이 맞다고 믿으므로 여기서 먼저 본다
static func _read_program(v: Variant) -> Dictionary:
	if not (v is Dictionary) or not _program_types_ok(v):
		return {}
	var r: Result = ProgramModel.from_dict(v)
	return (r.value as ProgramModel).to_dict() if r != null and r.ok else {}


static func _program_types_ok(d: Dictionary) -> bool:
	if not (d.get("format", null) is String):
		return false
	var stack: Array = []
	for key: String in ["main", "functions", "variables"]:
		if not (d.get(key, []) is Array):
			return false
		for item: Variant in (d.get(key, []) as Array):
			if not (item is Dictionary):
				return false
			if key == "variables":
				if not ((item as Dictionary).get("variable_id", null) is String):
					return false
			else:
				stack.append(item)
	while not stack.is_empty():
		var n: Variant = stack.pop_back()
		if not (n is Dictionary) or not ((n as Dictionary).get("node_id", null) is String) or not ((n as Dictionary).get("block_id", null) is String):
			return false
		for k: Variant in (n as Dictionary).keys():
			var x: Variant = (n as Dictionary)[k]
			if String(k) == "params":
				if not (x is Dictionary):
					return false
				for p: Variant in (x as Dictionary).keys():
					if String(p).ends_with("_id") and not ((x as Dictionary)[p] is String):
						return false
					if (x as Dictionary)[p] is Dictionary:
						stack.append((x as Dictionary)[p])
			elif x is Array:
				stack.append_array(x)
			elif x is Dictionary:
				stack.append(x)
	return true
