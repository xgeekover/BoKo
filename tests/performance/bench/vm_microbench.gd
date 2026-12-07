extends SceneTree
## BENCH-07 `vm_microbench`(PERFORMANCE_PLAN §7.1 — §5.7 frame_step_budget 근거, U-CE-06). P3-G 단계 3 · **방법 v2(VM-P5 — Queen D-064, P3-K 단계 6b)**.
## CODING_ENGINE §5.12 시험 프로그램 묶음(미로·감지 최악·명령 없는 반복·12겹 중첩) + **최악 보드 forever**(forever{v1 += 1}을 BENCH-01 최악 견본
## 16×16·엔티티 128에서 — 무한 반복 열쇠 비용이 보드 크기를 따른다, P3-M 메모 §4)를 **제품 HeadlessRunner와 같은 조립**(InstantPresenter + VirtualClock +
## CommandDispatcher + ExecutionDebugger + 실제 ExecutionController·ProgramInterpreter·BoardSimulation, 한도 사본 frame_time_cap_ms = 0 — headless 경로, C6-4)으로
## 각 N회 돌려 `vm_us_per_step` = **tick 루프만의** 벽시계 µs ÷ VM 단계를 잰다(headless — CPU만이라 결과 유효). 조립·prepare·검증 비용은 따로
## `setup_usec_per_run`(v1은 전체 µs에서 빈 프로그램 조립 평균을 뺐다 — 짧은 실행(maze 57단계)은 조립 비용에 끌려 worst가 단계 비용이 아니었다).
## 측정 실행 = 각 1,000회(이 스크립트 단독 — 최악 보드는 `WORST_REPS_CAP`회), CI C6 안의 TEST_PLAN PB-T07 = 같은 묶음 각 100회(최악 보드 같은 상한) 기록 전용
## (Queen D-056 C-14 — tests/performance/test_vm_step_cost.gd가 이 파일의 정적 함수를 부른다). 결과 `method = "tick_loop"`·`schema_version` 2 —
## v1 기록과 값을 비교하지 않는다(PB-T07 이력은 방법이 바뀌면 새로 시작).
## 단독 실행(외부 시간 제한 — PERFORMANCE_PLAN BENCH-07 60 s · 180 s):
##   tools/ci/to 180 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_microbench.gd -- --reps=1000 [--out=res://build/perf/]
## 출력: <out>/vm_microbench_<rep 수>.json(boko.vm_microbench v1) + 끝 줄 `BOKO_BENCH RESULT: COMPLETED bench=BENCH-07 reps=… worst_us_per_step=…`.
## 저사양 조정식(§5.7): frame_step_budget_low = clamp(floor(2000 / 최악 vm_us_per_step), 50, 200) — 결과 파일에 함께 적는다(판정 아님).

const FORMAT: String = "boko.vm_microbench"
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const MECHANICS_PATH: String = "res://core/data/mechanics/mechanics.json"
const DEFAULT_OUT: String = "res://build/perf/"
const DEFAULT_REPS: int = 1000
const METHOD: String = "tick_loop"
const WORST_STAGE: String = "res://tests/performance/fixtures/modules/perf_worst/stages/s01.json"
const WORST_REPS_CAP: int = 10                # 최악 보드 forever 한 실행 = 10,000단계(단계 한도) × 약 20 µs — 반복 수 상한(결과 runs 칸)
const PALETTE: Array[String] = ["move_forward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times", "repeat_until",
		"repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal", "logic_not", "logic_and", "logic_or",
		"variable_set", "variable_change", "value_variable", "value_number"]


func _initialize() -> void:
	var reps: int = DEFAULT_REPS
	var out_dir: String = DEFAULT_OUT
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--reps="):
			reps = maxi(1, a.substr(7).to_int())
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
	var result: Dictionary = measure(reps)
	var path: String = write_result(result, out_dir)
	print("BOKO_BENCH RESULT: COMPLETED bench=BENCH-07 reps=%d worst_us_per_step=%.3f budget_low=%d file=%s" % [reps,
			float(result["worst_us_per_step"]), int(result["frame_step_budget_low"]), path.get_file()])
	quit(0)


