class_name CoreProgressionCatalog
extends RefCounted
## Core 꾸미기·업적 카탈로그 파일 읽기(DATA_MODEL §11 "Core 카탈로그 꼴" v0.7.15 — `core/data/progression/cosmetics.json`·`achievements.json`,
## `boko.progression`) — P6-PR. 읽기(JSON 텍스트 → Dictionary)는 조립 루트(CoreDataLoader), 이 클래스는 Dictionary만 검증한다(RewardTable과 같은 길).
## 규칙: 최상위 키 = format · schema_version · 그리고 `cosmetics` 또는 `achievements` **하나뿐**(모르는 키 = 오류 — Core 부팅 검사, 개발 버그) ·
## 원소 = CosmeticDefinition·AchievementDefinition.from_dict(모듈 world.json과 같은 읽기) · id = `core.` 네임스페이스만(모듈 id 없음 — R-8) ·
## 같은 id 둘 = 오류. 실패면 부팅 오류(조립 루트 boot_errors — rewards.json과 같은 규칙).
## 콘텐츠와 맞춰 보는 값(gems_all 44 · three_stars_all 44 · 글자 키 ko·en)은 내용 시험(RW-T19 — tests/unit/progression/test_core_progression_catalog.gd)이 본다.

const FORMAT: String = "boko.progression"
const KIND_COSMETICS: String = "cosmetics"
const KIND_ACHIEVEMENTS: String = "achievements"
const CORE_NAMESPACE: String = "core"


## → ok value = Array[CosmeticDefinition](파일 순서). 실패 code: &"core_catalog_bad_format" | &"core_catalog_bad_schema" |
## &"core_catalog_bad_value"(args.key·index·field) | 원소의 from_dict 코드(&"cosmetic_invalid" — args.index를 더한다)
static func parse_cosmetics(d: Dictionary) -> Result:
	var head: Result = _check_head(d, KIND_COSMETICS)
	if head != null:
		return head
	var out: Array[CosmeticDefinition] = []
	var seen: Dictionary = {}
	var arr: Array = d[KIND_COSMETICS]
	for i: int in range(arr.size()):
		if typeof(arr[i]) != TYPE_DICTIONARY:
			return _bad(KIND_COSMETICS, i, "", "must be an object")
		var r: Result = CosmeticDefinition.from_dict(arr[i])
		if not r.ok:
			return _with_index(r, i)
		var c: CosmeticDefinition = r.value
		var id_problem: String = _id_problem(String(c.cosmetic_id), c.name_key, seen)
		if not id_problem.is_empty():
			return _bad(KIND_COSMETICS, i, "cosmetic_id", id_problem)
		seen[c.cosmetic_id] = true
		out.append(c)
	return Result.success(out)


## → ok value = Array[AchievementDefinition](파일 순서 = 판정·목록 순서). 실패 code: parse_cosmetics와 같은 꼴(원소 = &"achievement_invalid")
static func parse_achievements(d: Dictionary) -> Result:
	var head: Result = _check_head(d, KIND_ACHIEVEMENTS)
	if head != null:
		return head
	var out: Array[AchievementDefinition] = []
	var seen: Dictionary = {}
	var arr: Array = d[KIND_ACHIEVEMENTS]
	for i: int in range(arr.size()):
		if typeof(arr[i]) != TYPE_DICTIONARY:
			return _bad(KIND_ACHIEVEMENTS, i, "", "must be an object")
		var r: Result = AchievementDefinition.from_dict(arr[i])
		if not r.ok:
			return _with_index(r, i)
		var a: AchievementDefinition = r.value
		var id_problem: String = _id_problem(String(a.achievement_id), a.name_key, seen)
		if id_problem.is_empty() and not a.description_key.begins_with(CORE_NAMESPACE + "."):
			id_problem = "description_key must be a core.* key"
		if not id_problem.is_empty():
			return _bad(KIND_ACHIEVEMENTS, i, "achievement_id", id_problem)
		seen[a.achievement_id] = true
		out.append(a)
	return Result.success(out)


## 머리·최상위 키 검사. 통과 = null
static func _check_head(d: Dictionary, kind: String) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"core_catalog_bad_format", "format must be \"boko.progression\"", "", {"key": "format"}))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"core_catalog_bad_schema", "unsupported schema_version", "", {"key": "schema_version"}))
	for k: Variant in d.keys():
		var key: String = String(k)
		if key != "format" and key != "schema_version" and key != kind:
			return _bad(key, -1, "", "unknown top-level key (only \"%s\")" % kind)
	if typeof(d.get(kind, null)) != TYPE_ARRAY:
		return _bad(kind, -1, "", "must be an array")
	return null


## id = core.<local> · 이름 키 = core.* · 같은 id 없음 → 문제 문장("" = 통과)
static func _id_problem(id: String, name_key: String, seen: Dictionary) -> String:
	if Ids.namespace_of(id) != CORE_NAMESPACE:
		return "id \"%s\" must be in the core namespace" % id
	if seen.has(StringName(id)):
		return "duplicate id \"%s\"" % id
	if not name_key.begins_with(CORE_NAMESPACE + "."):
		return "name_key must be a core.* key"
	return ""


static func _with_index(r: Result, index: int) -> Result:
	var e: BokoError = r.error
	var args: Dictionary = e.args.duplicate()
	args["index"] = index
	return Result.failure(BokoError.make(e.code, "[%d] %s" % [index, e.message], e.user_message_key, args))


static func _bad(key: String, index: int, field: String, message: String) -> Result:
	var where: String = key if index < 0 else "%s[%d]" % [key, index]
	if not field.is_empty():
		where += "." + field
	return Result.failure(BokoError.make(&"core_catalog_bad_value", "%s %s" % [where, message], "",
			{"key": key, "index": index, "field": field}))
