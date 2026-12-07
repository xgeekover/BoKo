class_name ProgramValidator
extends RefCounted
## 실행 전 검사(CODING_ENGINE §4 — 구조 규칙 §4.2 = DATA_MODEL §5.5 22코드, 의미 규칙 §4.3 12코드, 순서 §4.4). 구현 P3-A(단계 2).
## 컨트롤러 prepare()·편집기 실시간 표시·모듈 검증기가 **같은 함수**를 부른다(§4.1). 원본 사전(ProgramModel.to_dict())을 본다 —
## 형식이 틀린 모델(ProgramModel.from_raw / new())도 bad_format으로 받는다.
## 순서(결정적): P1 형식(bad_format·bad_node_seq — 있으면 거기서 끝) → P2 노드 순회(명시적 스택, 재귀 없음 — 변수 초기값 → main 앞순서 →
## functions 앞순서, 노드마다 §4.4 목록 순) → P3 참조(unknown_* 순회 순 → duplicate_* → recursive_call) → P4 한도·팔레트(노드 수·깊이·
## 함수·변수 수 → block_not_in_palette → block_limit_exceeded → max_blocks_exceeded) → P5 경고(노드별 반복·분기·도달 불가 → 미사용 → 빈 프로그램).
## 앞순서 = 노드 자신 → params 식(키 순) → condition·value·left·right·operand → body·then·else(ProgramModel·ProgramBuilder와 같다).

const LIST_SLOTS: Array[String] = ["body", "then", "else"]
const EXPR_SLOTS: Array[String] = ["condition", "value", "left", "right", "operand"]
const INPUT_PREFIX: String = "input:"

var _registry: BlockRegistry


func _init(registry: BlockRegistry) -> void:
	_registry = registry


## 문제 목록(심각도·코드·node_id·slot·block_id·message_key·message_args). 순서는 결정적(§4.4). context = null이면 스테이지 문맥 없음.
func validate(program: ProgramModel, context: ValidationContext) -> Array[ValidationIssue]:
	var ctx: ValidationContext = context if context != null else ValidationContext.new()
	var raw: Dictionary = program.to_dict() if program != null else {}
	var issues: Array[ValidationIssue] = []
	# --- P1 형식 ---
	if not _format_ok(raw):
		issues.append(_issue(&"bad_format", "", {}))
		return issues
	var top: int = _max_node_number(raw)
	var seq: int = Ids.to_json_int(raw["next_node_seq"])
	if seq <= top:
		issues.append(_issue(&"bad_node_seq", "", {"next_node_seq": seq, "max": top}))
		return issues
	# --- P2 노드 순회 ---
	var st: Dictionary = {"seen": {}, "order": 0, "count": 0, "blocks_used": 0, "max_depth": 0, "deepest": "",
			"defs": [], "calls": [], "var_refs": [], "palette_nodes": [], "p5": []}
	var variables: Array = raw["variables"]
	for v: Variant in variables:
		var decl: Dictionary = v
		var init: int = Ids.to_json_int(decl.get("initial", 0))
		if init < ExecutionLimits.INT_MIN or init > ExecutionLimits.INT_MAX:
			issues.append(_issue(&"param_out_of_range", "", {"variable_id": String(decl["variable_id"]),
					"min": ExecutionLimits.INT_MIN, "max": ExecutionLimits.INT_MAX, "value": init}))
	for root: String in ["main", "functions"]:
		_walk_root(raw[root], root, ctx, st, issues)
	# --- P3 참조 ---
	_check_references(raw, st, issues)
	# --- P4 한도·팔레트 ---
	_check_limits(raw, ctx, st, issues)
	# --- P5 경고 ---
	issues.append_array(st["p5"])
	_check_unused(raw, ctx, st, issues)
	if (raw["main"] as Array).is_empty():
		issues.append(_issue(&"empty_program", "", {}))
	return issues


static func has_errors(issues: Array[ValidationIssue]) -> bool:
	for i: ValidationIssue in issues:
		if i.severity == &"error":
			return true
	return false


