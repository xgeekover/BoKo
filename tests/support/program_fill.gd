class_name ProgramFill
extends RefCounted
## [테스트 조립 도우미 — tests/support 전용, P5-I] 편집 원본(ProgramModel)을 **기준 해답 프로그램 전체**(main · functions · variables)로 채운다 —
## 화면의 편집기와 같은 길(제품 편집 연산 EditOp만: remove_node · insert_node · define_function · declare_variable · set_variable_initial).
## 시험 대본(SCN-04 · W2~W4 처음부터 끝까지 · SCN-05)이 쓴다. 예전 도우미(puzzle_screen_support.gd set_program)는 main만 넣어 W4(함수·변수)를
## 못 풀었다 — 그 몫을 더한 것(main만 있는 프로그램은 같은 결과).
## 규칙(정직하게):
##   · 스테이지가 준 것(시작 프로그램의 잠긴 함수 · 팔레트 미리 만든 변수)은 **그대로 둔다** — 같은 id가 이미 있으면 다시 만들지 않는다
##     (잠긴 함수 몸통은 기준 해답과 같다고 보지 않고, 그 함수의 몸통을 손대지 않는다 — 잠긴 블록은 아이도 못 바꾼다).
##   · 잠기지 않은 main 노드는 지우고 기준 해답 main을 차례대로 넣는다(잠긴 main 노드가 있으면 그 자리는 기준 해답의 같은 노드로 본다).
##   · 함수가 없으면 define_function(이름 키 그대로)으로 만들고 몸통을 넣는다 — 새 함수 id가 기준 해답과 다르면 main·몸통의 function_id를 바꿔 넣는다.
##   · 변수가 없으면 declare_variable(이름 키 · 초기값)로 — 새 id가 다르면 variable_id를 바꿔 넣는다. 있는데 초기값이 다르면 set_variable_initial.
## 어떤 연산이든 거절되면 그 자리에서 실패(Result — code·무엇을 하다가)를 돌려준다(시험이 막힘으로 적는다 — 조용히 건너뛰지 않는다).


static func fill(pm: ProgramModel, program: Dictionary) -> Result:
	var parsed: Result = ProgramModel.from_dict(program)
	if not parsed.ok:
		return parsed
	var src: ProgramModel = parsed.value
	var fmap: Dictionary = {}     # 기준 해답 function_id → 편집 원본 function_id
	var vmap: Dictionary = {}     # 기준 해답 variable_id → 편집 원본 variable_id
	# (1) 잠기지 않은 main 노드 지우기
	var locked_main: Dictionary = {}
	for old: ProgramNode in pm.get_main():
		if old.locked:
			locked_main[old.node_id] = true
			continue
		var rr: Result = pm.apply(EditOp.remove_node(old.node_id))
		if not rr.ok:
			return _why(rr, "remove main node %s" % old.node_id)
	# (2) 변수
	for vd: VariableDecl in src.get_variables():
		var have: VariableDecl = _var(pm, vd.variable_id)
		if have != null:
			vmap[vd.variable_id] = vd.variable_id
			if have.initial != vd.initial:
				var ri: Result = pm.apply(EditOp.set_variable_initial(vd.variable_id, vd.initial))
				if not ri.ok:
					return _why(ri, "set initial of %s" % vd.variable_id)
			continue
		var rv: Result = pm.apply(EditOp.declare_variable(vd.label_key, vd.initial))
		if not rv.ok:
			return _why(rv, "declare variable %s" % vd.variable_id)
		vmap[vd.variable_id] = String(rv.value)
	# (3) 함수
	for fn: ProgramNode in src.get_functions():
		var fid: String = String(fn.params.get("function_id", ""))
		var have_fn: ProgramNode = _fn(pm, fid)
		if have_fn != null:
			fmap[fid] = fid
			if have_fn.locked:
				continue
			for old_b: ProgramNode in have_fn.body.duplicate():
				var rb: Result = pm.apply(EditOp.remove_node(old_b.node_id))
				if not rb.ok:
					return _why(rb, "clear body of %s" % fid)
			var rf0: Result = _fill_body(pm, have_fn.node_id, fn, fmap, vmap)
			if not rf0.ok:
				return rf0
			continue
		var before := PackedStringArray()
		for f0: ProgramNode in pm.get_functions():
			before.append(String(f0.params.get("function_id", "")))
		var rd: Result = pm.apply(EditOp.define_function(String(fn.params.get("label_key", ""))))
		if not rd.ok:
			return _why(rd, "define function %s" % fid)
		var made: ProgramNode = pm.find_node(String(rd.value))
		if made == null:
			return Result.failure_code(&"fill_function_missing", "defined function node %s not found" % str(rd.value))
		fmap[fid] = String(made.params.get("function_id", ""))
		var rf: Result = _fill_body(pm, made.node_id, fn, fmap, vmap)
		if not rf.ok:
			return rf
	# (4) main
	var i: int = 0
	for n: ProgramNode in src.get_main():
		if locked_main.has(n.node_id):
			i += 1
			continue
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		var r: Result = pm.apply(EditOp.insert_node(_remap(n.to_dict(), fmap, vmap), at))
		if not r.ok:
			return _why(r, "insert main[%d] %s" % [i, n.block_id])
		i += 1
	return Result.success(pm)


