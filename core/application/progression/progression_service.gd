class_name ProgressionService
extends RefCounted
## 진행·보상 반영 서비스(ARCHITECTURE §5.14.10 — Queen D-074 단계 0 목록 3 · D-075 CR-S1) — P4-A 구현.
## 저장(SaveManager)의 진행을 바꾸는 application 길(SM-3·PS-1) — 화면·HookHost는 이 API(와 MissionService)로만 진행을 바꾼다(R-19).
## 저장 쓰기 시점은 부르는 쪽: 평가 사슬(StageOutcomeService)은 apply_success 뒤 save_now(&"stage_success"), record_attempt 뒤 mark_dirty.
## 이 서비스의 그 밖 쓰기(별명·첫 진입·한 번만 보기·실행 수)는 스스로 mark_dirty(디바운스 — ARCHITECTURE §6.5 저장 시점 표 밖).
## 불러오기 전(SaveManager.get_data() == null — SM-10)에는 아무것도 바꾸지 않는다(질의는 빈 진행).
## 이벤트: apply_success는 보내지 않는다 — 평가 사슬이 저장 뒤 reward_granted·progress_changed를 보낸다(§6.5 시퀀스).

const LOG_CATEGORY: StringName = &"save"
const SEEN_KINDS: Dictionary = {&"block": "seen_blocks", &"tip": "seen_tips"}

var _save: SaveManager = null
var _registry: WorldRegistry = null
var _rewards: RewardTable = null
var _xp: XpTable = null
var _events: EventManager = null
var _clock: ClockPort = null
var _logger: BokoLog = null


func _init(save: SaveManager, registry: WorldRegistry, rewards: RewardTable, xp: XpTable, events: EventManager,
		clock: ClockPort, logger: BokoLog) -> void:
	_save = save
	_registry = registry
	_rewards = rewards
	_xp = xp
	_events = events
	_clock = clock
	_logger = logger


## 보상 계산 입력(Queen D-075 CR-S1 — U-AR-27 해소): 이 결과를 반영하기 **전** 진행의 사본(SaveData.duplicate_data — 계산 뒤 반영이
## 입력을 바꾸지 않게)·RewardTable·XpTable·그 스테이지의 미션·월드(WorldRegistry)·업적 정의(P4 = 모듈 정의분 — WorldRegistry.get_achievement,
## Q-P4-10)를 묶는다. 평가 사슬(StageOutcomeService)이 RewardCalculator 앞에서 부른다.
func reward_input(stage: StageDefinition, result: StageResult) -> RewardInput:
	var i := RewardInput.new()
	i.stage = stage
	i.result = result
	i.progress = _snapshot()
	i.table = _rewards
	i.xp_table = _xp
	i.registry = _registry
	var sid: StringName = _stage_id(stage, result)
	if _registry != null and sid != &"":
		i.mission = _registry.get_mission_for_stage(sid)
		i.world = _registry.get_world(_registry.get_stage_world_id(sid))
		if i.world != null and i.world.world != null:
			for aid: StringName in i.world.world.achievement_ids:
				var a: AchievementDefinition = _registry.get_achievement(aid)
				if a != null:
					i.achievements.append(a)
	return i