## 입력의 유효 범위 [min, max] = 블록 min~max ∩ 스테이지 palette.input_limits("<block_id>.<input>") ∩ ±9999(CODING_ENGINE §3.8 ②).
## 편집 모델의 SetParam 사전 조건(ED-SET)과 같은 함수.
static func input_range(block_id: StringName, ip: BlockDefinition.BlockInputParam, palette: PaletteSpec) -> Array[int]:
	var lo: int = ExecutionLimits.INT_MIN
	var hi: int = ExecutionLimits.INT_MAX
	if ip.min_value != null:
		lo = maxi(lo, int(ip.min_value))
	if ip.max_value != null:
		hi = mini(hi, int(ip.max_value))
	if palette != null:
		var key: String = "%s.%s" % [String(block_id), String(ip.name)]
		if palette.input_limits.has(key):
			var lim: Dictionary = palette.input_limits[key]
			lo = maxi(lo, int(lim["min"]))
			hi = mini(hi, int(lim["max"]))
	var out: Array[int] = [lo, hi]
	return out


# =====================================================================================================================
# P1
# =====================================================================================================================

static func _format_ok(raw: Dictionary) -> bool:
	if raw.get("format", null) != "boko.program":
		return false
	var sv: Variant = raw.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema("boko.program", Ids.to_json_int(sv)):
		return false
	if not Ids.is_json_int(raw.get("next_node_seq", null)) or Ids.to_json_int(raw["next_node_seq"]) < 1:
		return false
	for key: String in ["variables", "functions", "main"]:
		if typeof(raw.get(key, null)) != TYPE_ARRAY:
			return false
		for item: Variant in (raw[key] as Array):
			if typeof(item) != TYPE_DICTIONARY:
				return false
	for item: Variant in (raw["variables"] as Array):
		var decl: Dictionary = item
		var vid: Variant = decl.get("variable_id", null)
		if typeof(vid) != TYPE_STRING or not Ids.is_variable_id(vid):
			return false
		if decl.has("initial") and not Ids.is_json_int(decl["initial"]):
			return false
	return true


## 형식이 맞는 node_id(nN)의 가장 큰 번호(명시적 스택)
static func _max_node_number(raw: Dictionary) -> int:
	var top: int = 0
	var stack: Array = []
	for key: String in ["main", "functions"]:
		stack.append_array(raw[key])
	while not stack.is_empty():
		var item: Variant = stack.pop_back()
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = item
		var id: Variant = d.get("node_id", null)
		if typeof(id) == TYPE_STRING and Ids.is_node_id(id):
			top = maxi(top, String(id).substr(1).to_int())
		stack.append_array(_child_values(d))
	return top


## 노드 사전의 자식 값(앞순서 — params 식(키 순) → 식 슬롯 → 문장 목록 원소). 사전이 아닌 것도 그대로(호출자가 거른다)
static func _child_values(d: Dictionary) -> Array:
	var out: Array = []
	var pv: Variant = d.get("params", null)
	if typeof(pv) == TYPE_DICTIONARY:
		var keys: Array = (pv as Dictionary).keys()
		keys.sort()
		for k: Variant in keys:
			if typeof(pv[k]) == TYPE_DICTIONARY:
				out.append(pv[k])
	for s: String in EXPR_SLOTS:
		if typeof(d.get(s, null)) == TYPE_DICTIONARY:
			out.append(d[s])
	for s: String in LIST_SLOTS:
		if d.get(s, null) is Array:
			out.append_array(d[s])
	return out


# =====================================================================================================================
# P2 — 노드 순회 (명시적 스택)
# =====================================================================================================================

func _walk_root(list: Array, root: String, ctx: ValidationContext, st: Dictionary, issues: Array[ValidationIssue]) -> void:
	var stack: Array[Dictionary] = []
	for k: int in range(list.size() - 1, -1, -1):
		var d: Dictionary = list[k]
		var fn: String = ""
		if root == "functions" and String(d.get("block_id", "")) == "function_define":
			var fid: Variant = _params(d).get("function_id", null)
			fn = String(fid) if typeof(fid) == TYPE_STRING else ""
		stack.append({"d": d, "parent_block": &"", "parent_known": true, "slot": root, "defined": true, "depth": 1,
				"root": root, "fn": fn, "next": _sibling_id(list, k), "next_block": _sibling_block(list, k)})
	while not stack.is_empty():
		var fr: Dictionary = stack.pop_back()
		var children: Array[Dictionary] = _visit(fr, ctx, st, issues)
		for k: int in range(children.size() - 1, -1, -1):
			stack.append(children[k])


