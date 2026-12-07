class_name ProgramNode
extends RefCounted
## AST 노드(DATA_MODEL §5.3 노드 공통 필드). from_dict/to_dict = P3 척추(단계 1), 편집 = P3-A.
## from_dict는 **너그럽다**(구조 오류는 ProgramValidator가 원본 사전을 보고 낸다 — 초안 복구 ED-L1): 객체가 아닌 자식은 건너뛴다.
## params 값 = 리터럴(int/bool/String) 또는 식 노드(ProgramNode — 원본이 객체면). 슬롯: 문장 목록 = 배열, 식 슬롯 = 노드 1개 또는 null.

const LIST_SLOTS: Array[String] = ["body", "then", "else"]
const EXPR_SLOTS: Array[String] = ["condition", "value", "left", "right", "operand"]

var node_id: String = ""
var block_id: StringName = &""
var params: Dictionary = {}                 # 이름(String) → 리터럴 또는 ProgramNode(식 노드)
var body: Array[ProgramNode] = []
var then: Array[ProgramNode] = []
var else_branch: Array[ProgramNode] = []    # JSON `else`(GDScript 예약어라 이름을 바꿨다)
var condition: ProgramNode = null
var value: ProgramNode = null
var left: ProgramNode = null
var right: ProgramNode = null
var operand: ProgramNode = null
var locked: bool = false                    # 편집기만 해석(튜토리얼 시작 프로그램)
var ui: Dictionary = {}                     # 편집기 전용 — 인터프리터·검증기는 무시


static func from_dict(d: Dictionary) -> Result:
	return Result.success(_parse(d))


static func _parse(d: Dictionary) -> ProgramNode:
	var n := ProgramNode.new()
	n.node_id = MsgCodec.get_str(d, "node_id")
	n.block_id = StringName(MsgCodec.get_str(d, "block_id"))
	var pv: Variant = d.get("params", {})
	if typeof(pv) == TYPE_DICTIONARY:
		for k: Variant in (pv as Dictionary).keys():
			var v: Variant = pv[k]
			n.params[String(k)] = _parse(v) if typeof(v) == TYPE_DICTIONARY else MsgCodec.from_json_value(v)
	for slot: String in LIST_SLOTS:
		var lv: Variant = d.get(slot, null)
		if typeof(lv) != TYPE_ARRAY:
			continue
		var list: Array[ProgramNode] = []
		for item: Variant in (lv as Array):
			if typeof(item) == TYPE_DICTIONARY:
				list.append(_parse(item))
		n.set_list(slot, list)
	for slot: String in EXPR_SLOTS:
		var ev: Variant = d.get(slot, null)
		if typeof(ev) == TYPE_DICTIONARY:
			n.set_expr(slot, _parse(ev))
	n.locked = MsgCodec.get_bool(d, "locked")
	n.ui = MsgCodec.get_dict(d, "ui")
	return n


func to_dict() -> Dictionary:
	var d: Dictionary = {"node_id": node_id, "block_id": String(block_id)}
	if not params.is_empty():
		var p: Dictionary = {}
		for k: Variant in params.keys():
			var v: Variant = params[k]
			p[String(k)] = (v as ProgramNode).to_dict() if v is ProgramNode else MsgCodec.to_json_value(v)
		d["params"] = p
	for slot: String in LIST_SLOTS:
		var list: Array[ProgramNode] = get_list(slot)
		if not list.is_empty():
			var arr: Array = []
			for c: ProgramNode in list:
				arr.append(c.to_dict())
			d[slot] = arr
	for slot: String in EXPR_SLOTS:
		var e: ProgramNode = get_expr(slot)
		if e != null:
			d[slot] = e.to_dict()
	if locked:
		d["locked"] = true
	if not ui.is_empty():
		d["ui"] = ui.duplicate(true)
	return d


## 문장 목록 슬롯(body·then·else)
func get_list(slot: String) -> Array[ProgramNode]:
	match slot:
		"body":
			return body
		"then":
			return then
		"else":
			return else_branch
	return []


func set_list(slot: String, list: Array[ProgramNode]) -> void:
	match slot:
		"body":
			body = list
		"then":
			then = list
		"else":
			else_branch = list


## 식 슬롯(condition·value·left·right·operand)
func get_expr(slot: String) -> ProgramNode:
	match slot:
		"condition":
			return condition
		"value":
			return value
		"left":
			return left
		"right":
			return right
		"operand":
			return operand
	return null


func set_expr(slot: String, node: ProgramNode) -> void:
	match slot:
		"condition":
			condition = node
		"value":
			value = node
		"left":
			left = node
		"right":
			right = node
		"operand":
			operand = node