## 성공 반영(평가 사슬 ST-1 — RewardCalculator 뒤 1회): 최고 기록(best_stars는 내려가지 않음 — F9)·attempts·지갑·XP·꾸미기·업적·
## 스테이지 코인 엔티티(grant.new_coin_entities)·통계·도장·월드 완료·잠금 해제 기록(SV-4)을 저장 메모리에 적용한다(쓰기는 부르는 쪽).
func apply_success(stage: StageDefinition, result: StageResult, grant: RewardGrant) -> void:
	var data: SaveData = _data()
	if data == null or result == null:
		return
	var sid: String = String(_stage_id(stage, result))
	if sid.is_empty():
		return
	var deltas: Dictionary = RewardCalculator.success_stat_deltas(ProgressView.new(data), result)
	var now: int = _now()
	var rec: Dictionary = _stage_record(data, sid)
	var first: bool = not bool(rec["completed"])
	rec["completed"] = true
	rec["best_stars"] = clampi(maxi(int(rec["best_stars"]), result.stars), 0, SaveData.BEST_STARS_MAX)
	rec["best_blocks"] = _min_or(rec["best_blocks"], result.blocks_used)
	rec["best_commands"] = _min_or(rec["best_commands"], result.commands_executed)
	rec["attempts"] = int(rec["attempts"]) + 1
	if first and rec["first_cleared_at"] == null:
		rec["first_cleared_at"] = now
	rec["hints_used_max_level"] = clampi(maxi(int(rec["hints_used_max_level"]), result.hints_used_max_level), 0,
			SaveData.HINT_LEVEL_MAX)
	if grant != null and not grant.new_coin_entities.is_empty():
		var coins: Array = _list(rec.get("coins_collected", []))
		for cid: String in grant.new_coin_entities:
			if not coins.has(cid):
				coins.append(cid)
		rec["coins_collected"] = coins
	var stamps: Array = _list(rec.get("process_stamps", []))
	_add_unique(stamps, "fixed_after_failure", result.fixed_after_failure)
	_add_unique(stamps, "used_step", result.step_mode_used)
	_add_unique(stamps, "used_hint", result.hints_used_max_level > 0)
	if not stamps.is_empty() or rec.has("process_stamps"):
		rec["process_stamps"] = stamps
	data.stages[sid] = rec
	for k: String in deltas.keys():
		if int(deltas[k]) > 0:
			_add_stat(data, k, int(deltas[k]))
	if grant != null:
		data.coins = clampi(data.coins + grant.coins, 0, SaveData.COINS_MAX)
		data.xp_total = maxi(0, data.xp_total + grant.xp)
		for it: String in grant.items:
			if not data.cosmetics_owned.has(it):
				data.cosmetics_owned.append(it)
		for aid: String in grant.achievements:
			if not data.achievements.has(aid):
				data.achievements[aid] = {"unlocked_at": now}
		for wid: Variant in (grant.unlocked.get(&"worlds", []) as Array):
			_world_record_set(data, String(wid), "unlocked", true)
	# 이 스테이지의 월드: 들어와 있으니 열림 기록(SV-4) + completion 처음 충족이면 완료 기록
	var world_id: String = _world_of(sid)
	if not world_id.is_empty():
		_world_record_set(data, world_id, "unlocked", true)
		var w: RegisteredWorld = _registry.get_world(StringName(world_id)) if _registry != null else null
		var wrec: Dictionary = data.worlds.get(world_id, {})
		if w != null and not bool(wrec.get("completed", false)) and _world_completed_now(w, data):
			_world_record_set(data, world_id, "completed", true)
			_world_record_set(data, world_id, "completed_at", now)
	_log_info("stage success applied", {"stage_id": sid, "stars": result.stars, "first_clear": first,
			"coins": grant.coins if grant != null else 0, "xp": grant.xp if grant != null else 0})


## 실패 반영(평가된 실패 — ST-2로 거른 stop·즉시 실행은 오지 않는다): attempts·힌트 최고 단계만. 차감 없음(D-026). 쓰기는 부르는 쪽(mark_dirty)
func record_attempt(stage: StageDefinition, result: StageResult) -> void:
	var data: SaveData = _data()
	if data == null or result == null:
		return
	var sid: String = String(_stage_id(stage, result))
	if sid.is_empty():
		return
	var rec: Dictionary = _stage_record(data, sid)
	rec["attempts"] = int(rec["attempts"]) + 1
	rec["hints_used_max_level"] = clampi(maxi(int(rec["hints_used_max_level"]), result.hints_used_max_level), 0,
			SaveData.HINT_LEVEL_MAX)
	data.stages[sid] = rec


