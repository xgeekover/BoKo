class_name MissionService
extends RefCounted
## 미션 서비스(ARCHITECTURE §5.14.10 — Queen D-074 단계 0 목록 3) — P4-A 구현.
## 미션 상태 기계(DATA_MODEL §8.3 locked → available → accepted → completed)와 NPC·스테이지·허브 앵커 질의. 미션 상태를 바꾸는 유일한 길(R-19·PS-1).
## 잠금 판정 = UnlockEvaluator.mission_status(unlock이 없으면 "첫 스테이지가 열리면 열림" — GAME_DESIGN §7.1). 저장 기록이 없는 미션은
## 질의마다 계산한 상태(locked·available)로 보인다 — 기록은 수락·대사 확인·스테이지 완료 때만 쓴다.
## 저장: accept = save_now(&"mission_accept")(ARCHITECTURE §6.5 저장 시점 "미션 수락"), mark_intro_seen = mark_dirty,
## on_stage_completed = 쓰지 않음(평가 사슬이 뒤에서 save_now(&"stage_success")). 불러오기 전(SM-10)에는 바꾸지 않는다.
## registry·save가 null인 조립(P1 단위 시험)에서도 질의는 빈 값으로 안전하다.
## 시각(accepted_at·completed_at): 생성자 마지막 **선택 인수** clock(ClockPort — 정본 §5.14.10에 없는 더하기, PHASE4_NOTES_A CR-A1 기록 요청).
## 없으면(null — P1 시험의 4인수 조립) 시각 칸은 null(DATA_MODEL §12.3 nullable). 조립 루트는 넣는다.

## npc_indicator 값(GAME_DESIGN §4 NPC 표식 · WF-04 — 기호·색은 화면 몫, Queen D-075 CR-S8)
const INDICATORS: Array[StringName] = [&"", &"new", &"in_progress", &"done"]
const LOG_CATEGORY: StringName = &"save"

var _registry: WorldRegistry = null
var _save: SaveManager = null
var _events: EventManager = null
var _logger: BokoLog = null
var _clock: ClockPort = null


func _init(registry: WorldRegistry, save: SaveManager, events: EventManager, logger: BokoLog, clock: ClockPort = null) -> void:
	_registry = registry
	_save = save
	_events = events
	_logger = logger
	_clock = clock


## NPC가 지금 줄 미션(world.json missions 순서에서 그 NPC의 첫 미완료 미션, 모두 완료면 마지막 완료 미션). 미션 없는 NPC = state none.
## 미등록 NPC·레지스트리 없음 = state none인 오퍼(null 아님)
func get_offer(npc_id: StringName) -> MissionOffer:
	var o := MissionOffer.new()
	o.npc_id = npc_id
	if _registry == null or _registry.get_npc(npc_id) == null:
		return o
	var view: ProgressView = _view()
	var mine: Array[MissionDefinition] = []
	for m: MissionDefinition in _registry.list_missions(WorldRegistry.owner_of(npc_id)):
		if m.npc_id == npc_id:
			mine.append(m)
	if mine.is_empty():
		return o
	var pick: MissionDefinition = null
	for m2: MissionDefinition in mine:
		if not view.is_mission_completed(m2.mission_id):
			pick = m2
			break
	if pick == null:
		pick = mine[mine.size() - 1]
	o.mission = pick
	o.state = mission_state(pick.mission_id)
	match o.state:
		&"accepted":
			o.next_stage_id = _first_incomplete(pick, view)
		&"available", &"completed":
			o.next_stage_id = pick.stage_ids[0] if not pick.stage_ids.is_empty() else &""
		&"locked":
			o.unlock = UnlockEvaluator.mission_status(pick.mission_id, _context(view))
	return o


## NPC 머리 위 표시: &"new"(수락 전 열린 미션) · &"in_progress"(수락한 미션) · &"done"(모두 완료 — 잡담만) · &""(줄 미션 없음·잠김)
func npc_indicator(npc_id: StringName) -> StringName:
	var o: MissionOffer = get_offer(npc_id)
	match o.state:
		&"available":
			return &"new"
		&"accepted":
			return &"in_progress"
		&"completed":
			return &"done"
	return &""


