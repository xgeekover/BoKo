extends SceneTree
## [측정 도구 — P3-M Q-G2, 판정 아님] VM 단계 비용 분해(프로파일). BENCH-07(vm_microbench.gd)이 잰 `vm_us_per_step`(제품 HeadlessRunner 전체 경로)이
## Phase 0 시제품(CODING_ENGINE §5.12 — 3.1~6.1 µs)보다 3~4배 큰 이유를 **층을 하나씩 더해** 가른다(같은 프로그램·같은 단계 수):
##   L0 vm   = ProgramInterpreter.step() + 명령은 BoardSimulation.apply_command → resume (컨트롤러·디버거 없음 — 시제품과 같은 층)
##   L1 +dbg = L0 + ExecutionDebugger.on_step / on_outcome(실행 기록·블록별 횟수·조건 설명)
##   L1s     = L1 + step_info_changed 구독자 1개(옛 화면 — CR-H3: 디버거가 단계마다 StepInfo를 만든다)
##   L2 full = 제품 HeadlessRunner.run과 같은 조립(ExecutionController + CommandDispatcher + InstantPresenter + VirtualClock + 디버거) —
##             조립 비용을 빼고 tick 루프만 잰다(HeadlessRunner.run 본문을 그대로 옮김 — 제품 코드를 바꾸지 않고 루프만 재려고).
##             한도는 HeadlessRunner처럼 사본에 `frame_time_cap_ms = 0`(C6-4 — headless 경로는 상한 끔, P3-K 6b)
## 그리고 단계 안에서 자주 부르는 연산의 단가(마이크로 — N회 평균)와, 긴 실행에서 실행 기록(TRACE_MAX 2000)이 찬 뒤의 단계 비용(500단계 묶음별).
## 이 파일은 측정 도구다 — 제품 코드를 부르기만 하고 바꾸지 않는다. 결과는 판정에 쓰지 않는다(고침 제안의 근거).
## 실행(외부 시간 제한):
##   tools/ci/to 900 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_profile.gd -- --reps=200 [--out=res://build/perf/]
## 출력: <out>/vm_profile_<reps>.json(boko.vm_profile v1) + 표준 출력 표 + 끝 줄 `BOKO_BENCH RESULT: COMPLETED bench=VM-PROFILE …`

const MB := preload("res://tests/performance/bench/vm_microbench.gd")
const FORMAT: String = "boko.vm_profile"
const DEFAULT_OUT: String = "res://build/perf/"
const WORST_STAGE: String = "res://tests/performance/fixtures/modules/perf_worst/stages/s01.json"
const MICRO_N: int = 20000
const CHUNK: int = 500
const WORST_REPS_CAP: int = 3


class StepInfoSink:
	extends RefCounted
	var count: int = 0

	func on_info(_info: StepInfo) -> void:
		count += 1


class Emitter:
	extends RefCounted
	signal changed(v: int)


func _initialize() -> void:
	var reps: int = 200
	var out_dir: String = DEFAULT_OUT
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--reps="):
			reps = maxi(1, a.substr(7).to_int())
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
	var blocks: BlockRegistry = MB._blocks()
	var mechanics: MechanicRegistry = MB._mechanics()
	var progs: Array[Dictionary] = MB.bundle()
	progs.append(_forever_change())
	if FileAccess.file_exists(WORST_STAGE):
		# 같은 forever{v1 += 1}을 BENCH-01 최악 보드(16×16 · 엔티티 128)에서 — 반복 머리의 무한 반복 열쇠(보드 스냅숏)·목표 확인 비용이 보드 크기를 따른다
		var worst: Dictionary = _forever_change()
		worst["id"] = "forever_change_worst_board"
		worst["stage_json"] = WORST_STAGE
		worst["reps_cap"] = WORST_REPS_CAP                       # 한 실행 약 5 s(10000단계 × 약 0.5 ms) — 반복을 줄인다(결과 runs 칸)
		progs.append(worst)
	var layers: Dictionary = {}
	for b: Dictionary in progs:
		var stage: StageDefinition = MB._stage(b)
		if b.has("stage_json"):
			stage = StageDefinition.from_dict(JSON.parse_string(FileAccess.get_file_as_string(String(b["stage_json"])))).value
		var pm: ProgramModel = ProgramModel.from_dict(b["program"]).value
		var lim: ExecutionLimits = ExecutionLimits.core_defaults()
		var n: int = mini(reps, int(b.get("reps_cap", reps)))
		var row: Dictionary = {}
		row["L0_vm"] = _layer(blocks, mechanics, stage, pm, lim, n, 0)
		row["L1_dbg"] = _layer(blocks, mechanics, stage, pm, lim, n, 1)
		row["L1s_dbg_subscribed"] = _layer(blocks, mechanics, stage, pm, lim, n, 2)
		row["L2_full"] = _full(blocks, mechanics, stage, pm, lim, n)
		layers[b["id"]] = row
	var chunks: Dictionary = _chunks(blocks, mechanics, _forever_change())
	var micro: Dictionary = _micro(blocks, mechanics)
	var result: Dictionary = {"format": FORMAT, "schema_version": 1, "reps": reps, "layers": layers, "chunks_forever_change": chunks,
			"micro_us": micro, "device": MB.device_info(), "unix": int(Time.get_unix_time_from_system())}
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path: String = out_dir.path_join("vm_profile_%d.json" % reps)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(result, "  ", true))
		f.close()
	_print_table(result)
	print("BOKO_BENCH RESULT: COMPLETED bench=VM-PROFILE reps=%d file=%s" % [reps, path.get_file()])
	quit(0)