## 실행 시작 통계(정본에 없는 보조 — PHASE4_NOTES_A 기록 요청): stats.runs_total += 1(Stop한 실행도 셈 — DATA_MODEL §12.3),
## 한 단계로 시작(started_by = step)이면 step_mode_runs_total += 1. 즉시 실행(instant — exploration)은 세지 않는다(ST-2). mark_dirty
func record_run_started(_stage_id_arg: StringName, started_by: StringName) -> void:
	var data: SaveData = _data()
	if data == null or started_by == &"instant":
		return
	_add_stat(data, "runs_total", 1)
	if started_by == &"step":
		_add_stat(data, "step_mode_runs_total", 1)
	_save.mark_dirty(&"run_started")


## 별명(OD-21 — 선택, 건너뛰기 기본). 규칙 = DATA_MODEL §12.3(0~12자) + 줄바꿈·제어 문자 없음. 앞뒤 공백은 잘라 저장한다.
## ok → value = null. 실패 code: &"nickname_invalid"(args.reason = too_long | control_char) | &"save_unavailable"(불러오기 전)
func set_nickname(nick: String) -> Result:
	var data: SaveData = _data()
	if data == null:
		return Result.failure_code(&"save_unavailable", "progress is not loaded", "", {"api": "set_nickname"})
	var n: String = nick.strip_edges()
	if n.length() > SaveData.NICKNAME_MAX_LENGTH:
		return Result.failure_code(&"nickname_invalid", "nickname is longer than %d" % SaveData.NICKNAME_MAX_LENGTH, "",
				{"reason": "too_long", "max": SaveData.NICKNAME_MAX_LENGTH})
	for i: int in range(n.length()):
		if n.unicode_at(i) < 32 or n.unicode_at(i) == 127:
			return Result.failure_code(&"nickname_invalid", "nickname has a control character", "", {"reason": "control_char"})
	if data.nickname != n:
		data.nickname = n
		_save.mark_dirty(&"nickname")
	return Result.success(null)


## 월드 첫 진입 기록(progress.worlds.<id>.first_entered_at — 컷신 재생을 **시작할 때** 기록, UI_UX_SPEC §2.4). 들어왔으니 unlocked도 true(SV-4).
## true = 이번이 첫 진입(값을 방금 기록함 — 오프닝 컷신을 튼다), false = 이미 기록이 있음(또는 불러오기 전)
func mark_world_entered(world_id: StringName) -> bool:
	var data: SaveData = _data()
	if data == null or world_id == &"":
		return false
	var rec: Dictionary = data.worlds.get(String(world_id), {})
	if rec.get("first_entered_at", null) != null:
		return false
	_world_record_set(data, String(world_id), "unlocked", true)
	_world_record_set(data, String(world_id), "first_entered_at", _now())
	_save.mark_dirty(&"world_entered")
	return true


## 한 번만 보여 줄 화면 상태 기록(ui_state — DATA_MODEL §12.3): kind = &"block"(seen_blocks — 새 블록 카드) | &"tip"(seen_tips — 코치 마크).
## 모르는 kind·빈 id = WARN + 무시. 이미 있으면 그대로. 목록 상한 256(오래된 것부터 버림)
func mark_seen(kind: StringName, id: StringName) -> void:
	var data: SaveData = _data()
	if data == null:
		return
	if not SEEN_KINDS.has(kind) or id == &"":
		_warn("mark_seen ignored", {"kind": String(kind), "id": String(id)})
		return
	var key: String = SEEN_KINDS[kind]
	var arr: Array = _list(data.ui_state.get(key, []))
	if arr.has(String(id)):
		return
	arr.append(String(id))
	while arr.size() > SaveData.UI_LIST_MAX:
		arr.remove_at(0)
	data.ui_state[key] = arr
	_save.mark_dirty(&"ui_state")