static func _fill_body(pm: ProgramModel, fn_node_id: String, fn: ProgramNode, fmap: Dictionary, vmap: Dictionary) -> Result:
	var i: int = 0
	for b: ProgramNode in fn.body:
		var at := SlotAddress.new()
		at.parent_id = fn_node_id
		at.slot = &"body"
		at.index = i
		var r: Result = pm.apply(EditOp.insert_node(_remap(b.to_dict(), fmap, vmap), at))
		if not r.ok:
			return _why(r, "insert body[%d] %s of %s" % [i, b.block_id, String(fn.params.get("function_id", ""))])
		i += 1
	return Result.success(null)


## 노드 사전(부분 트리)의 params.function_id·variable_id를 표에 따라 바꾼 사본(잠금 표시는 뺀다 — 아이가 넣는 블록)
static func _remap(d: Dictionary, fmap: Dictionary, vmap: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in d.keys():
		var key: String = String(k)
		var v: Variant = d[k]
		if key == "locked":
			continue
		if key == "params" and v is Dictionary:
			var p: Dictionary = {}
			for pk: Variant in (v as Dictionary).keys():
				var pv: Variant = (v as Dictionary)[pk]
				if String(pk) == "function_id" and fmap.has(String(pv)):
					p[pk] = fmap[String(pv)]
				elif String(pk) == "variable_id" and vmap.has(String(pv)):
					p[pk] = vmap[String(pv)]
				elif pv is Dictionary:
					p[pk] = _remap(pv as Dictionary, fmap, vmap)
				else:
					p[pk] = pv
			out[key] = p
		elif v is Dictionary:
			out[key] = _remap(v as Dictionary, fmap, vmap)
		elif v is Array:
			var arr: Array = []
			for e: Variant in v as Array:
				arr.append(_remap(e as Dictionary, fmap, vmap) if e is Dictionary else e)
			out[key] = arr
		else:
			out[key] = v
	return out


static func _var(pm: ProgramModel, variable_id: String) -> VariableDecl:
	for v: VariableDecl in pm.get_variables():
		if v.variable_id == variable_id:
			return v
	return null


static func _fn(pm: ProgramModel, function_id: String) -> ProgramNode:
	for f: ProgramNode in pm.get_functions():
		if String(f.params.get("function_id", "")) == function_id:
			return f
	return null


static func _why(r: Result, what: String) -> Result:
	var code: StringName = r.error.code if r.error != null else &"fill_failed"
	return Result.failure_code(code, "%s: %s" % [what, r.error.message if r.error != null else ""])
