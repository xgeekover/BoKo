class_name ProgramBuilder
extends RefCounted
## [테스트 도우미 — tests/support 전용] AST 빌더(CODING_ENGINE v0.4.1 §13.0 — Queen D-057 CR-12). 쓰는 쪽:
## `const P := preload("res://tests/support/program_builder.gd")`(class_name은 상수 식이 아니다 — 파싱 오류),
## `P.main([P.move(2), P.repeat(3, [P.move(1)])])`. 노드·프로그램 = Dictionary(DATA_MODEL §5) — ProgramModel이 필요하면 `P.program(d)`.
## main()은 node_id가 없는 노드에 `n1…`을 **앞순서**로 준다: main 문장 → functions, 노드마다 자신 → params 식(키 순) → 슬롯
## condition·value·left·right·operand·body·then·else 순. 이미 node_id가 있으면 그대로 두고 next_node_seq를 그보다 크게 한다.
## 숫자 칸(steps·count·식 슬롯)에 int를 주면 리터럴(식 슬롯은 value_number 노드), Dictionary를 주면 그 식 노드.

const FORMAT: String = "boko.program"
const EXPR_SLOTS: Array[String] = ["condition", "value", "left", "right", "operand"]
const LIST_SLOTS: Array[String] = ["body", "then", "else"]
## 함수 프리셋 이름(DATA_MODEL §5.3 function_define.label_key — f1 → preset_a …)
const FUNC_LABELS: Array[String] = ["core.func.preset_a", "core.func.preset_b", "core.func.preset_c", "core.func.preset_d",
		"core.func.preset_e", "core.func.preset_f", "core.func.preset_g", "core.func.preset_h"]


## 문장 노드 목록 → `boko.program`. variables = VariableDecl 사전 또는 variable_id 문자열
static func main(statements: Array, functions: Array = [], variables: Array = []) -> Dictionary:
	var main_list: Array = statements.duplicate(true)
	var fn_list: Array = functions.duplicate(true)
	var state: Dictionary = {"next": 1, "max": 0}
	for n: Variant in main_list:
		_assign(n, state)
	for n: Variant in fn_list:
		_assign(n, state)
	var vars: Array = []
	for v: Variant in variables:
		if typeof(v) == TYPE_DICTIONARY:
			vars.append((v as Dictionary).duplicate(true))
		else:
			vars.append({"variable_id": String(v), "initial": 0})
	return {"format": FORMAT, "schema_version": 1, "next_node_seq": maxi(int(state["next"]), int(state["max"]) + 1),
			"variables": vars, "functions": fn_list, "main": main_list}


static func program(d: Dictionary) -> ProgramModel:
	var r: Result = ProgramModel.from_dict(d)
	return r.value if r.ok else null


# --- 명령(L1) ---
static func move(steps: Variant = 1) -> Dictionary:
	return _n("move_forward", {"steps": steps})


static func back(steps: Variant = 1) -> Dictionary:
	return _n("move_backward", {"steps": steps})


static func left() -> Dictionary:
	return _n("turn_left")


static func right() -> Dictionary:
	return _n("turn_right")


static func jump() -> Dictionary:
	return _n("jump")


static func wait() -> Dictionary:
	return _n("wait")


static func interact() -> Dictionary:
	return _n("interact")


# --- 반복·조건(L2·L3) ---
static func repeat(count: Variant, body: Array) -> Dictionary:
	return _n("repeat_times", {"count": count}, {"body": body})


static func until(cond: Dictionary, body: Array) -> Dictionary:
	return _n("repeat_until", {}, {"condition": cond, "body": body})


static func forever(body: Array) -> Dictionary:
	return _n("repeat_forever", {}, {"body": body})


static func if_(cond: Dictionary, then: Array) -> Dictionary:
	return _n("if", {}, {"condition": cond, "then": then})


static func if_else(cond: Dictionary, then: Array, else_: Array) -> Dictionary:
	return _n("if_else", {}, {"condition": cond, "then": then, "else": else_})


static func blocked() -> Dictionary:
	return _n("sense_blocked")