## 묶음 5개: {id, board, start, facing, goals, program(boko.program)} 또는 {id, stage_json, reps_cap, program} — 보드는 tests/support BoardFixtures
## 표기와 같은 꼴을 직접 적는다(벤치는 대역을 쓰지 않는다)
static func bundle() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	# ① 미로(시제품 T4 — 벽 따라가기: repeat_until + if_else + 감지 2종, 명령·시뮬레이션 포함)
	out.append({"id": "maze", "board": {"size": [6, 6], "tiles": ["......", ".####.", ".#..#.", ".#.##.", ".#....", ".####G"]},
			"start": [0, 0], "facing": "E", "goals": [{"type": "reach"}],
			"program": _program([_until(_n("sense_goal"), [_if_else(_n("sense_blocked"), [_n("turn_right")],
				[_n("move_forward", {"steps": 1})])])])})
	# ② 감지 최악(명령 없이 감지 3종 + 논리 식 — 반복마다 식 노드 6개, 20 × 10회. repeat_times.count 상한 20 — blocks.json)
	out.append({"id": "sense_worst", "board": {"size": [3, 1], "tiles": ["..G"]}, "start": [0, 0], "facing": "E",
			"goals": [{"type": "reach"}],
			"program": _program([_repeat(20, [_repeat(10, [_if(_and(_not(_n("sense_blocked")), _or(_n("sense_item"),
				_n("sense_goal"))), [_set_var("v1", 1)])])])], [{"variable_id": "v1", "initial": 0}])})
	# ③ 명령 없는 반복(변수만 바뀜 — 무한 반복 열쇠가 매번 다름), 20 × 20 × 2회(C6 안 PB-T07 시간을 줄이려고 — 단계 수가 아니라 단계당 비용을 잰다)
	out.append({"id": "no_command_loop", "board": {"size": [2, 1], "tiles": [".."]}, "start": [0, 0], "facing": "E", "goals": [],
			"program": _program([_repeat(20, [_repeat(20, [_repeat(2, [_change_var("v1", 1)])])])],
				[{"variable_id": "v1", "initial": 0}])})
	# ④ 12겹 중첩(시제품 T6 — repeat_times(1) 11겹 + 안쪽 wait = 슬롯 깊이 12, 상한 MAX_DEPTH 12)
	var inner: Array = [_n("wait")]
	for i: int in range(11):
		inner = [_repeat(1, inner)]
	out.append({"id": "nested_12", "board": {"size": [2, 1], "tiles": [".."]}, "start": [0, 0], "facing": "E", "goals": [],
			"program": _program(inner)})
	# ⑤ (v2 — VM-P5) 최악 보드 forever: 명령 없는 끝나지 않는 반복(변수만 바뀜 — 열쇠가 매번 다름) → 단계 한도까지. 반복 머리마다 무한 반복 열쇠
	#    (보드 몫 = BoardSimulation.state_key — C6-5 세대 캐시가 없으면 보드 전체 정규 직렬화 1.5 ms)를 잰다 — M1(P3-M 109.6 ms/프레임)의 자리
	out.append({"id": "forever_worst_board", "stage_json": WORST_STAGE, "reps_cap": WORST_REPS_CAP,
			"program": _program([{"block_id": "repeat_forever", "body": [_change_var("v1", 1)]}], [{"variable_id": "v1", "initial": 0}])})
	return out


