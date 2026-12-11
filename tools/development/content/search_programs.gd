extends SceneTree
## 경계 있는 풀이 탐색(P5-T 콘텐츠 도구 — par 최소성 · 개념 필수성, PHASE5_SURVEY_STRUCTURE B.17·D-2 "경계 있는 열거 + 시험한 것만 주장").
## 판정은 **제품 엔진 그대로**(HeadlessRunner → StageEvaluator — 프로그램 검증·max_blocks·block_limits·input_limits 포함). 이 도구는
## 후보 프로그램을 만들기만 한다. 두 단계:
##   ① seq — 순서 블록(L1: move_forward(k)·move_backward(k)·turn_*·jump·interact·wait)만의 프로그램을 블록 수 차례로 넓이 우선 탐색,
##      같은 보드 상태(BoardSnapshot.state_key — 구름 발판이면 tick mod L 포함)는 한 번만 → **완전**(상태 상한 안에서 끝나면).
##   ② struct — 반복·조건이 든 프로그램을 블록 수 1..limit 차례로 **모두 열거**(repeat_times(count)·repeat_forever·repeat_until(조건)·
##      if·if_else, 조건 = sense_*·logic_not(sense_*)) — 예산(프로그램 수·시간) 안에서 다 돌면 그 크기까지 완전.
##      건전한 가지치기만: 바로 맞붙은 turn_left·turn_right 쌍(구름 발판이 없을 때 — 둘을 지운 더 작은 프로그램과 같다) ·
##      repeat_times·repeat_forever 몸 끝의 repeat_forever(밖으로 꺼낸 더 작은 프로그램과 같다) · repeat_forever는 목록의 끝에만 ·
##      count ≥ 2 · ①이 완전했으면 순서 블록뿐인 프로그램은 다시 돌리지 않는다.
##   **열거하지 않는 블록**(함수·변수·값·계산·비교·logic_and·logic_or)이 쓸 수 있는 블록에 있으면 `unsearched=`로 적는다 —
##   그때 NONE은 "열거한 문법 안에서 없음"일 뿐이다(우회 풀이 전부가 없다는 증명이 아니다).
##
## 쓰임: par 최소성 = `--below-par`(limit = par.blocks − 1 — FOUND면 par보다 짧은 풀이가 있다) ·
##       개념 필수성 = `--without repeat_times[,…]`(limit 기본 = palette.max_blocks — FOUND면 그 개념 없이 한도 안에서 풀린다).
## 실행: godot --headless --path . --script res://tools/development/content/search_programs.gd -- \
##         (--stage <스테이지 JSON> | --module <id> --id <s01>) [--root res://modules] [--below-par] [--without b1,b2] [--limit N]
##         [--steps 1..6] [--counts 2..6] [--max-programs 300000] [--max-states 200000] [--time-s 120]
##   steps·counts 기본 = 1..max(가로, 세로) · 2..max(가로, 세로)(블록 범위 · palette.input_limits와 겹친 만큼).
## 출력: `SEARCH_SEQ …` · `SEARCH_STRUCT …` · 찾으면 `SEARCH_PROGRAM <boko.program json>` ·
##   끝 줄 `PROGRAM_SEARCH RESULT: FOUND|NONE|INCOMPLETE stage=<id> limit=<n> best_blocks=<k|-> seq_exhaustive=<b> struct_exhaustive=<b>
##   struct_size_done=<s> programs=<p> unsearched=<…|->` → quit(0 NONE · 1 FOUND · 3 INCOMPLETE · 2 사용법·읽기 오류).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const MECHANICS_PATH: String = "res://core/data/mechanics/mechanics.json"
const SIMPLE: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "wait"]
const CONTROL: Array[String] = ["repeat_times", "repeat_forever", "repeat_until", "if", "if_else", "logic_not",
		"sense_blocked", "sense_item", "sense_goal"]
const SENSORS: Array[String] = ["sense_blocked", "sense_item", "sense_goal"]

