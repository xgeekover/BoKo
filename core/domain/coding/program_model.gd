class_name ProgramModel
extends RefCounted
## 프로그램 AST(`boko.program`, DATA_MODEL §5). 공개 API = CODING_ENGINE §3.9.
## P3 척추(단계 1): from_dict·to_dict·empty·duplicate_deep·find_node·address_of·count_blocks·count_block·node_count·max_depth.
## P3-A(단계 2): 편집 연산 apply·can_apply(§3.2 EditOp 14종 — ED-INS~ED-BATCH, 규칙 ED-R1~R3) · drop_targets(§3.4 DT-1~DT-8) ·
## undo·redo(§3.7 ED-U1~U5, 깊이 100) · set_read_only(§3.5) · 삽입 커서(§3.3 ED-CUR1~5) · 자동 채움(§3.6) · 초안 복구(ED-L1).
## 원본(`_raw`, DATA_MODEL §5 사전)이 진실이고 ProgramNode 나무·색인은 바뀔 때마다 원본에서 다시 만든다(노드 ≤ 300 — 비용 무시).
## from_dict는 형식 머리만 확인하고 원본을 깊은 복사로 보관한다 — to_dict()는 받은 원본 그대로(P1 초안 왕복 계약, ARCHITECTURE §5.14.7).
## 깊이(max_depth) = 루트 목록(main·functions)의 노드 1, 슬롯(문장 목록·식 슬롯)이나 params 식 안의 노드는 부모 + 1(DATA_MODEL §1.5 "슬롯 깊이").
## 되돌리기 = 명령 패턴(ADR-0014): 연산 하나가 원본에 가한 기본 변경(붙이기·떼기·입력값·변수)을 기록하고, 되돌리기는 그 역변경을 거꾸로,
## 다시하기는 같은 변경을 다시 한다(전체 스냅숏 아님). next_node_seq는 되돌려도 줄지 않는다(ED-R1·ED-U3).
## 레지스트리·팔레트가 필요한 판정(DT-1·DT-4·입력 타입·자동 채움 기본값·커서의 필수 식 칸)은 편집 문맥(set_edit_context —
## PHASE3_NOTES_A N-A-03)으로 받는다. 문맥이 없으면 그 판정만 건너뛴다(구조 규칙 DT-2·3·5·6·7·8은 언제나).

## 연산 1개마다 1회 (ProgramChange: op 종류, 영향받은 node_id들 — CODING_ENGINE §3.9)
signal changed(change: ProgramChange)

const FORMAT: String = "boko.program"
const ROOT_SLOTS: Array[String] = ["main", "functions"]
const UNDO_LIMIT: int = 100                                 # ED-U1
const INPUT_PREFIX: String = "input:"
## §3.6 자동 채움 — 식 슬롯 → value_number 값(블록 수에 안 셈, BD-3). 조건 칸은 비워 둔다.
const AUTOFILL: Dictionary = {
	"variable_set": {"value": 0}, "variable_change": {"value": 1},
	"op_add": {"left": 1, "right": 1}, "op_subtract": {"left": 1, "right": 1}, "op_multiply": {"left": 1, "right": 1},
	"compare_less": {"left": 0, "right": 0}, "compare_equal": {"left": 0, "right": 0}, "compare_greater": {"left": 0, "right": 0},
}
## 레지스트리가 없을 때 쓰는 Core 블록 표(CODING_ENGINE §1.3) — 감싸는 블록의 첫 문장 슬롯 · 필수 식 슬롯
const WRAPPERS: Dictionary = {"repeat_times": "body", "repeat_until": "body", "repeat_forever": "body", "if": "then", "if_else": "then"}
const REQUIRED_EXPR: Dictionary = {
	"repeat_until": ["condition"], "if": ["condition"], "if_else": ["condition"], "variable_set": ["value"],
	"variable_change": ["value"], "op_add": ["left", "right"], "op_subtract": ["left", "right"], "op_multiply": ["left", "right"],
	"compare_less": ["left", "right"], "compare_equal": ["left", "right"], "compare_greater": ["left", "right"],
	"logic_and": ["left", "right"], "logic_or": ["left", "right"], "logic_not": ["operand"],
}
## 함수 프리셋 이름(BD-4 — f1 → preset_a …)
const FUNC_LABELS: Array[String] = ["core.func.preset_a", "core.func.preset_b", "core.func.preset_c", "core.func.preset_d",
		"core.func.preset_e", "core.func.preset_f", "core.func.preset_g", "core.func.preset_h"]

var _raw: Dictionary = {}
var _main: Array[ProgramNode] = []
var _functions: Array[ProgramNode] = []
var _variables: Array[VariableDecl] = []
var _all: Array[ProgramNode] = []           # 앞순서(main → functions) 모든 노드 — 같은 node_id가 둘이어도 둘 다
var _index: Dictionary = {}                 # node_id → {"node": ProgramNode, "address": SlotAddress, "depth": int} — 처음 나온 것
var _raw_index: Dictionary = {}             # node_id → 원본 안의 노드 사전(같은 참조 — 편집이 이것을 고친다)
var _max_depth: int = 0
var _read_only: bool = false
var _undo: Array[Dictionary] = []           # {"op", "steps", "ids", "merge_key"}
var _redo: Array[Dictionary] = []
var _cursor: SlotAddress = null             # null = main 끝(ED-CUR1)
var _registry: BlockRegistry = null
var _palette: PaletteSpec = null
var _limits: ExecutionLimits = null
var _preset_variable_ids: PackedStringArray = PackedStringArray()


## DATA_MODEL §5. 형식 머리(format·schema_version)만 확인하고 나머지는 너그럽게 읽는다(구조 오류는 ProgramValidator).
## 초안 복구 ED-L1: next_node_seq가 정수인데 가장 큰 node 번호 이하이면 max+1로 고치고 경고 1개(Result.warnings — domain은 로그를 쓰지 않는다).
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure_code(&"program_bad_format", "format must be \"boko.program\"")
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"program_bad_schema", "unsupported boko.program schema_version")
	var m := ProgramModel.new()
	m._raw = d.duplicate(true)
	m._build()
	var out: Result = Result.success(m)
	var seq: Variant = m._raw.get("next_node_seq", null)
	var top: int = m._max_node_number()
	if Ids.is_json_int(seq) and Ids.to_json_int(seq) <= top:
		m._raw["next_node_seq"] = top + 1
		out.add_warning(BokoError.make(&"program_seq_repaired", "next_node_seq %d <= largest node number %d; set to %d"
				% [Ids.to_json_int(seq), top, top + 1], "", {"from": Ids.to_json_int(seq), "to": top + 1}))
	return out


## 검사·복구 없이 원본을 그대로 쥔 모델(형식이 틀려도) — 검증기·모듈 검증기가 bad_format·bad_node_seq까지 문제 목록으로 받을 때(N-A-04)
static func from_raw(d: Dictionary) -> ProgramModel:
	var m := ProgramModel.new()
	m._raw = d.duplicate(true)
	m._build()
	return m


func to_dict() -> Dictionary:
	return _raw.duplicate(true)


static func empty(preset_variables: Array[VariableDecl] = []) -> ProgramModel:
	var vars: Array = []
	var m := ProgramModel.new()
	for v: VariableDecl in preset_variables:
		vars.append(v.to_dict())
		m._preset_variable_ids.append(v.variable_id)
	m._raw = {"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "next_node_seq": 1,
			"variables": vars, "functions": [], "main": []}
	m._build()
	return m


## 실행용 복사본(ARCHITECTURE §3.2) — 원본과 아무것도 나누지 않는다(원본 그대로 — 검사·복구 없음, 편집 기록·문맥은 옮기지 않는다)
func duplicate_deep() -> ProgramModel:
	return from_raw(_raw)


## 편집 문맥(N-A-03): DT-1(can_place)·DT-4(block_limits·max_blocks)·입력값 타입/범위·자동 채움 기본값·필수 식 칸·프리셋 변수 잠금.
## 편집기 bind(program, registry, palette, limits)가 부른다.
func set_edit_context(registry: BlockRegistry, palette: PaletteSpec = null, limits: ExecutionLimits = null) -> void:
	_registry = registry
	_palette = palette
	_limits = limits


# =====================================================================================================================
# 편집 연산 (CODING_ENGINE §3.2)
# =====================================================================================================================

## §3.2. 실패 코드 = §3.4 표(wrong_context·type_mismatch·bad_slot·too_deep·too_many_nodes·block_limit·max_blocks·into_itself·
## recursive_call·locked) / edit_locked + 연산별(not_found·not_contiguous·not_wrapper·function_in_use·variable_in_use·function_limit·
## variable_limit·bad_param·param_out_of_range·bad_op). 성공 value = 새 노드 id(insert·wrap·duplicate·define_function) · 새 variable_id
## (declare_variable) · composite는 하위 결과 배열 · 그 밖 null.
func apply(op: EditOp) -> Result:
	if op == null:
		return Result.failure_code(&"bad_op", "EditOp is null")
	if _read_only:
		return Result.failure_code(&"edit_locked", "program is read-only while running")
	if _raw.is_empty():
		_raw = {"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "next_node_seq": 1,
				"variables": [], "functions": [], "main": []}
		_build()
	var seq_before: Array = _save_seq()
	var cursor_before: SlotAddress = _copy_addr(_cursor)
	var r: Result = _execute(op)
	if not r.ok:
		_restore_seq(seq_before)
		_cursor = cursor_before
		_fix_cursor()
		return r
	var info: Dictionary = r.value
	var steps: Array = info["steps"]
	if not steps.is_empty():
		_push_undo(op, steps, info["ids"])
		changed.emit(_change(op.kind, info["ids"]))
	return Result.success(info["result"])


