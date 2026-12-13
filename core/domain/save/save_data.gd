class_name SaveData
extends RefCounted
## 진행 저장 v1 (`boko.save`, DATA_MODEL §12.2·§12.3). SaveManager.get_data()의 반환 타입.
## domain — JSON 텍스트 ↔ Dictionary 변환은 application(SaveManager)이 한다(DATA_MODEL §14).
## from_dict = 검증(§12.3 검증 열) + JSON 숫자 정수 정규화(§1.3 F-1) + 모르는 키 보존(R-5·M-7, 최상위·중첩 모두).
## 설치되지 않은 모듈의 진행·초안·꾸미기도 그대로 둔다(§12.3 보존 규칙 — 레지스트리를 보지 않는다).
## 개인 항목은 profile.nickname 하나뿐(D-011, REQ-SAFE-905).
## 이 객체를 고치는 쪽은 application 서비스뿐(SM-3) — presentation은 ProgressView로만 본다.

const FORMAT: String = "boko.save"
const SLOT_ID: String = "slot_1"
const DEFAULT_RIG_ID: String = "core.rig.boko"
const EQUIP_SLOTS: Array[String] = ["hat", "outfit", "body_color", "accessory"]   # §11.2 slot
const COINS_MAX: int = 9999999
const NICKNAME_MAX_LENGTH: int = 12
const BEST_STARS_MAX: int = 3
const HINT_LEVEL_MAX: int = 3
const DRAFT_MAX_NODES: int = 300      # §1.5·§12.3 초안 하나의 노드 상한
const DRAFTS_MAX: int = 200           # §12.3 초안 합계 상한(오래된 것부터 버림)
const UI_LIST_MAX: int = 256          # ui_state 목록마다
const MISSION_STATES: Array[String] = ["locked", "available", "accepted", "completed"]   # §8.3
const PROCESS_STAMPS: Array[String] = ["fixed_after_failure", "used_step", "used_hint"]
const INT_MAX: int = 2147483647       # §1.3 int 상한(UnixTime 포함)
const PROGRAM_FORMAT: String = "boko.program"
## (P6-F2 BUG-0085) 선택 키가 틀렸을 때의 경고 코드 — 그 키만 버리거나 고쳐 읽고 저장 나머지는 그대로 받는다(args.field · reason)
const OPTIONAL_REPAIRED: StringName = &"save_optional_repaired"
const TOP_KEYS: Array[String] = ["format", "schema_version", "slot_id", "core_version", "created_at", "updated_at",
		"profile", "character", "wallet", "xp_total", "inventory", "progress", "drafts", "achievements",
		"ui_state", "stats"]

var schema_version: int = CoreInfo.max_schema(FORMAT)
var slot_id: String = SLOT_ID
var core_version: String = CoreInfo.CORE_VERSION
var created_at: int = 0
var updated_at: int = 0
var nickname: String = ""
var rig_id: String = DEFAULT_RIG_ID
var equipped: Dictionary = {"hat": null, "outfit": null, "body_color": null, "accessory": null}
var coins: int = 0
var xp_total: int = 0
var cosmetics_owned: Array = []
var worlds: Dictionary = {}          # world_id → WorldProgress(Dictionary — 알려진 필드 정규화, 모르는 키 보존)
var stages: Dictionary = {}          # stage_id → StageProgress
var missions: Dictionary = {}        # mission_id → MissionProgress
var last_location: Dictionary = {}   # 비면 null로 쓴다
var drafts: Dictionary = {}          # stage_id → {"saved_at": int, "program": boko.program}
var achievements: Dictionary = {}    # achievement_id → {"unlocked_at": int}
var stats: Dictionary = {}           # 값 = int ≥ 0 또는 목록
var ui_state: Dictionary = {}
var _unknown: Dictionary = {}        # 자리("" = 최상위 | "profile" | "character" | "wallet" | "inventory" | "progress") → 모르는 키


## §12.3 기본값의 새 저장. 시각은 인수로(domain은 시계를 쓰지 않는다 — M-3).
static func create_default(now_unix: int) -> SaveData:
	var s := SaveData.new()
	s.created_at = now_unix
	s.updated_at = now_unix
	return s