static func item() -> Dictionary:
	return _n("sense_item")


static func goal() -> Dictionary:
	return _n("sense_goal")


# --- 함수·변수·계산(L4·L5) ---
## fid = "f1"…"f8". label_key를 비우면 번호대로 프리셋(f1 → preset_a)
static func define(fid: String, body: Array, label_key: String = "") -> Dictionary:
	var lk: String = label_key
	if lk.is_empty():
		var num_i: int = fid.trim_prefix("f").to_int()
		lk = FUNC_LABELS[clampi(num_i - 1, 0, FUNC_LABELS.size() - 1)]
	return _n("function_define", {"function_id": fid, "label_key": lk}, {"body": body})


## `call`은 GDScript Object.call과 겹쳐 call_fn(Queen D-057 CR-12)
static func call_fn(fid: String) -> Dictionary:
	return _n("function_call", {"function_id": fid})


static func set_var(vid: String, v: Variant) -> Dictionary:
	return _n("variable_set", {"variable_id": vid}, {"value": _expr(v)})


static func change_var(vid: String, v: Variant) -> Dictionary:
	return _n("variable_change", {"variable_id": vid}, {"value": _expr(v)})


static func num(n: int) -> Dictionary:
	return _n("value_number", {"value": n})


static func var_(vid: String) -> Dictionary:
	return _n("value_variable", {"variable_id": vid})


static func add(l: Variant, r: Variant) -> Dictionary:
	return _bin("op_add", l, r)


static func sub(l: Variant, r: Variant) -> Dictionary:
	return _bin("op_subtract", l, r)


static func mul(l: Variant, r: Variant) -> Dictionary:
	return _bin("op_multiply", l, r)


static func less(l: Variant, r: Variant) -> Dictionary:
	return _bin("compare_less", l, r)


static func equal(l: Variant, r: Variant) -> Dictionary:
	return _bin("compare_equal", l, r)


static func greater(l: Variant, r: Variant) -> Dictionary:
	return _bin("compare_greater", l, r)


static func and_(l: Dictionary, r: Dictionary) -> Dictionary:
	return _bin("logic_and", l, r)


static func or_(l: Dictionary, r: Dictionary) -> Dictionary:
	return _bin("logic_or", l, r)


static func not_(x: Dictionary) -> Dictionary:
	return _n("logic_not", {}, {"operand": x})


# --- 내부 ---
static func _n(block_id: String, params: Dictionary = {}, slots: Dictionary = {}) -> Dictionary:
	var d: Dictionary = {"block_id": block_id}
	if not params.is_empty():
		d["params"] = params.duplicate(true)
	for k: Variant in slots.keys():
		d[String(k)] = slots[k]
	return d


static func _bin(block_id: String, l: Variant, r: Variant) -> Dictionary:
	return _n(block_id, {}, {"left": _expr(l), "right": _expr(r)})


static func _expr(v: Variant) -> Dictionary:
	if typeof(v) == TYPE_DICTIONARY:
		return v
	return num(int(v))


static func _assign(n: Variant, state: Dictionary) -> void:
	if typeof(n) != TYPE_DICTIONARY:
		return
	var node: Dictionary = n
	if node.has("node_id"):
		var id_s: String = String(node["node_id"])
		if id_s.begins_with("n") and id_s.substr(1).is_valid_int():
			state["max"] = maxi(int(state["max"]), id_s.substr(1).to_int())
	else:
		node["node_id"] = "n%d" % int(state["next"])
		state["next"] = int(state["next"]) + 1
	if node.has("params"):
		var params: Dictionary = node["params"]
		var keys: Array = params.keys()
		keys.sort()
		for k: Variant in keys:
			if typeof(params[k]) == TYPE_DICTIONARY:
				_assign(params[k], state)
	for s: String in EXPR_SLOTS:
		if node.has(s):
			_assign(node[s], state)
	for s: String in LIST_SLOTS:
		if node.has(s) and typeof(node[s]) == TYPE_ARRAY:
			for c: Variant in (node[s] as Array):
				_assign(c, state)