var _blocks: BlockRegistry
var _runner: HeadlessRunner
var _stage: StageDefinition
var _limits: ExecutionLimits
var _usable: Dictionary = {}
var _steps: Array[int] = []
var _counts: Array[int] = []
var _conds: Array = []          # [{node(dict without id), size}]
var _prune_turns: bool = true
var _tried: int = 0
var _max_programs: int = 300000
var _deadline_ms: int = 0
var _found: Dictionary = {}     # {"program": dict, "blocks": int}
var _skip_straight: bool = false
var _stop: bool = false


func _init() -> void:
	var args: Dictionary = _parse_args(OS.get_cmdline_user_args())
	var code: int = _main(args)
	_runner = null
	_stage = null
	_limits = null
	_blocks = null
	_found = {}
	quit(code)


func _main(args: Dictionary) -> int:
	_blocks = _load_blocks()
	var mechanics: MechanicRegistry = _load_mechanics()
	if _blocks == null or mechanics == null:
		print("SEARCH_ERROR core registries unavailable")
		return 2
	_runner = HeadlessRunner.new(_blocks, mechanics)
	var path: String = String(args.get("stage", ""))
	if path.is_empty() and args.has("module") and args.has("id"):
		path = "%s/%s/stages/%s.json" % [String(args.get("root", "res://modules")).trim_suffix("/"), args["module"], args["id"]]
	if path.is_empty():
		print("SEARCH_ERROR usage: --stage <file> | --module <id> --id <local>")
		return 2
	var j := JSON.new()
	if not FileAccess.file_exists(path) or j.parse(FileAccess.get_file_as_string(path)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		print("SEARCH_ERROR cannot read stage %s" % path)
		return 2
	var sr: Result = StageDefinition.from_dict(j.data)
	if not sr.ok:
		print("SEARCH_ERROR stage invalid %s" % path)
		return 2
	_stage = sr.value
	var lr: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), _stage.execution_limits)
	if not lr.ok:
		print("SEARCH_ERROR limits invalid")
		return 2
	_limits = lr.value
	var raw: Dictionary = j.data
	var board: Dictionary = raw.get("board", {})
	var size: Array = board.get("size", [1, 1])
	var dim: int = maxi(int(size[0]), int(size[1]))
	var without := PackedStringArray(String(args.get("without", "")).split(",", false))
	var palette_blocks: Array = _stage.palette.get("blocks", [])
	var unsearched := PackedStringArray()
	for b: Variant in palette_blocks:
		var id: String = String(b)
		if id in without:
			continue
		if id in SIMPLE or id in CONTROL:
			_usable[id] = true
		else:
			unsearched.append(id)
	var input_limits: Dictionary = _stage.palette.get("input_limits", {}) if typeof(_stage.palette.get("input_limits", {})) == TYPE_DICTIONARY else {}
	_steps = _range_arg(String(args.get("steps", "1..%d" % dim)), 1, 9, input_limits, "move_forward.steps")
	_counts = _range_arg(String(args.get("counts", "2..%d" % maxi(2, dim))), 2, 20, input_limits, "repeat_times.count")
	_max_programs = int(args.get("max-programs", "300000"))
	var max_states: int = int(args.get("max-states", "200000"))
	_deadline_ms = Time.get_ticks_msec() + int(float(args.get("time-s", "120")) * 1000.0)
	_prune_turns = TimedPlatformRule.cycle_lcm(_stage) <= 1
	_conds = []
	for s: String in SENSORS:
		if _usable.has(s):
			_conds.append({"node": {"block_id": s}, "size": 1})
	if _usable.has("logic_not"):
		for s: String in SENSORS:
			if _usable.has(s):
				_conds.append({"node": {"block_id": "logic_not", "operand": {"block_id": s}}, "size": 2})
	var below_par: bool = args.has("below-par")
	var limit: int
	if args.has("limit"):
		limit = int(args["limit"])
	elif below_par:
		limit = _stage.par_blocks() - 1
	else:
		var mb: Variant = _stage.palette.get("max_blocks", null)
		limit = int(mb) if mb != null else _stage.par_blocks()
	print("SEARCH stage=%s limit=%d usable=%s without=%s steps=%s counts=%s prune_turns=%s" % [_stage.stage_id, limit,
			",".join(PackedStringArray(_usable.keys())), ",".join(without) if not without.is_empty() else "-", str(_steps), str(_counts),
			str(_prune_turns)])
	if limit < 1:
		print("PROGRAM_SEARCH RESULT: NONE stage=%s limit=%d best_blocks=- seq_exhaustive=true struct_exhaustive=true struct_size_done=0 programs=0 unsearched=%s" % [
				_stage.stage_id, limit, ",".join(unsearched) if not unsearched.is_empty() else "-"])
		return 0
	# ① seq
	var seq: Dictionary = _search_seq(limit, max_states)
	print("SEARCH_SEQ found=%s levels_done=%d states=%d runs=%d exhaustive=%s" % [
			str(seq["found_blocks"]) if seq["found_blocks"] > 0 else "none", seq["levels"], seq["states"], seq["runs"], str(seq["exhaustive"])])
	var best: int = int(seq["found_blocks"])
	if best > 0:
		_found = {"program": seq["program"], "blocks": best}
	# ② struct — 순서 블록만의 답보다 더 작은 것을 찾는다
	var struct_limit: int = (best - 1) if best > 0 else limit
	var has_control: bool = false
	for c: String in ["repeat_times", "repeat_forever", "repeat_until", "if", "if_else"]:
		has_control = has_control or _usable.has(c)
	var struct_done: int = 0
	var struct_exhaustive: bool = true
	if has_control and struct_limit >= 1:
		_skip_straight = bool(seq["exhaustive"]) or best > 0
		for s: int in range(1, struct_limit + 1):
			_stop = false
			_enum_list(s, true, func(lst: Array) -> bool: return _visit(lst))
			if _stop and not _found.is_empty():
				struct_done = s
				break
			if _stop:
				struct_exhaustive = false
				break
			struct_done = s
		print("SEARCH_STRUCT size_done=%d limit=%d programs=%d exhaustive=%s" % [struct_done, struct_limit, _tried, str(struct_exhaustive)])
	var result: String
	if not _found.is_empty():
		result = "FOUND"
		print("SEARCH_PROGRAM " + JSON.stringify(_found["program"], "", true))
	elif bool(seq["exhaustive"]) and struct_exhaustive:
		result = "NONE"
	else:
		result = "INCOMPLETE"
	print("PROGRAM_SEARCH RESULT: %s stage=%s limit=%d best_blocks=%s seq_exhaustive=%s struct_exhaustive=%s struct_size_done=%d programs=%d unsearched=%s" % [
			result, _stage.stage_id, limit, str(_found["blocks"]) if not _found.is_empty() else "-", str(seq["exhaustive"]),
			str(struct_exhaustive), struct_done, _tried, ",".join(unsearched) if not unsearched.is_empty() else "-"])
	return {"FOUND": 1, "NONE": 0, "INCOMPLETE": 3}[result]


