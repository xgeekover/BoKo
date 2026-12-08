class_name StageSolutionChecker
extends RefCounted
## 스테이지 풀이 가능성(MODULE_SYSTEM §3.7 — FULL 전용 F3, D-021). 규칙을 다시 구현하지 않고 게임과 같은 코드를 부른다:
## ExecutionLimits.merge → ProgramValidator → runner(제품 HeadlessRunner — 테스트는 상속한 대역, MT-119) → StageEvaluator·StarRater →
## expect 대조 → 같은 해답 2회(결정성). 시그니처 = MODULE_SYSTEM §3.7 정본(runner = 생성자 — Queen D-075 CR-S2). 구현 P4-M.
##
## 결정성(§3.7 ⑥ "SimulationEvent.to_dict() 열이 같은가"): 제품 HeadlessRunner는 이벤트를 밖으로 내지 않는다(표현기로만 감).
## 그래서 실행마다 _EventTapRunner(HeadlessRunner 상속 — 제품 run() 루프 그대로)가 **받은 runner의 _make_world(stage)**(HeadlessRunner의
## 문서화된 상속 지점 — 대역도 여기만 덮어쓴다)로 월드를 만들고, 그 월드를 감싸 명령 결과의 이벤트를 받아 적는다. 비교 = 이벤트 열 +
## RunReport.to_dict()(실제 시간 duration_ms 제외). 월드·판정·한도는 받은 runner의 것 그대로다(메모 N-M02).
## 실행할 수 없을 때(HeadlessRunner가 failure = internal_error + details 이유를 줌 — CODING_ENGINE §6.12)는 그대로 대조에 넣는다.
## 그 밖의 internal_error(VM 불변식 위반)는 STAGE_SOLUTION_FAULTED(Core 버그 신호).

## HeadlessRunner가 "실행할 수 없음"에 붙이는 details 접두(CODING_ENGINE §6.12 — 그 밖의 internal_error = 엔진 결함)
const NOT_RUNNABLE_PREFIXES: Array[String] = ["program_missing", "world_unavailable", "program_invalid", "not_started"]

var _blocks: BlockRegistry = null
var _mechanics: MechanicRegistry = null
var _core_limits: ExecutionLimits = null
var _runner: HeadlessRunner = null


func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, core_limits: ExecutionLimits, runner: HeadlessRunner) -> void:
	_blocks = blocks
	_mechanics = mechanics
	_core_limits = core_limits
	_runner = runner


## 스테이지 하나의 모든 기준 해답을 실행·대조한다. 반환: ModuleIssue 목록(STAGE_PROGRAM_INVALID · STAGE_SOLUTION_* · STAGE_PAR_*).
## file = stages/<local_id>.json, json_path = $.reference_solutions[i](스테이지 단위 판정은 $.par). 한도 병합이 실패하면(G7이 이미
## STAGE_LIMITS_INVALID로 보고) 실행하지 않고 빈 목록.
func check(stage: StageDefinition) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	if stage == null:
		return out
	var file: String = ModuleManifest.stage_file_of(stage.stage_id)
	var mr: Result = ExecutionLimits.merge(_core_limits if _core_limits != null else ExecutionLimits.core_defaults(),
			stage.execution_limits)
	if not mr.ok:
		return out
	var limits: ExecutionLimits = mr.value
	var validator := ProgramValidator.new(_blocks)
	var ctx: ValidationContext = ValidationContext.for_stage(stage, limits)
	var solutions: Array[Dictionary] = stage.reference_solutions()
	var best_ok: Array[Dictionary] = []   # 성공한 해답 [{blocks, commands}] — par 판정용
	for i: int in range(solutions.size()):
		var sol: Dictionary = solutions[i]
		var at: String = "$.reference_solutions[%d]" % i
		var sid: String = str(sol.get("solution_id", "#%d" % i))
		var pv: Variant = sol.get("program", null)
		var program: ProgramModel = ProgramModel.from_raw(pv if typeof(pv) == TYPE_DICTIONARY else {})
		var first_error: ValidationIssue = null
		for vi: ValidationIssue in validator.validate(program, ctx):
			if vi.severity == &"error":
				first_error = vi
				break
		if first_error != null:
			out.append(_issue(&"STAGE_PROGRAM_INVALID", file, at + ".program",
					"solution \"%s\": program invalid (%s at %s)" % [sid, first_error.code, first_error.node_id],
					{"solution_id": sid, "issue_code": String(first_error.code), "node_id": first_error.node_id}))
			continue
		var expect: Dictionary = sol.get("expect", {}) if typeof(sol.get("expect", null)) == TYPE_DICTIONARY else {}
		var run1: Dictionary = _run_once(stage, program, limits)
		var report: RunReport = run1["report"]
		if _is_fault(report):
			out.append(_issue(&"STAGE_SOLUTION_FAULTED", file, at, "engine fault while running \"%s\" (Core bug?)" % sid,
					{"solution_id": sid, "failure_code": String(report.failure.code), "node_id": report.failure.node_id,
					"details": str(report.failure.details)}))
			continue
		var result: StageResult = StageEvaluator.evaluate(stage, report, null)
		if result == null:
			out.append(_issue(&"STAGE_SOLUTION_FAULTED", file, at, "engine fault while running \"%s\" (Core bug?)" % sid,
					{"solution_id": sid, "ended_by": String(report.ended_by)}))
			continue
		if result.success:
			result.stars = StarRater.rate(stage, result)
		out.append_array(_compare(file, at, sid, expect, report, result))
		if result.success:
			best_ok.append({"blocks": result.blocks_used, "commands": result.commands_executed})
		# ⑥ 결정성 — 같은 해답 한 번 더
		var run2: Dictionary = _run_once(stage, program, limits)
		if not _same_run(run1, run2):
			out.append(_issue(&"STAGE_SOLUTION_NONDETERMINISTIC", file, at,
					"solution \"%s\" produced different events on re-run" % sid,
					{"solution_id": sid, "events_first": (run1["events"] as Array).size(),
					"events_second": (run2["events"] as Array).size()}))
	_check_par(stage, file, best_ok, out)
	return out