## 적용 없이 판정만(드롭 미리 보기) — 결과는 apply와 같고, 원본·되돌리기·커서·next_node_seq·신호 모두 그대로
func can_apply(op: EditOp) -> Result:
	if op == null:
		return Result.failure_code(&"bad_op", "EditOp is null")
	if _read_only:
		return Result.failure_code(&"edit_locked", "program is read-only while running")
	var seq_before: Array = _save_seq()
	var cursor_before: SlotAddress = _copy_addr(_cursor)
	var r: Result = _execute(op)
	if r.ok:
		var steps: Array = (r.value as Dictionary)["steps"]
		_rollback(steps)
	_restore_seq(seq_before)
	_cursor = cursor_before
	return Result.success((r.value as Dictionary)["result"]) if r.ok else r


## §3.4 — 끄는 동안의 자리 후보 전부(문장 틈·식 칸·입력 식 칸)와 그 판정. ok인 것만 빛내고, 아닌 것은 reason_code(core.editor.drop.<code>)로
## 이유를 보인다. 판정 순서: DT-8(실행 중) → DT-7(끄는 노드가 잠김) → DT-1 → DT-5 → DT-2 → DT-3 → DT-4 → DT-6 → DT-7(잠긴 식 바꿔 끼움)
## (N-A-05). 넘겨받은 문맥은 이 호출 동안만 쓴다(편집 문맥을 바꾸지 않음).
func drop_targets(source: DragSource, registry: BlockRegistry, palette: PaletteSpec, limits: ExecutionLimits) -> Array[DropTarget]:
	var out: Array[DropTarget] = []
	if source == null:
		return out
	var saved: Array = [_registry, _palette, _limits]
	_registry = registry
	_palette = palette
	_limits = limits
	var is_move: bool = not source.node_id.is_empty()
	var tmpl: Dictionary = {}
	var pre: Dictionary = {}
	var source_code: StringName = &""
	if is_move:
		if not _raw_index.has(source.node_id):
			_restore_context(saved)
			return out
		pre = _prepare_move(source.node_id)
		source_code = pre["source_code"]
	else:
		if source.block_id == &"":
			_restore_context(saved)
			return out
		tmpl = _make_subtree({"block_id": String(source.block_id), "params": source.preset_params})
		pre = _prepare_insert(tmpl)
		source_code = pre["source_code"]
	for cand: Dictionary in _candidate_addresses():
		var code: StringName = &"edit_locked" if _read_only else source_code
		if code == &"":
			var chk: Dictionary = _check_move(source.node_id, cand, pre) if is_move else _check_insert(tmpl, cand, pre)
			code = chk["code"]
		var t := DropTarget.new()
		t.address = _to_slot_address(cand)
		t.mode = &"replace" if bool(cand["occupied"]) else &"insert"
		t.ok = code == &""
		t.reason_code = code
		out.append(t)
	_restore_context(saved)
	return out


## ED-U1~U5: 되돌리기 1칸. 실행 중(read-only)이거나 기록이 없으면 false
func undo() -> bool:
	if _read_only or _undo.is_empty():
		return false
	var e: Dictionary = _undo.pop_back()
	_rollback(e["steps"])
	_redo.push_back(e)
	_fix_cursor()
	changed.emit(_change(&"undo", e["ids"]))
	return true


func redo() -> bool:
	if _read_only or _redo.is_empty():
		return false
	var e: Dictionary = _redo.pop_back()
	for step: Dictionary in (e["steps"] as Array):
		_do(step)
	_undo.push_back(e)
	_fix_cursor()
	changed.emit(_change(&"redo", e["ids"]))
	return true


func can_undo() -> bool:
	return not _read_only and not _undo.is_empty()


func can_redo() -> bool:
	return not _read_only and not _redo.is_empty()


## §3.5 — 실행 중 true: apply·undo·redo가 edit_locked(undo·redo는 false)
func set_read_only(locked: bool) -> void:
	_read_only = locked


func is_read_only() -> bool:
	return _read_only


## ED-U4 — 스테이지를 나갈 때 기록 비우기
func clear_history() -> void:
	_undo.clear()
	_redo.clear()


# =====================================================================================================================
# 읽기 (P3 척추)
# =====================================================================================================================

func find_node(node_id: String) -> ProgramNode:
	var e: Variant = _index.get(node_id, null)
	return (e as Dictionary)["node"] if e != null else null


## 노드가 있는 자리. 루트 = {"" , main|functions, i}, 문장 목록 = {부모, body|then|else, i}, 식 슬롯 = {부모, slot, -1},
## params 식 = {부모, "input:<이름>", -1}(CODING_ENGINE §3.2 SlotAddress). 없으면 null
func address_of(node_id: String) -> SlotAddress:
	var e: Variant = _index.get(node_id, null)
	if e == null:
		return null
	return _copy_addr((e as Dictionary)["address"])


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


## 노드의 슬롯 깊이(루트 목록 = 1). 없으면 0
func depth_of(node_id: String) -> int:
	var e: Variant = _index.get(node_id, null)
	return int((e as Dictionary)["depth"]) if e != null else 0


# =====================================================================================================================
# 삽입 커서 ED-CUR (§3.3)
# =====================================================================================================================

## ED-CUR1: 처음 = main 끝. 늘 새 객체(고쳐도 모델은 그대로)
func get_cursor() -> SlotAddress:
	if _cursor == null:
		var a := SlotAddress.new()
		a.parent_id = ""
		a.slot = &"main"
		a.index = _list_len("", "main")
		return a
	return _copy_addr(_cursor)


## ED-CUR1: 틈·빈 칸을 탭하면 그리로. 없는 자리면 main 끝
func set_cursor(at: SlotAddress) -> void:
	_cursor = _copy_addr(at)
	_fix_cursor()


## ED-CUR3: 탭한 블록이 들어갈 자리. 식 블록 = 커서가 맞는 식 칸이면 그 칸, 아니면 선택된 블록 → 커서 바로 앞 블록 순으로 첫 번째 빈 호환
## 식 칸, 없으면 null(거절 — "이 블록은 빈칸(◇)에 끼워 줘"). 문장 블록 = 커서가 문장 틈이면 그 틈, 식 칸이면 그 문장 뒤(ED-CUR2 규칙).
func tap_target(block_id: StringName, selected_node_id: String = "") -> SlotAddress:
	var cur: SlotAddress = get_cursor()
	var cur_d: Dictionary = _addr_dict(cur)
	var is_expr_block: bool = _is_expression_block(block_id)
	var cur_kind: String = _slot_kind(String(cur.slot))
	if not is_expr_block:
		if cur_kind == "list":
			return cur
		var stmt: String = _statement_of(cur.parent_id)
		return _to_slot_address(_after_statement(stmt)) if not stmt.is_empty() else get_cursor()
	if cur_kind != "list" and _place_code(block_id, cur_d) == &"":
		return cur
	var owners: Array[String] = []
	if not selected_node_id.is_empty() and _raw_index.has(selected_node_id):
		owners.append(_statement_of(selected_node_id))
	if cur_kind == "list" and cur.index > 0:
		var before: Array = _list_at(cur.parent_id, String(cur.slot))
		if before.size() >= cur.index and typeof(before[cur.index - 1]) == TYPE_DICTIONARY:
			owners.append(String((before[cur.index - 1] as Dictionary).get("node_id", "")))
	elif cur_kind != "list":
		owners.append(_statement_of(cur.parent_id))
	for owner: String in owners:
		if owner.is_empty() or not _raw_index.has(owner):
			continue
		var found: Dictionary = _first_empty_expr(owner, block_id, false)
		if not found.is_empty():
			return _to_slot_address(found)
	return null


# =====================================================================================================================
# 실행기 — 연산별 사전 조건 → 기본 변경
# =====================================================================================================================

func _execute(op: EditOp) -> Result:
	match op.kind:
		&"insert_node":
			return _exec_insert(op)
		&"move_node":
			return _exec_move(op)
		&"remove_node":
			return _exec_remove(op.node_id, false)
		&"set_param":
			return _exec_set_param(op)
		&"wrap":
			return _exec_wrap(op)
		&"unwrap":
			return _exec_unwrap(op)
		&"duplicate":
			return _exec_duplicate(op)
		&"define_function":
			return _exec_define_function(op)
		&"remove_function":
			return _exec_remove(op.node_id, true)
		&"declare_variable":
			return _exec_declare_variable(op)
		&"remove_variable", &"set_variable_label", &"set_variable_initial":
			return _exec_variable_edit(op)
		&"composite":
			return _exec_composite(op)
	return _fail(&"bad_op", "unknown EditOp kind %s" % op.kind)