## 노드 하나의 P2 검사(§4.4 목록 순) + P3·P4·P5 재료 모으기. 돌려주는 값 = 자식 틀(앞순서)
func _visit(fr: Dictionary, ctx: ValidationContext, st: Dictionary, issues: Array[ValidationIssue]) -> Array[Dictionary]:
	var d: Dictionary = fr["d"]
	var nid_v: Variant = d.get("node_id", null)
	var nid: String = String(nid_v) if typeof(nid_v) == TYPE_STRING else ""
	var bid: String = String(d.get("block_id", "")) if typeof(d.get("block_id", null)) == TYPE_STRING else ""
	var depth: int = fr["depth"]
	var order: int = st["order"]
	st["order"] = order + 1
	st["count"] = int(st["count"]) + 1
	if depth > int(st["max_depth"]):
		st["max_depth"] = depth
		st["deepest"] = nid
	var seen: Dictionary = st["seen"]
	# id
	if not nid.is_empty() and seen.has(nid):
		issues.append(_node_issue(&"duplicate_node_id", nid, bid, {}))
	elif not nid.is_empty():
		seen[nid] = true
	if not Ids.is_node_id(nid):
		issues.append(_node_issue(&"bad_node_id", nid, bid, {}))
	# 블록
	var def: BlockDefinition = _registry.get_block(StringName(bid)) if _registry != null else null
	if def == null:
		issues.append(_node_issue(&"unknown_block", nid, bid, {}))
	elif not def.availability_enabled or (def.availability_experimental and not ctx.allow_experimental):
		issues.append(_node_issue(&"disabled_block", nid, bid, {}))
	# 문맥(CP-2·CP-3 = wrong_context, CP-4 = type_mismatch)
	var placement: StringName = &""
	if def != null and bool(fr["parent_known"]) and bool(fr["defined"]):
		placement = _registry.can_place(StringName(bid), fr["parent_block"], StringName(String(fr["slot"]))).code
		if placement == &"bad_slot":
			placement = &""
	if placement == &"wrong_context":
		issues.append(_node_issue(&"wrong_context", nid, bid, {}))
	if def != null:
		_check_slots(d, def, nid, bid, issues)
	if placement == &"type_mismatch":
		var expects: String = _expected_type(fr)
		issues.append(_node_issue(&"type_mismatch", nid, bid, {"expects": expects}))
	if def != null:
		_check_empty_slots(d, def, nid, bid, issues)
		_check_params(d, def, nid, bid, ctx, issues)
	# 재료
	if def != null and def.counts_as_block:
		st["blocks_used"] = int(st["blocks_used"]) + 1
	(st["palette_nodes"] as Array).append({"id": nid, "block": bid, "known": def != null, "locked": bool(d.get("locked", false))})
	if fr["root"] == "functions" and depth == 1 and bid == "function_define":
		var fid: Variant = _params(d).get("function_id", null)
		(st["defs"] as Array).append({"fid": String(fid) if typeof(fid) == TYPE_STRING else "", "id": nid, "order": order, "d": d})
	if bid == "function_call":
		var cf: Variant = _params(d).get("function_id", null)
		if typeof(cf) == TYPE_STRING and not String(cf).is_empty():
			(st["calls"] as Array).append({"fid": String(cf), "id": nid, "fn": fr["fn"], "order": order})
	if BlockRegistry.VARIABLE_BLOCKS.has(StringName(bid)):
		var vr: Variant = _params(d).get("variable_id", null)
		if typeof(vr) == TYPE_STRING and not String(vr).is_empty():
			(st["var_refs"] as Array).append({"vid": String(vr), "id": nid, "order": order})
	if def != null:
		_collect_p5(d, def, fr, nid, bid, st)
	return _children(d, def, bid, fr)


## bad_slot — 블록이 정의하지 않은 슬롯, 슬롯 값의 JSON 꼴이 틀림(문장 목록 = 배열·원소는 객체, 식 = 객체)
func _check_slots(d: Dictionary, def: BlockDefinition, nid: String, bid: String, issues: Array[ValidationIssue]) -> void:
	for s: String in EXPR_SLOTS + LIST_SLOTS:
		if not d.has(s):
			continue
		var sd: BlockDefinition.BlockSlotDef = BlockRegistry.find_slot(def, StringName(s))
		var v: Variant = d[s]
		var shape_ok: bool = v == null
		if LIST_SLOTS.has(s) and v is Array:
			shape_ok = true
			for item: Variant in (v as Array):
				shape_ok = shape_ok and typeof(item) == TYPE_DICTIONARY
		elif EXPR_SLOTS.has(s) and typeof(v) == TYPE_DICTIONARY:
			shape_ok = true
		if sd == null or not shape_ok:
			var it: ValidationIssue = _node_issue(&"bad_slot", nid, bid, {"slot": s})
			it.slot = s
			issues.append(it)