## 해답 하나 실행 → {"report": RunReport, "events": Array(SimulationEvent.to_dict() 열)}
func _run_once(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> Dictionary:
	var tap := _EventTapRunner.new(_blocks, _mechanics, _runner)
	var report: RunReport = tap.run(stage, program, limits)
	return {"report": report, "events": tap.events}


static func _is_fault(report: RunReport) -> bool:
	if report == null:
		return true
	if report.failure == null or report.failure.code != FailureCodes.INTERNAL_ERROR:
		return false
	var why: String = str(report.failure.details)
	for p: String in NOT_RUNNABLE_PREFIXES:
		if why.begins_with(p):
			return false
	return true


## ⑤ expect 대조: success → failure_code → stars → blocks_used·commands_executed
static func _compare(file: String, at: String, sid: String, expect: Dictionary, report: RunReport,
		result: StageResult) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	var want_success: bool = bool(expect.get("success", true))
	var actual_code: String = String(result.failure_code)
	if want_success and not result.success:
		var node_id: String = report.failure.node_id if report.failure != null else ""
		var cmd_seq: int = report.failure.command_seq if report.failure != null else -1
		var det: Dictionary = {"solution_id": sid, "ended_by": String(report.ended_by), "failure_code": actual_code,
				"node_id": node_id, "command_seq": cmd_seq}
		if report.failure != null and report.failure.code == FailureCodes.INTERNAL_ERROR:
			det["details"] = str(report.failure.details)
		out.append(_issue(&"STAGE_SOLUTION_FAILED", file, at, "solution \"%s\" failed: %s at %s" % [sid, actual_code, node_id], det))
		return out
	if not want_success:
		if result.success:
			out.append(_issue(&"STAGE_SOLUTION_UNEXPECTED_SUCCESS", file, at,
					"solution \"%s\" was expected to fail but succeeded" % sid, {"solution_id": sid}))
			return out
		var want_code: Variant = expect.get("failure_code", null)
		if typeof(want_code) == TYPE_STRING and String(want_code) != actual_code:
			out.append(_issue(&"STAGE_SOLUTION_WRONG_FAILURE", file, at,
					"solution \"%s\" failed with %s, expected %s" % [sid, actual_code, want_code],
					{"solution_id": sid, "actual": actual_code, "expected": String(want_code)}))
	var want_stars: Variant = expect.get("stars", null)
	if Ids.is_json_int(want_stars) and Ids.to_json_int(want_stars) != result.stars:
		out.append(_issue(&"STAGE_SOLUTION_STARS_MISMATCH", file, at,
				"solution \"%s\" earned %d stars, expected %d" % [sid, result.stars, Ids.to_json_int(want_stars)],
				{"solution_id": sid, "actual": result.stars, "expected": Ids.to_json_int(want_stars)}))
	for field: String in ["blocks_used", "commands_executed"]:
		var want: Variant = expect.get(field, null)
		if not Ids.is_json_int(want):
			continue
		var actual: int = result.blocks_used if field == "blocks_used" else result.commands_executed
		if Ids.to_json_int(want) != actual:
			out.append(_issue(&"STAGE_SOLUTION_COUNT_MISMATCH", file, at,
					"solution \"%s\" %s=%d, expected %d" % [sid, field, actual, Ids.to_json_int(want)],
					{"solution_id": sid, "field": field, "actual": actual, "expected": Ids.to_json_int(want)}))
	return out


## 스테이지 단위: 성공 해답 중 par(blocks, 있으면 commands) 이내가 하나도 없으면 STAGE_PAR_MISMATCH(3별 불가),
## 성공 해답의 최소 blocks_used < par.blocks면 STAGE_PAR_LOOSE(경고). 성공 해답이 없으면 판정하지 않는다(해답별 문제가 이미 있다).
static func _check_par(stage: StageDefinition, file: String, best_ok: Array[Dictionary], out: Array[ModuleIssue]) -> void:
	if best_ok.is_empty():
		return
	var par_b: int = stage.par_blocks()
	var par_c: int = stage.par_commands()
	var meets: bool = false
	var best_blocks: int = 2147483647
	for s: Dictionary in best_ok:
		var b: int = s["blocks"]
		var c: int = s["commands"]
		best_blocks = mini(best_blocks, b)
		if b <= par_b and (par_c < 0 or c <= par_c):
			meets = true
	if not meets:
		out.append(_issue(&"STAGE_PAR_MISMATCH", file, "$.par", "no successful solution meets par (%d blocks)" % par_b,
				{"par_blocks": par_b, "par_commands": par_c if par_c >= 0 else null, "best_blocks": best_blocks}))
	elif best_blocks < par_b:
		out.append(_warning(&"STAGE_PAR_LOOSE", file, "$.par.blocks", "best known solution uses %d blocks, par is %d" % [
				best_blocks, par_b], {"best": best_blocks, "par": par_b}))


## 두 실행이 같은가: 이벤트 열 + 보고서(실제 시간 duration_ms 제외)
static func _same_run(a: Dictionary, b: Dictionary) -> bool:
	if JSON.stringify(a["events"], "", true, true) != JSON.stringify(b["events"], "", true, true):
		return false
	return JSON.stringify(_comparable(a["report"]), "", true, true) == JSON.stringify(_comparable(b["report"]), "", true, true)


static func _comparable(report: RunReport) -> Dictionary:
	if report == null:
		return {}
	var d: Dictionary = report.to_dict()
	d.erase("duration_ms")
	return d


static func _issue(code: StringName, file: String, json_path: String, message: String, details: Dictionary) -> ModuleIssue:
	return ModuleIssue.error(code, file, json_path, message, details)


static func _warning(code: StringName, file: String, json_path: String, message: String, details: Dictionary) -> ModuleIssue:
	return ModuleIssue.warning(code, file, json_path, message, details)


# ------------------------------------------------------------------------------------------------
## 제품 HeadlessRunner의 run() 루프를 그대로 쓰고, 월드만 받은 runner의 상속 지점(_make_world)에서 받아 감싼다.
class _EventTapRunner:
	extends HeadlessRunner
	var events: Array = []
	var _inner: HeadlessRunner

	func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, inner: HeadlessRunner) -> void:
		super._init(blocks, mechanics)
		_inner = inner

	func _make_world(stage: StageDefinition) -> Result:
		var r: Result = _inner._make_world(stage) if _inner != null else super._make_world(stage)
		if not r.ok or r.value == null:
			return r
		return Result.success(_TapWorld.new(r.value as ProgramWorldPort, events))


## 명령 결과의 이벤트를 받아 적는 월드 감싸기(ProgramWorldPort 그대로 넘긴다)
class _TapWorld:
	extends ProgramWorldPort
	var _inner: ProgramWorldPort
	var _sink: Array

	func _init(inner: ProgramWorldPort, sink: Array) -> void:
		_inner = inner
		_sink = sink

	func sense(sensor: StringName) -> SenseResult:
		return _inner.sense(sensor)

	func apply_command(command: Command) -> CommandOutcome:
		var o: CommandOutcome = _inner.apply_command(command)
		if o != null:
			for e: SimulationEvent in o.events:
				_sink.append(e.to_dict() if e != null else null)
		return o

	func evaluate_goals() -> Array[GoalStatus]:
		return _inner.evaluate_goals()

	func snapshot() -> BoardSnapshot:
		return _inner.snapshot()

	func restore(snap: BoardSnapshot) -> void:
		_inner.restore(snap)

	func state_key() -> String:
		return _inner.state_key()