## ED-INS — 새 노드에 n+next_node_seq를 앞순서로, 식 자리가 차 있으면 바꿔 끼우기(옛 식은 지움)
func _exec_insert(op: EditOp) -> Result:
	if op.at == null or typeof(op.template.get("block_id", null)) != TYPE_STRING:
		return _fail(&"bad_op", "insert_node needs template.block_id and at")
	var node: Dictionary = _make_subtree(op.template)
	var at: Dictionary = _addr_dict(op.at)
	var pre: Dictionary = _prepare_insert(node)
	if pre["source_code"] != &"":
		return _fail(pre["source_code"], "insert rejected")
	var chk: Dictionary = _check_insert(node, at, pre)
	if chk["code"] != &"":
		return _fail(chk["code"], "insert of %s rejected" % String(node["block_id"]), chk.get("args", {}))
	_assign_ids(node)
	var steps: Array = []
	var ids: PackedStringArray = _subtree_ids(node)
	var res: Dictionary = chk["resolved"]
	var occupant: Dictionary = res["occupant"]
	if not occupant.is_empty():
		ids.append_array(_subtree_ids(occupant))
		_run(steps, {"t": "detach", "p": at["p"], "s": at["s"], "i": -1, "node": occupant.duplicate(true)})
	if bool(res["literal"]):
		_run(steps, _param_step(String(at["p"]), _input_name(String(at["s"])), null, false))
	var place: Dictionary = {"p": at["p"], "s": at["s"], "i": int(at["i"]) if res["kind"] == "list" else -1}
	_run(steps, {"t": "attach", "p": place["p"], "s": place["s"], "i": place["i"], "node": node.duplicate(true)})
	var nid: String = String(node["node_id"])
	if res["kind"] == "list":
		_cursor = _to_slot_address(_cursor_for_statement(nid))
	else:
		_cursor = _to_slot_address(_cursor_after_expression(nid))
	return _ok(steps, ids, nid)


## ED-MOV — 부분 트리를 그대로 옮김(node_id 유지). 같은 목록 안 이동은 index 보정(to.index = 옮기기 전 목록의 틈)
func _exec_move(op: EditOp) -> Result:
	if not _raw_index.has(op.node_id):
		return _fail(&"not_found", "node %s not found" % op.node_id)
	if op.to == null:
		return _fail(&"bad_slot", "move_node needs a destination")
	var pre: Dictionary = _prepare_move(op.node_id)
	if pre["source_code"] != &"":
		return _fail(pre["source_code"], "node %s cannot move" % op.node_id)
	var to: Dictionary = _addr_dict(op.to)
	var chk: Dictionary = _check_move(op.node_id, to, pre)
	if chk["code"] != &"":
		return _fail(chk["code"], "move of %s rejected" % op.node_id)
	var src: Dictionary = pre["src"]
	var steps: Array = []
	if bool(chk["noop"]):
		return _ok(steps, PackedStringArray(), null)
	var node: Dictionary = _raw_index[op.node_id]
	var ids: PackedStringArray = _subtree_ids(node)
	var keep_cursor: bool = _cursor != null and (ids.has(_cursor.parent_id))
	var saved_cursor: SlotAddress = _copy_addr(_cursor)
	_run(steps, {"t": "detach", "p": src["p"], "s": src["s"], "i": src["i"], "node": node.duplicate(true)})
	var place: Dictionary = to.duplicate()
	var kind: String = _slot_kind(String(to["s"]))
	if kind == "list" and to["p"] == src["p"] and to["s"] == src["s"] and int(to["i"]) > int(src["i"]):
		place["i"] = int(to["i"]) - 1
	if kind != "list":
		place["i"] = -1
		var res: Dictionary = _resolve(to)
		var occupant: Dictionary = res["occupant"]
		if not occupant.is_empty():
			ids.append_array(_subtree_ids(occupant))
			_run(steps, {"t": "detach", "p": to["p"], "s": to["s"], "i": -1, "node": occupant.duplicate(true)})
		if bool(res["literal"]):
			_run(steps, _param_step(String(to["p"]), _input_name(String(to["s"])), null, false))
	_run(steps, {"t": "attach", "p": place["p"], "s": place["s"], "i": place["i"], "node": node.duplicate(true)})
	if keep_cursor:
		_cursor = saved_cursor
		_fix_cursor()
	return _ok(steps, ids, null)


## ED-DEL — 부분 트리 삭제 / ED-FN 함수 삭제(as_function = remove_function). function_define을 remove_node로 지워도 함수 삭제 규칙을 쓴다.
func _exec_remove(node_id: String, as_function: bool) -> Result:
	if not _raw_index.has(node_id):
		return _fail(&"not_found", "node %s not found" % node_id)
	var node: Dictionary = _raw_index[node_id]
	var is_fn: bool = String(node.get("block_id", "")) == "function_define"
	if as_function and not is_fn:
		return _fail(&"wrong_context", "node %s is not a function definition" % node_id)
	if _has_locked(node):
		return _fail(&"locked", "node %s is locked" % node_id)
	if is_fn:
		var callers: PackedStringArray = _callers_of(String(_params_of(node).get("function_id", "")), _subtree_ids(node))
		if not callers.is_empty():
			return _fail(&"function_in_use", "function is still called", {"node_ids": Array(callers)})
	var src: Dictionary = _addr_dict(address_of(node_id))
	var steps: Array = []
	_run(steps, {"t": "detach", "p": src["p"], "s": src["s"], "i": src["i"], "node": node.duplicate(true)})
	return _ok(steps, _subtree_ids(node), null)


## ED-SET — 입력값 변경(리터럴·ref·enum만 — 식은 insert/move). 같은 merge_key 연속 변경은 되돌리기 1칸(ED-U2)
func _exec_set_param(op: EditOp) -> Result:
	if not _raw_index.has(op.node_id):
		return _fail(&"not_found", "node %s not found" % op.node_id)
	var node: Dictionary = _raw_index[op.node_id]
	if bool(node.get("locked", false)):
		return _fail(&"locked", "node %s is locked" % op.node_id)
	var name_s: String = String(op.name)
	var chk: Dictionary = _param_check(String(node.get("block_id", "")), name_s, op.value)
	if chk["code"] != &"":
		return _fail(chk["code"], "set_param %s.%s rejected" % [op.node_id, name_s], chk.get("args", {}))
	var params: Dictionary = _params_of(node)
	var new_value: Variant = chk["value"]
	var ids: PackedStringArray = PackedStringArray([op.node_id])
	if params.has(name_s) and typeof(params[name_s]) == typeof(new_value) and params[name_s] == new_value:
		return _ok([], ids, null)
	if params.has(name_s) and typeof(params[name_s]) == TYPE_DICTIONARY:
		ids.append_array(_subtree_ids(params[name_s]))
	var steps: Array = []
	_run(steps, _param_step(op.node_id, name_s, new_value, true))
	return _ok(steps, ids, null)


## ED-WRAP — 한 목록 안 연속 문장을 감싸는 블록(첫 문장 슬롯)으로
func _exec_wrap(op: EditOp) -> Result:
	if op.node_ids.is_empty():
		return _fail(&"bad_op", "wrap needs node ids")
	var picked: Array[Dictionary] = []
	var list_p: String = ""
	var list_s: String = ""
	for id: String in op.node_ids:
		if not _raw_index.has(id):
			return _fail(&"not_found", "node %s not found" % id)
		var a: Dictionary = _addr_dict(address_of(id))
		if _slot_kind(String(a["s"])) != "list":
			return _fail(&"not_contiguous", "only statements in one list can be wrapped")
		if picked.is_empty():
			list_p = a["p"]
			list_s = a["s"]
		elif a["p"] != list_p or a["s"] != list_s:
			return _fail(&"not_contiguous", "statements are not in the same list")
		picked.append(a)
	picked.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["i"]) < int(y["i"]))
	for k: int in range(1, picked.size()):
		if int(picked[k]["i"]) != int(picked[k - 1]["i"]) + 1:
			return _fail(&"not_contiguous", "statements to wrap must be contiguous")
	var wslot: String = _first_list_slot(String(op.wrapper_block_id))
	if wslot.is_empty():
		return _fail(&"wrong_context", "%s cannot wrap statements" % op.wrapper_block_id)
	var wrapped: Array[Dictionary] = []
	for a: Dictionary in picked:
		var n: Dictionary = _list_at(list_p, list_s)[int(a["i"])]
		if _has_locked(n):
			return _fail(&"locked", "a wrapped statement is locked")
		wrapped.append(n)
	var wrapper: Dictionary = _make_subtree({"block_id": String(op.wrapper_block_id)})
	var at: Dictionary = {"p": list_p, "s": list_s, "i": int(picked[0]["i"])}
	var code: StringName = _place_code(op.wrapper_block_id, at)
	if code == &"" and _registry != null:
		for n: Dictionary in wrapped:
			code = _registry.can_place(StringName(String(n.get("block_id", ""))), op.wrapper_block_id, StringName(wslot)).code
			if code != &"":
				break
	if code == &"":
		var height: int = 0
		for n: Dictionary in wrapped:
			height = maxi(height, _height(n))
		if _addr_depth(at) + maxi(height, _height(wrapper) - 1) > ExecutionLimits.MAX_DEPTH:
			code = &"too_deep"
	if code == &"" and node_count() + _preorder(wrapper).size() > ExecutionLimits.MAX_NODES:
		code = &"too_many_nodes"
	var none: Array[Dictionary] = []
	if code == &"":
		code = _limit_code(_preorder(wrapper), none)
	if code != &"":
		return _fail(code, "wrap rejected")
	_assign_ids(wrapper)
	var steps: Array = []
	var ids: PackedStringArray = PackedStringArray([String(wrapper["node_id"])])
	for k: int in range(picked.size() - 1, -1, -1):
		var n: Dictionary = _list_at(list_p, list_s)[int(picked[k]["i"])]
		_run(steps, {"t": "detach", "p": list_p, "s": list_s, "i": int(picked[k]["i"]), "node": n.duplicate(true)})
	var inner: Array = []
	for n: Dictionary in wrapped:
		inner.append(n.duplicate(true))
		ids.append(String(n.get("node_id", "")))
	wrapper[wslot] = inner
	_run(steps, {"t": "attach", "p": list_p, "s": list_s, "i": int(at["i"]), "node": wrapper.duplicate(true)})
	return _ok(steps, ids, String(wrapper["node_id"]))