## empty_slot — 필수 식 칸이 비었음 / 문장 목록이 min_items보다 짧음
func _check_empty_slots(d: Dictionary, def: BlockDefinition, nid: String, bid: String, issues: Array[ValidationIssue]) -> void:
	for sd: BlockDefinition.BlockSlotDef in def.slots:
		var s: String = String(sd.name)
		var empty: bool = false
		if sd.kind == &"expression":
			empty = sd.required and typeof(d.get(s, null)) != TYPE_DICTIONARY
		else:
			var n: int = (d[s] as Array).size() if d.get(s, null) is Array else 0
			empty = n < maxi(sd.min_items, 1 if sd.required else 0)
		if empty:
			var it: ValidationIssue = _node_issue(&"empty_slot", nid, bid, {"slot": s, "expects": String(sd.expects)})
			it.slot = s
			issues.append(it)


## bad_param(꼴·없는 입력·식을 받지 않는 입력에 식) → param_out_of_range(리터럴 범위) → missing_param(기본값 없는 function_id·variable_id)
func _check_params(d: Dictionary, def: BlockDefinition, nid: String, bid: String, ctx: ValidationContext,
		issues: Array[ValidationIssue]) -> void:
	var pv: Variant = d.get("params", {})
	if typeof(pv) != TYPE_DICTIONARY:
		issues.append(_node_issue(&"bad_param", nid, bid, {"param": ""}))
		return
	var params: Dictionary = pv
	var keys: Array = params.keys()
	keys.sort()
	var ranges: Array[ValidationIssue] = []
	for k: Variant in keys:
		var name_s: String = String(k)
		var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(def, StringName(name_s))
		var v: Variant = params[k]
		if ip == null or (typeof(v) == TYPE_DICTIONARY and not ip.accepts_expression):
			issues.append(_node_issue(&"bad_param", nid, bid, {"param": name_s}))
			continue
		if typeof(v) == TYPE_DICTIONARY or v == null:
			continue
		if not _literal_ok(ip, v):
			issues.append(_node_issue(&"bad_param", nid, bid, {"param": name_s}))
			continue
		if ip.type == &"int":
			var span: Array[int] = input_range(StringName(bid), ip, ctx.palette)
			var n: int = Ids.to_json_int(v)
			if n < span[0] or n > span[1]:
				ranges.append(_node_issue(&"param_out_of_range", nid, bid, {"param": name_s, "min": span[0], "max": span[1],
						"value": n, "label_key": ip.label_key}))
	issues.append_array(ranges)
	for ip: BlockDefinition.BlockInputParam in def.inputs:
		if ip.default_value != null or (ip.type != &"function_ref" and ip.type != &"variable_ref"):
			continue
		var v: Variant = params.get(String(ip.name), null)
		if v == null or (typeof(v) == TYPE_STRING and String(v).is_empty()):
			issues.append(_node_issue(&"missing_param", nid, bid, {"param": String(ip.name)}))


static func _literal_ok(ip: BlockDefinition.BlockInputParam, v: Variant) -> bool:
	match ip.type:
		&"int":
			return typeof(v) != TYPE_BOOL and Ids.is_json_int(v)
		&"bool":
			return typeof(v) == TYPE_BOOL
		&"enum":
			return typeof(v) == TYPE_STRING and ip.values.has(String(v))
		&"text":
			return typeof(v) == TYPE_STRING and String(v).length() <= ip.max_length
		&"function_ref":
			return typeof(v) == TYPE_STRING and Ids.is_function_id(v)
		&"variable_ref":
			return typeof(v) == TYPE_STRING and Ids.is_variable_id(v)
	return false


