extends SceneTree
## B1 Phase 0 prototype: explicit-stack step VM (no recursion, no await) + tiny board simulation.
## Run: godot --headless --path proto --script res://vm_proto.gd   (always under an external timeout)
## Prints "PROTO RESULT: PASS|FAIL passed=<n> failed=<m>" as the last line (sentinel).

const DIRS := {"N": Vector2i(0, -1), "E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0)}
const RIGHT := {"N": "E", "E": "S", "S": "W", "W": "N"}
const LEFT := {"N": "W", "W": "S", "S": "E", "E": "N"}
const INT_MIN := -9999
const INT_MAX := 9999

# ---------------------------------------------------------------- board simulation (subset)
class Sim extends RefCounted:
	var w: int
	var d: int
	var tiles: Array = []
	var heights: Array = []
	var cell := Vector2i.ZERO
	var facing := "E"
	var gems := {}          # Vector2i -> collected(bool)
	var inventory := {"gem": 0}
	var goal_cells: Array = []
	var need_all_gems := false
	var tick := 0
	var log: PackedStringArray = []

	func _init(rows: Array, start: Vector2i, face: String, gem_cells: Array = [], hrows: Array = []) -> void:
		tiles = rows
		d = rows.size()
		w = (rows[0] as String).length()
		heights = hrows
		cell = start
		facing = face
		for g in gem_cells:
			gems[g] = false
		need_all_gems = gem_cells.size() > 0
		for z in d:
			for x in w:
				if (rows[z] as String)[x] == "G":
					goal_cells.append(Vector2i(x, z))

	func tile_at(c: Vector2i) -> String:
		if c.x < 0 or c.y < 0 or c.x >= w or c.y >= d:
			return "OUT"
		return (tiles[c.y] as String)[c.x]

	func h_at(c: Vector2i) -> int:
		if heights.is_empty() or tile_at(c) == "OUT":
			return 0
		return int((heights[c.y] as String)[c.x])

	func front(dir_sign: int = 1) -> Vector2i:
		return cell + DIRS[facing] * dir_sign

	func blocked_reason(target: Vector2i) -> String:
		var t := tile_at(target)
		if t == "OUT": return "edge"
		if t == "#": return "wall"
		if t == "_": return "void"
		if t == "~": return "water"
		if h_at(target) != h_at(cell): return "height"
		return "clear"

	func sense(sensor: String) -> Dictionary:
		match sensor:
			"blocked":
				var r := blocked_reason(front())
				return {"value": r != "clear", "reason": r}
			"item":
				var has: bool = gems.has(cell) and not gems[cell]
				return {"value": has, "reason": "item_here" if has else "no_item"}
			"goal":
				if cell in goal_cells: return {"value": true, "reason": "on_goal"}
				if goals_met(): return {"value": true, "reason": "goals_met"}
				return {"value": false, "reason": "not_goal"}
		return {"value": false, "reason": "?"}

	func goals_met() -> bool:
		if goal_cells.size() > 0 and not (cell in goal_cells):
			return false
		if need_all_gems:
			for g in gems:
				if not gems[g]: return false
		return true

	func apply(cmd: Dictionary) -> Dictionary:
		tick += 1
		var c: String = cmd.command
		match c:
			"turn":
				facing = RIGHT[facing] if cmd.args.turn == "right" else LEFT[facing]
				log.append("T%s" % facing)
				return {"status": "ok"}
			"wait":
				log.append("W")
				return {"status": "ok"}
			"interact":
				if gems.has(cell) and not gems[cell]:
					gems[cell] = true
					inventory.gem += 1
					log.append("I+gem")
					return {"status": "ok"}
				log.append("I0")
				return {"status": "ok", "warning": "interacted_nothing"}
			"move", "jump":
				var sign := -1 if (c == "move" and cmd.args.direction == "backward") else 1
				var target := front(sign)
				var t := tile_at(target)
				if t == "OUT" or t == "_" or t == "~":
					cell = target
					log.append("F%s" % [target])
					return {"status": "failed", "code": "fell_water" if t == "~" else "fell_void"}
				if t == "#":
					log.append("B")
					return {"status": "blocked", "warning": "blocked"}
				var dh := h_at(target) - h_at(cell)
				if c == "move" and dh != 0:
					log.append("Bh")
					return {"status": "blocked", "warning": "blocked"}
				if c == "jump" and absi(dh) >= 2:
					log.append("Bj")
					return {"status": "blocked", "warning": "too_high"}
				cell = target
				log.append("%s%s" % ["M" if c == "move" else "J", target])
				return {"status": "ok"}
		return {"status": "failed", "code": "internal_error"}

	func state_key() -> String:
		# tick excluded on purpose (no time mechanics in v1)
		var parts := PackedStringArray([str(cell), facing, str(inventory.gem)])
		for g in gems:
			parts.append("1" if gems[g] else "0")
		return "|".join(parts)

# ---------------------------------------------------------------- explicit-stack VM
class VM extends RefCounted:
	enum St { READY, RUNNING, AWAITING, FINISHED, FAULTED }
	const T_LIST := 0
	const T_STMT := 1
	const T_EXPR := 2
	const T_LOOP := 3
	const T_CALL := 4
	const T_UNITS := 5

	var state := St.READY
	var tasks: Array = []
	var values: Array = []
	var vars := {}
	var funcs := {}
	var world: Sim
	var steps := 0
	var commands := 0
	var depth := 0
	var max_depth_seen := 0
	var max_steps := 10000
	var max_commands := 300
	var max_call_depth := 16
	var cycle_detect := true
	var forever_count := 0
	var failure := ""
	var fail_node := ""
	var seen := {}
	var last_unit_node := ""

	func start(prog: Dictionary, w: Sim) -> void:
		world = w
		for v in prog.get("variables", []):
			vars[v.variable_id] = int(v.get("initial", 0))
		for f in prog.get("functions", []):
			funcs[f.params.function_id] = f
		tasks = [{"t": T_LIST, "nodes": prog.main, "i": 0}]
		state = St.RUNNING

	func _fault(code: String, node_id: String) -> Dictionary:
		state = St.FAULTED
		failure = code
		fail_node = node_id
		return {"kind": "faulted", "failure": code, "node_id": node_id}

	func _count_step(node_id: String) -> bool:
		if steps >= max_steps:
			_fault("step_limit", node_id)
			return false
		steps += 1
		return true

	func step() -> Dictionary:
		if state == St.AWAITING: return {"kind": "waiting"}
		if state == St.FINISHED: return {"kind": "finished"}
		if state == St.FAULTED: return {"kind": "faulted", "failure": failure, "node_id": fail_node}
		var guard := 0
		while true:
			guard += 1
			if guard > 10000:
				return _fault("internal_error", "")
			if tasks.is_empty():
				state = St.FINISHED
				return {"kind": "finished"}
			var t: Dictionary = tasks.back()
			match t.t:
				T_LIST:
					if t.i >= (t.nodes as Array).size():
						tasks.pop_back()
						continue
					var n: Dictionary = t.nodes[t.i]
					t.i += 1
					tasks.push_back({"t": T_STMT, "n": n, "ph": 0})
					continue
				T_CALL:
					tasks.pop_back()
					depth -= 1
					continue
				T_STMT:
					if t.ph == 0:
						t.ph = 1
						_push_stmt_exprs(t.n)
						continue
					tasks.pop_back()
					var res := _exec_stmt(t.n)
					if res.is_empty():
						continue   # bookkeeping conversion (loops)
					return res
				T_EXPR:
					if t.ph == 0:
						t.ph = 1
						_push_children(t.n)
						continue
					if not _count_step(t.n.node_id):
						return {"kind": "faulted", "failure": failure, "node_id": fail_node}
					tasks.pop_back()
					return _eval(t.n)
				T_LOOP:
					var lr := _loop_visit(t)
					if lr.is_empty():
						continue   # condition pushed (bookkeeping)
					return lr
				T_UNITS:
					if t.idx >= t.count:
						tasks.pop_back()
						continue
					return _emit_unit(t)
		return {}

	func _push_stmt_exprs(n: Dictionary) -> void:
		var b: String = n.block_id
		var p: Dictionary = n.get("params", {})
		match b:
			"move_forward", "move_backward":
				if p.get("steps") is Dictionary: tasks.push_back({"t": T_EXPR, "n": p.steps, "ph": 0})
			"repeat_times":
				if p.get("count") is Dictionary: tasks.push_back({"t": T_EXPR, "n": p.count, "ph": 0})
			"if", "if_else":
				tasks.push_back({"t": T_EXPR, "n": n.condition, "ph": 0})
			"variable_set", "variable_change":
				tasks.push_back({"t": T_EXPR, "n": n.value, "ph": 0})

	func _push_children(n: Dictionary) -> void:
		# right first so that left is evaluated first (LIFO)
		if n.has("right"): tasks.push_back({"t": T_EXPR, "n": n.right, "ph": 0})
		if n.has("left"): tasks.push_back({"t": T_EXPR, "n": n.left, "ph": 0})
		if n.has("operand"): tasks.push_back({"t": T_EXPR, "n": n.operand, "ph": 0})

	func _eval(n: Dictionary) -> Dictionary:
		var b: String = n.block_id
		var v: Variant = null
		var sense := {}
		match b:
			"value_number": v = int(n.params.value)
			"value_variable": v = int(vars.get(n.params.variable_id, 0))
			"op_add", "op_subtract", "op_multiply":
				var r: int = values.pop_back()
				var l: int = values.pop_back()
				v = l + r if b == "op_add" else (l - r if b == "op_subtract" else l * r)
				if v < INT_MIN or v > INT_MAX:
					return _fault("value_out_of_range", n.node_id)
			"compare_less", "compare_equal", "compare_greater":
				var r2: int = values.pop_back()
				var l2: int = values.pop_back()
				v = l2 < r2 if b == "compare_less" else (l2 == r2 if b == "compare_equal" else l2 > r2)
			"logic_and", "logic_or":
				var r3: bool = values.pop_back()
				var l3: bool = values.pop_back()
				v = (l3 and r3) if b == "logic_and" else (l3 or r3)
			"logic_not": v = not bool(values.pop_back())
			"sense_blocked", "sense_item", "sense_goal":
				sense = world.sense(b.substr(6))
				v = sense.value
			_: return _fault("internal_error", n.node_id)
		values.push_back(v)
		return {"kind": "advanced", "node_id": n.node_id, "expr": true, "value": v, "sense": sense}

	func _exec_stmt(n: Dictionary) -> Dictionary:
		var b: String = n.block_id
		var p: Dictionary = n.get("params", {})
		match b:
			"move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact":
				var count := 1
				if b.begins_with("move"):
					var s: Variant = p.get("steps", 1)
					count = int(values.pop_back()) if s is Dictionary else int(s)
					if count < 1 or count > 9:
						return _fault("value_out_of_range", n.node_id)
				var cmd := "move"
				var args := {}
				match b:
					"move_forward": args = {"direction": "forward"}
					"move_backward": args = {"direction": "backward"}
					"turn_left": cmd = "turn"; args = {"turn": "left"}
					"turn_right": cmd = "turn"; args = {"turn": "right"}
					_: cmd = b
				var u := {"t": T_UNITS, "n": n, "cmd": cmd, "args": args, "idx": 0, "count": count}
				tasks.push_back(u)
				return _emit_unit(u)
			"repeat_times":
				var c: Variant = p.get("count", 2)
				var total := int(values.pop_back()) if c is Dictionary else int(c)
				if total < 0 or total > 20:
					return _fault("value_out_of_range", n.node_id)
				tasks.push_back({"t": T_LOOP, "n": n, "kind": "times", "k": 0, "total": total, "ph": 1})
				return {}
			"repeat_until":
				tasks.push_back({"t": T_LOOP, "n": n, "kind": "until", "k": 0, "total": -1, "ph": 0})
				return {}
			"repeat_forever":
				forever_count += 1
				tasks.push_back({"t": T_LOOP, "n": n, "kind": "forever", "k": 0, "total": -1, "ph": 1})
				return {}
			"if", "if_else":
				if not _count_step(n.node_id): return {"kind": "faulted", "failure": failure, "node_id": fail_node}
				var cond: bool = values.pop_back()
				var branch := "none"
				if cond:
					branch = "then"
					tasks.push_back({"t": T_LIST, "nodes": n.get("then", []), "i": 0})
				elif b == "if_else":
					branch = "else"
					tasks.push_back({"t": T_LIST, "nodes": n.get("else", []), "i": 0})
				return {"kind": "advanced", "node_id": n.node_id, "branch": branch, "value": cond}
			"variable_set", "variable_change":
				if not _count_step(n.node_id): return {"kind": "faulted", "failure": failure, "node_id": fail_node}
				var val: int = values.pop_back()
				var nv := val if b == "variable_set" else int(vars[p.variable_id]) + val
				if nv < INT_MIN or nv > INT_MAX:
					return _fault("value_out_of_range", n.node_id)
				vars[p.variable_id] = nv
				return {"kind": "advanced", "node_id": n.node_id, "value": nv}
			"function_call":
				if not _count_step(n.node_id): return {"kind": "faulted", "failure": failure, "node_id": fail_node}
				if depth >= max_call_depth:
					return _fault("call_depth_limit", n.node_id)
				if not funcs.has(p.function_id):
					return _fault("internal_error", n.node_id)
				depth += 1
				max_depth_seen = maxi(max_depth_seen, depth)
				tasks.push_back({"t": T_CALL, "f": p.function_id})
				tasks.push_back({"t": T_LIST, "nodes": funcs[p.function_id].get("body", []), "i": 0})
				return {"kind": "advanced", "node_id": n.node_id, "call": p.function_id}
		return _fault("internal_error", n.node_id)

	func _loop_visit(t: Dictionary) -> Dictionary:
		var n: Dictionary = t.n
		if t.kind == "until" and t.ph == 0:
			t.ph = 1
			tasks.push_back({"t": T_EXPR, "n": n.condition, "ph": 0})
			return {}
		if not _count_step(n.node_id):
			return {"kind": "faulted", "failure": failure, "node_id": fail_node}
		t.k += 1
		var exit := false
		var cond_v: Variant = null
		match t.kind:
			"times":
				exit = t.k > t.total
			"until":
				cond_v = values.pop_back()
				exit = cond_v
				t.ph = 0
			"forever":
				exit = false
		if exit:
			tasks.pop_back()
			return {"kind": "advanced", "node_id": n.node_id, "loop": t.kind, "iteration": t.k, "exit": true}
		if cycle_detect and t.kind != "times":
			var key := _state_key()
			if seen.has(key):
				return _fault("endless_loop", n.node_id)
			seen[key] = true
		tasks.push_back({"t": T_LIST, "nodes": n.get("body", []), "i": 0})
		return {"kind": "advanced", "node_id": n.node_id, "loop": t.kind, "iteration": t.k,
				"total": t.total, "forever_head": t.kind == "forever"}

	func _emit_unit(u: Dictionary) -> Dictionary:
		if not _count_step(u.n.node_id):
			return {"kind": "faulted", "failure": failure, "node_id": fail_node}
		if commands >= max_commands:
			return _fault("command_limit", u.n.node_id)
		commands += 1
		u.idx += 1
		state = St.AWAITING
		last_unit_node = u.n.node_id
		return {"kind": "command", "node_id": u.n.node_id,
				"cmd": {"seq": commands, "command": u.cmd, "args": u.args, "unit_index": u.idx, "unit_count": u.count}}

	func resume(outcome: Dictionary) -> void:
		if state != St.AWAITING: return
		if outcome.status == "failed":
			state = St.FAULTED
			failure = outcome.code
			fail_node = last_unit_node
			return
		if outcome.status == "blocked" and not tasks.is_empty():
			var top: Dictionary = tasks.back()
			if top.t == T_UNITS and top.n.node_id == last_unit_node:
				tasks.pop_back()   # SIM rule: remaining units of a blocked block are skipped
		state = St.RUNNING

	func inside_forever() -> bool:
		for t in tasks:
			if t.t == T_LOOP and t.kind == "forever":
				return true
		return false

	func _state_key() -> String:
		var parts := PackedStringArray()
		for t in tasks:
			match t.t:
				T_LIST: parts.append("L%d" % t.i)
				T_STMT: parts.append("S%s" % t.n.node_id)
				T_LOOP: parts.append("O%s:%d" % [t.n.node_id, (t.total - t.k) if t.kind == "times" else 0])
				T_CALL: parts.append("C%s" % t.f)
				T_UNITS: parts.append("U%s:%d" % [t.n.node_id, t.idx])
				T_EXPR: parts.append("E%s" % t.n.node_id)
		parts.append(str(vars))
		parts.append(world.state_key())
		return ";".join(parts)

# ---------------------------------------------------------------- headless runner
var _seq := 0
func nid() -> String:
	_seq += 1
	return "n%d" % _seq

func N(block: String, params: Dictionary = {}, slots: Dictionary = {}) -> Dictionary:
	var n := {"node_id": nid(), "block_id": block, "params": params}
	n.merge(slots)
	return n

func prog(main: Array, functions: Array = [], variables: Array = []) -> Dictionary:
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": _seq + 1,
			"variables": variables, "functions": functions, "main": main}

