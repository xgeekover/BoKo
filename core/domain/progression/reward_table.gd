class_name RewardTable
extends RefCounted
## [P4 단계 0 스텁 — from_dict 구현 = 단계 1 P4-S(값 = core/data/progression/rewards.json — GAME_DESIGN §7.4)]
## Core 기본 보상 표(DATA_MODEL §11 rewards.json, `boko.progression`). RewardCalculator 입력(RewardInput.table).
## Reward = {coins: int, xp: int, items: Array[NsId]}(DATA_MODEL §7.10) — 원본 Dictionary로 담는다.

var first_clear: Dictionary = {}               # Reward — 일반·튜토리얼 첫 성공
var per_new_star: Dictionary = {}              # {coins, xp} — 새 별 1개당
var replay: Dictionary = {}                    # {coins, xp} — 새 별 없는 재성공
var mission_complete: Dictionary = {}          # Reward — 미션 마지막 스테이지 첫 성공(미션 rewards가 없을 때 기본)
var world_complete: Dictionary = {}            # Reward — 월드 완료 조건 첫 충족(world.json rewards.world_complete가 없을 때 기본)
var first_clear_challenge: Dictionary = {}     # Reward — kind = challenge 첫 성공
var per_new_star_challenge: Dictionary = {}    # {coins, xp} — kind = challenge 새 별 1개당
var persistence_bonus_xp: int = 0              # rewards.json persistence_bonus.xp(끈기 보너스 — 규칙 9)
var stage_coin_value: int = 0                  # 스테이지 coin 엔티티 1개의 지갑 코인(규칙 8)


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "RewardTable.from_dict is implemented in Phase 4 step 1")


func to_dict() -> Dictionary:
	return {}