## ok → value = SaveData. 실패 code = &"save_invalid", args = {"field": 첫 문제 경로, "issues": [{field, code, detail}]}.
## schema_version은 정수 ≥ 1이면 받아 둔다 — 지원 범위·마이그레이션 판정은 SaveMigrator·SaveManager가 한다.
## 경고(Result.warnings): 노드 상한을 넘은 초안 버림(draft_too_large) · 초안 합계 상한으로 버림(draft_trimmed) ·
##   (P6-F2 BUG-0085 — R-5 정신) **선택 키**가 틀림(save_optional_repaired — 그 키만 버리거나 고쳐 읽음, 저장 전체는 받는다):
##   stats.<키> 전부(목록·int ≥ 0이 아니면 버림 · int 상한을 넘는 정수는 상한으로) · progress.worlds.<id>의 선택 필드 module_version_seen(SemVer|null) ·
##   hub_collectibles(id 목록 — 문자열 아닌 원소·중복은 뺌) · hub_collectibles_bonus(bool) · progress.stages.<id>의 선택 필드 coins_collected(id 목록) ·
##   process_stamps(값 목록 밖·중복은 뺌). 필수 필드·옛 규칙(지갑 · XP · 장착 · 별 · 닉네임 …)은 그대로 오류.
static func from_dict(d: Dictionary) -> Result:
	var r := DocFieldReader.new()
	var s := SaveData.new()
	var warnings: Array[BokoError] = []
	var fmt: String = r.string_field(d, "format", "", true, "")
	if d.has("format") and typeof(d["format"]) == TYPE_STRING and fmt != FORMAT:
		r.add("format", "bad_value", "'%s' is not %s" % [fmt, FORMAT])
	s.schema_version = r.int_field(d, "schema_version", "", true, s.schema_version, 1, INT_MAX)
	s.slot_id = r.string_field(d, "slot_id", "", true, SLOT_ID)
	s.core_version = r.string_field(d, "core_version", "", true, CoreInfo.CORE_VERSION)
	if d.has("core_version") and typeof(d["core_version"]) == TYPE_STRING and SemVer.parse(s.core_version) == null:
		r.add("core_version", "bad_value", "not a SemVer")
	s.created_at = r.int_field(d, "created_at", "", true, 0, 0, INT_MAX)
	s.updated_at = r.int_field(d, "updated_at", "", true, 0, 0, INT_MAX)

	var profile: Dictionary = r.dict_field(d, "profile", "", false)
	s.nickname = r.string_field(profile, "nickname", "profile", false, "", NICKNAME_MAX_LENGTH)
	s._unknown["profile"] = _rest(profile, ["nickname"])

	var character: Dictionary = r.dict_field(d, "character", "", true)
	s.rig_id = r.string_field(character, "rig_id", "character", true, DEFAULT_RIG_ID)
	s.equipped = _read_equipped(r, r.dict_field(character, "equipped", "character", true))
	s._unknown["character"] = _rest(character, ["rig_id", "equipped"])

	var wallet: Dictionary = r.dict_field(d, "wallet", "", true)
	s.coins = r.int_field(wallet, "coins", "wallet", true, 0, 0, COINS_MAX)
	s._unknown["wallet"] = _rest(wallet, ["coins"])
	s.xp_total = r.int_field(d, "xp_total", "", true, 0, 0, INT_MAX)

	var inventory: Dictionary = r.dict_field(d, "inventory", "", true)
	s.cosmetics_owned = r.string_list(inventory, "cosmetics_owned", "inventory", true, true)
	s._unknown["inventory"] = _rest(inventory, ["cosmetics_owned"])
	for slot: Variant in s.equipped.keys():
		var item: Variant = s.equipped[slot]
		if item != null and not s.cosmetics_owned.has(item):
			r.add("character.equipped." + String(slot), "not_owned", String(item))

	var progress: Dictionary = r.dict_field(d, "progress", "", true)
	s.worlds = _read_records(r, progress, "worlds", "world", warnings)
	s.stages = _read_records(r, progress, "stages", "stage", warnings)
	s.missions = _read_records(r, progress, "missions", "mission", warnings)
	s.last_location = _read_last_location(r, progress)
	s._unknown["progress"] = _rest(progress, ["worlds", "stages", "missions", "last_location"])

	s.drafts = _read_drafts(r, r.dict_field(d, "drafts", "", true), warnings)
	s.achievements = _read_achievements(r, r.dict_field(d, "achievements", "", true))
	s.stats = _read_stats(r.dict_field(d, "stats", "", true), warnings)
	s.ui_state = _read_ui_state(r, r.dict_field(d, "ui_state", "", false))
	s._unknown[""] = _rest(d, TOP_KEYS)

	if not r.ok():
		return Result.failure(BokoError.make(&"save_invalid", "save data failed validation at '%s'" % r.first_field(),
				"", {"field": r.first_field(), "issues": r.issues}))
	var res := Result.success(s)
	for w: BokoError in warnings:
		res.add_warning(w)
	return res


