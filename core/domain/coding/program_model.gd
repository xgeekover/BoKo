class_name ProgramModel
extends RefCounted
## 프로그램 AST(`boko.program`, DATA_MODEL §5). 공개 API = CODING_ENGINE §3.9.
## **P3 척추(단계 1) 실제**: from_dict·to_dict·empty·duplicate_deep·find_node·address_of·count_blocks·count_block·node_count·max_depth.
## **아직 스텁**(P3-A 단계 2): apply·can_apply·drop_targets·undo·redo·can_undo·can_redo·set_read_only·커서·초안 복구 ED-L1.
## from_dict는 형식 머리만 확인하고 원본을 깊은 복사로 보관한다 — to_dict()는 받은 원본 그대로(P1 초안 왕복 계약, ARCHITECTURE §5.14.7).
## 나머지 구조는 너그럽게 읽어 ProgramNode 나무와 node_id 색인을 만든다(구조 오류는 ProgramValidator가 원본을 보고 낸다).
## 깊이(max_depth) = 루트 목록(main·functions)의 노드 1, 슬롯(문장 목록·식 슬롯)이나 params 식 안의 노드는 부모 + 1(DATA_MODEL §1.5 "슬롯 깊이").

## 연산 1개마다 1회 (ProgramChange: op 종류, 영향받은 node_id들 — CODING_ENGINE §3.9)
signal changed(change: ProgramChange)

const FORMAT: String = "boko.program"
const ROOT_SLOTS: Array[String] = ["main", "functions"]

var _raw: Dictionary = {}
var _main: Array[ProgramNode] = []
var _functions: Array[ProgramNode] = []
var _variables: Array[VariableDecl] = []
var _all: Array[ProgramNode] = []           # 앞순서(main → functions) 모든 노드 — 같은 node_id가 둘이어도 둘 다
var _index: Dictionary = {}                 # node_id → {"node": ProgramNode, "address": SlotAddress, "depth": int} — 처음 나온 것
var _max_depth: int = 0


## DATA_MODEL §5. 초안 복구(ED-L1)는 P3-A
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure_code(&"program_bad_format", "format must be \"boko.program\"")
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"program_bad_schema", "unsupported boko.program schema_version")
	var m := ProgramModel.new()
	m._raw = d.duplicate(true)
	m._build()
	return Result.success(m)


func to_dict() -> Dictionary:
	return _raw.duplicate(true)


static func empty(preset_variables: Array[VariableDecl] = []) -> ProgramModel:
	var vars: Array = []
	for v: VariableDecl in preset_variables:
		vars.append(v.to_dict())
	var r: Result = from_dict({"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "next_node_seq": 1,
			"variables": vars, "functions": [], "main": []})
	return r.value


## 실행용 복사본(ARCHITECTURE §3.2) — 원본과 아무것도 나누지 않는다
func duplicate_deep() -> ProgramModel:
	var r: Result = from_dict(_raw)
	return r.value


## CODING_ENGINE §3.2. 실패 코드 = §3.4 표 / edit_locked — P3-A
func apply(_op: EditOp) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramModel.apply is implemented in Phase 3 (P3-A)")


## 적용 없이 판정만(드롭 미리 보기) — P3-A
func can_apply(_op: EditOp) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramModel.can_apply is implemented in Phase 3 (P3-A)")


func drop_targets(_source: DragSource, _registry: BlockRegistry, _palette: PaletteSpec, _limits: ExecutionLimits) -> Array[DropTarget]:
	return []


func undo() -> bool:
	return false


func redo() -> bool:
	return false


func can_undo() -> bool:
	return false


func can_redo() -> bool:
	return false


func set_read_only(_locked: bool) -> void:
	pass


func find_node(node_id: String) -> ProgramNode:
	var e: Variant = _index.get(node_id, null)
	return (e as Dictionary)["node"] if e != null else null


## 노드가 있는 자리. 루트 = {"" , main|functions, i}, 문장 목록 = {부모, body|then|else, i}, 식 슬롯 = {부모, slot, -1},
## params 식 = {부모, "input:<이름>", -1}(CODING_ENGINE §3.2 SlotAddress). 없으면 null
func address_of(node_id: String) -> SlotAddress:
	var e: Variant = _index.get(node_id, null)
	if e == null:
		return null
	var a: SlotAddress = (e as Dictionary)["address"]
	var out := SlotAddress.new()
	out.parent_id = a.parent_id
	out.slot = a.slot
	out.index = a.index
	return out


## DATA_MODEL §5.6 — 유일한 블록 수 계산: 모든 노드(functions·main·식 노드) 중 counts_as_block = true인 블록 수
func count_blocks(registry: BlockRegistry) -> int:
	var n: int = 0
	for node: ProgramNode in _all:
		if registry != null and registry.counts_as_block(node.block_id):
			n += 1
	return n


func count_block(block_id: StringName) -> int:
	var n: int = 0
	for node: ProgramNode in _all:
		if node.block_id == block_id:
			n += 1
	return n


func max_depth() -> int:
	return _max_depth


func node_count() -> int:
	return _all.size()


## 읽기 보조(척추): 루트 목록 — main·functions의 노드(앞순서 나무의 뿌리)
func get_main() -> Array[ProgramNode]:
	return _main


func get_functions() -> Array[ProgramNode]:
	return _functions


func get_variables() -> Array[VariableDecl]:
	return _variables


## ED-CUR — P3-A
func get_cursor() -> SlotAddress:
	return null


func set_cursor(_at: SlotAddress) -> void:
	pass


func _build() -> void:
	_all.clear()
	_index.clear()
	_max_depth = 0
	_variables.clear()
	var vv: Variant = _raw.get("variables", [])
	if typeof(vv) == TYPE_ARRAY:
		for item: Variant in (vv as Array):
			if typeof(item) == TYPE_DICTIONARY:
				var vr: Result = VariableDecl.from_dict(item)
				if vr.ok:
					_variables.append(vr.value)
	for slot: String in ROOT_SLOTS:
		var list: Array[ProgramNode] = []
		var lv: Variant = _raw.get(slot, [])
		if typeof(lv) == TYPE_ARRAY:
			for item: Variant in (lv as Array):
				if typeof(item) == TYPE_DICTIONARY:
					list.append((ProgramNode.from_dict(item).value) as ProgramNode)
		if slot == "main":
			_main = list
		else:
			_functions = list
		for i: int in range(list.size()):
			_visit(list[i], "", StringName(slot), i, 1)


func _visit(node: ProgramNode, parent_id: String, slot: StringName, index: int, depth: int) -> void:
	_all.append(node)
	_max_depth = maxi(_max_depth, depth)
	if not node.node_id.is_empty() and not _index.has(node.node_id):
		var a := SlotAddress.new()
		a.parent_id = parent_id
		a.slot = slot
		a.index = index
		_index[node.node_id] = {"node": node, "address": a, "depth": depth}
	var keys: Array = node.params.keys()
	keys.sort()
	for k: Variant in keys:
		var pv: Variant = node.params[k]
		if pv is ProgramNode:
			_visit(pv, node.node_id, StringName("input:" + String(k)), -1, depth + 1)
	for s: String in ProgramNode.EXPR_SLOTS:
		var e: ProgramNode = node.get_expr(s)
		if e != null:
			_visit(e, node.node_id, StringName(s), -1, depth + 1)
	for s: String in ProgramNode.LIST_SLOTS:
		var children: Array[ProgramNode] = node.get_list(s)
		for i: int in range(children.size()):
			_visit(children[i], node.node_id, StringName(s), i, depth + 1)
