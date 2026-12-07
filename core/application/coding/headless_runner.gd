class_name HeadlessRunner
extends RefCounted
## 화면 없이 끝까지 실행(ARCHITECTURE §3.2·v0.9.5 §5.11, CODING_ENGINE §6.12) — **제품 코드**, P3-E.
## 실제 화면과 같은 ExecutionController·VM·CommandDispatcher·BoardSimulation 경로를 InstantPresenter + VirtualClock으로 돌린다:
## prepare → run → 끝(SUCCEEDED·FAILED·STOPPED)까지 [VirtualClock.advance(100) → tick()] 반복(LIM-T6·T8 — 명령마다는
## InstantPresenter가 명목 표현 시간만큼 앞당긴다). 생성자 = Queen D-056 C-7. 상속할 수 있다(테스트 대역은 상속 — MODULE_SYSTEM MT-119):
## 덮어쓸 자리 = _make_world(stage)(월드 만들기).
## 실행할 수 없을 때(월드를 못 만듦·프로그램 검증 오류)도 RunReport를 돌려준다: ended_by = failed, failure = internal_error,
## details = 이유(메모 N-E07). 모듈 검증기는 기준 해답을 먼저 ProgramValidator로 검사한다(MODULE_SYSTEM §3.7).

const FRAME_ADVANCE_MS: int = 100         # tick 루프마다(30 FPS 33 ms × 최고 속도 3.0 — LIM-T6 ④·LIM-T8)
const TICK_DELTA: float = 0.016           # tick(delta)의 delta — 시간 판정에 쓰지 않는다(LIM-T0)
const LOOP_GUARD: int = 1000000           # 방어 상한(시간 한도 max_run_ms 600000 / 100 = 6000번이면 이미 끝난다)

var _blocks: BlockRegistry
var _mechanics: MechanicRegistry


func _init(blocks: BlockRegistry, mechanics: MechanicRegistry) -> void:
	_blocks = blocks
	_mechanics = mechanics


func run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport:
	if program == null:
		return _error_report("program_missing")
	var wr: Result = _make_world(stage)
	if not wr.ok or wr.value == null:
		return _error_report("world_unavailable: %s" % (wr.error.message if wr.error != null else "null world"))
	var world: ProgramWorldPort = wr.value
	var clock := VirtualClock.new()
	var presenter := InstantPresenter.new(clock)
	var dispatcher := CommandDispatcher.new(presenter)
	var debugger := ExecutionDebugger.new()
	var ctrl := ExecutionController.new(_blocks, dispatcher, debugger, clock)
	var palette: PaletteSpec = null
	var options := RunOptions.new()
	if stage != null:
		var pr: Result = PaletteSpec.from_dict(stage.palette)
		palette = pr.value if pr.ok else null
		var ev: Variant = stage.goals.get("evaluate", null)
		if typeof(ev) == TYPE_STRING and not (ev as String).is_empty():
			options.goal_evaluate = StringName(ev)
	# C6-4: tick 시간 상한은 끈다 — VirtualClock은 InstantPresenter가 tick 안에서 명목 표현 시간만큼 앞당기므로, 켜 두면 명령마다
	# tick이 끊겨 루프 수·시간 누적(LIM-T8)·EC-T38 기대가 바뀐다. 한도 객체는 복사해서 바꾼다(호출자 것을 건드리지 않음)
	var run_limits: ExecutionLimits = ExecutionLimits.merge(limits if limits != null else ExecutionLimits.core_defaults(), {}).value
	run_limits.frame_time_cap_ms = 0.0
	var issues: Array[ValidationIssue] = ctrl.prepare(program, world, run_limits, palette, options)
	for i: ValidationIssue in issues:
		if i.severity == &"error":
			return _error_report("program_invalid: %s" % i.code)
	ctrl.run()
	if ctrl.get_state() == ExecutionController.State.IDLE:
		return _error_report("not_started")
	var loops: int = 0
	while not _is_end(ctrl.get_state()) and loops < LOOP_GUARD:
		loops += 1
		clock.advance(FRAME_ADVANCE_MS)
		ctrl.tick(TICK_DELTA)
	if not _is_end(ctrl.get_state()):
		ctrl.stop()
	return ctrl.get_last_report()


## 상속 지점 — 스테이지 → ProgramWorldPort(기본 = BoardSimulation.from_stage). ok → value = 월드
func _make_world(stage: StageDefinition) -> Result:
	if stage == null:
		return Result.failure_code(&"no_stage", "HeadlessRunner.run needs a stage")
	return BoardSimulation.from_stage(stage, _mechanics)


static func _is_end(s: ExecutionController.State) -> bool:
	return s == ExecutionController.State.SUCCEEDED or s == ExecutionController.State.FAILED \
			or s == ExecutionController.State.STOPPED


static func _error_report(details: String) -> RunReport:
	var r := RunReport.new()
	r.ended_by = &"failed"
	r.failure = FailureInfo.make(FailureCodes.INTERNAL_ERROR)
	r.failure.details = details
	return r