## ED-UNWRAP — 감싸개를 없애고 안쪽 문장을 그 자리에 펼침(if_else = then 다음 else). 조건·횟수 식은 지움
func _exec_unwrap(op: EditOp) -> Result:
	if not _raw_index.has(op.node_id):
		return _fail(&"not_found", "node %s not found" % op.node_id)
	var node: Dictionary = _raw_index[op.node_id]
	var bid: String = String(node.get("block_id", ""))
	var lists: Array[String] = _list_slots_of(bid)
	var at: Dictionary = _addr_dict(address_of(op.node_id))
	if lists.is_empty() or _slot_kind(String(at["s"])) != "list" or bid == "function_define":
		return _fail(&"not_wrapper", "node %s is not a wrapping block" % op.node_id)
	if _has_locked(node):
		return _fail(&"locked", "node %s is locked" % op.node_id)
	var children: Array[Dictionary] = []
	for s: String in lists:
		var lv: Variant = node.get(s, null)
		if lv is Array:
			for c: Variant in (lv as Array):
				if typeof(c) == TYPE_DICTIONARY:
					children.append((c as Dictionary).duplicate(true))
	var steps: Array = []
	_run(steps, {"t": "detach", "p": at["p"], "s": at["s"], "i": at["i"], "node": node.duplicate(true)})
	for k: int in range(children.size()):
		_run(steps, {"t": "attach", "p": at["p"], "s": at["s"], "i": int(at["i"]) + k, "node": children[k]})
	return _ok(steps, _subtree_ids(node), null)


## ED-DUP — 문장 부분 트리를 새 ID로 복사해 바로 뒤에(복사본은 잠기지 않는다)
func _exec_duplicate(op: EditOp) -> Result:
	if not _raw_index.has(op.node_id):
		return _fail(&"not_found", "node %s not found" % op.node_id)
	var node: Dictionary = _raw_index[op.node_id]
	var at: Dictionary = _addr_dict(address_of(op.node_id))
	if _slot_kind(String(at["s"])) != "list" or String(node.get("block_id", "")) == "function_define":
		return _fail(&"wrong_context", "only statements can be duplicated")
	var copy: Dictionary = node.duplicate(true)
	for n: Dictionary in _preorder(copy):
		n.erase("node_id")
		n.erase("locked")
	var added: Array[Dictionary] = _preorder(copy)
	var code: StringName = &""
	if node_count() + added.size() > ExecutionLimits.MAX_NODES:
		code = &"too_many_nodes"
	var none: Array[Dictionary] = []
	if code == &"":
		code = _limit_code(added, none)
	if code != &"":
		return _fail(code, "duplicate rejected")
	_assign_ids(copy)
	var steps: Array = []
	_run(steps, {"t": "attach", "p": at["p"], "s": at["s"], "i": int(at["i"]) + 1, "node": copy.duplicate(true)})
	return _ok(steps, _subtree_ids(copy), String(copy["node_id"]))


## ED-FN — functions에 function_define 추가, function_id = 쓰지 않은 가장 작은 fN(N ≤ 8)
func _exec_define_function(op: EditOp) -> Result:
	var fid: String = _free_function_id()
	if fid.is_empty() or _function_count() >= _max_functions():
		return _fail(&"function_limit", "no more functions can be defined", {"max": _max_functions()})
	var lk: String = op.label_key
	if lk.is_empty():
		lk = FUNC_LABELS[fid.substr(1).to_int() - 1]
	var node: Dictionary = {"block_id": "function_define", "params": {"function_id": fid, "label_key": lk}, "body": []}
	var added: Array[Dictionary] = [node]
	var none: Array[Dictionary] = []
	var code: StringName = _limit_code(added, none)
	if code == &"" and node_count() + 1 > ExecutionLimits.MAX_NODES:
		code = &"too_many_nodes"
	if code != &"":
		return _fail(code, "define_function rejected")
	_assign_ids(node)
	var steps: Array = []
	_run(steps, {"t": "attach", "p": "", "s": "functions", "i": _list_len("", "functions"), "node": node.duplicate(true)})
	return _ok(steps, PackedStringArray([String(node["node_id"])]), String(node["node_id"]))


## ED-VAR 선언 — variables에 추가(vN = 쓰지 않은 가장 작은 번호). 블록이 아니라 블록 수 0
func _exec_declare_variable(op: EditOp) -> Result:
	if _variable_count() >= _max_variables():
		return _fail(&"variable_limit", "no more variables can be declared", {"max": _max_variables()})
	if op.initial < ExecutionLimits.INT_MIN or op.initial > ExecutionLimits.INT_MAX:
		return _fail(&"param_out_of_range", "initial outside -9999~9999", {"min": ExecutionLimits.INT_MIN, "max": ExecutionLimits.INT_MAX})
	var used: Dictionary = {}
	for v: Variant in _var_list():
		if typeof(v) == TYPE_DICTIONARY:
			used[String((v as Dictionary).get("variable_id", ""))] = true
	var k: int = 1
	while used.has("v%d" % k):
		k += 1
	var vid: String = "v%d" % k
	var decl: Dictionary = {"variable_id": vid, "initial": op.initial}
	if not op.label_key.is_empty():
		decl["label_key"] = op.label_key
	var steps: Array = []
	_run(steps, {"t": "var_ins", "index": _var_list().size(), "decl": decl})
	return _ok(steps, PackedStringArray(), vid)


## ED-VAR 삭제·이름·초기값 — 스테이지 프리셋 변수는 삭제·이름 변경 불가(locked), 참조가 있으면 삭제 불가(variable_in_use)
func _exec_variable_edit(op: EditOp) -> Result:
	var idx: int = _var_index(op.variable_id)
	if idx < 0:
		return _fail(&"not_found", "variable %s not found" % op.variable_id)
	var preset: bool = _is_preset_variable(op.variable_id)
	var steps: Array = []
	match op.kind:
		&"remove_variable":
			if preset:
				return _fail(&"locked", "stage preset variable cannot be removed")
			var refs: PackedStringArray = _variable_refs(op.variable_id)
			if not refs.is_empty():
				return _fail(&"variable_in_use", "variable is still used", {"node_ids": Array(refs)})
			_run(steps, {"t": "var_del", "index": idx, "decl": (_var_list()[idx] as Dictionary).duplicate(true)})
		&"set_variable_label":
			if preset:
				return _fail(&"locked", "stage preset variable cannot be renamed")
			_run(steps, _var_field_step(idx, "label_key", op.label_key))
		_:
			if op.initial < ExecutionLimits.INT_MIN or op.initial > ExecutionLimits.INT_MAX:
				return _fail(&"param_out_of_range", "initial outside -9999~9999",
						{"min": ExecutionLimits.INT_MIN, "max": ExecutionLimits.INT_MAX})
			_run(steps, _var_field_step(idx, "initial", op.initial))
	return _ok(steps, PackedStringArray(), null)


## ED-BATCH — 전부 적용하거나 하나도 안 함. 되돌리기 1칸
func _exec_composite(op: EditOp) -> Result:
	var steps: Array = []
	var ids: PackedStringArray = PackedStringArray()
	var results: Array = []
	for sub: EditOp in op.ops:
		var r: Result = _execute(sub) if sub != null else _fail(&"bad_op", "null EditOp in composite")
		if not r.ok:
			_rollback(steps)
			return r
		var info: Dictionary = r.value
		steps.append_array(info["steps"])
		ids.append_array(info["ids"])
		results.append(info["result"])
	return _ok(steps, ids, results)


# =====================================================================================================================
# 사전 조건 — apply와 drop_targets가 같은 판정을 쓴다
# =====================================================================================================================

## 넣을 부분 트리에 대한 판정 재료(자리와 무관)
func _prepare_insert(node: Dictionary) -> Dictionary:
	var nodes: Array[Dictionary] = _preorder(node)
	var code: StringName = &""
	if String(node.get("block_id", "")) == "function_define" and _function_count() >= _max_functions():
		code = &"function_limit"
	return {"nodes": nodes, "height": _height(node), "calls": _calls_in(nodes, {}), "source_code": code}


