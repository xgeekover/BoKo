class_name XpTable
extends RefCounted
## XP 레벨 표(DATA_MODEL §11 `core/data/progression/xp_levels.json`, `boko.progression` — 값 = GAME_DESIGN §7.3 `8·L·(L−1)`, 최대 Lv 20).
## P4 단계 1(P4-S 척추) = from_dict·to_dict·질의 실제. 레벨 업 보상 적용(규칙 10)은 RewardCalculator(P4-A).
## levels 원소(정규화) = {level: int, xp_required: int, reward?: Reward, title_key?: LocKey}. 규칙: level = 1부터 빈틈없이, Lv 1의
## xp_required = 0, xp_required 엄격 증가, reward = RewardTable.read_reward(items 꼴), title_key = 로컬라이즈 키(3마디 이상).

const FORMAT: String = "boko.progression"

var levels: Array[Dictionary] = []


## 실패 code: &"xp_table_bad_format" | &"xp_table_bad_schema" | &"xp_table_bad_value"(args.index)
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"xp_table_bad_format", "format must be \"boko.progression\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"xp_table_bad_schema", "unsupported schema_version"))
	var lv_v: Variant = d.get("levels", null)
	if typeof(lv_v) != TYPE_ARRAY or (lv_v as Array).is_empty():
		return _bad(-1, "levels must be a non-empty array")
	var t := XpTable.new()
	var prev_xp: int = -1
	var src: Array = lv_v
	for i: int in range(src.size()):
		if typeof(src[i]) != TYPE_DICTIONARY:
			return _bad(i, "level entry must be an object")
		var e: Dictionary = src[i]
		if not Ids.is_json_int(e.get("level", null)) or Ids.to_json_int(e["level"]) != i + 1:
			return _bad(i, "level must be %d (consecutive from 1)" % (i + 1))
		var xr_v: Variant = e.get("xp_required", null)
		if not Ids.is_json_int(xr_v):
			return _bad(i, "xp_required must be an integer")
		var xr: int = Ids.to_json_int(xr_v)
		if (i == 0 and xr != 0) or (i > 0 and xr <= prev_xp):
			return _bad(i, "xp_required must start at 0 and strictly increase")
		prev_xp = xr
		var out: Dictionary = {"level": i + 1, "xp_required": xr}
		var rw_v: Variant = e.get("reward", null)
		if rw_v != null:
			var rw: Variant = RewardTable.read_reward(rw_v, true)
			if rw == null:
				return _bad(i, "reward must be a Reward {coins, xp?, items?}")
			out["reward"] = rw
		var tk_v: Variant = e.get("title_key", null)
		if tk_v != null:
			if typeof(tk_v) != TYPE_STRING or not SchemaReader.is_loc_key(tk_v):
				return _bad(i, "title_key must be a localization key")
			out["title_key"] = String(tk_v)
		t.levels.append(out)
	return Result.success(t)


func to_dict() -> Dictionary:
	var out: Array = []
	for e: Dictionary in levels:
		out.append(e.duplicate(true))
	return {"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "levels": out}


## 누적 XP → 레벨(1부터 — xp_required ≤ xp인 가장 높은 레벨, 최대 레벨을 넘으면 최대 유지 — RW-T13). 표가 비면 0
func level_for(xp: int) -> int:
	var lv: int = 0
	for e: Dictionary in levels:
		if int(e["xp_required"]) <= xp:
			lv = int(e["level"])
		else:
			break
	if lv == 0 and not levels.is_empty():
		lv = 1   # 음수 XP — 저장 검증이 막지만 질의는 Lv 1
	return lv


## 그 레벨에 처음 닿을 때 1회 주는 Reward(DATA_MODEL §11.1 규칙 10 — {coins, xp, items}). 없으면 {}
func reward_for(level: int) -> Dictionary:
	if level < 1 or level > levels.size():
		return {}
	var rw: Variant = levels[level - 1].get("reward", null)
	return (rw as Dictionary).duplicate(true) if typeof(rw) == TYPE_DICTIONARY else {}


## 그 레벨의 칭호 키(GAME_DESIGN §7.3 — Lv 1·5·10·15·20). 없으면 ""
func title_key_for(level: int) -> String:
	if level < 1 or level > levels.size():
		return ""
	return String(levels[level - 1].get("title_key", ""))


## 공개 보조(정본에 없는 이름 — 단계 1 기록 요청): 표의 최대 레벨(빈 표 = 0)
func max_level() -> int:
	return levels.size()


static func _bad(index: int, message: String) -> Result:
	return Result.failure(BokoError.make(&"xp_table_bad_value", message, "", {"index": index}))