## P5 재료(노드별 — 순회 순): loop_body_required · empty_loop_body · repeat_zero_times · empty_branch · empty_function_body ·
## unreachable_after_forever(같은 목록에서 계속 반복 뒤 첫 문장)
func _collect_p5(d: Dictionary, def: BlockDefinition, fr: Dictionary, nid: String, bid: String, st: Dictionary) -> void:
	var p5: Array = st["p5"]
	var op: String = MsgCodec.get_str(def.execution, "op")
	var kind: String = MsgCodec.get_str(def.execution, "kind")
	if kind == "control":
		match op:
			"repeat_until", "repeat_forever":
				if _list_size(d, "body") == 0:
					p5.append(_node_issue(&"loop_body_required", nid, bid, {}))
			"repeat_times":
				if _list_size(d, "body") == 0:
					p5.append(_node_issue(&"empty_loop_body", nid, bid, {}))
				var c: Variant = _params(d).get("count", null)
				if Ids.is_json_int(c) and typeof(c) != TYPE_BOOL and Ids.to_json_int(c) == 0:
					p5.append(_node_issue(&"repeat_zero_times", nid, bid, {}))
			"if":
				if _list_size(d, "then") == 0:
					var it: ValidationIssue = _node_issue(&"empty_branch", nid, bid, {"slot": "then"})
					it.slot = "then"
					p5.append(it)
			"if_else":
				if _list_size(d, "then") == 0 and _list_size(d, "else") == 0:
					var it2: ValidationIssue = _node_issue(&"empty_branch", nid, bid, {"slot": "then"})
					it2.slot = "then"
					p5.append(it2)
	if kind == "function" and op == "define" and fr["root"] == "functions" and int(fr["depth"]) == 1 \
			and _list_size(d, "body") == 0:
		p5.append(_node_issue(&"empty_function_body", nid, bid, {}))
	var next_id: String = fr["next"]
	if kind == "control" and op == "repeat_forever" and not next_id.is_empty():
		p5.append(_node_issue(&"unreachable_after_forever", next_id, String(fr.get("next_block", "")), {}))