func to_dict() -> Dictionary:
	var d: Dictionary = _unknown_at("")
	d["format"] = FORMAT
	d["schema_version"] = schema_version
	d["slot_id"] = slot_id
	d["core_version"] = core_version
	d["created_at"] = created_at
	d["updated_at"] = updated_at
	var profile: Dictionary = _unknown_at("profile")
	profile["nickname"] = nickname
	d["profile"] = profile
	var character: Dictionary = _unknown_at("character")
	character["rig_id"] = rig_id
	character["equipped"] = equipped.duplicate(true)
	d["character"] = character
	var wallet: Dictionary = _unknown_at("wallet")
	wallet["coins"] = coins
	d["wallet"] = wallet
	d["xp_total"] = xp_total
	var inventory: Dictionary = _unknown_at("inventory")
	inventory["cosmetics_owned"] = cosmetics_owned.duplicate()
	d["inventory"] = inventory
	var progress: Dictionary = _unknown_at("progress")
	progress["worlds"] = worlds.duplicate(true)
	progress["stages"] = stages.duplicate(true)
	progress["missions"] = missions.duplicate(true)
	progress["last_location"] = null if last_location.is_empty() else last_location.duplicate(true)
	d["progress"] = progress
	d["drafts"] = drafts.duplicate(true)
	d["achievements"] = achievements.duplicate(true)
	d["ui_state"] = ui_state.duplicate(true)
	d["stats"] = stats.duplicate(true)
	return d


## 현재 상태가 §12.3 검증을 통과하는가 — 문제 목록(비면 통과). 쓰기 전 확인용(SaveManager).
func validate() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var r := from_dict(to_dict())
	if r.ok:
		return out
	var issues: Array = r.error.args.get("issues", [])
	for item: Variant in issues:
		if typeof(item) == TYPE_DICTIONARY:
			out.append(item)
	return out


func duplicate_data() -> SaveData:
	var r := from_dict(to_dict())
	if r.ok:
		return r.value
	return null


## 스테이지·미션·월드 기록이 하나라도 있는가(SaveManager.has_progress()).
func has_any_progress() -> bool:
	return not (worlds.is_empty() and stages.is_empty() and missions.is_empty())


## 초안 넣기(§12.3): 프로그램 = `boko.program` Dictionary(편집 원본 to_dict() 결과 — 실행 상태 없음, PRD I-32).
## 노드 > DRAFT_MAX_NODES면 넣지 않음(draft_too_large). 넣은 뒤 합계 > DRAFTS_MAX면 오래된 것(saved_at, 같으면 먼저 넣은 것)부터 버림.
## ok → value = 버린 stage_id 목록(PackedStringArray).
func put_draft(stage_id: String, program: Dictionary, now_unix: int) -> Result:
	if stage_id == "":
		return Result.failure_code(&"draft_bad_stage", "empty stage_id")
	if String(program.get("format", "")) != PROGRAM_FORMAT:
		return Result.failure_code(&"draft_bad_program", "program format is not %s" % PROGRAM_FORMAT)
	var nodes: int = count_program_nodes(program)
	if nodes > DRAFT_MAX_NODES:
		return Result.failure_code(&"draft_too_large", "draft has %d nodes > %d" % [nodes, DRAFT_MAX_NODES], "",
				{"nodes": nodes})
	if drafts.has(stage_id):
		drafts.erase(stage_id)   # 다시 넣어 "가장 최근" 순서가 되게
	drafts[stage_id] = {"saved_at": now_unix, "program": _ints_deep(program)}
	return Result.success(trim_drafts(drafts, DRAFTS_MAX))


