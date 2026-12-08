class_name ProgressionService
extends RefCounted
## [P1 스텁 → P4 단계 0 공개 API 시그니처 — 구현 P4-A] 진행·보상 반영 서비스(ARCHITECTURE §5.14.10 — Queen D-074 단계 0 목록 3).
## 저장(SaveManager)의 진행을 바꾸는 유일한 application 길(SM-3) — 화면·HookHost는 이 API(와 MissionService)로만 진행을 바꾼다(R-19).
## 저장 쓰기 시점은 부르는 쪽: 평가 사슬(StageOutcomeService)은 apply_success 뒤 save_now(&"stage_success"), 그 밖은 mark_dirty(디바운스).
## 스텁 = §5.14.0 "Phase 열" 규칙: Result는 not_implemented, 질의는 빈 값·null. 조립 루트(P4 단계 1)는 core/data/progression의
## rewards.json·xp_levels.json을 읽어 RewardTable·XpTable을 넣는다(Queen D-075 CR-S1 — 진행 표를 쥔 이 서비스가 RewardInput을 만든다).

var _save: SaveManager = null
var _registry: WorldRegistry = null
var _rewards: RewardTable = null
var _xp: XpTable = null
var _events: EventManager = null
var _clock: ClockPort = null
var _logger: BokoLog = null


func _init(save: SaveManager, registry: WorldRegistry, rewards: RewardTable, xp: XpTable, events: EventManager,
		clock: ClockPort, logger: BokoLog) -> void:
	_save = save
	_registry = registry
	_rewards = rewards
	_xp = xp
	_events = events
	_clock = clock
	_logger = logger


## 보상 계산 입력(Queen D-075 CR-S1 — U-AR-27 해소): 이 결과를 반영하기 **전** 진행(SaveManager.get_progress_view)·RewardTable·XpTable·
## 그 스테이지의 미션·월드(WorldRegistry)·업적 정의(P4 = 모듈 정의분)를 묶어 돌려준다. 평가 사슬(StageOutcomeService)이 apply_success 전에 부른다.
## [본문 = P4-A] 스텁 null
func reward_input(_stage: StageDefinition, _result: StageResult) -> RewardInput:
	return null


## 성공 반영(평가 사슬 ST-1 — StageOutcomeService가 RewardCalculator 뒤 1회): 최고 기록(best_stars는 내려가지 않음)·attempts·코인·XP·
## 꾸미기·업적·스테이지 코인 엔티티(grant.new_coin_entities)·통계·도장·월드 완료·잠금 해제 기록(SV-4)을 저장 메모리에 적용한다(쓰기는 부르는 쪽).
func apply_success(_stage: StageDefinition, _result: StageResult, _grant: RewardGrant) -> void:
	pass


## 실패 반영(평가된 실패 — ST-2로 거른 stop·즉시 실행은 오지 않는다): attempts·통계만. 차감 없음(D-026)
func record_attempt(_stage: StageDefinition, _result: StageResult) -> void:
	pass


## 별명(OD-21 — 선택, 건너뛰기 기본). 규칙 = DATA_MODEL §12.3(≤ 12자). ok → value = null.
## 실패 code: &"nickname_invalid" | &"save_unavailable"(P4-A가 확정 — 스텁은 not_implemented)
func set_nickname(_nick: String) -> Result:
	return Result.failure_code(&"not_implemented", "ProgressionService.set_nickname is implemented in Phase 4")


## 월드 첫 진입 기록(progress.worlds.<id>.first_entered_at — 컷신 재생을 **시작할 때** 기록, UI_UX_SPEC §2.4).
## true = 이번이 첫 진입(값을 방금 기록함 — 오프닝 컷신을 튼다), false = 이미 기록이 있음
func mark_world_entered(_world_id: StringName) -> bool:
	return false


## 한 번만 보여 줄 화면 상태 기록(ui_state — DATA_MODEL §12.3): kind = &"block"(seen_blocks — 새 블록 카드) | &"tip"(seen_tips — 코치 마크)
func mark_seen(_kind: StringName, _id: StringName) -> void:
	pass


## 월드의 학습 목표 달성(REQ-PROC-143 ① — SCN-05): objective_id → {completed: int, total: int}(그 목표를 가리키는 스테이지 중 성공 수 / 전체).
## 스텁 {}
func learning_progress(_world_id: StringName) -> Dictionary:
	return {}


## 보코 상태·보호자 공간 요약(ARCHITECTURE §3.4 Character Status · WF-11·WF-12): {nickname, xp_total, level, title_key, coins,
## stars_total, worlds_completed}. 스텁 {}
func get_profile_summary() -> Dictionary:
	return {}
