class_name UnlockCondition
extends RefCounted
## [P1 스텁 — from_dict/to_dict 구현 = P4 단계 1 P4-S, 평가 = UnlockEvaluator(P4-A)] 잠금 해제 조건 하나(DATA_MODEL §8.4).
## UnlockSpec.requires·UnlockStatus.unmet·assumed의 원소. 파라미터는 종류마다 다르다(아래 TYPES 주석) — params에 원본 그대로.

## DATA_MODEL §8.4 조건 종류 9개(파라미터): always(—) · stage_completed(stage_id) · stage_stars_at_least(stage_id, stars) ·
## mission_completed(mission_id) · world_completed(world_id) · world_stars_at_least(world_id, stars) ·
## stages_completed_in_world(world_id, count) · stars_total_at_least(stars) · xp_at_least(xp)
const TYPES: Array[StringName] = [&"always", &"stage_completed", &"stage_stars_at_least", &"mission_completed",
		&"world_completed", &"world_stars_at_least", &"stages_completed_in_world", &"stars_total_at_least", &"xp_at_least"]

var type: StringName = &""       # DATA_MODEL §8.4 조건 종류(TYPES)
var params: Dictionary = {}      # 종류별 파라미터(stage_id·mission_id·world_id·stars·count·xp)


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "UnlockCondition.from_dict is implemented in Phase 4")


func to_dict() -> Dictionary:
	return {}
