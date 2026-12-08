class_name AchievementDefinition
extends RefCounted
## [P4 단계 0 — 필드만(Queen D-074 Q-P4-10), 파싱·검증 = P4] 업적 정의(DATA_MODEL §11.3). P4 = 정의 파싱·검증 + 모듈 정의분 지급 기록
## (RewardGrant.achievements·저장 achievements), Core 카탈로그(achievements.json — 24개)·업적 토스트 = P6.

var achievement_id: StringName = &""    # NsId
var name_key: String = ""
var description_key: String = ""
var icon: String = ""                   # AssetRef
var hidden: bool = false
var condition: Dictionary = {}          # AchievementCondition 원본 {type, …}(DATA_MODEL §11.3 표 12종)
var reward: Dictionary = {}             # Reward — {} = null(보상 없음)


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "AchievementDefinition.from_dict is implemented in Phase 4")


func to_dict() -> Dictionary:
	return {}
