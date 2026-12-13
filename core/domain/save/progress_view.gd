class_name ProgressView
extends RefCounted
## 저장 진행의 읽기 전용 보기(ARCHITECTURE §5.14.7 get_progress_view(), MODULE_SYSTEM §5.5 UnlockContext.progress).
## domain에 둔다 — UnlockContext(domain/progression)가 필드로 쓰므로. 읽기 질의만 있고 고치는 메서드는 없다(SM-3).
## 돌려주는 목록·사전은 복사본이다(받는 쪽이 고쳐도 저장이 바뀌지 않는다).
## 주인 없는 기록(설치에 없는 모듈의 기록)도 그대로 센다 — 별·XP 같은 총계가 줄어 보이지 않게(MODULE_SYSTEM SV-3).
## world_id = 모듈 ID(DATA_MODEL §12.2 — progress.worlds 키), 스테이지·미션 NsId의 네임스페이스가 그 월드.

var _data: SaveData


func _init(data: SaveData = null) -> void:
	_data = data if data != null else SaveData.new()


func has_progress() -> bool:
	return _data.has_any_progress()


func get_coins() -> int:
	return _data.coins


func get_xp_total() -> int:
	return _data.xp_total


func get_nickname() -> String:
	return _data.nickname


# --- 월드 ---
func get_world_ids() -> PackedStringArray:
	return _keys(_data.worlds)


func has_world_record(world_id: StringName) -> bool:
	return _data.worlds.has(String(world_id))


func is_world_unlocked(world_id: StringName) -> bool:
	return bool(_record(_data.worlds, world_id).get("unlocked", false))


func is_world_completed(world_id: StringName) -> bool:
	return bool(_record(_data.worlds, world_id).get("completed", false))


func get_world_record(world_id: StringName) -> Dictionary:
	return _record(_data.worlds, world_id).duplicate(true)


# --- 스테이지 ---
func get_stage_ids() -> PackedStringArray:
	return _keys(_data.stages)


func has_stage_record(stage_id: StringName) -> bool:
	return _data.stages.has(String(stage_id))


func is_stage_completed(stage_id: StringName) -> bool:
	return bool(_record(_data.stages, stage_id).get("completed", false))


func get_stage_best_stars(stage_id: StringName) -> int:
	return Ids.to_json_int(_record(_data.stages, stage_id).get("best_stars", 0), 0)


func get_stage_record(stage_id: StringName) -> Dictionary:
	return _record(_data.stages, stage_id).duplicate(true)


## Stop 제외 시도 수(DATA_MODEL §10.9·§12.3 progress.stages[id].attempts). 기록이 없으면 0.
## [Phase 1 수정 라운드 F-06 — P1-D 임시 다리 ProgressSnapshot의 stage_attempts를 옮김(StageManager가 AttemptInfo에 씀)]
func get_stage_attempts(stage_id: StringName) -> int:
	return maxi(Ids.to_json_int(_record(_data.stages, stage_id).get("attempts", 0), 0), 0)


## 그 월드(네임스페이스) 스테이지들의 best_stars 합(주인 없는 기록 포함).
func stars_in_world(world_id: StringName) -> int:
	var total: int = 0
	for id: String in _keys(_data.stages):
		if Ids.namespace_of(id) == String(world_id):
			total += get_stage_best_stars(StringName(id))
	return total


func stages_completed_in_world(world_id: StringName) -> int:
	var n: int = 0
	for id: String in _keys(_data.stages):
		if Ids.namespace_of(id) == String(world_id) and is_stage_completed(StringName(id)):
			n += 1
	return n


## 모든 스테이지 기록의 best_stars 합(SV-3 — 주인 없는 기록 포함, 잠금 조건 stars_total_at_least).
func total_stars() -> int:
	var total: int = 0
	for id: String in _keys(_data.stages):
		total += get_stage_best_stars(StringName(id))
	return total


# --- 미션 ---
func get_mission_ids() -> PackedStringArray:
	return _keys(_data.missions)