# ---------------------------------------------------------------- ① 순서 블록 넓이 우선(상태 중복 제거)
func _search_seq(limit: int, max_states: int) -> Dictionary:
	var ops: Array = _simple_ops()
	var out: Dictionary = {"found_blocks": 0, "program": {}, "levels": 0, "states": 0, "runs": 0, "exhaustive": true}
	if ops.is_empty():
		return out
	var lcm: int = TimedPlatformRule.cycle_lcm(_stage)
	var seen: Dictionary = {}
	var frontier: Array = [[]]
	for level: int in range(1, limit + 1):
		var next: Array = []
		for prefix: Array in frontier:
			for op: Dictionary in ops:
				if Time.get_ticks_msec() > _deadline_ms:
					out["exhaustive"] = false
					out["levels"] = level - 1
					return out
				var lst: Array = prefix.duplicate()
				lst.append(op)
				var prog: Dictionary = _program(lst)
				var rr: Dictionary = _run(prog)
				out["runs"] = int(out["runs"]) + 1
				if bool(rr["success"]):
					out["found_blocks"] = level
					out["program"] = prog
					out["levels"] = level
					return out
				if StringName(rr["ended_by"]) != &"finished" or rr["snapshot"] == null:
					continue
				var key: String = (rr["snapshot"] as BoardSnapshot).state_key(lcm)
				if seen.has(key):
					continue
				seen[key] = true
				if seen.size() > max_states:
					out["exhaustive"] = false
					out["levels"] = level - 1
					out["states"] = seen.size()
					return out
				next.append(lst)
		out["levels"] = level
		out["states"] = seen.size()
		frontier = next
		if frontier.is_empty():
			break
	return out


