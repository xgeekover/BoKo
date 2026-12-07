class_name HintDefinition
extends RefCounted
## 힌트 한 단계(DATA_MODEL §7.8). StageSession.request_hint()의 값(ARCHITECTURE §5.14.5). P3-G 단계 3.
## from_dict는 꼴(타입·level 1~3·reveal_solution_prefix ≥ 0)만 본다 — 내용 규칙(배열 안 유일·빈틈없는 오름차순·칸이 보드 안·
## highlight_blocks ⊆ palette.blocks·reveal은 level 3만·≤ floor(par.blocks / 2)·로케일 완전성)은 모듈 검증기(G7 — P4) 몫.

var level: int = 1
var text_key: String = ""
var highlight_cells: Array[Vector2i] = []
var highlight_blocks: Array[StringName] = []
var reveal_solution_prefix: int = 0
var for_failure_codes: Array[StringName] = []


static func from_dict(d: Dictionary) -> Result:
	var lv: Variant = d.get("level", null)
	if not Ids.is_json_int(lv) or Ids.to_json_int(lv) < 1 or Ids.to_json_int(lv) > 3:
		return Result.failure_code(&"bad_value", "hint.level must be an integer 1..3", "", {"field": "level"})
	var tk: Variant = d.get("text_key", null)
	if typeof(tk) != TYPE_STRING or (tk as String).is_empty():
		return Result.failure_code(&"bad_value", "hint.text_key must be a non-empty string", "", {"field": "text_key"})
	var h := HintDefinition.new()
	h.level = Ids.to_json_int(lv)
	h.text_key = tk
	var cells: Variant = d.get("highlight_cells", [])
	if typeof(cells) != TYPE_ARRAY:
		return Result.failure_code(&"bad_value", "hint.highlight_cells must be an array", "", {"field": "highlight_cells"})
	for c: Variant in (cells as Array):
		var cell: Variant = MsgCodec.cell_from_json(c)
		if cell == null:
			return Result.failure_code(&"bad_value", "hint.highlight_cells holds [x, z] cells", "", {"field": "highlight_cells"})
		h.highlight_cells.append(cell)
	var blocks: Variant = d.get("highlight_blocks", [])
	if typeof(blocks) != TYPE_ARRAY:
		return Result.failure_code(&"bad_value", "hint.highlight_blocks must be an array", "", {"field": "highlight_blocks"})
	for b: Variant in (blocks as Array):
		if typeof(b) != TYPE_STRING:
			return Result.failure_code(&"bad_value", "hint.highlight_blocks holds block ids", "", {"field": "highlight_blocks"})
		h.highlight_blocks.append(StringName(b))
	var rp: Variant = d.get("reveal_solution_prefix", 0)
	if not Ids.is_json_int(rp) or Ids.to_json_int(rp) < 0:
		return Result.failure_code(&"bad_value", "hint.reveal_solution_prefix must be an integer ≥ 0", "",
				{"field": "reveal_solution_prefix"})
	h.reveal_solution_prefix = Ids.to_json_int(rp)
	var codes: Variant = d.get("for_failure_codes", [])
	if typeof(codes) != TYPE_ARRAY:
		return Result.failure_code(&"bad_value", "hint.for_failure_codes must be an array", "", {"field": "for_failure_codes"})
	for fc: Variant in (codes as Array):
		if typeof(fc) != TYPE_STRING:
			return Result.failure_code(&"bad_value", "hint.for_failure_codes holds failure codes", "", {"field": "for_failure_codes"})
		h.for_failure_codes.append(StringName(fc))
	return Result.success(h)


func to_dict() -> Dictionary:
	var cells: Array = []
	for c: Vector2i in highlight_cells:
		cells.append([c.x, c.y])
	var blocks: Array = []
	for b: StringName in highlight_blocks:
		blocks.append(String(b))
	var codes: Array = []
	for fc: StringName in for_failure_codes:
		codes.append(String(fc))
	return {"level": level, "text_key": text_key, "highlight_cells": cells, "highlight_blocks": blocks,
			"reveal_solution_prefix": reveal_solution_prefix, "for_failure_codes": codes}
