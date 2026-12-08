class_name XpTable
extends RefCounted
## [P4 단계 0 스텁 — from_dict·질의 구현 = 단계 1 P4-S(값 = core/data/progression/xp_levels.json — GAME_DESIGN §7.3 `8·L·(L−1)`, Lv 20)]
## XP 레벨 표(DATA_MODEL §11 xp_levels.json). levels 원소 = {level, xp_required, reward?: Reward, title_key?: LocKey}, xp_required 엄격 증가.

var levels: Array[Dictionary] = []


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "XpTable.from_dict is implemented in Phase 4 step 1")


func to_dict() -> Dictionary:
	return {}


## 누적 XP → 레벨(1부터, 최대 레벨 유지 — RW-T13). 스텁 0
func level_for(_xp: int) -> int:
	return 0


## 그 레벨에 처음 닿을 때 1회 주는 Reward(DATA_MODEL §11.1 규칙 10). 없으면 {}
func reward_for(_level: int) -> Dictionary:
	return {}


## 그 레벨의 칭호 키(GAME_DESIGN §7.3). 없으면 ""
func title_key_for(_level: int) -> String:
	return ""