## 묶음을 각 reps회(최악 보드는 reps_cap까지) → {format, schema_version 2, method "tick_loop", reps, programs: {id: {runs, steps_total, usec_total,
## ticks_total, setup_usec_per_run, vm_us_per_step, vm_us_per_step_raw, ended_by, frame_time_cap_ms}}, worst_us_per_step, frame_step_budget_low, device}.
## vm_us_per_step = tick 루프 µs ÷ 단계(조립·prepare 제외) · raw = 조립 포함 ÷ 단계 · frame_time_cap_ms = 실제로 쓴 한도(headless 경로 0)
static func measure(reps: int) -> Dictionary:
	var blocks: BlockRegistry = _blocks()
	var mechanics: MechanicRegistry = _mechanics()
	var programs: Dictionary = {}
	var worst: float = 0.0
	for b: Dictionary in bundle():
		var stage: StageDefinition = _stage(b)
		var pm: ProgramModel = ProgramModel.from_dict(b["program"]).value
		var n: int = mini(reps, int(b.get("reps_cap", reps)))
		var steps: int = 0
		var usec: int = 0
		var setup_usec: int = 0
		var ticks: int = 0
		var ended: String = ""
		var cap_used: float = -1.0
		for i: int in range(n):
			var r: Dictionary = tick_loop_run(blocks, mechanics, stage, pm, ExecutionLimits.core_defaults())
			usec += int(r["usec"])
			setup_usec += int(r["setup_usec"])
			steps += int(r["steps"])
			ticks += int(r["ticks"])
			ended = String(r["ended"])
			cap_used = float(r["frame_time_cap_ms"])
		var per: float = float(usec) / float(maxi(steps, 1))
		var raw: float = float(usec + setup_usec) / float(maxi(steps, 1))
		worst = maxf(worst, per)
		programs[b["id"]] = {"runs": n, "steps_total": steps, "usec_total": usec, "ticks_total": ticks,
				"setup_usec_per_run": float(setup_usec) / float(maxi(n, 1)), "vm_us_per_step": per, "vm_us_per_step_raw": raw,
				"ended_by": ended, "frame_time_cap_ms": cap_used}
	return {"format": FORMAT, "schema_version": 2, "method": METHOD, "bench": "BENCH-07", "reps": reps, "programs": programs,
			"worst_us_per_step": worst, "frame_step_budget_low": clampi(floori(2000.0 / maxf(worst, 0.001)), 50, 200),
			"device": device_info(), "unix": int(Time.get_unix_time_from_system())}


## 한 실행(v2 — VM-P5): HeadlessRunner.run 본문과 같은 조립·순서(한도 사본에 frame_time_cap_ms = 0 — C6-4 headless 경로) → prepare → run →
## [clock.advance(FRAME_ADVANCE_MS) → tick] 루프. 루프만 잰다(usec), 조립·prepare는 setup_usec. vm_profile.gd L2도 이 함수를 쓴다(같은 값)
static func tick_loop_run(blocks: BlockRegistry, mechanics: MechanicRegistry, stage: StageDefinition, pm: ProgramModel,
		lim: ExecutionLimits) -> Dictionary:
	var s0: int = Time.get_ticks_usec()
	var run_lim: ExecutionLimits = ExecutionLimits.merge(lim, {}).value
	run_lim.frame_time_cap_ms = 0.0
	var world: BoardSimulation = BoardSimulation.from_stage(stage, mechanics).value
	var clock := VirtualClock.new()
	var presenter := InstantPresenter.new(clock)
	var dispatcher := CommandDispatcher.new(presenter)
	var debugger := ExecutionDebugger.new()
	var ctrl := ExecutionController.new(blocks, dispatcher, debugger, clock)
	var palette: PaletteSpec = PaletteSpec.from_dict(stage.palette).value
	var options := RunOptions.new()
	var ev: Variant = stage.goals.get("evaluate", null)
	if typeof(ev) == TYPE_STRING and not (ev as String).is_empty():
		options.goal_evaluate = StringName(ev)
	ctrl.prepare(pm.duplicate_deep(), world, run_lim, palette, options)
	ctrl.run()
	var t0: int = Time.get_ticks_usec()
	var loops: int = 0
	while not HeadlessRunner._is_end(ctrl.get_state()) and loops < HeadlessRunner.LOOP_GUARD:
		loops += 1
		clock.advance(HeadlessRunner.FRAME_ADVANCE_MS)
		ctrl.tick(HeadlessRunner.TICK_DELTA)
	var t1: int = Time.get_ticks_usec()
	var rep: RunReport = ctrl.get_last_report()
	var steps: int = rep.steps_executed if rep != null else 0
	var ended: String = "" if rep == null else "%s:%s%s" % [rep.ended_by, rep.failure.code if rep.failure != null else "",
			(":" + rep.failure.details) if rep.failure != null and not rep.failure.details.is_empty() else ""]
	return {"usec": t1 - t0, "setup_usec": t0 - s0, "steps": steps, "ticks": loops, "ended": ended,
			"frame_time_cap_ms": run_lim.frame_time_cap_ms}


