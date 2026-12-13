class_name RewardTable
extends RefCounted
## Core 기본 보상 표(DATA_MODEL §11 `core/data/progression/rewards.json`, `boko.progression` — 값 = GAME_DESIGN §7.4).
## RewardCalculator 입력(RewardInput.table). 읽기(JSON 텍스트 → Dictionary)는 CoreDataLoader(조립 루트)가, 이 클래스는 Dictionary만 검증한다.
## P4 단계 1(P4-S 척추) = from_dict·to_dict 실제. 계산 규칙(§11.1)은 RewardCalculator(P4-A).
## Reward = {coins: int, xp: int, items: Array[NsId]}(DATA_MODEL §7.10), 별 1개·재성공 = {coins, xp} — 정규화한 Dictionary(정수, items 문자열).

const FORMAT: String = "boko.progression"

var first_clear: Dictionary = {}               # Reward — 일반·튜토리얼 첫 성공
var per_new_star: Dictionary = {}              # {coins, xp} — 새 별 1개당
var replay: Dictionary = {}                    # {coins, xp} — 새 별 없는 재성공
var mission_complete: Dictionary = {}          # Reward — 미션 마지막 스테이지 첫 성공(미션 rewards가 없을 때 기본)
var world_complete: Dictionary = {}            # Reward — 월드 완료 조건 첫 충족(world.json rewards.world_complete가 없을 때 기본)
var first_clear_challenge: Dictionary = {}     # Reward — kind = challenge 첫 성공
var per_new_star_challenge: Dictionary = {}    # {coins, xp} — kind = challenge 새 별 1개당
var persistence_bonus_xp: int = 0              # rewards.json persistence_bonus.xp(끈기 보너스 — 규칙 9)
var stage_coin_value: int = 0                  # 스테이지 coin 엔티티 1개의 지갑 코인(규칙 8)
## (P6-PR — DATA_MODEL §11 v0.7.15 선택 키 hub_collectibles_complete: {coins}) 한 월드 바람방울을 모두 주웠을 때 월드마다 1회(규칙 12).
## 없으면 0(옛 rewards.json 그대로 읽힌다). to_dict는 키가 있었을 때만 쓴다(왕복 = 원본 꼴)
var hub_collectibles_complete_coins: int = 0
var _has_hub_collectibles_complete: bool = false


## 실패 code: &"reward_table_bad_format" | &"reward_table_bad_schema" | &"reward_table_bad_value"(args.key)
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"reward_table_bad_format", "format must be \"boko.progression\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"reward_table_bad_schema", "unsupported schema_version"))
	var parts: Dictionary = {}
	for key: String in ["first_clear", "mission_complete", "world_complete", "first_clear_challenge"]:
		var r: Variant = read_reward(d.get(key, null), true)
		if r == null:
			return _bad(key, "must be a Reward {coins >= 0, xp >= 0, items: [NsId]}")
		parts[key] = r
	for key: String in ["per_new_star", "replay", "per_new_star_challenge"]:
		var p: Variant = read_reward(d.get(key, null), false)
		if p == null:
			return _bad(key, "must be {coins >= 0, xp >= 0}")
		parts[key] = p
	var pb: Variant = d.get("persistence_bonus", null)
	if typeof(pb) != TYPE_DICTIONARY or not _is_count((pb as Dictionary).get("xp", null)):
		return _bad("persistence_bonus", "must be {xp >= 0}")
	var scv: Variant = d.get("stage_coin_value", null)
	if not _is_count(scv):
		return _bad("stage_coin_value", "must be an integer >= 0")
	var hcc_coins: int = 0
	var has_hcc: bool = d.has("hub_collectibles_complete")
	if has_hcc:
		var hcc: Variant = d["hub_collectibles_complete"]
		if typeof(hcc) != TYPE_DICTIONARY or not _is_count((hcc as Dictionary).get("coins", null)):
			return _bad("hub_collectibles_complete", "must be {coins >= 0}")
		hcc_coins = Ids.to_json_int((hcc as Dictionary)["coins"])
	var t := RewardTable.new()
	t.hub_collectibles_complete_coins = hcc_coins
	t._has_hub_collectibles_complete = has_hcc
	t.first_clear = parts["first_clear"]
	t.mission_complete = parts["mission_complete"]
	t.world_complete = parts["world_complete"]
	t.first_clear_challenge = parts["first_clear_challenge"]
	t.per_new_star = parts["per_new_star"]
	t.replay = parts["replay"]
	t.per_new_star_challenge = parts["per_new_star_challenge"]
	t.persistence_bonus_xp = Ids.to_json_int((pb as Dictionary)["xp"])
	t.stage_coin_value = Ids.to_json_int(scv)
	return Result.success(t)


func to_dict() -> Dictionary:
	var d: Dictionary = {
		"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT),
		"first_clear": first_clear.duplicate(true), "per_new_star": per_new_star.duplicate(true),
		"replay": replay.duplicate(true), "mission_complete": mission_complete.duplicate(true),
		"world_complete": world_complete.duplicate(true), "first_clear_challenge": first_clear_challenge.duplicate(true),
		"per_new_star_challenge": per_new_star_challenge.duplicate(true),
		"persistence_bonus": {"xp": persistence_bonus_xp}, "stage_coin_value": stage_coin_value,
	}
	if _has_hub_collectibles_complete or hub_collectibles_complete_coins > 0:
		d["hub_collectibles_complete"] = {"coins": hub_collectibles_complete_coins}
	return d


## Reward(with_items) 또는 {coins, xp}(with_items = false) 하나를 검증·정규화한다. 틀리면 null.
## 공개 보조(정본에 없는 이름 — PHASE4_NOTES_S 단계 1 기록 요청): XpTable 레벨 보상과 (P4-A) 스테이지·미션·월드 보상이 같은 꼴을 읽는다.
## with_items면 xp·items는 없어도 된다(0·[] — DATA_MODEL §11 xp_levels 예 `{coins, items}`).
static func read_reward(v: Variant, with_items: bool) -> Variant:
	if typeof(v) != TYPE_DICTIONARY:
		return null
	var src: Dictionary = v
	if not _is_count(src.get("coins", null)):
		return null
	var xp_v: Variant = src.get("xp", 0 if with_items else null)
	if not _is_count(xp_v):
		return null
	var out: Dictionary = {"coins": Ids.to_json_int(src["coins"]), "xp": Ids.to_json_int(xp_v)}
	if with_items:
		var items_v: Variant = src.get("items", [])
		if typeof(items_v) != TYPE_ARRAY:
			return null
		var items: Array = []
		for it: Variant in (items_v as Array):
			if typeof(it) != TYPE_STRING or not Ids.is_ns_id(it):
				return null
			items.append(String(it))
		out["items"] = items
	return out


static func _is_count(v: Variant) -> bool:
	return Ids.is_json_int(v) and Ids.to_json_int(v) >= 0


static func _bad(key: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"reward_table_bad_value", "%s %s" % [key, message], "", {"key": key}))