func _simple_ops() -> Array:
	var ops: Array = []
	for b: String in SIMPLE:
		if not _usable.has(b):
			continue
		if b == "move_forward" or b == "move_backward":
			for k: int in _steps:
				ops.append({"block_id": b, "params": {"steps": k}})
		else:
			ops.append({"block_id": b})
	return ops


# ---------------------------------------------------------------- ② 구조 열거(블록 수 = 정확히 size)
## visit(list) -> bool(false = 멈춤). 반환 false = 멈춤 전파
func _enum_list(size: int, allow_forever: bool, visit: Callable) -> bool:
	if size == 0:
		return visit.call([])
	for first: int in range(1, size + 1):
		var last_only: bool = first == size
		var go_on: bool = _enum_stmt(first, allow_forever and last_only, func(st: Dictionary) -> bool:
			return _enum_list(size - first, allow_forever, func(rest: Array) -> bool:
				if _prune_turns and not rest.is_empty() and _opposite_turns(st, rest[0] as Dictionary):
					return true
				var lst: Array = [st]
				lst.append_array(rest)
				return visit.call(lst)))
		if not go_on:
			return false
	return true


func _enum_stmt(size: int, allow_forever: bool, visit: Callable) -> bool:
	if size == 1:
		for op: Dictionary in _simple_ops():
			if not visit.call(op):
				return false
		return true
	var body: int = size - 1
	if _usable.has("repeat_times"):
		for c: int in _counts:
			var ok: bool = _enum_list(body, false, func(b: Array) -> bool:
				return visit.call({"block_id": "repeat_times", "params": {"count": c}, "body": b}))
			if not ok:
				return false
	if allow_forever and _usable.has("repeat_forever"):
		var okf: bool = _enum_list(body, false, func(b: Array) -> bool:
			return visit.call({"block_id": "repeat_forever", "body": b}))
		if not okf:
			return false
	for cond: Dictionary in _conds:
		var rest: int = size - 1 - int(cond["size"])
		if rest < 1:
			continue
		if _usable.has("repeat_until"):
			var oku: bool = _enum_list(rest, true, func(b: Array) -> bool:
				return visit.call({"block_id": "repeat_until", "condition": cond["node"], "body": b}))
			if not oku:
				return false
		if _usable.has("if"):
			var oki: bool = _enum_list(rest, true, func(b: Array) -> bool:
				return visit.call({"block_id": "if", "condition": cond["node"], "then": b}))
			if not oki:
				return false
		if _usable.has("if_else") and rest >= 2:
			for t: int in range(1, rest):
				var oke: bool = _enum_list(t, true, func(tb: Array) -> bool:
					return _enum_list(rest - t, true, func(eb: Array) -> bool:
						return visit.call({"block_id": "if_else", "condition": cond["node"], "then": tb, "else": eb})))
				if not oke:
					return false
	return true


static func _opposite_turns(a: Dictionary, b: Dictionary) -> bool:
	var x: String = String(a.get("block_id", ""))
	var y: String = String(b.get("block_id", ""))
	return (x == "turn_left" and y == "turn_right") or (x == "turn_right" and y == "turn_left")