## 미션 수락(available → accepted, accepted_at·current_stage_id = 첫 미완료 스테이지) + 저장(save_now — §6.5 "미션 수락").
## 이미 accepted·completed면 ok(그대로, 쓰기 없음). 실패 code: &"mission_unknown" | &"mission_locked" | &"save_unavailable"(불러오기 전 — 보조)
func accept(mission_id: StringName) -> Result:
	var m: MissionDefinition = _registry.get_mission(mission_id) if _registry != null else null
	if m == null:
		return Result.failure_code(&"mission_unknown", "mission is not registered", "", {"mission_id": String(mission_id)})
	var data: SaveData = _data()
	if data == null:
		return Result.failure_code(&"save_unavailable", "progress is not loaded", "", {"api": "accept"})
	var state: StringName = mission_state(mission_id)
	if state == &"accepted" or state == &"completed":
		return Result.success(null)
	if state == &"locked":
		return Result.failure_code(&"mission_locked", "mission is locked", "", {"mission_id": String(mission_id)})
	var rec: Dictionary = _record(data, mission_id)
	rec["state"] = "accepted"
	rec["accepted_at"] = _now()
	var first: StringName = _first_incomplete(m, ProgressView.new(data))
	rec["current_stage_id"] = String(first) if first != &"" else null
	data.missions[String(mission_id)] = rec
	_save.save_now(&"mission_accept")
	_changed(mission_id)
	_log_info("mission accepted", {"mission_id": String(mission_id)})
	return Result.success(null)


## 미션 첫 대사(intro_keys)를 본 기록(progress.missions.<id>.intro_seen) — 다음부터 대사 없이 미션 패널로. 기록이 없으면 지금 상태로 만든다
func mark_intro_seen(mission_id: StringName) -> void:
	var data: SaveData = _data()
	if data == null or _registry == null or _registry.get_mission(mission_id) == null:
		return
	var rec: Dictionary = _record(data, mission_id)
	if bool(rec.get("intro_seen", false)):
		return
	rec["intro_seen"] = true
	data.missions[String(mission_id)] = rec
	_save.mark_dirty(&"mission_intro")


## 평가 사슬(ST-1)이 성공 뒤 1회(apply_success 다음 — 그 스테이지는 이미 완료로 기록돼 있다): 미션의 stage_ids가 모두 완료면
## completed·completed_at(current_stage_id 비움), 아니면 accepted(수락 없이 스테이지 선택으로 들어와 깬 경우도 — accepted_at이 없으면 지금)·
## current_stage_id = 다음 미완료. 이미 completed면 그대로(다시 해도 내려가지 않음 — IT-SM-07). 쓰기는 부르는 쪽.
## (P4-FH RA-08 — DATA_MODEL §8.3 locked → available → accepted → completed) 지금 **잠긴**(locked — 미션 unlock 미충족) 미션은 스테이지를 깨도
## 진행하지 않는다(기록 없음 — 스테이지 완료 기록은 평가 사슬이 따로 남긴다). 조건이 채워지면 그때 available(질의 계산)
func on_stage_completed(stage_id: StringName) -> void:
	var data: SaveData = _data()
	var m: MissionDefinition = mission_for_stage(stage_id)
	if data == null or m == null:
		return
	var rec: Dictionary = _record(data, m.mission_id)
	if String(rec.get("state", "")) == "completed":
		return
	if mission_state(m.mission_id) == &"locked":
		return
	var view := ProgressView.new(data)
	var next: StringName = _first_incomplete(m, view)
	if next == &"":
		rec["state"] = "completed"
		rec["completed_at"] = _now()
		rec["current_stage_id"] = null
		if rec.get("accepted_at", null) == null:
			rec["accepted_at"] = rec["completed_at"]
		_log_info("mission completed", {"mission_id": String(m.mission_id)})
	else:
		rec["state"] = "accepted"
		if rec.get("accepted_at", null) == null:
			rec["accepted_at"] = _now()
		rec["current_stage_id"] = String(next)
	data.missions[String(m.mission_id)] = rec