## 시제품 벤치와 같은 프로그램(CODING_ENGINE §5.12 "forever{change v by 1}") — 변수가 늘어 무한 반복 열쇠가 매번 다름 → 단계 한도(10000)까지
static func _forever_change() -> Dictionary:
	return {"id": "forever_change", "board": {"size": [2, 1], "tiles": [".."]}, "start": [0, 0], "facing": "E", "goals": [],
			"program": MB._program([{"block_id": "repeat_forever", "body": [MB._change_var("v1", 1)]}],
				[{"variable_id": "v1", "initial": 0}])}


## L0·L1·L1s — 조립은 재지 않고 step 루프만. mode 0 = vm, 1 = + 디버거, 2 = + 디버거 + step_info 구독자
func _layer(blocks: BlockRegistry, mechanics: MechanicRegistry, stage: StageDefinition, pm: ProgramModel, lim: ExecutionLimits,
		reps: int, mode: int) -> Dictionary:
	var usec: int = 0
	var steps: int = 0
	var vm_us: int = 0
	var dbg_us: int = 0
	var apply_us: int = 0
	var ended: String = ""
	for i: int in range(reps):
		var world: BoardSimulation = BoardSimulation.from_stage(stage, mechanics).value
		var vm := ProgramInterpreter.new(blocks)
		var prog: ProgramModel = pm.duplicate_deep()
		vm.start(prog, world, lim)
		var dbg: ExecutionDebugger = null
		var sink := StepInfoSink.new()
		if mode >= 1:
			dbg = ExecutionDebugger.new()
			dbg.begin_run(1, prog, blocks)
			dbg.bind_world(world)
			if mode == 2:
				dbg.step_info_changed.connect(sink.on_info)
		var t0: int = Time.get_ticks_usec()
		var guard: int = 0
		while guard < 100000:
			guard += 1
			var a: int = Time.get_ticks_usec()
			var r: StepResult = vm.step()
			var b: int = Time.get_ticks_usec()
			vm_us += b - a
			if dbg != null:
				dbg.on_step(r, vm)
				dbg_us += Time.get_ticks_usec() - b
			if r.kind == &"command":
				var c: int = Time.get_ticks_usec()
				var oc: CommandOutcome = world.apply_command(r.command)
				if dbg != null:
					dbg.on_outcome(r.command, oc, world)
				apply_us += Time.get_ticks_usec() - c
				vm.resume(oc)
			elif r.kind == &"finished" or r.kind == &"faulted":
				ended = "%s:%s" % [r.kind, r.failure.code if r.failure != null else ""]
				break
		usec += Time.get_ticks_usec() - t0
		steps += vm.get_steps_executed()
	var s: float = float(maxi(steps, 1))
	return {"runs": reps, "steps_total": steps, "us_per_step": float(usec) / s, "vm_step_us_per_step": float(vm_us) / s,
			"debugger_us_per_step": float(dbg_us) / s, "apply_command_us_per_step": float(apply_us) / s, "ended": ended}


