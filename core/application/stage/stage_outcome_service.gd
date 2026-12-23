class_name StageOutcomeService
extends RefCounted
## 평가·보상·저장 사슬(ARCHITECTURE §5.14.5 ST-1·§6.5 — Queen D-074 Q-P4-1로 StageManager에서 뗐다, U-AR-18 해소) — P4-A 구현.
## StageManager가 **이미 받는 의존으로 자기가 만든다** → StageManager 생성자·`stage_evaluated` 신호 불변, 사슬을 단독으로 시험할 수 있다.
## conclude(session, report) = run_concluded(report) 한 번의 결과 확정(같은 호출 안에서 끝난다 — 결과 연출보다 먼저, QD-12):
##   StageEvaluator.evaluate(stage, report, attempt.to_facts() + 시도 ID) → (성공) StarRater.rate → ProgressionService.reward_input →
##   RewardCalculator.calculate → ProgressionService.apply_success → MissionService.on_stage_completed → SaveManager.save_now(&"stage_success")
##   → events.reward_granted · progress_changed(stage·mission·world·wallet·xp·cosmetic·achievement) · achievement_unlocked
##   / (실패) ProgressionService.record_attempt → mark_dirty(차감 없음 — D-026) / (stop·즉시 실행 — ST-2) 평가 없음(StageEvaluator = null).
## 반환 = {"result": StageResult | null, "grant": RewardGrant | null}(실패면 grant null, ST-2면 둘 다 null). stage_evaluated는 StageManager가 낸다.
## 시도 ID 멱등(ST-5)은 StageManager가 세션마다 쥔다(같은 ID가 다시 오면 여기를 부르지 않는다). 시도 ID = "<session_serial>:<generation>".
## 평가 뒤 세션 AttemptInfo.attempt_index = 저장 attempts + 1(다음 실행의 번호 — DATA_MODEL §10.9).
## progression·missions·save가 null인 조립(P1 단위 시험)에서도 평가 결과는 돌려준다(반영·저장만 건너뜀).

const LOG_CATEGORY: StringName = &"exec"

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


## 시도 ID(ST-5): "<session_serial>:<generation>"(공개 보조 — StageManager가 같은 값으로 멱등을 본다)
static func attempt_id_for(session: StageSession, report: RunReport) -> String:
	if session == null or report == null:
		return ""
	return "%d:%d" % [session.get_serial(), report.generation]


func conclude(session: StageSession, report: RunReport) -> Dictionary:
	var out: Dictionary = {"result": null, "grant": null}
	if session == null or report == null or session.stage == null:
		return out
	var stage: StageDefinition = session.stage
	var attempt: AttemptInfo = session.get_attempt_info()
	var facts: AttemptFacts = attempt.to_facts() if attempt != null else AttemptFacts.new()
	facts.attempt_id = attempt_id_for(session, report)
	facts.blocks_used_ids = StageEvaluator.block_ids_of(session.get_program())   # (P6-I0 CR-PR-2) 블록 업적 6 — 이번 실행 프로그램의 블록 종류
	var result: StageResult = StageEvaluator.evaluate(stage, report, facts)
	if result == null:
		return out                                                   # ST-2 — stop·즉시 실행
	out["result"] = result
	if session.is_studio:                                            # (0.4.0 — ADR-0029) 별만 — 보상 · 진행 · 저장 없음
		if result.success:
			result.stars = StarRater.rate(stage, result)
			out["grant"] = RewardGrant.empty()
		_log_info("studio stage evaluated", {"stage_id": String(stage.stage_id), "success": result.success, "stars": result.stars})
		return out
	if not result.success:
		if _progression != null:
			_progression.record_attempt(stage, result)
		if _loaded():
			_save.mark_dirty(&"stage_attempt")
		_next_attempt_index(attempt, stage)
		_log_info("stage evaluated", {"stage_id": String(stage.stage_id), "attempt_id": result.attempt_id, "success": false,
				"failure_code": String(result.failure_code)})
		return out
	result.stars = StarRater.rate(stage, result)
	var input: RewardInput = _progression.reward_input(stage, result) if _progression != null else _fallback_input(stage, result)
	var grant: RewardGrant = RewardCalculator.calculate(input)
	if _progression != null:
		_progression.apply_success(stage, result, grant)
	if _missions != null:
		_missions.on_stage_completed(stage.stage_id)
	var err: Error = ERR_UNAVAILABLE
	if _loaded():
		err = _save.save_now(&"stage_success")                      # 실패해도 메모리 진행 유지 — SaveManager가 save_failed(SM-5)
	_next_attempt_index(attempt, stage)
	_announce(stage, grant)
	out["grant"] = grant
	_log_info("stage evaluated", {"stage_id": String(stage.stage_id), "attempt_id": result.attempt_id, "success": true,
			"stars": result.stars, "coins": grant.coins, "xp": grant.xp, "first_clear": grant.first_clear, "save": err})
	return out


# ------------------------------------------------------------------------------------------------
## 진행 서비스 없는 조립(P1 시험) — 저장 진행 보기만으로 계산 입력(표 없음 = Core 기본 0)
func _fallback_input(stage: StageDefinition, result: StageResult) -> RewardInput:
	var i := RewardInput.new()
	i.stage = stage
	i.result = result
	i.progress = _save.get_progress_view() if _save != null else ProgressView.new()
	i.registry = _registry
	return i


## 불러온 저장이 있을 때만 쓰기 요청(불러오기 전 = SM-10 — SaveManager가 거부하며 WARN을 남기므로 여기서 거른다)
func _loaded() -> bool:
	return _save != null and _save.get_data() != null


func _next_attempt_index(attempt: AttemptInfo, stage: StageDefinition) -> void:
	if attempt == null or _save == null:
		return
	attempt.attempt_index = _save.get_progress_view().get_stage_attempts(stage.stage_id) + 1


## 저장 뒤 알림(§6.5 시퀀스 — reward_granted · progress_changed). 화면 갱신 범위 = 월드
func _announce(stage: StageDefinition, grant: RewardGrant) -> void:
	if _events == null:
		return
	var world_id: StringName = _registry.get_stage_world_id(stage.stage_id) if _registry != null else &""
	if world_id == &"":
		world_id = WorldRegistry.owner_of(stage.stage_id)
	_events.reward_granted.emit(grant)
	_change(&"stage", stage.stage_id, world_id)
	if _missions != null:
		var m: MissionDefinition = _missions.mission_for_stage(stage.stage_id)
		if m != null:
			_change(&"mission", m.mission_id, world_id)
	if grant.coins > 0:
		_change(&"wallet", &"", world_id)
	if grant.xp > 0:
		_change(&"xp", &"", world_id)
	for it: String in grant.items:
		_change(&"cosmetic", StringName(it), world_id)
	for aid: String in grant.achievements:
		_change(&"achievement", StringName(aid), world_id)
		_events.achievement_unlocked.emit(StringName(aid))
	if int(grant.coins_breakdown.get(&"world", 0)) > 0 or int(grant.xp_breakdown.get(&"world", 0)) > 0:
		_change(&"world", world_id, world_id)
	for wid: Variant in (grant.unlocked.get(&"worlds", []) as Array):
		_change(&"world", StringName(String(wid)), StringName(String(wid)))


func _change(kind: StringName, id: StringName, world_id: StringName) -> void:
	var c := ProgressChange.new()
	c.kind = kind
	c.id = id
	c.world_id = world_id
	_events.progress_changed.emit(c)


func _log_info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)