## 넣기 판정: 자리 → DT-1 → DT-2 → DT-3 → DT-4 → DT-6 → DT-7(잠긴 식 바꿔 끼움)
func _check_insert(node: Dictionary, at: Dictionary, pre: Dictionary) -> Dictionary:
	var res: Dictionary = _resolve(at)
	var out: Dictionary = {"code": &"", "resolved": res}
	if res["code"] != &"":
		out["code"] = res["code"]
		return out
	var occupant: Dictionary = res["occupant"]
	var removed: Array[Dictionary] = _preorder(occupant)
	var code: StringName = _place_code(StringName(String(node.get("block_id", ""))), at)
	if code == &"" and _addr_depth(at) + int(pre["height"]) - 1 > ExecutionLimits.MAX_DEPTH:
		code = &"too_deep"
	if code == &"" and node_count() - removed.size() + (pre["nodes"] as Array).size() > ExecutionLimits.MAX_NODES:
		code = &"too_many_nodes"
	if code == &"":
		code = _limit_code(pre["nodes"], removed)
	if code == &"" and _creates_cycle(_function_at(String(at["p"])), pre["calls"], {}):
		code = &"recursive_call"
	if code == &"" and not occupant.is_empty() and _has_locked(occupant):
		code = &"locked"
	out["code"] = code
	return out


## 옮길 노드에 대한 판정 재료. source_code = 잠긴 노드(자신·안쪽)면 locked(DT-7 — 모든 자리에 같다)
func _prepare_move(node_id: String) -> Dictionary:
	var node: Dictionary = _raw_index[node_id]
	var nodes: Array[Dictionary] = _preorder(node)
	var excluded: Dictionary = {}
	for n: Dictionary in nodes:
		excluded[String(n.get("node_id", ""))] = true
	return {"nodes": nodes, "height": _height(node), "calls": _calls_in(nodes, {}), "excluded": excluded,
			"src": _addr_dict(address_of(node_id)), "source_code": &"locked" if _has_locked(node) else &""}


## 옮기기 판정: 자리 → DT-1 → DT-5(자기 안) → DT-2 → DT-6 → DT-7(잠긴 식 바꿔 끼움). 개수는 늘지 않는다(DT-3·DT-4 해당 없음)
func _check_move(node_id: String, to: Dictionary, pre: Dictionary) -> Dictionary:
	var out: Dictionary = {"code": &"", "noop": false}
	var res: Dictionary = _resolve(to)
	if res["code"] != &"":
		out["code"] = res["code"]
		return out
	var node: Dictionary = _raw_index[node_id]
	var code: StringName = _place_code(StringName(String(node.get("block_id", ""))), to)
	var excluded: Dictionary = pre["excluded"]
	if code == &"" and (excluded.has(String(to["p"]))):
		code = &"into_itself"
	if code == &"" and _addr_depth(to) + int(pre["height"]) - 1 > ExecutionLimits.MAX_DEPTH:
		code = &"too_deep"
	var src: Dictionary = pre["src"]
	if code == &"" and _creates_cycle(_function_at(String(to["p"])), pre["calls"], excluded):
		code = &"recursive_call"
	var occupant: Dictionary = res["occupant"]
	if code == &"" and not occupant.is_empty() and String(occupant.get("node_id", "")) != node_id and _has_locked(occupant):
		code = &"locked"
	out["code"] = code
	if code == &"":
		var kind: String = res["kind"]
		if kind == "list":
			out["noop"] = to["p"] == src["p"] and to["s"] == src["s"] \
					and (int(to["i"]) == int(src["i"]) or int(to["i"]) == int(src["i"]) + 1)
		else:
			out["noop"] = String(occupant.get("node_id", "")) == node_id
	return out


## 자리 해석: kind(list·expr·input) · occupant(식 자리에 있는 노드 사전) · literal(입력에 리터럴이 있음) · code(자리가 없으면 bad_slot)
func _resolve(at: Dictionary) -> Dictionary:
	var out: Dictionary = {"code": &"", "kind": "", "occupant": {}, "literal": false}
	var p: String = String(at.get("p", ""))
	var s: String = String(at.get("s", ""))
	var kind: String = _slot_kind(s)
	out["kind"] = kind
	if p.is_empty():
		if not ROOT_SLOTS.has(s):
			out["code"] = &"bad_slot"
		elif int(at.get("i", -1)) < 0 or int(at.get("i", -1)) > _list_len("", s):
			out["code"] = &"bad_slot"
		return out
	if not _raw_index.has(p) or kind.is_empty():
		out["code"] = &"bad_slot"
		return out
	var parent: Dictionary = _raw_index[p]
	if kind == "list":
		if int(at.get("i", -1)) < 0 or int(at.get("i", -1)) > _list_len(p, s):
			out["code"] = &"bad_slot"
		return out
	var cur: Variant = parent.get(s, null) if kind == "expr" else _params_of(parent).get(_input_name(s), null)
	if typeof(cur) == TYPE_DICTIONARY:
		out["occupant"] = cur
	elif kind == "input" and cur != null:
		out["literal"] = true
	return out


## DT-1 — 레지스트리 can_place(루트·문장·식·입력). 레지스트리가 없으면 통과
func _place_code(block_id: StringName, at: Dictionary) -> StringName:
	if _registry == null:
		return &""
	var p: String = String(at.get("p", ""))
	var parent_block: StringName = &""
	if not p.is_empty():
		if not _raw_index.has(p):
			return &"bad_slot"
		parent_block = StringName(String((_raw_index[p] as Dictionary).get("block_id", "")))
	return _registry.can_place(block_id, parent_block, StringName(String(at.get("s", "")))).code


## DT-4 — block_limits·max_blocks(늘어날 때만 거부 — 이미 넘친 초안은 지우지 않는다 §3.8). 팔레트가 없으면 통과
func _limit_code(added: Array[Dictionary], removed: Array[Dictionary]) -> StringName:
	if _palette == null:
		return &""
	var delta: Dictionary = {}
	for n: Dictionary in added:
		var b: String = String(n.get("block_id", ""))
		delta[b] = int(delta.get(b, 0)) + 1
	for n: Dictionary in removed:
		var b: String = String(n.get("block_id", ""))
		delta[b] = int(delta.get(b, 0)) - 1
	for b: Variant in delta.keys():
		var key: String = String(b)
		if int(delta[b]) > 0 and _palette.block_limits.has(key):
			if count_block(StringName(key)) + int(delta[b]) > int(_palette.block_limits[key]):
				return &"block_limit"
	if _palette.max_blocks != null and _registry != null:
		var grow: int = 0
		for b: Variant in delta.keys():
			if _registry.counts_as_block(StringName(String(b))):
				grow += int(delta[b])
		if grow > 0 and count_blocks(_registry) + grow > int(_palette.max_blocks):
			return &"max_blocks"
	return &""


## ED-SET 사전 조건 — 리터럴만, (문맥이 있으면) 입력 이름·타입·범위(블록 min~max ∩ palette.input_limits, ±9999). value = 정규화한 값
func _param_check(block_id: String, name_s: String, value: Variant) -> Dictionary:
	var out: Dictionary = {"code": &"", "value": value}
	var t: int = typeof(value)
	if t == TYPE_DICTIONARY or t == TYPE_ARRAY or t == TYPE_OBJECT or t == TYPE_NIL:
		out["code"] = &"bad_param"
		return out
	if t == TYPE_STRING_NAME:
		out["value"] = String(value)
	if _registry == null or not _registry.has_block(StringName(block_id)):
		if Ids.is_json_int(value) and t == TYPE_FLOAT:
			out["value"] = Ids.to_json_int(value)
		return out
	var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(_registry.get_block(StringName(block_id)), StringName(name_s))
	if ip == null:
		out["code"] = &"bad_param"
		return out
	var v: Variant = out["value"]
	var good: bool = true
	match ip.type:
		&"int":
			good = Ids.is_json_int(v) and typeof(v) != TYPE_BOOL
			if good:
				var n: int = Ids.to_json_int(v)
				out["value"] = n
				var span: Array[int] = ProgramValidator.input_range(StringName(block_id), ip, _palette)
				if n < span[0] or n > span[1]:
					out["code"] = &"param_out_of_range"
					out["args"] = {"min": span[0], "max": span[1], "value": n}
					return out
		&"bool":
			good = typeof(v) == TYPE_BOOL
		&"enum":
			good = typeof(v) == TYPE_STRING and ip.values.has(String(v))
		&"text":
			good = typeof(v) == TYPE_STRING and String(v).length() <= ip.max_length
		&"function_ref":
			good = typeof(v) == TYPE_STRING and Ids.is_function_id(v)
		&"variable_ref":
			good = typeof(v) == TYPE_STRING and Ids.is_variable_id(v)
	if not good:
		out["code"] = &"bad_param"
	return out