## 월드의 학습 목표 달성(REQ-PROC-143 ① — SCN-05): objective_id → {completed: int, total: int}
## total = 그 목표를 learning.objectives에 가진 그 월드 스테이지 수, completed = 그중 성공한 수. 미등록 월드 = {}
func learning_progress(world_id: StringName) -> Dictionary:
	var out: Dictionary = {}
	if _registry == null or not _registry.has_world(world_id):
		return out
	var view: ProgressView = _view()
	var stages: Array[StageDefinition] = _registry.list_stages(world_id)
	for o: LearningObjective in _registry.list_objectives(world_id):
		var total: int = 0
		var done: int = 0
		for s: StageDefinition in stages:
			if s.learning_objectives.has(o.objective_id):
				total += 1
				if view.is_stage_completed(s.stage_id):
					done += 1
		out[o.objective_id] = {"completed": done, "total": total}
	return out


## 보코 상태·보호자 공간 요약(ARCHITECTURE §3.4 Character Status · WF-11·WF-12): {nickname, xp_total, level, title_key, coins,
## stars_total, worlds_completed}. title_key = 지금 레벨 이하에서 가장 높은 칭호(없으면 ""). 총계는 주인 없는 기록 포함(SV-3)
func get_profile_summary() -> Dictionary:
	var view: ProgressView = _view()
	var xp: int = view.get_xp_total()
	var level: int = _xp.level_for(xp) if _xp != null else 0
	var title: String = ""
	if _xp != null:
		for lv: int in range(1, level + 1):
			var t: String = _xp.title_key_for(lv)
			if not t.is_empty():
				title = t
	var worlds_done: int = 0
	for wid: String in view.get_world_ids():
		if view.is_world_completed(StringName(wid)):
			worlds_done += 1
	return {"nickname": view.get_nickname(), "xp_total": xp, "level": level, "title_key": title, "coins": view.get_coins(),
			"stars_total": view.total_stars(), "worlds_completed": worlds_done}


# ------------------------------------------------------------------------------------------------
# P6 공개 API — **스텁**(Phase 6 단계 0 계약, P6-S — ARCHITECTURE §5.14.10 "P6 더하기" · DATA_MODEL §11 · §12.3).
# 이름·인수·반환 꼴만 정했다. 본문은 구현 전 자리(실패 코드 not_implemented 또는 빈 값) — 구현 = P6-PR.
# 아직 부르는 곳이 없다(조립 루트·화면은 구현 때 잇는다). 인수 이름 앞 밑줄은 쓰지 않는 인수 경고를 막으려는 것 — 구현 때 뗀다.

const STUB_CODE: StringName = &"not_implemented"


## 스텁 — Core 카탈로그(cosmetics.json·achievements.json) 넣기. 지금은 아무것도 안 함
func set_core_catalog(_cosmetics: Array[CosmeticDefinition], _achievements: Array[AchievementDefinition]) -> void:
	pass


## 스텁 — 꾸미기 정의. 지금은 늘 null
func get_cosmetic(_cosmetic_id: StringName) -> CosmeticDefinition:
	return null


## 스텁 — 옷장·상점 목록. 지금은 늘 빈 목록
func list_cosmetics(_slot: StringName = &"") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	return out


## 스텁 — 사기. 지금은 늘 실패 not_implemented(저장 쓰기 없음)
func buy_cosmetic(_cosmetic_id: StringName) -> Result:
	return _stub("buy_cosmetic")


## 스텁 — 입기. 지금은 늘 실패 not_implemented
func equip_cosmetic(_cosmetic_id: StringName) -> Result:
	return _stub("equip_cosmetic")


## 스텁 — 벗기. 지금은 늘 실패 not_implemented
func unequip_slot(_slot: StringName) -> Result:
	return _stub("unequip_slot")


## 스텁 — 장착 꼴. 지금은 늘 빈 사전
func get_loadout() -> Dictionary:
	return {}


## 스텁 — 바람방울 줍기. 지금은 늘 실패 not_implemented
func pick_collectible(_world_id: StringName, _collectible_id: StringName) -> Result:
	return _stub("pick_collectible")