## 없음 = {}. 복사본을 돌려준다.
func get_draft_program(stage_id: String) -> Dictionary:
	if not drafts.has(stage_id):
		return {}
	var rec: Variant = drafts[stage_id]
	if typeof(rec) != TYPE_DICTIONARY:
		return {}
	var program: Variant = (rec as Dictionary).get("program", {})
	if typeof(program) != TYPE_DICTIONARY:
		return {}
	return (program as Dictionary).duplicate(true)


## GM-5 — 탐험 모드 재개 위치(마커 이름). stage_id가 비면 키를 두지 않는다(허브로).
func set_last_location(world_id: String, anchor: String, stage_id: String = "") -> void:
	var loc: Dictionary = {"world_id": world_id, "anchor": anchor}
	if stage_id != "":
		loc["stage_id"] = stage_id
	last_location = loc


## boko.program 안의 노드 수(§1.5 — `node_id`를 가진 객체, main·functions·식 노드·슬롯 전부).
static func count_program_nodes(program: Variant) -> int:
	var n: int = 0
	if typeof(program) == TYPE_DICTIONARY:
		var d: Dictionary = program
		if d.has("node_id"):
			n += 1
		for v: Variant in d.values():
			n += count_program_nodes(v)
	elif typeof(program) == TYPE_ARRAY:
		for v: Variant in (program as Array):
			n += count_program_nodes(v)
	return n


## 합계 > max_count면 가장 오래된 초안(saved_at 최소, 같으면 사전 순서상 먼저)부터 지운다. 지운 stage_id 목록.
static func trim_drafts(p_drafts: Dictionary, max_count: int) -> PackedStringArray:
	var removed := PackedStringArray()
	while p_drafts.size() > max_count:
		var oldest_key: Variant = null
		var oldest_t: int = 0
		for k: Variant in p_drafts.keys():
			var rec: Variant = p_drafts[k]
			var t: int = 0
			if typeof(rec) == TYPE_DICTIONARY:
				t = Ids.to_json_int((rec as Dictionary).get("saved_at", 0), 0)
			if oldest_key == null or t < oldest_t:
				oldest_key = k
				oldest_t = t
		p_drafts.erase(oldest_key)
		removed.append(String(oldest_key))
	return removed


## 스키마 필드 경로 전부(개인정보 검사 SD-T07·문서 대조용). 레코드 안 필드는 `progress.stages.*.best_stars` 꼴.
static func schema_field_paths() -> PackedStringArray:
	return PackedStringArray([
		"format", "schema_version", "slot_id", "core_version", "created_at", "updated_at",
		"profile.nickname",
		"character.rig_id", "character.equipped.hat", "character.equipped.outfit", "character.equipped.body_color",
		"character.equipped.accessory",
		"wallet.coins", "xp_total", "inventory.cosmetics_owned",
		"progress.worlds.*.unlocked", "progress.worlds.*.completed", "progress.worlds.*.completed_at",
		"progress.worlds.*.first_entered_at", "progress.worlds.*.module_version_seen", "progress.worlds.*.hub_collectibles",
		"progress.worlds.*.hub_collectibles_bonus",
		"progress.stages.*.completed", "progress.stages.*.best_stars", "progress.stages.*.best_blocks",
		"progress.stages.*.best_commands", "progress.stages.*.attempts", "progress.stages.*.first_cleared_at",
		"progress.stages.*.gems_collected", "progress.stages.*.hints_used_max_level",
		"progress.stages.*.coins_collected", "progress.stages.*.process_stamps",
		"progress.missions.*.state", "progress.missions.*.accepted_at", "progress.missions.*.completed_at",
		"progress.missions.*.current_stage_id", "progress.missions.*.intro_seen",
		"progress.last_location.world_id", "progress.last_location.anchor", "progress.last_location.stage_id",
		"drafts.*.saved_at", "drafts.*.program",
		"achievements.*.unlocked_at",
		"ui_state.seen_blocks", "ui_state.seen_tips", "ui_state.tutorial_done",
		"stats.*",
	])