## 자식 틀(앞순서). 정의에 없는 슬롯·식을 받지 않는 입력 안의 노드도 순회한다(id·블록 검사) — 문맥 검사만 건너뛴다(defined = false)
func _children(d: Dictionary, def: BlockDefinition, bid: String, fr: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var depth: int = int(fr["depth"]) + 1
	var base: Dictionary = {"parent_block": StringName(bid), "parent_known": def != null, "depth": depth, "root": fr["root"],
			"fn": fr["fn"], "next": ""}
	var params: Dictionary = _params(d)
	var keys: Array = params.keys()
	keys.sort()
	for k: Variant in keys:
		if typeof(params[k]) == TYPE_DICTIONARY:
			var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(def, StringName(String(k)))
			var f: Dictionary = base.duplicate()
			f["d"] = params[k]
			f["slot"] = INPUT_PREFIX + String(k)
			f["defined"] = ip != null and ip.accepts_expression
			out.append(f)
	for s: String in EXPR_SLOTS:
		if typeof(d.get(s, null)) == TYPE_DICTIONARY:
			var f2: Dictionary = base.duplicate()
			f2["d"] = d[s]
			f2["slot"] = s
			f2["defined"] = BlockRegistry.find_slot(def, StringName(s)) != null
			out.append(f2)
	for s: String in LIST_SLOTS:
		if not (d.get(s, null) is Array):
			continue
		var list: Array = d[s]
		for k: int in range(list.size()):
			if typeof(list[k]) != TYPE_DICTIONARY:
				continue
			var f3: Dictionary = base.duplicate()
			f3["d"] = list[k]
			f3["slot"] = s
			f3["defined"] = BlockRegistry.find_slot(def, StringName(s)) != null
			f3["next"] = _sibling_id(list, k)
			f3["next_block"] = _sibling_block(list, k)
			out.append(f3)
	return out


# =====================================================================================================================
# P3 — 참조
# =====================================================================================================================

func _check_references(raw: Dictionary, st: Dictionary, issues: Array[ValidationIssue]) -> void:
	var declared: Dictionary = {}
	var dup_vars: Array[String] = []
	for v: Variant in (raw["variables"] as Array):
		var vid: String = String((v as Dictionary)["variable_id"])
		if declared.has(vid):
			dup_vars.append(vid)
		declared[vid] = true
	var defined: Dictionary = {}
	var dup_defs: Array[Dictionary] = []
	for def_v: Variant in (st["defs"] as Array):
		var df: Dictionary = def_v
		if String(df["fid"]).is_empty():
			continue
		if defined.has(df["fid"]):
			dup_defs.append(df)
		else:
			defined[df["fid"]] = df
	# unknown_function · unknown_variable — 순회 순
	var unknown: Array[Dictionary] = []
	for c: Variant in (st["calls"] as Array):
		if not defined.has((c as Dictionary)["fid"]):
			unknown.append({"order": (c as Dictionary)["order"], "issue": _issue(&"unknown_function", (c as Dictionary)["id"],
					{"function_id": (c as Dictionary)["fid"]}, "function_call")})
	for r: Variant in (st["var_refs"] as Array):
		if not declared.has((r as Dictionary)["vid"]):
			unknown.append({"order": (r as Dictionary)["order"], "issue": _issue(&"unknown_variable", (r as Dictionary)["id"],
					{"variable_id": (r as Dictionary)["vid"]}, "")})
	unknown.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
	for u: Dictionary in unknown:
		issues.append(u["issue"])
	for df: Dictionary in dup_defs:
		issues.append(_issue(&"duplicate_function_id", df["id"], {"function_id": df["fid"]}, "function_define"))
	for vid: String in dup_vars:
		issues.append(_issue(&"duplicate_variable_id", "", {"variable_id": vid}))
	_check_recursion(st, defined, issues)


## 호출 그래프(정의 순 · 함수 몸체 안 호출 순)를 반복적 DFS로 — 회색(지금 경로) 함수로 가는 호출 = 고리를 닫는 호출(한 번씩)
func _check_recursion(st: Dictionary, defined: Dictionary, issues: Array[ValidationIssue]) -> void:
	var edges: Dictionary = {}          # fid → [{"to", "id"}]
	for c: Variant in (st["calls"] as Array):
		var call: Dictionary = c
		var src_fn: String = call["fn"]
		if src_fn.is_empty() or not defined.has(src_fn) or not defined.has(call["fid"]):
			continue
		if not edges.has(src_fn):
			edges[src_fn] = []
		(edges[src_fn] as Array).append({"to": call["fid"], "id": call["id"]})
	var color: Dictionary = {}          # fid → 1 회색 · 2 검정
	var reported: Dictionary = {}
	var order: Array = []
	for df: Variant in (st["defs"] as Array):
		var fid: String = (df as Dictionary)["fid"]
		if defined.has(fid) and not order.has(fid):
			order.append(fid)
	for start: Variant in order:
		if color.has(start):
			continue
		var stack: Array = [[String(start), 0]]
		color[start] = 1
		while not stack.is_empty():
			var top: Array = stack.back()
			var f: String = top[0]
			var out_edges: Array = edges.get(f, [])
			var k: int = top[1]
			if k >= out_edges.size():
				color[f] = 2
				stack.pop_back()
				continue
			top[1] = k + 1
			var e: Dictionary = out_edges[k]
			var g: String = e["to"]
			if int(color.get(g, 0)) == 1:
				if not reported.has(e["id"]):
					reported[e["id"]] = true
					issues.append(_issue(&"recursive_call", e["id"], {"function_id": g}, "function_call"))
			elif not color.has(g):
				color[g] = 1
				stack.append([g, 0])


# =====================================================================================================================
# P4 — 한도·팔레트
# =====================================================================================================================

func _check_limits(raw: Dictionary, ctx: ValidationContext, st: Dictionary, issues: Array[ValidationIssue]) -> void:
	var count: int = st["count"]
	if count > ExecutionLimits.MAX_NODES:
		issues.append(_issue(&"too_many_nodes", "", {"count": count, "max": ExecutionLimits.MAX_NODES}))
	if int(st["max_depth"]) > ExecutionLimits.MAX_DEPTH:
		issues.append(_issue(&"too_deep", st["deepest"], {"max": ExecutionLimits.MAX_DEPTH}))
	var palette: PaletteSpec = ctx.palette
	var fn_max: int = mini(palette.max_functions, ExecutionLimits.MAX_FUNCTIONS) if palette != null else ExecutionLimits.MAX_FUNCTIONS
	var defs: Array = st["defs"]
	for k: int in range(fn_max, defs.size()):
		issues.append(_issue(&"too_many_functions", (defs[k] as Dictionary)["id"], {"max": fn_max}, "function_define"))
	var var_max: int = mini(palette.max_variables, ExecutionLimits.MAX_VARIABLES) if palette != null else ExecutionLimits.MAX_VARIABLES
	var var_count: int = (raw["variables"] as Array).size()
	if var_count > var_max:
		issues.append(_issue(&"too_many_variables", "", {"count": var_count, "max": var_max}))
	if palette == null:
		return
	for n: Variant in (st["palette_nodes"] as Array):
		var pn: Dictionary = n
		if bool(pn["known"]) and not bool(pn["locked"]) and not palette.has_block(StringName(String(pn["block"]))):
			issues.append(_issue(&"block_not_in_palette", pn["id"], {"block": pn["block"]}, pn["block"]))
	var seen_count: Dictionary = {}
	for n: Variant in (st["palette_nodes"] as Array):
		var pn: Dictionary = n
		var b: String = pn["block"]
		if not palette.block_limits.has(b):
			continue
		seen_count[b] = int(seen_count.get(b, 0)) + 1
		var limit: int = int(palette.block_limits[b])
		if int(seen_count[b]) > limit:
			issues.append(_issue(&"block_limit_exceeded", pn["id"], {"block": b, "max": limit}, b))
	var used: int = st["blocks_used"]
	if palette.max_blocks != null and used > int(palette.max_blocks):
		issues.append(_issue(&"max_blocks_exceeded", "", {"count": used, "max": int(palette.max_blocks)}))


# =====================================================================================================================
# P5 — 미사용
# =====================================================================================================================

func _check_unused(raw: Dictionary, ctx: ValidationContext, st: Dictionary, issues: Array[ValidationIssue]) -> void:
	var called: Dictionary = {}
	for c: Variant in (st["calls"] as Array):
		called[(c as Dictionary)["fid"]] = true
	var reported: Dictionary = {}
	for df_v: Variant in (st["defs"] as Array):
		var df: Dictionary = df_v
		if String(df["fid"]).is_empty() or called.has(df["fid"]) or reported.has(df["fid"]):
			continue
		reported[df["fid"]] = true
		issues.append(_issue(&"unused_function", df["id"], {"function_id": df["fid"]}, "function_define"))
	var used_vars: Dictionary = {}
	for r: Variant in (st["var_refs"] as Array):
		used_vars[(r as Dictionary)["vid"]] = true
	var presets: Dictionary = {}
	if ctx.palette != null:
		for v: VariableDecl in ctx.palette.preset_variables:
			presets[v.variable_id] = true
	var done: Dictionary = {}
	for v: Variant in (raw["variables"] as Array):
		var vid: String = String((v as Dictionary)["variable_id"])
		if used_vars.has(vid) or presets.has(vid) or done.has(vid):
			continue
		done[vid] = true
		issues.append(_issue(&"unused_variable", "", {"variable_id": vid}))


# =====================================================================================================================
# 보조
# =====================================================================================================================

static func _issue(code: StringName, node_id: String, args: Dictionary, block_id: String = "") -> ValidationIssue:
	var it: ValidationIssue = ValidationIssue.make(code, node_id, args)
	it.block_id = block_id
	return it


static func _node_issue(code: StringName, node_id: String, block_id: String, args: Dictionary) -> ValidationIssue:
	var a: Dictionary = args.duplicate()
	if not block_id.is_empty():
		a["block"] = block_id
	return _issue(code, node_id, a, block_id)


static func _params(d: Dictionary) -> Dictionary:
	var pv: Variant = d.get("params", null)
	return pv if typeof(pv) == TYPE_DICTIONARY else {}


static func _list_size(d: Dictionary, s: String) -> int:
	return (d[s] as Array).size() if d.get(s, null) is Array else 0


static func _sibling_id(list: Array, k: int) -> String:
	if k + 1 >= list.size() or typeof(list[k + 1]) != TYPE_DICTIONARY:
		return ""
	var id: Variant = (list[k + 1] as Dictionary).get("node_id", null)
	return String(id) if typeof(id) == TYPE_STRING else ""


static func _sibling_block(list: Array, k: int) -> String:
	if k + 1 >= list.size() or typeof(list[k + 1]) != TYPE_DICTIONARY:
		return ""
	return MsgCodec.get_str(list[k + 1], "block_id")


## type_mismatch 메시지용 — 그 자리가 바라는 출력(number·boolean)
func _expected_type(fr: Dictionary) -> String:
	var parent: BlockDefinition = _registry.get_block(fr["parent_block"]) if _registry != null else null
	var slot: String = fr["slot"]
	if slot.begins_with(INPUT_PREFIX):
		var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(parent, StringName(slot.substr(INPUT_PREFIX.length())))
		return String(ip.expression_type) if ip != null else ""
	var sd: BlockDefinition.BlockSlotDef = BlockRegistry.find_slot(parent, StringName(slot))
	return String(sd.expects) if sd != null else ""