## DT-6 — dest 함수 몸체에 calls(function_id들)를 더하면 호출 그래프에 고리가 생기는가(excluded = 옮기는 부분 트리 — 옛 자리 호출은 뺀다)
func _creates_cycle(dest: String, calls: Array[String], excluded: Dictionary) -> bool:
	if dest.is_empty() or calls.is_empty():
		return false
	var graph: Dictionary = {}
	for f: Dictionary in _function_defs():
		var fid: String = String(_params_of(f).get("function_id", ""))
		if graph.has(fid):
			continue
		var body: Array[Dictionary] = _preorder(f)
		body.pop_front()
		graph[fid] = _calls_in(body, excluded)
	for start: String in calls:
		var stack: Array[String] = [start]
		var seen: Dictionary = {}
		while not stack.is_empty():
			var f: String = stack.pop_back()
			if f == dest:
				return true
			if seen.has(f):
				continue
			seen[f] = true
			var nxt: Variant = graph.get(f, null)
			if nxt is Array:
				for g: Variant in (nxt as Array):
					stack.append(String(g))
	return false


## 판정용 부분 트리 — 템플릿 깊은 복사(node_id·locked 지움) + 자동 채움(§3.6: 식 슬롯 value_number, 문맥이 있으면 int 입력 기본값 —
## input_limits로 좁힌 범위 밖이면 min) + function_define이면 빈 function_id·이름 채움
func _make_subtree(template: Dictionary) -> Dictionary:
	var node: Dictionary = MsgCodec.to_json_value(template)
	for n: Dictionary in _preorder(node):
		n.erase("node_id")
		n.erase("locked")
		var bid: String = String(n.get("block_id", ""))
		if n.has("params") and typeof(n["params"]) != TYPE_DICTIONARY:
			n.erase("params")
		var fill: Dictionary = AUTOFILL.get(bid, {})
		for s: Variant in fill.keys():
			if typeof(n.get(s, null)) != TYPE_DICTIONARY:
				n[s] = {"block_id": "value_number", "params": {"value": int(fill[s])}}
		_fill_defaults(n)
		if bid == "function_define":
			var params: Dictionary = n.get("params", {})
			var fid: Variant = params.get("function_id", null)
			if typeof(fid) != TYPE_STRING or not Ids.is_function_id(fid):
				var free: String = _free_function_id()
				if not free.is_empty():
					params["function_id"] = free
					if not params.has("label_key"):
						params["label_key"] = FUNC_LABELS[free.substr(1).to_int() - 1]
				n["params"] = params
			if not n.has("body"):
				n["body"] = []
	return node


## int 입력 기본값(문맥이 있을 때) — 이미 값(리터럴·식)이 있으면 그대로
func _fill_defaults(n: Dictionary) -> void:
	if _registry == null:
		return
	var bid: StringName = StringName(String(n.get("block_id", "")))
	var def: BlockDefinition = _registry.get_block(bid)
	if def == null:
		return
	for ip: BlockDefinition.BlockInputParam in def.inputs:
		if ip.type != &"int" or typeof(ip.default_value) != TYPE_INT:
			continue
		var params: Dictionary = n.get("params", {})
		if params.has(String(ip.name)):
			continue
		var span: Array[int] = ProgramValidator.input_range(bid, ip, _palette)
		var dv: int = ip.default_value
		params[String(ip.name)] = dv if dv >= span[0] and dv <= span[1] else span[0]
		n["params"] = params


func _assign_ids(node: Dictionary) -> void:
	var seq: int = _seq()
	for n: Dictionary in _preorder(node):
		if not n.has("node_id"):
			n["node_id"] = "n%d" % seq
			seq += 1
	_set_seq(seq)


# =====================================================================================================================
# 기본 변경 — attach·detach·param·var_ins·var_del·var_field (되돌리기 = 같은 기록의 역변경)
# =====================================================================================================================

func _run(steps: Array, step: Dictionary) -> void:
	_do(step)
	steps.append(step)


func _rollback(steps: Array) -> void:
	for k: int in range(steps.size() - 1, -1, -1):
		_undo_step(steps[k])


func _do(step: Dictionary) -> void:
	match String(step["t"]):
		"attach":
			step["mk"] = _attach(String(step["p"]), String(step["s"]), int(step["i"]), step["node"])
		"detach":
			_detach(String(step["p"]), String(step["s"]), int(step["i"]), false)
		"param":
			step["mk"] = _set_param_raw(String(step["id"]), String(step["name"]), bool(step["has_new"]), step["new"], false)
		"var_ins":
			_var_insert(int(step["index"]), step["decl"])
		"var_del":
			_var_remove(int(step["index"]))
		"var_field":
			_var_set(int(step["index"]), String(step["field"]), bool(step["has_new"]), step["new"])
	_build()


func _undo_step(step: Dictionary) -> void:
	match String(step["t"]):
		"attach":
			_detach(String(step["p"]), String(step["s"]), int(step["i"]), bool(step.get("mk", false)))
		"detach":
			_attach(String(step["p"]), String(step["s"]), int(step["i"]), step["node"])
		"param":
			_set_param_raw(String(step["id"]), String(step["name"]), bool(step["has_old"]), step["old"], bool(step.get("mk", false)))
		"var_ins":
			_var_remove(int(step["index"]))
		"var_del":
			_var_insert(int(step["index"]), step["decl"])
		"var_field":
			_var_set(int(step["index"]), String(step["field"]), bool(step["has_old"]), step["old"])
	_build()


## 노드를 자리에 붙인다(깊은 복사). 담을 목록·params를 새로 만들었으면 true(되돌릴 때 비면 지운다 — 원본 모양 그대로)
func _attach(p: String, s: String, i: int, node: Dictionary) -> bool:
	var holder: Dictionary = _raw if p.is_empty() else _raw_index[p]
	var copy: Dictionary = node.duplicate(true)
	var made: bool = false
	match _slot_kind(s):
		"list":
			if typeof(holder.get(s, null)) != TYPE_ARRAY:
				holder[s] = []
				made = true
			(holder[s] as Array).insert(i, copy)
			_cursor_shift(p, s, i, 1)
		"expr":
			holder[s] = copy
		"input":
			if typeof(holder.get("params", null)) != TYPE_DICTIONARY:
				holder["params"] = {}
				made = true
			(holder["params"] as Dictionary)[_input_name(s)] = copy
	return made


## 자리의 노드를 뗀다. drop_empty = 붙일 때 만든 담을 것이면 비었을 때 지운다. 커서가 떼어 낸 부분 트리 안이면 그 자리로(ED-CUR5)
func _detach(p: String, s: String, i: int, drop_empty: bool) -> void:
	var holder: Dictionary = _raw if p.is_empty() else _raw_index[p]
	var removed: Variant = null
	match _slot_kind(s):
		"list":
			var arr: Array = holder[s]
			removed = arr[i]
			arr.remove_at(i)
			if drop_empty and arr.is_empty():
				holder.erase(s)
			_cursor_shift(p, s, i, -1)
		"expr":
			removed = holder.get(s, null)
			holder.erase(s)
		"input":
			var params: Dictionary = holder["params"]
			removed = params.get(_input_name(s), null)
			params.erase(_input_name(s))
			if drop_empty and params.is_empty():
				holder.erase("params")
	if _cursor != null and typeof(removed) == TYPE_DICTIONARY and _subtree_ids(removed).has(_cursor.parent_id):
		_cursor.parent_id = p
		_cursor.slot = StringName(s)
		_cursor.index = i if _slot_kind(s) == "list" else -1


func _set_param_raw(id: String, name_s: String, has_value: bool, value: Variant, drop_empty: bool) -> bool:
	var node: Dictionary = _raw_index[id]
	var made: bool = false
	if has_value:
		if typeof(node.get("params", null)) != TYPE_DICTIONARY:
			node["params"] = {}
			made = true
		(node["params"] as Dictionary)[name_s] = value.duplicate(true) if typeof(value) == TYPE_DICTIONARY else value
	elif typeof(node.get("params", null)) == TYPE_DICTIONARY:
		var params: Dictionary = node["params"]
		params.erase(name_s)
		if drop_empty and params.is_empty():
			node.erase("params")
	return made


## 입력값 기록 한 칸(old = 지금 값)
func _param_step(id: String, name_s: String, value: Variant, has_value: bool) -> Dictionary:
	var params: Dictionary = _params_of(_raw_index[id])
	var has_old: bool = params.has(name_s)
	var old: Variant = params.get(name_s, null)
	return {"t": "param", "id": id, "name": name_s, "has_old": has_old,
			"old": (old as Dictionary).duplicate(true) if typeof(old) == TYPE_DICTIONARY else old,
			"has_new": has_value, "new": value}


func _var_field_step(idx: int, field: String, value: Variant) -> Dictionary:
	var decl: Dictionary = _var_list()[idx]
	var empty_label: bool = field == "label_key" and String(value).is_empty()
	return {"t": "var_field", "index": idx, "field": field, "has_old": decl.has(field), "old": decl.get(field, null),
			"has_new": not empty_label, "new": value}


func _var_insert(idx: int, decl: Dictionary) -> void:
	if typeof(_raw.get("variables", null)) != TYPE_ARRAY:
		_raw["variables"] = []
	(_raw["variables"] as Array).insert(idx, decl.duplicate(true))


func _var_remove(idx: int) -> void:
	(_raw["variables"] as Array).remove_at(idx)


