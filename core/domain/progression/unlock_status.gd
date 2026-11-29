class_name UnlockStatus
extends RefCounted
## [P1 골격(필드) — 평가는 P4, ARCHITECTURE §13.0] 잠금 해제 판정 결과(MODULE_SYSTEM §5.5).

var unlocked: bool = false
var unmet: Array[UnlockCondition] = []      # 남은 조건 — 안내용
var assumed: Array[UnlockCondition] = []    # 대상 모듈이 없어 충족으로 간주한 조건(U-DM-09)