func _visit(lst: Array) -> bool:
	if _skip_straight and _straight(lst):
		return true
	if _tried >= _max_programs or Time.get_ticks_msec() > _deadline_ms:
		_stop = true
		return false
	_tried += 1
	var prog: Dictionary = _program(lst)
	var rr: Dictionary = _run(prog)
	if bool(rr["success"]):
		_found = {"program": prog, "blocks": int(rr["blocks"])}
		_stop = true
		return false
	return true


static func _straight(lst: Array) -> bool:
	for st: Variant in lst:
		if not String((st as Dictionary).get("block_id", "")) in SIMPLE:
			return false
	return true


# ---------------------------------------------------------------- 실행 · 프로그램 만들기
func _run(prog: Dictionary) -> Dictionary:
	var pr: Result = ProgramModel.from_dict(prog)
	if not pr.ok:
		return {"success": false, "ended_by": "invalid", "snapshot": null, "blocks": 0}
	var report: RunReport = _runner.run(_stage, pr.value, _limits)
	var res: StageResult = StageEvaluator.evaluate(_stage, report, null)
	return {"success": res != null and res.success, "ended_by": String(report.ended_by), "snapshot": report.final_snapshot,
			"blocks": report.blocks_used}


func _program(lst: Array) -> Dictionary:
	var seq: Array[int] = [0]
	var main: Array = []
	for st: Variant in lst:
		main.append(_with_ids(st as Dictionary, seq))
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": seq[0] + 1, "variables": [], "functions": [], "main": main}


static func _with_ids(n: Dictionary, seq: Array[int]) -> Dictionary:
	seq[0] += 1
	var out: Dictionary = {"node_id": "n%d" % seq[0], "block_id": n["block_id"]}
	if n.has("params"):
		out["params"] = (n["params"] as Dictionary).duplicate()
	for slot: String in ["condition", "operand"]:
		if n.has(slot):
			out[slot] = _with_ids(n[slot] as Dictionary, seq)
	for slot: String in ["body", "then", "else"]:
		if n.has(slot):
			var arr: Array = []
			for c: Variant in (n[slot] as Array):
				arr.append(_with_ids(c as Dictionary, seq))
			out[slot] = arr
	return out


# ---------------------------------------------------------------- 인수 · Core 데이터
func _range_arg(spec: String, lo_cap: int, hi_cap: int, input_limits: Dictionary, key: String) -> Array[int]:
	var parts := spec.split("..")
	var lo: int = int(parts[0])
	var hi: int = int(parts[1]) if parts.size() > 1 else lo
	lo = maxi(lo, lo_cap)
	hi = mini(hi, hi_cap)
	var il: Variant = input_limits.get(key, null)
	if typeof(il) == TYPE_DICTIONARY:
		lo = maxi(lo, int((il as Dictionary).get("min", lo)))
		hi = mini(hi, int((il as Dictionary).get("max", hi)))
	var out: Array[int] = []
	for v: int in range(lo, hi + 1):
		out.append(v)
	return out


func _load_blocks() -> BlockRegistry:
	var d: Variant = _read_json(BLOCKS_PATH)
	if typeof(d) != TYPE_DICTIONARY:
		return null
	var reg := BlockRegistry.new(CoreInfo.core_version())
	if not reg.register_catalog(d).ok:
		return null
	reg.freeze()
	return reg


func _load_mechanics() -> MechanicRegistry:
	var d: Variant = _read_json(MECHANICS_PATH)
	if typeof(d) != TYPE_DICTIONARY:
		return null
	var reg := MechanicRegistry.new()
	if not reg.register_catalog(d).ok:
		return null
	reg.freeze()
	return reg


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return j.data


func _parse_args(argv: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	var i: int = 0
	while i < argv.size():
		var a: String = argv[i]
		if a.begins_with("--"):
			if i + 1 < argv.size() and not argv[i + 1].begins_with("--"):
				out[a.substr(2)] = argv[i + 1]
				i += 2
			else:
				out[a.substr(2)] = "true"
				i += 1
		else:
			i += 1
	return out
