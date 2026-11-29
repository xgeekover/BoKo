class_name ProgressSnapshot
extends RefCounted
## 저장 진행의 읽기 전용 사진 — WorldManager·StageManager·GameManager가 P1 골격에서 쓰는 몇 가지 질의만.
## [P1-D 임시 다리 — N-D01] 정본은 `SaveManager.get_progress_view() -> ProgressView`(§5.14.7)인데 ProgressView의 필드·메서드는
## P1-B 몫이라 아직 정해지지 않았다. 그래서 계약에 이미 있는 `SaveManager.get_data().to_dict()`(boko.save, DATA_MODEL §12.3
## 필드 표가 정본)만 읽는다 — 저장을 고치지 않는다(SM-3). 병합 뒤 ProgressView API가 정해지면 이 클래스 안만 바꾼다.
## 숫자는 JSON 왕복일 수 있어 float일 수도 있다 → Ids.to_json_int.

var _d: Dictionary = {}


static func from_save(save: SaveManager) -> ProgressSnapshot:
	var s := ProgressSnapshot.new()
	if save == null:
		return s
	var data: SaveData = save.get_data()
	if data != null:
		s._d = data.to_dict()
	return s


static func from_dict(save_dict: Dictionary) -> ProgressSnapshot:
	var s := ProgressSnapshot.new()
	s._d = save_dict.duplicate(true)
	return s


func _section(path: Array[String]) -> Dictionary:
	var cur: Variant = _d
	for key: String in path:
		if typeof(cur) != TYPE_DICTIONARY:
			return {}
		cur = (cur as Dictionary).get(key, null)
	return cur if typeof(cur) == TYPE_DICTIONARY else {}


func _world(world_id: StringName) -> Dictionary:
	var worlds: Dictionary = _section(["progress", "worlds"])
	var w: Variant = worlds.get(String(world_id), null)
	return w if typeof(w) == TYPE_DICTIONARY else {}


func _stage(stage_id: StringName) -> Dictionary:
	var stages: Dictionary = _section(["progress", "stages"])
	var s: Variant = stages.get(String(stage_id), null)
	return s if typeof(s) == TYPE_DICTIONARY else {}


func has_world_record(world_id: StringName) -> bool:
	return not _world(world_id).is_empty()


## SV-4: 한 번 열린 월드는 닫히지 않는다(progress.worlds[id].unlocked)
func world_unlocked(world_id: StringName) -> bool:
	return _world(world_id).get("unlocked", false) == true


func world_completed(world_id: StringName) -> bool:
	return _world(world_id).get("completed", false) == true


func stage_completed(stage_id: StringName) -> bool:
	return _stage(stage_id).get("completed", false) == true


func stage_best_stars(stage_id: StringName) -> int:
	return clampi(Ids.to_json_int(_stage(stage_id).get("best_stars", 0)), 0, 3)


## Stop 제외 시도 수(DATA_MODEL §10.9)
func stage_attempts(stage_id: StringName) -> int:
	return maxi(Ids.to_json_int(_stage(stage_id).get("attempts", 0)), 0)


## progress.last_location → {world_id, anchor, stage_id}(StringName). 없으면 {}
func last_location() -> Dictionary:
	var progress: Dictionary = _section(["progress"])
	var loc: Variant = progress.get("last_location", null)
	if typeof(loc) != TYPE_DICTIONARY:
		return {}
	var l: Dictionary = loc
	var wid: Variant = l.get("world_id", "")
	if typeof(wid) != TYPE_STRING or String(wid).is_empty():
		return {}
	var anchor: Variant = l.get("anchor", "")
	var sid: Variant = l.get("stage_id", "")
	return {
		"world_id": StringName(wid),
		"anchor": StringName(anchor) if typeof(anchor) == TYPE_STRING else &"",
		"stage_id": StringName(sid) if typeof(sid) == TYPE_STRING else &"",
	}


## ui_state.tutorial_done(DATA_MODEL §12.3) — is_first_run()의 둘째 조건
func tutorial_done() -> bool:
	return _section(["ui_state"]).get("tutorial_done", false) == true