# ---------------------------------------------------------------- 내부

func _unknown_at(place: String) -> Dictionary:
	var v: Variant = _unknown.get(place, {})
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return (v as Dictionary).duplicate(true)


## known에 없는 키만 깊게 복사(정수 정규화). 모르는 키 보존(R-5).
static func _rest(d: Dictionary, known: Array) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in d.keys():
		if not known.has(k):
			out[k] = _ints_deep(d[k])
	return out


static func _ints_deep(v: Variant) -> Variant:
	return DocFieldReader.normalize_ints(v)


static func _read_equipped(r: DocFieldReader, eq: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for slot: String in EQUIP_SLOTS:
		out[slot] = null
	for k: Variant in eq.keys():
		var v: Variant = eq[k]
		if v != null and typeof(v) != TYPE_STRING:
			r.add("character.equipped." + String(k), "bad_type", "cosmetic_id or null expected")
			continue
		out[k] = v   # 모르는 장착 칸도 보존(앞으로의 호환 — R-5)
	return out


static func _read_records(r: DocFieldReader, progress: Dictionary, key: String, kind: String,
		warnings: Array[BokoError]) -> Dictionary:
	var out: Dictionary = {}
	var src: Dictionary = r.dict_field(progress, key, "progress", true)
	for id: Variant in src.keys():
		var path: String = "progress.%s.%s" % [key, String(id)]
		var rec: Variant = src[id]
		if typeof(rec) != TYPE_DICTIONARY:
			r.add(path, "bad_type", "object expected")
			continue
		match kind:
			"world":
				out[id] = _read_world(r, rec, path, warnings)
			"stage":
				out[id] = _read_stage(r, rec, path, warnings)
			_:
				out[id] = _read_mission(r, rec, path)
	return out


static func _read_world(r: DocFieldReader, rec: Dictionary, path: String, warnings: Array[BokoError]) -> Dictionary:
	var out: Dictionary = _ints_deep(rec)
	out["unlocked"] = r.bool_field(rec, "unlocked", path, false, false)
	out["completed"] = r.bool_field(rec, "completed", path, false, false)
	out["completed_at"] = r.nullable_int(rec, "completed_at", path, 0, INT_MAX)
	out["first_entered_at"] = r.nullable_int(rec, "first_entered_at", path, 0, INT_MAX)
	if rec.has("module_version_seen"):   # (선택) SemVer | null — 틀리면 그 키만 버림(BUG-0085)
		var v: Variant = rec["module_version_seen"]
		if v != null and (typeof(v) != TYPE_STRING or SemVer.parse(String(v)) == null):
			out.erase("module_version_seen")
			_repaired(warnings, path + ".module_version_seen", "dropped (SemVer or null expected)")
		else:
			out["module_version_seen"] = v
	if rec.has("hub_collectibles"):   # (P6-PR — DATA_MODEL §12.3 v0.7.15 선택 필드) 처음 주운 바람방울 id 목록 — 중복 없음
		_put_or_drop(out, "hub_collectibles", _lenient_id_list(rec["hub_collectibles"], path + ".hub_collectibles", warnings))
	if rec.has("hub_collectibles_bonus"):   # (P6-F2 BUG-0081 — 선택 필드) 그 월드 바람방울 보너스를 줬는가(월드마다 한 번). 없으면 false
		if typeof(rec["hub_collectibles_bonus"]) != TYPE_BOOL:
			out.erase("hub_collectibles_bonus")
			_repaired(warnings, path + ".hub_collectibles_bonus", "dropped (bool expected)")
	return out


static func _read_stage(r: DocFieldReader, rec: Dictionary, path: String, warnings: Array[BokoError]) -> Dictionary:
	var out: Dictionary = _ints_deep(rec)
	out["completed"] = r.bool_field(rec, "completed", path, false, false)
	out["best_stars"] = r.int_field(rec, "best_stars", path, false, 0, 0, BEST_STARS_MAX)
	out["best_blocks"] = r.nullable_int(rec, "best_blocks", path, 0, INT_MAX)
	out["best_commands"] = r.nullable_int(rec, "best_commands", path, 0, INT_MAX)
	out["attempts"] = r.int_field(rec, "attempts", path, false, 0, 0, INT_MAX)
	out["first_cleared_at"] = r.nullable_int(rec, "first_cleared_at", path, 0, INT_MAX)
	out["gems_collected"] = r.string_list(rec, "gems_collected", path, false, true)
	out["hints_used_max_level"] = r.int_field(rec, "hints_used_max_level", path, false, 0, 0, HINT_LEVEL_MAX)
	if rec.has("coins_collected"):   # (선택) — 틀리면 그 키만 버리거나 고쳐 읽음(BUG-0085)
		_put_or_drop(out, "coins_collected", _lenient_id_list(rec["coins_collected"], path + ".coins_collected", warnings))
	if rec.has("process_stamps"):    # (선택) 값 목록 밖·중복은 뺌(BUG-0085)
		_put_or_drop(out, "process_stamps", _lenient_id_list(rec["process_stamps"], path + ".process_stamps", warnings, PROCESS_STAMPS))
	return out


## (P6-F2 BUG-0085) 선택 id 목록 관대한 읽기: 목록이 아니면 null(= 그 키를 버림). 목록이면 문자열(allowed가 있으면 그 안의 값)만, 같은 값은 한 번 —
## 무엇이든 뺐으면 경고 하나(save_optional_repaired)
static func _lenient_id_list(v: Variant, field: String, warnings: Array[BokoError], allowed: Array = []) -> Variant:
	if typeof(v) != TYPE_ARRAY:
		_repaired(warnings, field, "dropped (list expected)")
		return null
	var out: Array = []
	var removed: int = 0
	for item: Variant in (v as Array):
		if typeof(item) != TYPE_STRING or (not allowed.is_empty() and not allowed.has(item)) or out.has(item):
			removed += 1
			continue
		out.append(item)
	if removed > 0:
		_repaired(warnings, field, "repaired (%d bad or duplicate entries removed)" % removed)
	return out


static func _put_or_drop(out: Dictionary, key: String, value: Variant) -> void:
	if value == null:
		out.erase(key)
	else:
		out[key] = value


static func _repaired(warnings: Array[BokoError], field: String, what: String) -> void:
	warnings.append(BokoError.make(OPTIONAL_REPAIRED, "optional save field '%s' %s — the rest of the save is kept" % [field, what], "",
			{"field": field, "reason": what}))


static func _read_mission(r: DocFieldReader, rec: Dictionary, path: String) -> Dictionary:
	var out: Dictionary = _ints_deep(rec)
	out["state"] = r.enum_field(rec, "state", path, false, "locked", MISSION_STATES)
	out["accepted_at"] = r.nullable_int(rec, "accepted_at", path, 0, INT_MAX)
	out["completed_at"] = r.nullable_int(rec, "completed_at", path, 0, INT_MAX)
	out["current_stage_id"] = r.nullable_string(rec, "current_stage_id", path)
	out["intro_seen"] = r.bool_field(rec, "intro_seen", path, false, false)
	return out


static func _read_last_location(r: DocFieldReader, progress: Dictionary) -> Dictionary:
	if not progress.has("last_location") or progress["last_location"] == null:
		return {}
	var v: Variant = progress["last_location"]
	if typeof(v) != TYPE_DICTIONARY:
		r.add("progress.last_location", "bad_type", "object or null expected")
		return {}
	var rec: Dictionary = v
	var path := "progress.last_location"
	var out: Dictionary = _ints_deep(rec)
	out["world_id"] = r.string_field(rec, "world_id", path, true, "")
	out["anchor"] = r.string_field(rec, "anchor", path, true, "")
	if rec.has("stage_id"):
		out["stage_id"] = r.nullable_string(rec, "stage_id", path)
	return out


static func _read_drafts(r: DocFieldReader, src: Dictionary, warnings: Array[BokoError]) -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in src.keys():
		var path: String = "drafts." + String(id)
		var v: Variant = src[id]
		if typeof(v) != TYPE_DICTIONARY:
			r.add(path, "bad_type", "object expected")
			continue
		var rec: Dictionary = v
		var saved_at: int = r.int_field(rec, "saved_at", path, true, 0, 0, INT_MAX)
		var program: Dictionary = r.dict_field(rec, "program", path, true)
		if (rec.has("program") and typeof(rec["program"]) == TYPE_DICTIONARY
				and String(program.get("format", "")) != PROGRAM_FORMAT):
			r.add(path + ".program.format", "bad_value", "not %s" % PROGRAM_FORMAT)
			continue
		var nodes: int = count_program_nodes(program)
		if nodes > DRAFT_MAX_NODES:
			warnings.append(BokoError.make(&"draft_too_large", "draft dropped: %d nodes > %d" % [nodes, DRAFT_MAX_NODES],
					"", {"stage_id": String(id), "nodes": nodes}))
			continue
		var draft: Dictionary = _ints_deep(rec)
		draft["saved_at"] = saved_at
		draft["program"] = _ints_deep(program)
		out[id] = draft
	for removed: String in trim_drafts(out, DRAFTS_MAX):
		warnings.append(BokoError.make(&"draft_trimmed", "oldest draft dropped (limit %d)" % DRAFTS_MAX, "",
				{"stage_id": removed}))
	return out


static func _read_achievements(r: DocFieldReader, src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in src.keys():
		var path: String = "achievements." + String(id)
		var v: Variant = src[id]
		if typeof(v) != TYPE_DICTIONARY:
			r.add(path, "bad_type", "object expected")
			continue
		var rec: Dictionary = v
		var out_rec: Dictionary = _ints_deep(rec)
		out_rec["unlocked_at"] = r.int_field(rec, "unlocked_at", path, true, 0, 0, INT_MAX)
		out[id] = out_rec
	return out


## stats(업적 계산용 누적 통계 — 키마다 선택): 값 = int ≥ 0 또는 목록. (P6-F2 BUG-0085) 틀린 값은 그 키만 버린다(음수 · 소수 · 글 · bool · 객체 · null)
## + 경고. int 상한(INT_MAX)을 넘는 정수 값은 상한으로 고쳐 읽는다(+ 경고) — 그 뒤 쓰기가 막히지 않게
static func _read_stats(src: Dictionary, warnings: Array[BokoError]) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in src.keys():
		var path: String = "stats." + String(k)
		var v: Variant = src[k]
		var t: int = typeof(v)
		if t == TYPE_ARRAY:
			out[k] = _ints_deep(v)
		elif Ids.is_json_int(v):
			var i: int = Ids.to_json_int(v)
			if i < 0:
				_repaired(warnings, path, "dropped (int >= 0 expected)")
				continue
			out[k] = i
		elif (t == TYPE_INT and int(v) > INT_MAX) or (t == TYPE_FLOAT and float(v) == floor(float(v)) and float(v) > float(INT_MAX)):
			out[k] = INT_MAX
			_repaired(warnings, path, "clamped to %d" % INT_MAX)
		else:
			_repaired(warnings, path, "dropped (int >= 0 or list expected)")
	return out


static func _read_ui_state(r: DocFieldReader, src: Dictionary) -> Dictionary:
	var out: Dictionary = _ints_deep(src)
	if src.has("seen_blocks"):
		out["seen_blocks"] = r.string_list(src, "seen_blocks", "ui_state", false, true, UI_LIST_MAX)
	if src.has("seen_tips"):
		out["seen_tips"] = r.string_list(src, "seen_tips", "ui_state", false, true, UI_LIST_MAX)
	if src.has("tutorial_done"):
		out["tutorial_done"] = r.bool_field(src, "tutorial_done", "ui_state", false, false)
	return out