## L2 — HeadlessRunner.run 본문(조립 → prepare → run → [clock.advance(100) → tick]까지)과 같은 조립, tick 루프만 잰다
func _full(blocks: BlockRegistry, mechanics: MechanicRegistry, stage: StageDefinition, pm: ProgramModel, lim: ExecutionLimits,
		reps: int) -> Dictionary:
	var usec: int = 0
	var steps: int = 0
	var ticks: int = 0
	var ended: String = ""
	# HeadlessRunner.run과 같게 한도 사본의 tick 시간 상한을 끈다(C6-4 — VirtualClock 경로는 0, P3-I 메모 N-I-07·변경 요청 ④).
	# 끄지 않으면 명령이 있는 프로그램은 VirtualClock이 tick 안에서 흘러 명령마다 tick이 끊긴다(루프 수·tick 고정 비용이 늘어 L2 값이 제품 headless와 달라짐).
	var run_lim: ExecutionLimits = ExecutionLimits.merge(lim, {}).value
	run_lim.frame_time_cap_ms = 0.0
	for i: int in range(reps):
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
		usec += Time.get_ticks_usec() - t0
		ticks += loops
		var rep: RunReport = ctrl.get_last_report()
		steps += rep.steps_executed
		ended = "%s:%s" % [rep.ended_by, rep.failure.code if rep.failure != null else ""]
	return {"runs": reps, "steps_total": steps, "ticks_total": ticks, "us_per_step": float(usec) / float(maxi(steps, 1)), "ended": ended}


## 긴 실행(forever_change — 10000단계) 500단계 묶음별 µs/단계: L0 vs L1(실행 기록 2000개가 찬 뒤 앞에서 버리기 — Array.pop_front)
func _chunks(blocks: BlockRegistry, mechanics: MechanicRegistry, b: Dictionary) -> Dictionary:
	var stage: StageDefinition = MB._stage(b)
	var pm: ProgramModel = ProgramModel.from_dict(b["program"]).value
	var out: Dictionary = {}
	for mode: int in [0, 1]:
		var acc: Array = []
		for rep: int in range(5):
			var world: BoardSimulation = BoardSimulation.from_stage(stage, mechanics).value
			var vm := ProgramInterpreter.new(blocks)
			var prog: ProgramModel = pm.duplicate_deep()
			vm.start(prog, world, ExecutionLimits.core_defaults())
			var dbg: ExecutionDebugger = null
			if mode == 1:
				dbg = ExecutionDebugger.new()
				dbg.begin_run(1, prog, blocks)
				dbg.bind_world(world)
			var t0: int = Time.get_ticks_usec()
			var last_steps: int = 0
			var idx: int = 0
			while true:
				var r: StepResult = vm.step()
				if dbg != null:
					dbg.on_step(r, vm)
				if r.kind == &"finished" or r.kind == &"faulted":
					break
				var s: int = vm.get_steps_executed()
				if s - last_steps >= CHUNK:
					var now: int = Time.get_ticks_usec()
					if acc.size() <= idx:
						acc.append(0.0)
					acc[idx] = float(acc[idx]) + float(now - t0) / float(s - last_steps)
					idx += 1
					t0 = now
					last_steps = s
		var avg: Array = []
		for v: Variant in acc:
			avg.append(snappedf(float(v) / 5.0, 0.01))
		out["L0_vm" if mode == 0 else "L1_dbg"] = avg
	return out