## 같은 기기 비교 열쇠(PB-T07 "같은 기기의 직전 값") — 개인정보 없음(OS 이름·CPU 모델)
static func device_info() -> Dictionary:
	return {"os": OS.get_name(), "cpu": OS.get_processor_name(), "cores": OS.get_processor_count()}


static func write_result(result: Dictionary, out_dir: String) -> String:
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path: String = out_dir.path_join("vm_microbench_%d.json" % int(result["reps"]))
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(result, "  ", true))
		f.close()
	return path


# ------------------------------------------------------------------------------------------------ 조립
static func _blocks() -> BlockRegistry:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	reg.register_catalog(JSON.parse_string(FileAccess.get_file_as_string(BLOCKS_PATH)))
	reg.freeze()
	return reg


static func _mechanics() -> MechanicRegistry:
	var reg := MechanicRegistry.new()
	reg.register_catalog(JSON.parse_string(FileAccess.get_file_as_string(MECHANICS_PATH)))
	reg.freeze()
	return reg


static func _stage(b: Dictionary) -> StageDefinition:
	if b.has("stage_json"):
		return StageDefinition.from_dict(JSON.parse_string(FileAccess.get_file_as_string(String(b["stage_json"])))).value
	var d: Dictionary = {"format": "boko.stage", "schema_version": 1, "stage_id": "bench.%s" % b["id"], "kind": "normal",
			"title_key": "bench.stage.title", "briefing_key": "bench.stage.briefing", "learning": {"objectives": ["bench.obj"]},
			"board": b["board"], "entities": [],
			"actor": {"start": {"cell": b["start"], "facing": b["facing"]}, "inventory": {}, "resources": {}},
			"goals": {"mode": "all", "evaluate": "on_program_end", "list": b["goals"]},
			"palette": {"blocks": PALETTE.duplicate(), "max_variables": 2}, "par": {"blocks": 1}, "hints": [], "reference_solutions": []}
	return StageDefinition.from_dict(d).value


static var _seq: int = 0


static func _program(main: Array, variables: Array = []) -> Dictionary:
	_seq = 0
	for n: Variant in main:
		_ids(n)
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": _seq + 1, "variables": variables, "functions": [],
			"main": main}


static func _ids(n: Variant) -> void:
	if typeof(n) != TYPE_DICTIONARY:
		return
	var d: Dictionary = n
	_seq += 1
	d["node_id"] = "n%d" % _seq
	for k: String in ["condition", "value", "left", "right", "operand"]:
		if d.has(k):
			_ids(d[k])
	for k2: String in ["body", "then", "else"]:
		if d.has(k2):
			for c: Variant in (d[k2] as Array):
				_ids(c)


static func _n(block_id: String, params: Dictionary = {}) -> Dictionary:
	var d: Dictionary = {"block_id": block_id}
	if not params.is_empty():
		d["params"] = params
	return d


static func _until(cond: Dictionary, body: Array) -> Dictionary:
	return {"block_id": "repeat_until", "condition": cond, "body": body}


static func _repeat(count: int, body: Array) -> Dictionary:
	return {"block_id": "repeat_times", "params": {"count": count}, "body": body}


static func _if(cond: Dictionary, then: Array) -> Dictionary:
	return {"block_id": "if", "condition": cond, "then": then}


static func _if_else(cond: Dictionary, then: Array, else_: Array) -> Dictionary:
	return {"block_id": "if_else", "condition": cond, "then": then, "else": else_}


static func _not(x: Dictionary) -> Dictionary:
	return {"block_id": "logic_not", "operand": x}


static func _and(l: Dictionary, r: Dictionary) -> Dictionary:
	return {"block_id": "logic_and", "left": l, "right": r}


static func _or(l: Dictionary, r: Dictionary) -> Dictionary:
	return {"block_id": "logic_or", "left": l, "right": r}


static func _set_var(vid: String, v: int) -> Dictionary:
	return {"block_id": "variable_set", "params": {"variable_id": vid}, "value": {"block_id": "value_number", "params": {"value": v}}}


static func _change_var(vid: String, v: int) -> Dictionary:
	return {"block_id": "variable_change", "params": {"variable_id": vid}, "value": {"block_id": "value_number", "params": {"value": v}}}