## 스텁 — 허브 바람방울 목록. 지금은 늘 빈 목록
func hub_collectibles(_world_id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	return out


## 스텁 — 업적 평가(스테이지 밖). 지금은 늘 빈 목록(판정·쓰기 없음)
func evaluate_achievements(_trigger: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	return out


## 스텁 — 플레이 시간 누적. 지금은 아무것도 안 함
func add_play_time(_seconds: int) -> void:
	pass


func _stub(api: String) -> Result:
	return Result.failure_code(STUB_CODE, "P6 stub: not implemented yet", "", {"api": api})


# ------------------------------------------------------------------------------------------------
func _data() -> SaveData:
	return _save.get_data() if _save != null else null


func _view() -> ProgressView:
	return _save.get_progress_view() if _save != null else ProgressView.new()


## 반영 전 진행의 사본(계산 입력 — 뒤의 apply_success가 바꾸지 않게). 불러오기 전이면 빈 진행
func _snapshot() -> ProgressView:
	var data: SaveData = _data()
	if data == null:
		return _view()
	var copy: SaveData = data.duplicate_data()
	return ProgressView.new(copy) if copy != null else _view()


func _now() -> int:
	return _clock.unix_now() if _clock != null else 0


static func _stage_id(stage: StageDefinition, result: StageResult) -> StringName:
	if result != null and result.stage_id != &"":
		return result.stage_id
	return stage.stage_id if stage != null else &""


## 기록의 정규 칸(DATA_MODEL §12.3 StageProgress — SaveData._read_stage와 같은 기본값)을 채운 사본
static func _stage_record(data: SaveData, sid: String) -> Dictionary:
	var src: Variant = data.stages.get(sid, {})
	var rec: Dictionary = (src as Dictionary).duplicate(true) if typeof(src) == TYPE_DICTIONARY else {}
	var defaults: Dictionary = {"completed": false, "best_stars": 0, "best_blocks": null, "best_commands": null, "attempts": 0,
			"first_cleared_at": null, "gems_collected": [], "hints_used_max_level": 0}
	for k: String in defaults.keys():
		if not rec.has(k):
			rec[k] = defaults[k]
	return rec


static func _world_record_set(data: SaveData, world_id: String, key: String, value: Variant) -> void:
	var src: Variant = data.worlds.get(world_id, {})
	var rec: Dictionary = (src as Dictionary).duplicate(true) if typeof(src) == TYPE_DICTIONARY else {}
	for k: String in ["unlocked", "completed"]:
		if not rec.has(k):
			rec[k] = false
	for k2: String in ["completed_at", "first_entered_at"]:
		if not rec.has(k2):
			rec[k2] = null
	rec[key] = value
	data.worlds[world_id] = rec


## 월드 completion — all_missions는 "그 미션의 스테이지가 모두 완료"도 완료로 본다(MissionService.on_stage_completed가 이 호출 뒤라서)
func _world_completed_now(w: RegisteredWorld, data: SaveData) -> bool:
	var view := ProgressView.new(data)
	if String(w.world.completion.get("type", "all_stages")) != "all_missions":
		return RewardCalculator.world_completion_met(w, view)
	if w.world.missions.is_empty():
		return false
	for m: MissionDefinition in w.world.missions:
		if view.is_mission_completed(m.mission_id):
			continue
		if m.stage_ids.is_empty():
			return false
		for st: StringName in m.stage_ids:
			if not view.is_stage_completed(st):
				return false
	return true


func _world_of(sid: String) -> String:
	if _registry != null:
		var w: StringName = _registry.get_stage_world_id(StringName(sid))
		if w != &"":
			return String(w)
	return Ids.namespace_of(sid)


static func _add_stat(data: SaveData, key: String, n: int) -> void:
	data.stats[key] = maxi(0, Ids.to_json_int(data.stats.get(key, 0), 0)) + n


static func _min_or(current: Variant, value: int) -> int:
	if current == null or not Ids.is_json_int(current):
		return value
	return mini(Ids.to_json_int(current), value)


static func _list(v: Variant) -> Array:
	var out: Array = []
	if typeof(v) == TYPE_ARRAY:
		for x: Variant in (v as Array):
			out.append(String(x))
	return out


static func _add_unique(arr: Array, value: String, when: bool) -> void:
	if when and not arr.has(value):
		arr.append(value)


func _log_info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
