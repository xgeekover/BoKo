class_name AchievementDefinition
extends RefCounted
## 업적 정의(DATA_MODEL §11.3 — Queen D-074 Q-P4-10). P4 = 정의 읽기 + 모듈 정의분 지급 기록(RewardGrant.achievements·저장 achievements),
## Core 카탈로그(achievements.json — Core 21 · CoreProgressionCatalog가 읽는다)·업적 토스트 = P6. 조건 충족 판정 = RewardCalculator.achievement_met
## 하나(규칙 6 · 규칙 11 — 스테이지 밖은 ProgressionService.evaluate_achievements).
## P4-A(단계 2) = from_dict·to_dict 실제 — 꼴만 본다(정의가 모듈에 있는지·아이콘 존재·키 완전성은 모듈 검증 G7·G9 — P4-M).
## WorldRegistry.get_achievement(P4-M)가 world.json achievements[] 원소를 이것으로 읽는다.

## DATA_MODEL §11.3 condition.type → 파라미터(count = 정수 ≥ 0, ns = NsId, module = module_id, block = 블록 id).
## (P6-PR — v0.7.15) hub_collectibles_total = 처음 주운 바람방울 수(stats.hub_collectibles_total) — 12 → 13종
const CONDITIONS: Dictionary = {
	"stages_completed_total": {"count": "count"}, "stage_completed": {"stage_id": "ns"},
	"world_completed": {"world_id": "module"}, "stars_total": {"count": "count"}, "three_stars_total": {"count": "count"},
	"gems_collected_total": {"count": "count"}, "first_success_with_block": {"block_id": "block"},
	"par_clears_total": {"count": "count"}, "no_hint_clears_total": {"count": "count"},
	"step_mode_runs_total": {"count": "count"}, "runs_total": {"count": "count"}, "retry_success_total": {"count": "count"},
	"hub_collectibles_total": {"count": "count"},
}

var achievement_id: StringName = &""    # NsId
var name_key: String = ""
var description_key: String = ""
var icon: String = ""                   # AssetRef
var hidden: bool = false
var condition: Dictionary = {}          # AchievementCondition 정규형 {type, <파라미터>}(DATA_MODEL §11.3 표 13종)
var reward: Dictionary = {}             # Reward 정규형 {coins, xp, items} — {} = null(보상 없음)


## 실패 code: &"achievement_invalid"(args.field)
static func from_dict(d: Dictionary) -> Result:
	var a := AchievementDefinition.new()
	var id_v: Variant = d.get("achievement_id", null)
	if typeof(id_v) != TYPE_STRING or not Ids.is_ns_id(id_v):
		return _bad("achievement_id", "must be a NsId")
	a.achievement_id = StringName(id_v)
	for k: String in ["name_key", "description_key"]:
		var v: Variant = d.get(k, null)
		if typeof(v) != TYPE_STRING or not SchemaReader.is_loc_key(v):
			return _bad(k, "must be a localization key")
		a.set(k, String(v))
	var icon_v: Variant = d.get("icon", null)
	if typeof(icon_v) != TYPE_STRING or (icon_v as String).is_empty():
		return _bad("icon", "must be an asset reference")
	a.icon = icon_v
	var h_v: Variant = d.get("hidden", false)
	if typeof(h_v) != TYPE_BOOL:
		return _bad("hidden", "must be a bool")
	a.hidden = h_v
	var c_v: Variant = d.get("condition", null)
	if typeof(c_v) != TYPE_DICTIONARY:
		return _bad("condition", "must be an object")
	var cond: Dictionary = c_v
	var t_v: Variant = cond.get("type", null)
	if typeof(t_v) != TYPE_STRING or not CONDITIONS.has(t_v):
		return _bad("condition.type", "unknown achievement condition type")
	var out_c: Dictionary = {"type": String(t_v)}
	var spec: Dictionary = CONDITIONS[t_v]
	for pk: String in spec.keys():
		var kind: String = spec[pk]
		var pv: Variant = cond.get(pk, null)
		if kind == "count":
			if not Ids.is_json_int(pv) or Ids.to_json_int(pv) < 0:
				return _bad("condition." + pk, "must be an integer >= 0")
			out_c[pk] = Ids.to_json_int(pv)
		else:
			var good: bool = typeof(pv) == TYPE_STRING and not (pv as String).is_empty()
			if good and kind == "ns":
				good = Ids.is_ns_id(pv)
			elif good and kind == "module":
				good = Ids.is_module_id(pv)
			if not good:
				return _bad("condition." + pk, "must be a " + kind + " id")
			out_c[pk] = String(pv)
	a.condition = out_c
	var r_v: Variant = d.get("reward", null)
	if r_v != null:
		var rw: Variant = RewardTable.read_reward(r_v, true)
		if rw == null:
			return _bad("reward", "must be a Reward {coins, xp, items} or null")
		a.reward = rw
	return Result.success(a)


func to_dict() -> Dictionary:
	return {"achievement_id": String(achievement_id), "name_key": name_key, "description_key": description_key, "icon": icon,
			"hidden": hidden, "condition": condition.duplicate(true), "reward": null if reward.is_empty() else reward.duplicate(true)}


static func _bad(field: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"achievement_invalid", "%s %s" % [field, message], "", {"field": field}))
