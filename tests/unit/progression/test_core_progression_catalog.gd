extends GdUnitTestSuite
## Core 꾸미기·업적 카탈로그 내용과 읽기(DATA_MODEL §11 "Core 카탈로그 꼴" · GAME_DESIGN §7.6·§7.7 · §3.2 키 꼴) — P6-PR 보조 시험(계획 ID 없음).
## 실제 파일 = res://core/data/progression/cosmetics.json·achievements.json · res://localization/{ko,en}/*.json(FileAccess로 직접 읽음).
## 읽기 = 제품 CoreProgressionCatalog(Dictionary 검증). 대역(Mock) 없음.

const COSMETICS: String = "res://core/data/progression/cosmetics.json"
const ACHIEVEMENTS: String = "res://core/data/progression/achievements.json"
const XP_LEVELS: String = "res://core/data/progression/xp_levels.json"
const LOCALES: Array[String] = ["ko", "en"]


static func _json(path: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	return j.data


## res://localization/<locale>/*.json의 messages 전부(키 → 문장)
static func _messages(locale: String) -> Dictionary:
	var out: Dictionary = {}
	var dir: String = "res://localization/%s/" % locale
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json"):
			out.merge((_json(dir + f).get("messages", {}) as Dictionary))
	return out


func _cosmetics() -> Array[CosmeticDefinition]:
	var r: Result = CoreProgressionCatalog.parse_cosmetics(_json(COSMETICS))
	assert_bool(r.ok).override_failure_message(r.error.message if not r.ok else "").is_true()
	var out: Array[CosmeticDefinition] = []
	out.assign(r.value)
	return out


func _achievements() -> Array[AchievementDefinition]:
	var r: Result = CoreProgressionCatalog.parse_achievements(_json(ACHIEVEMENTS))
	assert_bool(r.ok).override_failure_message(r.error.message if not r.ok else "").is_true()
	var out: Array[AchievementDefinition] = []
	out.assign(r.value)
	return out


func test_core_cosmetics_match_game_design_table() -> void:
	var list: Array[CosmeticDefinition] = _cosmetics()
	assert_int(list.size()).is_equal(19)                                               # 기본 2 · 상점 11 · Core 보상 6
	var by_source: Dictionary = {}
	var defaults: Dictionary = {}
	for c: CosmeticDefinition in list:
		by_source[c.source] = int(by_source.get(c.source, 0)) + 1
		assert_str(String(c.cosmetic_id)).starts_with("core.cos_")
		var local: String = String(c.cosmetic_id).trim_prefix("core.cos_")
		assert_str(c.name_key).is_equal("core.cos.%s.name" % local)
		assert_str(c.icon).is_equal("res://assets/ui/icons/cosmetics/%s.svg" % local)
		if c.slot == &"body_color":
			assert_str(String(c.visual["key"])).is_equal("core.rig.boko")
			assert_bool(SchemaReader.is_color(String(c.visual["color"]))).is_true()
		else:
			assert_str(String(c.visual["key"])).is_equal("core.mesh." + local)
			# (P6-I0 — AR 요청) 메시 꾸미기는 정점 색이 곧 디자인 — 색을 주면 불투명 표면 전체가 한 색이 된다
			assert_that(c.visual.get("color", "missing")).override_failure_message("%s visual.color" % c.cosmetic_id).is_null()
		if c.source == &"shop":
			assert_int(c.price_coins).is_greater(0)
		else:
			assert_int(c.price_coins).is_equal(-1)                                       # 기본·보상·업적 = 살 수 없음
		if c.source == &"default":
			assert_bool(defaults.has(c.slot)).is_false()                                 # 칸마다 기본 하나
			defaults[c.slot] = c.cosmetic_id
	assert_dict(by_source).is_equal({&"default": 2, &"shop": 11, &"reward": 5, &"achievement": 1})
	assert_dict(defaults).is_equal({&"hat": &"core.cos_hat_explorer", &"body_color": &"core.cos_color_coral"})
	# 레벨 보상(xp_levels.json items)·업적 보상(items)이 가리키는 Core 꾸미기가 카탈로그에 있다
	var ids: Array[StringName] = []
	for c2: CosmeticDefinition in list:
		ids.append(c2.cosmetic_id)
	for lv: Variant in (_json(XP_LEVELS).get("levels", []) as Array):
		for it: Variant in ((lv as Dictionary).get("reward", {}) as Dictionary).get("items", []):
			assert_bool(ids.has(StringName(String(it)))).override_failure_message(String(it)).is_true()
	for a: AchievementDefinition in _achievements():
		for it2: Variant in (a.reward.get("items", []) as Array):
			assert_bool(ids.has(StringName(String(it2)))).override_failure_message(String(it2)).is_true()


func test_core_achievements_match_game_design_table() -> void:
	var list: Array[AchievementDefinition] = _achievements()
	assert_int(list.size()).is_equal(21)
	var seen: Dictionary = {}
	for a: AchievementDefinition in list:
		var local: String = String(a.achievement_id).trim_prefix("core.ach_")
		assert_str(String(a.achievement_id)).starts_with("core.ach_")
		assert_str(a.name_key).is_equal("core.ach.%s.name" % local)
		assert_str(a.description_key).is_equal("core.ach.%s.desc" % local)
		assert_str(a.icon).is_equal("res://assets/ui/icons/achievements/%s.svg" % local)
		assert_bool(AchievementDefinition.CONDITIONS.has(String(a.condition["type"]))).is_true()
		seen[a.achievement_id] = a
	var bells: AchievementDefinition = seen[&"core.ach_bells_all"]
	assert_dict(bells.condition).is_equal({"type": "hub_collectibles_total", "count": 32})
	assert_int(int(bells.reward["coins"])).is_equal(50)
	var crown: AchievementDefinition = seen[&"core.ach_three_stars_all"]
	assert_bool(crown.hidden).is_true()
	assert_array(crown.reward["items"]).is_equal(["core.cos_hat_crown"])
	var hidden: int = 0
	for a2: AchievementDefinition in list:
		if a2.hidden:
			hidden += 1
	assert_int(hidden).is_equal(1)


## 글자 키 ko·en 둘 다 있음(문장 하드코딩 금지 — 글자 수·문장 규칙은 UX-A07이 text_limits.json으로 잰다)
func test_catalog_text_keys_exist_in_both_locales() -> void:
	var keys: Array[String] = []
	for c: CosmeticDefinition in _cosmetics():
		keys.append(c.name_key)
	for a: AchievementDefinition in _achievements():
		keys.append(a.name_key)
		keys.append(a.description_key)
	for loc: String in LOCALES:
		var m: Dictionary = _messages(loc)
		for k: String in keys:
			assert_bool(m.has(k)).override_failure_message("%s missing in %s" % [k, loc]).is_true()
			assert_str(String(m.get(k, ""))).is_not_empty()


## 읽기 규칙: format · schema_version · 최상위 키 하나뿐 · core 네임스페이스만 · 같은 id 없음
func test_catalog_parse_rejects_bad_files() -> void:
	var good: Dictionary = _json(COSMETICS)
	var d: Dictionary = good.duplicate(true)
	d["format"] = "boko.world"
	assert_str(String(CoreProgressionCatalog.parse_cosmetics(d).error.code)).is_equal("core_catalog_bad_format")
	d = good.duplicate(true)
	d["schema_version"] = 2
	assert_str(String(CoreProgressionCatalog.parse_cosmetics(d).error.code)).is_equal("core_catalog_bad_schema")
	d = good.duplicate(true)
	d["achievements"] = []
	assert_str(String(CoreProgressionCatalog.parse_cosmetics(d).error.code)).is_equal("core_catalog_bad_value")
	d = good.duplicate(true)
	d.erase("cosmetics")
	assert_str(String(CoreProgressionCatalog.parse_cosmetics(d).error.code)).is_equal("core_catalog_bad_value")
	d = good.duplicate(true)
	((d["cosmetics"] as Array)[0] as Dictionary)["cosmetic_id"] = "some_world.cos_hat_x"
	assert_str(String(CoreProgressionCatalog.parse_cosmetics(d).error.code)).is_equal("core_catalog_bad_value")
	d = good.duplicate(true)
	(d["cosmetics"] as Array).append(((d["cosmetics"] as Array)[0] as Dictionary).duplicate(true))
	var dup: Result = CoreProgressionCatalog.parse_cosmetics(d)
	assert_str(String(dup.error.code)).is_equal("core_catalog_bad_value")
	assert_int(int(dup.error.args["index"])).is_equal(19)
	d = good.duplicate(true)
	((d["cosmetics"] as Array)[3] as Dictionary)["slot"] = "shoes"
	var bad_el: Result = CoreProgressionCatalog.parse_cosmetics(d)
	assert_str(String(bad_el.error.code)).is_equal("cosmetic_invalid")
	assert_int(int(bad_el.error.args["index"])).is_equal(3)
	var ag: Dictionary = _json(ACHIEVEMENTS)
	ag["cosmetics"] = []
	assert_str(String(CoreProgressionCatalog.parse_achievements(ag).error.code)).is_equal("core_catalog_bad_value")
	ag = _json(ACHIEVEMENTS)
	((ag["achievements"] as Array)[0] as Dictionary)["condition"] = {"type": "boss_defeated"}
	assert_str(String(CoreProgressionCatalog.parse_achievements(ag).error.code)).is_equal("achievement_invalid")
