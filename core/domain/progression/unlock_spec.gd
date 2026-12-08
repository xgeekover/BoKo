class_name UnlockSpec
extends RefCounted
## [P4 단계 0 스텁 — from_dict/to_dict 구현 = 단계 1 P4-S, 평가 = UnlockEvaluator(P4-A)] 잠금 해제 조건 묶음(DATA_MODEL §8.4).
## 월드·스테이지·미션·꾸미기·허브 소품(StateProp.visible_when) 공용. requires가 비면 항상 열림.
## 위치 = core/domain/progression/(DATA_MODEL §14 — Queen D-074 단계 0). 모듈 문서 클래스는 지금 원본 Dictionary를 보관한다
## (WorldDefinition.unlock·StageDefinition.unlock·MissionDefinition.unlock) — 읽는 쪽이 from_dict로 바꾼다.

const MODES: Array[StringName] = [&"all", &"any"]

var mode: StringName = &"all"                 # &"all" | &"any"
var requires: Array[UnlockCondition] = []     # 비면 항상 열림


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "UnlockSpec.from_dict is implemented in Phase 4 step 1")


func to_dict() -> Dictionary:
	return {}