## 단계 안 연산 단가(µs, MICRO_N회 평균) — 미로를 50단계 돌린 상태에서
func _micro(blocks: BlockRegistry, mechanics: MechanicRegistry) -> Dictionary:
	var b: Dictionary = MB.bundle()[0]
	var stage: StageDefinition = MB._stage(b)
	var pm: ProgramModel = ProgramModel.from_dict(b["program"]).value
	var world: BoardSimulation = BoardSimulation.from_stage(stage, mechanics).value
	var vm := ProgramInterpreter.new(blocks)
	vm.start(pm, world, ExecutionLimits.core_defaults())
	var dbg := ExecutionDebugger.new()
	dbg.begin_run(1, pm, blocks)
	dbg.bind_world(world)
	for i: int in range(50):
		var r: StepResult = vm.step()
		dbg.on_step(r, vm)
		if r.kind == &"command":
			vm.resume(world.apply_command(r.command))
	var out: Dictionary = {}
	out["empty_loop"] = _time(func() -> void: pass)
	out["Time.get_ticks_usec (L0·L1 안쪽 계측 3번/단계)"] = _time(func() -> void: Time.get_ticks_usec())
	out["StepResult.new"] = _time(func() -> void: StepResult.new())
	out["TraceEntry.new"] = _time(func() -> void: TraceEntry.new())
	out["vm.get_call_stack"] = _time(func() -> void: vm.get_call_stack())
	out["vm.get_variables(dup)"] = _time(func() -> void: vm.get_variables())
	out["vm.get_innermost_loop_id"] = _time(func() -> void: vm.get_innermost_loop_id())
	out["vm._state_key (maze 6x6, 0 entities)"] = _time(func() -> void: vm._state_key())
	out["world.state_key (maze 6x6)"] = _time(func() -> void: world.state_key())
	out["world.snapshot (maze 6x6)"] = _time(func() -> void: world.snapshot())
	out["world.sense(blocked)"] = _time(func() -> void: world.sense(&"blocked"))
	out["world.evaluate_goals"] = _time(func() -> void: world.evaluate_goals())
	out["dbg.get_step_info (maze)"] = _time(func() -> void: dbg.get_step_info())
	out["program.find_node"] = _time(func() -> void: pm.find_node("n3"))
	out["registry.get_block"] = _time(func() -> void: blocks.get_block(&"if_else"))
	var def: BlockDefinition = blocks.get_block(&"if_else")
	out["MsgCodec.get_str(execution, kind)"] = _time(func() -> void: MsgCodec.get_str(def.execution, "kind"))
	var em := Emitter.new()
	out["signal emit (0 connections)"] = _time(func() -> void: em.changed.emit(1))
	var full: Array[TraceEntry] = []
	for i: int in range(RunReport.TRACE_MAX):
		full.append(TraceEntry.new())
	var te := TraceEntry.new()
	out["trace append+pop_front (2000 full)"] = _time(func() -> void:
		full.append(te)
		full.pop_front())
	var small: Array[TraceEntry] = []
	out["trace append (not full) + pop_back"] = _time(func() -> void:
		small.append(te)
		small.pop_back())
	# 최악 보드(BENCH-01 견본 — 16×16, 엔티티 128): 무한 반복 열쇠·스냅숏·목표 확인 단가
	if FileAccess.file_exists(WORST_STAGE):
		var sd: StageDefinition = StageDefinition.from_dict(JSON.parse_string(FileAccess.get_file_as_string(WORST_STAGE))).value
		var ww: BoardSimulation = BoardSimulation.from_stage(sd, mechanics).value
		out["world.state_key (worst 16x16, 128 entities)"] = _time(func() -> void: ww.state_key(), 2000)
		out["world.snapshot (worst)"] = _time(func() -> void: ww.snapshot(), 2000)
		out["world.evaluate_goals (worst)"] = _time(func() -> void: ww.evaluate_goals(), 2000)
		out["world.sense(blocked) (worst)"] = _time(func() -> void: ww.sense(&"blocked"), 2000)
	return out


static func _time(fn: Callable, n: int = MICRO_N) -> float:
	var t0: int = Time.get_ticks_usec()
	for i: int in range(n):
		fn.call()
	return snappedf(float(Time.get_ticks_usec() - t0) / float(n), 0.001)


static func _print_table(r: Dictionary) -> void:
	print("VM_PROFILE reps=%d (µs/step — 단계 수는 층마다 같아야 한다)" % int(r["reps"]))
	print("program | L0 vm (step / apply) | L1 +dbg (on_step) | L1s +step_info sub | L2 full | steps/run | ended")
	for id: Variant in (r["layers"] as Dictionary).keys():
		var row: Dictionary = r["layers"][id]
		var l0: Dictionary = row["L0_vm"]
		var l1: Dictionary = row["L1_dbg"]
		var l1s: Dictionary = row["L1s_dbg_subscribed"]
		var l2: Dictionary = row["L2_full"]
		print("%s | %.2f (%.2f / %.2f) | %.2f (%.2f) | %.2f | %.2f | %d | %s / %s" % [id, l0["us_per_step"], l0["vm_step_us_per_step"],
				l0["apply_command_us_per_step"], l1["us_per_step"], l1["debugger_us_per_step"], l1s["us_per_step"], l2["us_per_step"],
				int(l0["steps_total"]) / int(l0["runs"]), l0["ended"], l2["ended"]])
	print("chunks forever_change (500 steps each) L0: %s" % str(r["chunks_forever_change"]["L0_vm"]))
	print("chunks forever_change (500 steps each) L1: %s" % str(r["chunks_forever_change"]["L1_dbg"]))
	for k: Variant in (r["micro_us"] as Dictionary).keys():
		print("micro %s = %.3f µs" % [k, float(r["micro_us"][k])])