func run(p: Dictionary, sim: Sim, opts: Dictionary = {}) -> Dictionary:
	var vm := VM.new()
	vm.max_steps = opts.get("max_steps", 10000)
	vm.max_commands = opts.get("max_commands", 300)
	vm.max_call_depth = opts.get("max_call_depth", 16)
	vm.cycle_detect = opts.get("cycle_detect", true)
	var on_goals_met: bool = opts.get("on_goals_met", false)
	vm.start(p, sim)
	var cmds := PackedStringArray()
	var warnings := 0
	while true:
		var r := vm.step()
		match r.kind:
			"command":
				var c: Dictionary = r.cmd
				cmds.append(c.command.to_upper() + ("_" + str(c.args.values()[0]).to_upper() if c.args.size() > 0 else ""))
				var out := sim.apply(c)
				if out.has("warning"): warnings += 1
				vm.resume(out)
				if out.status != "failed" and (on_goals_met or vm.inside_forever()) and sim.goals_met():
					return {"ended_by": "goals_met", "cmds": cmds, "vm": vm, "warnings": warnings}
			"advanced":
				if r.get("forever_head", false) and sim.goals_met():
					return {"ended_by": "goals_met", "cmds": cmds, "vm": vm, "warnings": warnings}
			"finished":
				return {"ended_by": "finished", "success": sim.goals_met(), "cmds": cmds, "vm": vm, "warnings": warnings}
			"faulted":
				return {"ended_by": "failed", "code": r.failure, "node_id": r.get("node_id", ""), "cmds": cmds, "vm": vm, "warnings": warnings}
			"waiting":
				return {"ended_by": "bug_waiting"}
	return {}

