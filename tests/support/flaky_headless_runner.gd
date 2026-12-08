class_name FlakyHeadlessRunner
extends HeadlessRunner
## [테스트 대역 — tests/support 전용, MODULE_SYSTEM §12.2 · MT-119] 제품 HeadlessRunner를 상속해 **flaky_from_run번째 run()부터** 다른
## 시뮬레이션 이벤트를 내는 대역 — StageSolutionChecker의 결정성 검사(같은 해답 2회, §3.7 ⑥)가 어긋남을 잡는지 본다.
## 제품 클래스와 다른 이름(Queen QD-1 — Instant*·Virtual*·Raw*는 제품 이름). 덮어쓰는 자리 = 제품의 상속 지점 _make_world(stage).
## 어긋나게 하는 법: 그 run의 월드를 감싸 **첫 명령 결과의 이벤트 목록 끝에 같은 이벤트 사본 하나**(seq + 1)를 더한다 —
## 보드 상태·판정은 바뀌지 않고 이벤트 열만 달라진다. P4 단계 1(P4-S 척추) — 시그니처 + 단순 동작.

var flaky_from_run: int = 2      # 이 차례의 run부터 어긋난다(1 = 처음부터)
var run_count: int = 0           # _make_world 호출 = run 수(프로그램이 없으면 세지 않는다 — 제품 run()이 월드를 만들기 전에 돌아간다)


func _make_world(stage: StageDefinition) -> Result:
	run_count += 1
	var r: Result = super._make_world(stage)
	if not r.ok or run_count < flaky_from_run:
		return r
	return Result.success(_FlakyWorld.new(r.value))


## 감싼 월드 — 첫 apply_command 결과에 이벤트 하나를 더한다. 나머지는 그대로 넘긴다.
class _FlakyWorld:
	extends ProgramWorldPort
	var _inner: ProgramWorldPort
	var _done: bool = false

	func _init(inner: ProgramWorldPort) -> void:
		_inner = inner

	func sense(sensor: StringName) -> SenseResult:
		return _inner.sense(sensor)

	func apply_command(command: Command) -> CommandOutcome:
		var o: CommandOutcome = _inner.apply_command(command)
		if not _done and not o.events.is_empty():
			_done = true
			var last: SimulationEvent = o.events[o.events.size() - 1]
			var extra := SimulationEvent.new()
			extra.seq = last.seq + 1
			extra.type = last.type
			extra.command_seq = last.command_seq
			extra.node_id = last.node_id
			extra.actor_id = last.actor_id
			extra.data = last.data.duplicate(true)
			o.events.append(extra)
		return o

	func evaluate_goals() -> Array[GoalStatus]:
		return _inner.evaluate_goals()

	func snapshot() -> BoardSnapshot:
		return _inner.snapshot()

	func restore(snap: BoardSnapshot) -> void:
		_inner.restore(snap)

	func state_key() -> String:
		return _inner.state_key()
