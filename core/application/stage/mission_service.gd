class_name MissionService
extends RefCounted
## [P1 스텁 → P4 단계 0 공개 API 시그니처 — 구현 P4-A] 미션 서비스(ARCHITECTURE §5.14.10 — Queen D-074 단계 0 목록 3).
## 미션 상태 기계(DATA_MODEL §8.3 locked → available → accepted → completed)와 NPC·스테이지·허브 앵커 질의. 미션 상태를 바꾸는 유일한 길(R-19).
## 스텁 = §5.14.0 "Phase 열" 규칙: Result는 not_implemented, 질의는 빈 값·null.

## npc_indicator 값(GAME_DESIGN §4 NPC 표식 · WF-04 — 기호·색은 화면 몫)
const INDICATORS: Array[StringName] = [&"", &"new", &"in_progress", &"done"]

var _registry: WorldRegistry = null
var _save: SaveManager = null
var _events: EventManager = null
var _logger: BokoLog = null


func _init(registry: WorldRegistry, save: SaveManager, events: EventManager, logger: BokoLog) -> void:
	_registry = registry
	_save = save
	_events = events
	_logger = logger


## NPC가 지금 줄 미션(world.json missions 순서에서 그 NPC의 첫 미완료 미션, 없으면 마지막 완료 미션 — 규칙은 P4-A). 스텁 null
func get_offer(_npc_id: StringName) -> MissionOffer:
	return null


## NPC 머리 위 표시: &"new"(수락 전 열린 미션) · &"in_progress"(수락한 미션) · &"done"(모두 완료 — 잡담만) · &""(줄 미션 없음·잠김)
func npc_indicator(_npc_id: StringName) -> StringName:
	return &""


## 미션 수락(available → accepted, accepted_at·current_stage_id) + 저장(save_now — ARCHITECTURE §6.5 저장 시점 "미션 수락").
## 이미 accepted·completed면 ok(그대로). 실패 code: &"mission_unknown" | &"mission_locked"
func accept(_mission_id: StringName) -> Result:
	return Result.failure_code(&"not_implemented", "MissionService.accept is implemented in Phase 4")


## 미션 첫 대사(intro_keys)를 본 기록(progress.missions.<id>.intro_seen) — 다음부터 대사 없이 미션 패널로
func mark_intro_seen(_mission_id: StringName) -> void:
	pass


## 평가 사슬(ST-1)이 성공 뒤 1회: current_stage_id 앞으로, 모든 stage_ids 성공이면 completed·completed_at
func on_stage_completed(_stage_id: StringName) -> void:
	pass


## 스테이지가 속한 미션(WorldRegistry.get_mission_for_stage와 같은 값). 없으면 null
func mission_for_stage(_stage_id: StringName) -> MissionDefinition:
	return null


## 같은 미션의 다음 스테이지(T10 「다음」). 마지막이면 &""
func next_stage_in_mission(_stage_id: StringName) -> StringName:
	return &""


## 스테이지 미션을 준 NPC의 허브 마커(world.json npcs[].hub_anchor — T10 미션 끝 허브 복귀·last_location.anchor). 없으면 &""
func hub_anchor_for_stage(_stage_id: StringName) -> StringName:
	return &""