## 기록이 없으면 &""(= 아직 저장에 상태 없음 — 잠금 판정은 UnlockEvaluator).
func get_mission_state(mission_id: StringName) -> StringName:
	return StringName(String(_record(_data.missions, mission_id).get("state", "")))


func is_mission_completed(mission_id: StringName) -> bool:
	return get_mission_state(mission_id) == &"completed"


func get_mission_record(mission_id: StringName) -> Dictionary:
	return _record(_data.missions, mission_id).duplicate(true)


# --- 보상·꾸미기·업적 ---
func owns_cosmetic(cosmetic_id: StringName) -> bool:
	return _data.cosmetics_owned.has(String(cosmetic_id))


func get_cosmetics_owned() -> PackedStringArray:
	var out := PackedStringArray()
	for id: Variant in _data.cosmetics_owned:
		out.append(String(id))
	return out


## 장착 칸(hat·outfit·body_color·accessory)의 cosmetic_id, 비었으면 "".
func get_equipped(slot: StringName) -> String:
	var v: Variant = _data.equipped.get(String(slot), null)
	return "" if v == null else String(v)


func has_achievement(achievement_id: StringName) -> bool:
	return _data.achievements.has(String(achievement_id))


func get_achievement_ids() -> PackedStringArray:
	return _keys(_data.achievements)


## (P6-I0 CR-CS-5) 업적을 얻은 시각(저장 achievements[id].unlocked_at — 유닉스 초). 없거나 꼴이 틀리면 0
func get_achievement_unlocked_at(achievement_id: StringName) -> int:
	var rec: Variant = _data.achievements.get(String(achievement_id), null)
	if typeof(rec) != TYPE_DICTIONARY:
		return 0
	return maxi(0, Ids.to_json_int((rec as Dictionary).get("unlocked_at", 0), 0))


## stats의 정수 값(없거나 목록이면 0).
func get_stat(key: StringName) -> int:
	var v: Variant = _data.stats.get(String(key), 0)
	return Ids.to_json_int(v, 0)


## (P6-PR) stats의 목록 값(blocks_succeeded_with — DATA_MODEL §12.3). 없거나 목록이 아니면 빈 목록. 문자열 원소만
func get_stat_list(key: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	var v: Variant = _data.stats.get(String(key), null)
	if typeof(v) == TYPE_ARRAY:
		for x: Variant in (v as Array):
			if typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME:
				out.append(String(x))
	return out


## (P6-PR) 그 월드에서 처음 주운 바람방울 id(progress.worlds[id].hub_collectibles — DATA_MODEL §8.2.2·§12.3). 없으면 빈 목록
func get_hub_collectibles(world_id: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	var v: Variant = _record(_data.worlds, world_id).get("hub_collectibles", null)
	if typeof(v) == TYPE_ARRAY:
		for x: Variant in (v as Array):
			if typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME:
				out.append(String(x))
	return out


func has_hub_collectible(world_id: StringName, collectible_id: StringName) -> bool:
	return get_hub_collectibles(world_id).has(String(collectible_id))


# --- 재개·초안 ---
## {world_id, anchor, stage_id?} 복사본, 없으면 {}.
func get_last_location() -> Dictionary:
	return _data.last_location.duplicate(true)


func has_draft(stage_id: StringName) -> bool:
	return _data.drafts.has(String(stage_id))


func get_ui_state() -> Dictionary:
	return _data.ui_state.duplicate(true)


## ui_state.tutorial_done(DATA_MODEL §12.3) — GameManager.is_first_run()의 둘째 조건. [F-06 — ProgressSnapshot.tutorial_done을 옮김]
func is_tutorial_done() -> bool:
	return _data.ui_state.get("tutorial_done", false) == true


# ---------------------------------------------------------------- 내부

static func _keys(d: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in d.keys():
		out.append(String(k))
	return out


static func _record(d: Dictionary, id: StringName) -> Dictionary:
	var v: Variant = d.get(String(id), {})
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return v
