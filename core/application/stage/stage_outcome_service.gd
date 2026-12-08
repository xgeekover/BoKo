class_name StageOutcomeService
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-A] 평가·보상·저장 사슬(ARCHITECTURE §5.14.5 ST-1·§6.5 — Queen D-074 Q-P4-1로 StageManager에서 뗐다, U-AR-18 해소).
## StageManager가 **이미 받는 의존으로 자기가 만든다** → StageManager 생성자·`stage_evaluated` 신호 불변, 사슬을 단독으로 시험할 수 있다.
## conclude(session, report) = run_concluded(report) 한 번의 결과 확정:
##   StageEvaluator.evaluate(stage, report, attempt.to_facts()) → (성공) StarRater.rate → RewardCalculator.calculate(RewardInput) →
##   ProgressionService.apply_success → MissionService.on_stage_completed → SaveManager.save_now(&"stage_success") → events.reward_granted·progress_changed
##   / (실패) ProgressionService.record_attempt → mark_dirty / (stop·즉시 실행 — ST-2) 평가 없음.
## 반환 = {"result": StageResult | null, "grant": RewardGrant | null}(실패면 grant null, ST-2면 둘 다 null). stage_evaluated는 StageManager가 낸다.
## 시도 ID 멱등(ST-5)은 StageManager가 지금처럼 세션마다 쥔다.

var _registry: WorldRegistry = null
var _save: SaveManager = null
var _progression: ProgressionService = null
var _missions: MissionService = null
var _events: EventManager = null
var _logger: BokoLog = null


func _init(registry: WorldRegistry, save: SaveManager, progression: ProgressionService, missions: MissionService,
		events: EventManager, logger: BokoLog) -> void:
	_registry = registry
	_save = save
	_progression = progression
	_missions = missions
	_events = events
	_logger = logger


func conclude(_session: StageSession, _report: RunReport) -> Dictionary:
	return {"result": null, "grant": null}