## 스테이지가 속한 미션(WorldRegistry.get_mission_for_stage와 같은 값). 없으면 null
func mission_for_stage(stage_id: StringName) -> MissionDefinition:
	return _registry.get_mission_for_stage(stage_id) if _registry != null else null


## 같은 미션의 다음 스테이지(T10 「다음」 — mission.stage_ids 순서). 마지막·미션 없음 = &""
func next_stage_in_mission(stage_id: StringName) -> StringName:
	var m: MissionDefinition = mission_for_stage(stage_id)
	if m == null:
		return &""
	var i: int = m.stage_ids.find(stage_id)
	if i < 0 or i + 1 >= m.stage_ids.size():
		return &""
	return m.stage_ids[i + 1]


## 스테이지 미션을 준 NPC의 허브 마커(world.json npcs[].hub_anchor — T10 미션 끝 허브 복귀·last_location.anchor). 없으면 &""
func hub_anchor_for_stage(stage_id: StringName) -> StringName:
	var m: MissionDefinition = mission_for_stage(stage_id)
	if m == null:
		return &""
	var npc: NpcDefinition = _registry.get_npc(m.npc_id)
	return StringName(npc.hub_anchor) if npc != null else &""


## 미션 하나의 지금 상태(정본에 없는 보조 — 미션 패널·시험): 저장 기록(accepted·completed — available 기록도 잠금 재평가 없이 열림)
## 또는 계산(UnlockEvaluator.mission_status → available·locked). 미등록 = &"none"
func mission_state(mission_id: StringName) -> StringName:
	if _registry == null or _registry.get_mission(mission_id) == null:
		return &"none"
	var view: ProgressView = _view()
	var saved: StringName = view.get_mission_state(mission_id)
	if saved == &"accepted" or saved == &"completed":
		return saved
	return &"available" if UnlockEvaluator.mission_status(mission_id, _context(view)).unlocked else &"locked"


# ------------------------------------------------------------------------------------------------
func _data() -> SaveData:
	return _save.get_data() if _save != null else null


func _view() -> ProgressView:
	return _save.get_progress_view() if _save != null else ProgressView.new()


func _context(view: ProgressView) -> UnlockContext:
	return UnlockEvaluator.make_context(view, _registry)


## 시각(UnixTime) — 시계가 없으면 null(DATA_MODEL §12.3 nullable 칸)
func _now() -> Variant:
	if _clock == null:
		return null
	return _clock.unix_now()


static func _first_incomplete(m: MissionDefinition, view: ProgressView) -> StringName:
	for sid: StringName in m.stage_ids:
		if not view.is_stage_completed(sid):
			return sid
	return &""


## 저장 기록 사본(DATA_MODEL §12.3 MissionProgress 정규 칸). 없으면 지금 계산한 상태로 새 기록
func _record(data: SaveData, mission_id: StringName) -> Dictionary:
	var src: Variant = data.missions.get(String(mission_id), null)
	var rec: Dictionary = (src as Dictionary).duplicate(true) if typeof(src) == TYPE_DICTIONARY else {}
	if not rec.has("state"):
		var st: StringName = mission_state(mission_id)
		rec["state"] = String(st) if st == &"available" or st == &"locked" else "locked"
	for k: String in ["accepted_at", "completed_at", "current_stage_id"]:
		if not rec.has(k):
			rec[k] = null
	if not rec.has("intro_seen"):
		rec["intro_seen"] = false
	return rec


func _changed(mission_id: StringName) -> void:
	if _events == null:
		return
	var c := ProgressChange.new()
	c.kind = &"mission"
	c.id = mission_id
	c.world_id = WorldRegistry.owner_of(mission_id)
	_events.progress_changed.emit(c)


func _log_info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)