func _var_set(idx: int, field: String, has_value: bool, value: Variant) -> void:
	var decl: Dictionary = (_raw["variables"] as Array)[idx]
	if has_value:
		decl[field] = value
	else:
		decl.erase(field)


# =====================================================================================================================
# 되돌리기 기록 · 신호
# =====================================================================================================================

func _push_undo(op: EditOp, steps: Array, ids: PackedStringArray) -> void:
	_redo.clear()
	if op.kind == &"set_param" and not op.merge_key.is_empty() and not _undo.is_empty():
		var last: Dictionary = _undo.back()
		if String(last["merge_key"]) == op.merge_key:
			(last["steps"] as Array).append_array(steps)
			return
	_undo.push_back({"op": op.kind, "steps": steps, "ids": ids,
			"merge_key": op.merge_key if op.kind == &"set_param" else ""})
	while _undo.size() > UNDO_LIMIT:
		_undo.pop_front()


static func _change(kind: StringName, ids: PackedStringArray) -> ProgramChange:
	var c := ProgramChange.new()
	c.op = kind
	c.node_ids = ids.duplicate()
	return c


static func _ok(steps: Array, ids: PackedStringArray, result: Variant) -> Result:
	return Result.success({"steps": steps, "ids": ids, "result": result})


static func _fail(code: StringName, message: String, args: Dictionary = {}) -> Result:
	return Result.failure_code(code, message, "", args)


func _restore_context(saved: Array) -> void:
	_registry = saved[0]
	_palette = saved[1]
	_limits = saved[2]


# =====================================================================================================================
# 커서 보조 (ED-CUR2·4·5)
# =====================================================================================================================

## ED-CUR2: 넣은 문장의 비어 있는 필수 식 칸 → (감싸는 블록이면) 첫 문장 슬롯 안 → 바로 뒤
func _cursor_for_statement(nid: String) -> Dictionary:
	var empty_slot: Dictionary = _first_empty_expr(nid, &"", true)
	return empty_slot if not empty_slot.is_empty() else _after_statement(nid)


## ED-CUR4: 식을 채우면 같은 문장의 다음 빈 필수 식 칸 → 없으면 ED-CUR2의 문장 규칙
func _cursor_after_expression(nid: String) -> Dictionary:
	var stmt: String = _statement_of(nid)
	if stmt.is_empty():
		return _addr_dict(get_cursor())
	return _cursor_for_statement(stmt)


## 문장 뒤 자리 — 감싸는 블록이면 첫 문장 슬롯 안(끝), 아니면 그 문장 바로 뒤
func _after_statement(nid: String) -> Dictionary:
	var node: Dictionary = _raw_index.get(nid, {})
	var lists: Array[String] = _list_slots_of(String(node.get("block_id", "")))
	if not lists.is_empty() and String(node.get("block_id", "")) != "function_define":
		return {"p": nid, "s": lists[0], "i": _list_len(nid, lists[0])}
	if String(node.get("block_id", "")) == "function_define":
		return {"p": nid, "s": "body", "i": _list_len(nid, "body")}
	var a: Dictionary = _addr_dict(address_of(nid))
	return {"p": a["p"], "s": a["s"], "i": int(a["i"]) + 1}


## nid 문장(과 그 식들)의 앞순서 첫 빈 식 칸(입력 식 → 식 슬롯 순, 채워진 식은 그 안을 먼저). required_only = 필수 칸만(ED-CUR2·4),
## block_id ≠ &"" 이면 그 블록이 들어갈 수 있는 칸만(ED-CUR3). 문장 목록 안으로는 내려가지 않는다(같은 문장 안).
func _first_empty_expr(nid: String, block_id: StringName, required_only: bool) -> Dictionary:
	if not _raw_index.has(nid):
		return {}
	return _first_empty_in(_raw_index[nid], block_id, required_only)


func _first_empty_in(n: Dictionary, block_id: StringName, required_only: bool) -> Dictionary:
	var id: String = String(n.get("node_id", ""))
	var params: Dictionary = _params_of(n)
	var keys: Array = params.keys()
	keys.sort()
	for k: Variant in keys:
		if typeof(params[k]) == TYPE_DICTIONARY:
			var inner: Dictionary = _first_empty_in(params[k], block_id, required_only)
			if not inner.is_empty():
				return inner
	for s: String in _expr_slots_of(String(n.get("block_id", "")), required_only):
		var cur: Variant = n.get(s, null)
		if typeof(cur) == TYPE_DICTIONARY:
			var found: Dictionary = _first_empty_in(cur, block_id, required_only)
			if not found.is_empty():
				return found
		elif block_id == &"" or _place_code(block_id, {"p": id, "s": s, "i": -1}) == &"":
			return {"p": id, "s": s, "i": -1}
	return {}


## 노드가 속한 문장(자신이 목록 안이면 자신, 식이면 목록 안에 있는 가장 가까운 조상). 없으면 ""
func _statement_of(nid: String) -> String:
	var cur: String = nid
	while not cur.is_empty() and _index.has(cur):
		var a: SlotAddress = (_index[cur] as Dictionary)["address"]
		if _slot_kind(String(a.slot)) == "list":
			return cur
		cur = a.parent_id
	return ""


## 커서 자리 검사 — 없는 부모·범위 밖 틈·모르는 슬롯이면 main 끝(null)
func _fix_cursor() -> void:
	if _cursor == null:
		return
	var p: String = _cursor.parent_id
	var s: String = String(_cursor.slot)
	var kind: String = _slot_kind(s)
	var valid: bool = false
	if p.is_empty():
		valid = ROOT_SLOTS.has(s) and _cursor.index >= 0 and _cursor.index <= _list_len("", s)
	elif _raw_index.has(p) and not kind.is_empty():
		valid = _cursor.index >= 0 and _cursor.index <= _list_len(p, s) if kind == "list" else true
		if kind != "list":
			_cursor.index = -1
	if not valid:
		_cursor = null


## 같은 목록에서 틈 i에 붙이기(+1)·떼기(-1)가 일어나면 그 뒤 커서 틈을 같이 민다
func _cursor_shift(p: String, s: String, i: int, delta: int) -> void:
	if _cursor == null or _cursor.parent_id != p or String(_cursor.slot) != s:
		return
	if (delta > 0 and _cursor.index >= i) or (delta < 0 and _cursor.index > i):
		_cursor.index += delta


# =====================================================================================================================
# 구조 보조
# =====================================================================================================================

static func _slot_kind(s: String) -> String:
	if ROOT_SLOTS.has(s) or ProgramNode.LIST_SLOTS.has(s):
		return "list"
	if ProgramNode.EXPR_SLOTS.has(s):
		return "expr"
	if s.begins_with(INPUT_PREFIX) and s.length() > INPUT_PREFIX.length():
		return "input"
	return ""


static func _input_name(s: String) -> String:
	return s.substr(INPUT_PREFIX.length())


static func _params_of(node: Dictionary) -> Dictionary:
	var pv: Variant = node.get("params", null)
	return pv if typeof(pv) == TYPE_DICTIONARY else {}