var passed := 0
var failed := 0
func check(name: String, cond: bool, info: Variant = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", info)

func flat(rows_len: int = 8) -> Sim:
	return Sim.new([".".repeat(rows_len), ".".repeat(rows_len - 1) + "G"], Vector2i(0, 0), "E")  # a stage always has >=1 goal

func _initialize() -> void:
	print("B1 VM prototype — Godot ", Engine.get_version_info().string)
	# T1 original spec example (§4.1-B): MOVE_FORWARD(2) TURN_RIGHT JUMP REPEAT(3){MOVE_FORWARD(1)}
	var sim1 := Sim.new(["........", "........", "........", "........", "........"], Vector2i(0, 0), "E")
	var p1 := prog([N("move_forward", {"steps": 2}), N("turn_right"), N("jump"),
		N("repeat_times", {"count": 3}, {"body": [N("move_forward", {"steps": 1})]})])
	var r1 := run(p1, sim1)
	check("T1 spec example command sequence", ",".join(r1.cmds) == "MOVE_FORWARD,MOVE_FORWARD,TURN_RIGHT,JUMP,MOVE_FORWARD,MOVE_FORWARD,MOVE_FORWARD", r1.cmds)
	check("T1 ended finished", r1.ended_by == "finished")
	print("     T1 steps=%d commands=%d" % [r1.vm.steps, r1.vm.commands])

	# T2 forever{turn_right} -> endless_loop early
	var p2 := prog([N("repeat_forever", {}, {"body": [N("turn_right")]})])
	var sim2 := Sim.new(["...G"], Vector2i(0, 0), "E")
	var r2 := run(p2, sim2)
	check("T2 forever turn -> endless_loop", r2.get("code", "") == "endless_loop", r2)
	print("     T2 commands before detection=%d steps=%d" % [r2.vm.commands, r2.vm.steps])
	var r2b := run(p2, Sim.new(["...G"], Vector2i(0, 0), "E"), {"cycle_detect": false})
	check("T2b same without detection -> command_limit", r2b.get("code", "") == "command_limit", r2b.get("code"))

	# T3 empty forever (validator would block; interpreter must still stop)
	var r3 := run(prog([N("repeat_forever", {}, {"body": []})]), flat())
	check("T3 empty forever -> endless_loop", r3.get("code", "") == "endless_loop", r3)
	var r3b := run(prog([N("repeat_forever", {}, {"body": []})]), flat(), {"cycle_detect": false})
	check("T3b empty forever w/o detection -> step_limit", r3b.get("code", "") == "step_limit", r3b.get("code"))

	# T4 wall-follow maze with repeat_until(sense_goal){ if sense_blocked {turn_right} else {move} }
	var maze := ["....#", "###.#", "G...#"]
	var p4 := prog([N("repeat_until", {}, {"condition": N("sense_goal"), "body": [
		N("if_else", {}, {"condition": N("sense_blocked"), "then": [N("turn_right")], "else": [N("move_forward", {"steps": 1})]})]})])
	var r4 := run(p4, Sim.new(maze, Vector2i(0, 0), "E"))
	check("T4 maze reaches goal", r4.ended_by == "finished" and r4.success, r4)
	print("     T4 commands=%d steps=%d steps/command=%.1f" % [r4.vm.commands, r4.vm.steps, float(r4.vm.steps) / r4.vm.commands])

	# T5 recursion: f1 { move; f1 } — unvalidated, must stop with call_depth_limit, no stack overflow
	_seq = 100
	var f1 := {"node_id": nid(), "block_id": "function_define", "params": {"function_id": "f1"},
		"body": [N("turn_right"), N("function_call", {"function_id": "f1"})]}
	var r5 := run(prog([N("function_call", {"function_id": "f1"})], [f1]), flat(), {"cycle_detect": false})
	check("T5 recursion -> call_depth_limit", r5.get("code", "") == "call_depth_limit", r5.get("code"))
	print("     T5 max depth reached=%d commands=%d" % [r5.vm.max_depth_seen, r5.vm.commands])

	# T6 deep nesting: 12 nested repeat_times(1) around one move -> 1 command, no recursion problem
	var inner: Dictionary = N("move_forward", {"steps": 1})
	for i in 12:
		inner = N("repeat_times", {"count": 1}, {"body": [inner]})
	var r6 := run(prog([inner]), flat())
	check("T6 12-deep nesting runs", r6.ended_by == "finished" and r6.cmds.size() == 1, r6)

	# T7 determinism x100 on T4
	var first := ""
	var same := true
	for i in 100:
		var s := Sim.new(maze, Vector2i(0, 0), "E")
		var r := run(p4, s)
		var sig := ",".join(s.log) + "#" + str(r.vm.steps)
		if i == 0: first = sig
		elif sig != first: same = false
	check("T7 100 runs identical event log", same)

	# T8 variables: v1 = 2*3 ; repeat v1 { move }
	_seq = 200
	var p8 := prog([
		N("variable_set", {"variable_id": "v1"}, {"value": N("op_multiply", {}, {"left": N("value_number", {"value": 2}), "right": N("value_number", {"value": 3})})}),
		N("repeat_times", {"count": N("value_variable", {"variable_id": "v1"})}, {"body": [N("move_forward", {"steps": 1})]})
	], [], [{"variable_id": "v1", "initial": 0}])
	var r8 := run(p8, flat(10))
	check("T8 v1=2*3 then repeat v1 -> 6 moves", r8.cmds.size() == 6 and r8.ended_by == "finished", r8)

	# T9 overflow guard: 99*99*2 > 9999
	var p9 := prog([N("variable_set", {"variable_id": "v1"}, {"value": N("op_multiply", {}, {"left": N("op_multiply", {}, {"left": N("value_number", {"value": 99}), "right": N("value_number", {"value": 99})}), "right": N("value_number", {"value": 2})})})], [], [{"variable_id": "v1", "initial": 0}])
	var r9 := run(p9, flat())
	check("T9 99*99*2 -> value_out_of_range", r9.get("code", "") == "value_out_of_range", r9)

	# T10 forever{move} with goal ahead -> goals_met (per-command check)
	var r10 := run(prog([N("repeat_forever", {}, {"body": [N("move_forward", {"steps": 1})]})]), Sim.new(["...G.."], Vector2i(0, 0), "E"))
	check("T10 forever move -> goals_met after 3 moves", r10.ended_by == "goals_met" and r10.cmds.size() == 3, r10)

	# T11 blocked unit skipping: move_forward(3) into wall at distance 1 -> 2 commands (1 ok, 1 blocked), 3rd skipped
	var r11 := run(prog([N("move_forward", {"steps": 3})]), Sim.new(["..#..."], Vector2i(0, 0), "E"))
	check("T11 blocked skips remaining units", r11.cmds.size() == 2 and r11.warnings == 1, r11)

	# T12 logic truth table via if_else (not / and / or)
	var tt_ok := true
	for op in ["logic_and", "logic_or"]:
		for a in [0, 1]:
			for b in [0, 1]:
				var ca := N("compare_equal", {}, {"left": N("value_number", {"value": a}), "right": N("value_number", {"value": 1})})
				var cb := N("compare_equal", {}, {"left": N("value_number", {"value": b}), "right": N("value_number", {"value": 1})})
				var pt := prog([N("if_else", {}, {"condition": N(op, {}, {"left": ca, "right": cb}), "then": [N("turn_right")], "else": [N("turn_left")]})])
				var rt := run(pt, flat())
				var want: bool = (a == 1 and b == 1) if op == "logic_and" else (a == 1 or b == 1)
				if (rt.cmds[0] == "TURN_RIGHT") != want: tt_ok = false
	for a in [0, 1]:
		var cn := N("compare_equal", {}, {"left": N("value_number", {"value": a}), "right": N("value_number", {"value": 1})})
		var pn := prog([N("if_else", {}, {"condition": N("logic_not", {}, {"operand": cn}), "then": [N("turn_right")], "else": [N("turn_left")]})])
		if (run(pn, flat()).cmds[0] == "TURN_RIGHT") != (a == 0): tt_ok = false
	check("T12 and/or/not truth table (10 cases)", tt_ok)

	# T13 jump heights: up +1 ok, +2 too_high
	var simj := Sim.new(["...."], Vector2i(0, 0), "E", [], ["0123"])
	var r13 := run(prog([N("jump"), N("jump"), N("move_forward", {"steps": 1})]), simj)
	check("T13 jump +1 twice ok, then move into +1 blocked", ",".join(simj.log) == "J(1, 0),J(2, 0),Bh", simj.log)

	# ------------------------------------------------ benchmarks
	print("BENCH")
	for det in [false, true]:
		var pb := prog([N("repeat_forever", {}, {"body": [N("variable_change", {"variable_id": "v1"}, {"value": N("value_number", {"value": 1})})]})], [], [{"variable_id": "v1", "initial": 0}])
		var t0 := Time.get_ticks_usec()
		var rb := run(pb, flat(), {"max_steps": 20000, "cycle_detect": det})
		var us := Time.get_ticks_usec() - t0
		print("     forever{change v by 1} detect=%s -> %s steps=%d time=%.2f ms  (%.2f us/step)" % [det, rb.get("code"), rb.vm.steps, us / 1000.0, float(us) / rb.vm.steps])
	var t1 := Time.get_ticks_usec()
	var total_steps := 0
	for i in 200:
		var rr := run(p4, Sim.new(maze, Vector2i(0, 0), "E"))
		total_steps += rr.vm.steps
	var us1 := Time.get_ticks_usec() - t1
	print("     maze program x200: total steps=%d time=%.2f ms (%.2f us/step incl. sim+detect)" % [total_steps, us1 / 1000.0, float(us1) / total_steps])
	# frame budget estimate: 200 steps per frame
	print("     => frame_step_budget=200 costs ~%.3f ms/frame on this machine (M4)" % (200.0 * float(us1) / total_steps / 1000.0))

	print("PROTO RESULT: %s passed=%d failed=%d" % ["PASS" if failed == 0 else "FAIL", passed, failed])
	quit(0 if failed == 0 else 1)
