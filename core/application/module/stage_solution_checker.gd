class_name StageSolutionChecker
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-M(F3, MT-110~120)] 스테이지 풀이 가능성(MODULE_SYSTEM §3.7 — FULL 전용). 규칙을 다시 구현하지 않고
## 게임과 같은 코드를 부른다: ExecutionLimits.merge → ProgramValidator → runner(제품 HeadlessRunner — 테스트는 상속한 대역, MT-119) →
## StageEvaluator·StarRater → expect 대조 → 같은 해답 2회(결정성). 시그니처 = MODULE_SYSTEM §3.7 정본(runner = 생성자).
## 스텁: 빈 목록 — 호출자가 아직 없다(ModuleValidator FULL F3는 P4-M이 이 구현과 함께 켠다. 그 전에는 S1·C7이 판정하지 않는다).

var _blocks: BlockRegistry = null
var _mechanics: MechanicRegistry = null
var _core_limits: ExecutionLimits = null
var _runner: HeadlessRunner = null


func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, core_limits: ExecutionLimits, runner: HeadlessRunner) -> void:
	_blocks = blocks
	_mechanics = mechanics
	_core_limits = core_limits
	_runner = runner


## 스테이지 하나의 모든 기준 해답을 실행·대조한다. 반환: ModuleIssue 목록(STAGE_PROGRAM_INVALID · STAGE_SOLUTION_* · STAGE_PAR_*)
func check(_stage: StageDefinition) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	return out
