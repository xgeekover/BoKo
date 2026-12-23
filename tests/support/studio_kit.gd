extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 실제 Core 데이터(블록 · 메커닉)로 스튜디오 부품을 만든다 + 자주 쓰는 판 · 풀이.

const P := preload("res://tests/support/program_builder.gd")

static var _mechanics: MechanicRegistry = null
static var _blocks: BlockRegistry = null


static func mechanics() -> MechanicRegistry:
	if _mechanics == null:
		_mechanics = MechanicRegistry.new()
		assert(_mechanics.register_catalog(_data("mechanics/mechanics.json")).ok)
		_mechanics.freeze()
	return _mechanics


static func blocks() -> BlockRegistry:
	if _blocks == null:
		_blocks = BlockRegistry.new(CoreInfo.core_version())
		assert(_blocks.register_catalog(_data("blocks/blocks.json")).ok)
		_blocks.freeze()
	return _blocks


static func _data(path: String) -> Dictionary:
	return JSON.parse_string(CoreDataLoader.new().read_core_data(path).text)


static func board() -> StudioBoard:
	return StudioBoard.new(mechanics())


## 프로그램 사전 — [["move_forward", 5], ["turn_left"], …]
static func program(steps: Array) -> Dictionary:
	var main: Array = []
	for i: int in range(steps.size()):
		var s: Array = steps[i]
		var n: Dictionary = {"node_id": "n%d" % (i + 1), "block_id": s[0]}
		if s.size() > 1:
			n["params"] = {"steps": s[1]}
		main.append(n)
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": steps.size() + 1, "variables": [], "functions": [], "main": main}


## 새 판(6×5 · 출발 (0,4) 동쪽 · 깃발 (5,0))의 풀이
static func fresh_solution() -> Dictionary:
	return program([["move_forward", 5], ["turn_left"], ["move_forward", 4]])


static func parse(d: Dictionary) -> StageDefinition:
	var issues: Array[SchemaIssue] = []
	return StageDefinition.parse(d, issues, StudioStageBuilder.NAMESPACE)