## 노드 사전의 자식 노드들(앞순서: params 식(키 순) → condition·value·left·right·operand → body·then·else)
static func _raw_children(d: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var params: Dictionary = _params_of(d)
	var keys: Array = params.keys()
	keys.sort()
	for k: Variant in keys:
		if typeof(params[k]) == TYPE_DICTIONARY:
			out.append(params[k])
	for s: String in ProgramNode.EXPR_SLOTS:
		if typeof(d.get(s, null)) == TYPE_DICTIONARY:
			out.append(d[s])
	for s: String in ProgramNode.LIST_SLOTS:
		var lv: Variant = d.get(s, null)
		if lv is Array:
			for c: Variant in (lv as Array):
				if typeof(c) == TYPE_DICTIONARY:
					out.append(c)
	return out


## 부분 트리 앞순서(자신 포함 — 같은 사전 참조)
static func _preorder(d: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if d.is_empty():
		return out
	var stack: Array[Dictionary] = [d]
	while not stack.is_empty():
		var n: Dictionary = stack.pop_back()
		out.append(n)
		var kids: Array[Dictionary] = _raw_children(n)
		for k: int in range(kids.size() - 1, -1, -1):
			stack.append(kids[k])
	return out


static func _subtree_ids(d: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for n: Dictionary in _preorder(d):
		var id: Variant = n.get("node_id", null)
		if typeof(id) == TYPE_STRING:
			out.append(id)
	return out


## 부분 트리 높이(잎 = 1)
static func _height(d: Dictionary) -> int:
	if d.is_empty():
		return 0
	var best: int = 1
	var stack: Array = [[d, 1]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var lvl: int = item[1]
		best = maxi(best, lvl)
		for c: Dictionary in _raw_children(item[0]):
			stack.append([c, lvl + 1])
	return best


static func _has_locked(d: Dictionary) -> bool:
	for n: Dictionary in _preorder(d):
		if bool(n.get("locked", false)):
			return true
	return false


## 부분 트리 안 function_call의 function_id(excluded id 안의 노드는 뺀다)
static func _calls_in(nodes: Array[Dictionary], excluded: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for n: Dictionary in nodes:
		if excluded.has(String(n.get("node_id", ""))):
			continue
		if String(n.get("block_id", "")) == "function_call":
			var fid: Variant = _params_of(n).get("function_id", null)
			if typeof(fid) == TYPE_STRING and not out.has(String(fid)):
				out.append(String(fid))
	return out


## 자리(부모 id)가 들어 있는 함수의 function_id — main이거나 루트 자리면 ""
func _function_at(p: String) -> String:
	var cur: String = p
	while not cur.is_empty() and _index.has(cur):
		var a: SlotAddress = (_index[cur] as Dictionary)["address"]
		if a.parent_id.is_empty():
			if String(a.slot) != "functions":
				return ""
			var fid: Variant = _params_of(_raw_index.get(cur, {})).get("function_id", null)
			return String(fid) if typeof(fid) == TYPE_STRING else ""
		cur = a.parent_id
	return ""


## 자리의 슬롯 깊이(루트 목록 = 1, 노드 안 = 그 노드 깊이 + 1)
func _addr_depth(at: Dictionary) -> int:
	var p: String = String(at.get("p", ""))
	return 1 if p.is_empty() else depth_of(p) + 1


func _list_at(p: String, s: String) -> Array:
	var holder: Dictionary = _raw if p.is_empty() else _raw_index.get(p, {})
	var lv: Variant = holder.get(s, null)
	return lv if lv is Array else []


func _list_len(p: String, s: String) -> int:
	return _list_at(p, s).size()


func _function_defs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Variant in _list_at("", "functions"):
		if typeof(item) == TYPE_DICTIONARY and String((item as Dictionary).get("block_id", "")) == "function_define":
			out.append(item)
	return out


func _function_count() -> int:
	return _function_defs().size()


func _free_function_id() -> String:
	var used: Dictionary = {}
	for f: Dictionary in _function_defs():
		used[String(_params_of(f).get("function_id", ""))] = true
	for k: int in range(1, ExecutionLimits.MAX_FUNCTIONS + 1):
		if not used.has("f%d" % k):
			return "f%d" % k
	return ""


func _max_functions() -> int:
	return mini(_palette.max_functions, ExecutionLimits.MAX_FUNCTIONS) if _palette != null else ExecutionLimits.MAX_FUNCTIONS


func _max_variables() -> int:
	return mini(_palette.max_variables, ExecutionLimits.MAX_VARIABLES) if _palette != null else ExecutionLimits.MAX_VARIABLES


func _var_list() -> Array:
	var vv: Variant = _raw.get("variables", null)
	return vv if vv is Array else []


func _variable_count() -> int:
	return _var_list().size()


func _var_index(vid: String) -> int:
	var lst: Array = _var_list()
	for k: int in range(lst.size()):
		if typeof(lst[k]) == TYPE_DICTIONARY and String((lst[k] as Dictionary).get("variable_id", "")) == vid:
			return k
	return -1


func _is_preset_variable(vid: String) -> bool:
	if _preset_variable_ids.has(vid):
		return true
	if _palette != null:
		for v: VariableDecl in _palette.preset_variables:
			if v.variable_id == vid:
				return true
	return false


## 변수를 읽거나 쓰는 노드(variable_set·variable_change·value_variable — params.variable_id)
func _variable_refs(vid: String) -> PackedStringArray:
	var out := PackedStringArray()
	for id: Variant in _raw_index.keys():
		var n: Dictionary = _raw_index[id]
		if BlockRegistry.VARIABLE_BLOCKS.has(StringName(String(n.get("block_id", "")))) \
				and String(_params_of(n).get("variable_id", "")) == vid:
			out.append(String(id))
	out.sort()
	return _in_document_order(out)


## fid를 부르는 function_call 노드(excluded 안은 뺀다)
func _callers_of(fid: String, excluded: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for node: ProgramNode in _all:
		if node.block_id == &"function_call" and not excluded.has(node.node_id) \
				and String(node.params.get("function_id", "")) == fid:
			out.append(node.node_id)
	return out


func _in_document_order(ids: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for node: ProgramNode in _all:
		if ids.has(node.node_id) and not out.has(node.node_id):
			out.append(node.node_id)
	return out


func _is_expression_block(block_id: StringName) -> bool:
	if _registry != null and _registry.has_block(block_id):
		return _registry.get_block(block_id).placement_contexts.has(&"expression")
	return not WRAPPERS.has(String(block_id)) and not ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait",
			"interact", "function_define", "function_call", "variable_set", "variable_change"].has(String(block_id))


## 블록의 문장 목록 슬롯(정의 순서). 문맥이 없으면 Core 표
func _list_slots_of(block_id: String) -> Array[String]:
	var out: Array[String] = []
	if _registry != null and _registry.has_block(StringName(block_id)):
		for sd: BlockDefinition.BlockSlotDef in _registry.get_block(StringName(block_id)).slots:
			if sd.kind == &"statements":
				out.append(String(sd.name))
		return out
	if block_id == "if_else":
		out.append_array(["then", "else"])
	elif block_id == "function_define":
		out.append("body")
	elif WRAPPERS.has(block_id):
		out.append(String(WRAPPERS[block_id]))
	return out


func _first_list_slot(block_id: String) -> String:
	if block_id == "function_define":
		return ""
	var lists: Array[String] = _list_slots_of(block_id)
	return lists[0] if not lists.is_empty() else ""


## 블록의 식 슬롯(정의 순서). required_only = 필수만. 문맥이 없으면 Core 표(필수 칸)
func _expr_slots_of(block_id: String, required_only: bool) -> Array[String]:
	var out: Array[String] = []
	if _registry != null and _registry.has_block(StringName(block_id)):
		for sd: BlockDefinition.BlockSlotDef in _registry.get_block(StringName(block_id)).slots:
			if sd.kind == &"expression" and (sd.required or not required_only):
				out.append(String(sd.name))
		return out
	for s: Variant in (REQUIRED_EXPR.get(block_id, []) as Array):
		out.append(String(s))
	return out


## drop_targets 후보: main·functions 틈 → 노드마다(앞순서) 문장 슬롯 틈·식 슬롯·식을 받는 입력. occupied = 식 자리에 노드가 있음
func _candidate_addresses() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: String in ROOT_SLOTS:
		for i: int in range(_list_len("", s) + 1):
			out.append({"p": "", "s": s, "i": i, "occupied": false})
	for node: ProgramNode in _all:
		var id: String = node.node_id
		if id.is_empty() or (_index[id] as Dictionary)["node"] != node:
			continue
		var raw: Dictionary = _raw_index[id]
		var def: BlockDefinition = _registry.get_block(node.block_id) if _registry != null else null
		if def == null:
			continue
		for ip: BlockDefinition.BlockInputParam in def.inputs:
			if ip.accepts_expression:
				out.append({"p": id, "s": INPUT_PREFIX + String(ip.name), "i": -1,
						"occupied": typeof(_params_of(raw).get(String(ip.name), null)) == TYPE_DICTIONARY})
		for sd: BlockDefinition.BlockSlotDef in def.slots:
			var s: String = String(sd.name)
			if sd.kind == &"statements":
				for i: int in range(_list_len(id, s) + 1):
					out.append({"p": id, "s": s, "i": i, "occupied": false})
			else:
				out.append({"p": id, "s": s, "i": -1, "occupied": typeof(raw.get(s, null)) == TYPE_DICTIONARY})
	return out


func _seq() -> int:
	var v: Variant = _raw.get("next_node_seq", null)
	var n: int = Ids.to_json_int(v, 1) if Ids.is_json_int(v) else 1
	return maxi(n, _max_node_number() + 1)


func _set_seq(n: int) -> void:
	_raw["next_node_seq"] = n


## [있었나, 값] — 실패·판정만 한 연산 뒤 원본 모양 그대로 되돌리기
func _save_seq() -> Array:
	return [_raw.has("next_node_seq"), _raw.get("next_node_seq", null)]


func _restore_seq(saved: Array) -> void:
	if bool(saved[0]):
		_raw["next_node_seq"] = saved[1]
	else:
		_raw.erase("next_node_seq")


func _max_node_number() -> int:
	var top: int = 0
	for node: ProgramNode in _all:
		if Ids.is_node_id(node.node_id):
			top = maxi(top, node.node_id.substr(1).to_int())
	return top


static func _addr_dict(a: SlotAddress) -> Dictionary:
	if a == null:
		return {"p": "", "s": "", "i": -1}
	return {"p": a.parent_id, "s": String(a.slot), "i": a.index}


static func _to_slot_address(d: Dictionary) -> SlotAddress:
	var a := SlotAddress.new()
	a.parent_id = String(d.get("p", ""))
	a.slot = StringName(String(d.get("s", "")))
	a.index = int(d.get("i", -1))
	return a


static func _copy_addr(a: SlotAddress) -> SlotAddress:
	if a == null:
		return null
	var out := SlotAddress.new()
	out.parent_id = a.parent_id
	out.slot = a.slot
	out.index = a.index
	return out


func _build() -> void:
	_all.clear()
	_index.clear()
	_raw_index.clear()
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
					for n: Dictionary in _preorder(item):
						var id: Variant = n.get("node_id", null)
						if typeof(id) == TYPE_STRING and not _raw_index.has(id):
							_raw_index[id] = n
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
