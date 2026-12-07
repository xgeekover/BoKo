class_name EditOp
extends RefCounted
## 편집 연산 값 객체(명령 패턴 — CODING_ENGINE v0.4.1 §3.2, ADR-0014). ProgramModel.apply(op)로만 적용한다.
## 모양 = Queen D-057 CR-1: 한 클래스 + 종류 값 14가지 + 종류마다 정적 생성자(생성자는 필드만 채운다 — 사전 조건·적용·역연산은
## ProgramModel(P3-A)). 인수 뜻은 §3.2 표.

const KINDS: Array[StringName] = [&"insert_node", &"move_node", &"remove_node", &"set_param", &"wrap", &"unwrap",
		&"duplicate", &"define_function", &"remove_function", &"declare_variable", &"remove_variable",
		&"set_variable_label", &"set_variable_initial", &"composite"]

var kind: StringName = &""
var template: Dictionary = {}          # insert_node — block_id + params + 자동 채움 자식(§3.6)
var at: SlotAddress = null             # insert_node
var node_id: String = ""               # move_node·remove_node·set_param·unwrap·duplicate·remove_function
var to: SlotAddress = null             # move_node
var name: StringName = &""             # set_param 입력 이름
var value: Variant = null              # set_param 값(리터럴·ref·enum)
var merge_key: String = ""             # set_param — 한 상호작용 안 연속 변경을 합치는 열쇠(ED-U2)
var node_ids: PackedStringArray = PackedStringArray()   # wrap — 한 목록 안 연속 문장
var wrapper_block_id: StringName = &"" # wrap
var label_key: String = ""             # define_function·declare_variable·set_variable_label
var variable_id: String = ""           # remove_variable·set_variable_label·set_variable_initial
var initial: int = 0                   # declare_variable·set_variable_initial
var ops: Array[EditOp] = []            # composite(ED-BATCH)


static func _make(p_kind: StringName) -> EditOp:
	var op := EditOp.new()
	op.kind = p_kind
	return op


static func insert_node(p_template: Dictionary, p_at: SlotAddress) -> EditOp:
	var op := _make(&"insert_node")
	op.template = p_template.duplicate(true)
	op.at = p_at
	return op


static func move_node(p_node_id: String, p_to: SlotAddress) -> EditOp:
	var op := _make(&"move_node")
	op.node_id = p_node_id
	op.to = p_to
	return op


static func remove_node(p_node_id: String) -> EditOp:
	var op := _make(&"remove_node")
	op.node_id = p_node_id
	return op


static func set_param(p_node_id: String, p_name: StringName, p_value: Variant, p_merge_key: String = "") -> EditOp:
	var op := _make(&"set_param")
	op.node_id = p_node_id
	op.name = p_name
	op.value = p_value
	op.merge_key = p_merge_key
	return op


static func wrap(p_node_ids: PackedStringArray, p_wrapper_block_id: StringName) -> EditOp:
	var op := _make(&"wrap")
	op.node_ids = p_node_ids.duplicate()
	op.wrapper_block_id = p_wrapper_block_id
	return op


static func unwrap(p_node_id: String) -> EditOp:
	var op := _make(&"unwrap")
	op.node_id = p_node_id
	return op


## 정본 이름(CE §3.2). 주의: 클래스 이름으로 부르면(`EditOp.duplicate(id)`) GDScript 리소스의 `Resource.duplicate(bool)`이
## 먼저 잡혀 이 함수에 닿지 않는다(실측 — PHASE3_NOTES_A CR-A1). 클래스에서는 duplicate_node를 쓴다.
static func duplicate(p_node_id: String) -> EditOp:
	return duplicate_node(p_node_id)


## ED-DUP 생성자 — duplicate와 같다(kind = &"duplicate"). 클래스 이름으로 부를 수 있는 이름(CR-A1)
static func duplicate_node(p_node_id: String) -> EditOp:
	var op := _make(&"duplicate")
	op.node_id = p_node_id
	return op


static func define_function(p_label_key: String) -> EditOp:
	var op := _make(&"define_function")
	op.label_key = p_label_key
	return op


static func remove_function(p_node_id: String) -> EditOp:
	var op := _make(&"remove_function")
	op.node_id = p_node_id
	return op


static func declare_variable(p_label_key: String, p_initial: int = 0) -> EditOp:
	var op := _make(&"declare_variable")
	op.label_key = p_label_key
	op.initial = p_initial
	return op


static func remove_variable(p_variable_id: String) -> EditOp:
	var op := _make(&"remove_variable")
	op.variable_id = p_variable_id
	return op


static func set_variable_label(p_variable_id: String, p_label_key: String) -> EditOp:
	var op := _make(&"set_variable_label")
	op.variable_id = p_variable_id
	op.label_key = p_label_key
	return op


static func set_variable_initial(p_variable_id: String, p_initial: int) -> EditOp:
	var op := _make(&"set_variable_initial")
	op.variable_id = p_variable_id
	op.initial = p_initial
	return op


static func composite(p_ops: Array[EditOp]) -> EditOp:
	var op := _make(&"composite")
	op.ops = p_ops.duplicate()
	return op
