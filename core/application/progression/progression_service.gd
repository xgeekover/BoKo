class_name ProgressionService
extends RefCounted
## 진행·보상 반영 서비스(ARCHITECTURE §5.14.10 — Queen D-074 단계 0 목록 3 · D-075 CR-S1) — P4-A 구현.
## 저장(SaveManager)의 진행을 바꾸는 application 길(SM-3·PS-1) — 화면·HookHost는 이 API(와 MissionService)로만 진행을 바꾼다(R-19).
## 저장 쓰기 시점은 부르는 쪽: 평가 사슬(StageOutcomeService)은 apply_success 뒤 save_now(&"stage_success"), record_attempt 뒤 mark_dirty.
## 이 서비스의 그 밖 쓰기(별명·첫 진입·한 번만 보기·실행 수)는 스스로 mark_dirty(디바운스 — ARCHITECTURE §6.5 저장 시점 표 밖).
## 불러오기 전(SaveManager.get_data() == null — SM-10)에는 아무것도 바꾸지 않는다(질의는 빈 진행).
## 이벤트: apply_success는 보내지 않는다 — 평가 사슬이 저장 뒤 reward_granted·progress_changed를 보낸다(§6.5 시퀀스).
## (P6-PR — §5.14.10 "P6 더하기" · PS-5~PS-8 · DATA_MODEL §11 규칙 11·12 · §12.3) Core 카탈로그 · 꾸미기 사기·입기·벗기·장착 꼴 ·
## 업적 판정 한 곳(evaluate_achievements — 조건 함수는 RewardCalculator.achievement_met 하나) · 바람방울 줍기 · 플레이 시간.
## 사기·입기·벗기·줍기 = 한 SaveData 안에서 바꾼 뒤 save_now **한 번**(PS-7). 쓰기가 실패하면(≠ OK) 바꾼 것을 모두 되돌리고
## save_write_failed(args.error)로 끝난다(E-7 — 반쪽 상태·"돈만 빠짐" 없음. 정본 코드 목록 밖 — PHASE6_NOTES_PR N-PR). 읽기 전용(M-5·충돌) =
## save_read_only, 불러오기 전·저장 안 하는 실행(SM-11) = save_unavailable — 둘 다 아무것도 바꾸지 않는다(PS-6). 사건은 저장 뒤.

const LOG_CATEGORY: StringName = &"save"
const SEEN_KINDS: Dictionary = {&"block": "seen_blocks", &"tip": "seen_tips"}

var _save: SaveManager = null
var _registry: WorldRegistry = null
var _rewards: RewardTable = null
var _xp: XpTable = null
var _events: EventManager = null
var _clock: ClockPort = null
var _logger: BokoLog = null
## (P6-PR) Core 카탈로그(set_core_catalog — 조립 루트가 부팅 1회). 순서 = 파일 순서(목록·판정 순서)
var _core_cosmetics: Array[CosmeticDefinition] = []
var _core_cosmetic_index: Dictionary = {}      # StringName → CosmeticDefinition
var _core_achievements: Array[AchievementDefinition] = []
var _core_achievement_index: Dictionary = {}   # StringName → AchievementDefinition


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
## 입력을 바꾸지 않게)·RewardTable·XpTable·그 스테이지의 미션·월드(WorldRegistry)·업적 정의를 묶는다. 평가 사슬(StageOutcomeService)이
## RewardCalculator 앞에서 부른다. (P6-PR — DATA_MODEL §11.1 규칙 11) 업적 = **판정 대상 전부**(all_achievements — Core 카탈로그 + 등록된
## 모듈 업적, 카탈로그 순). P4는 그 스테이지 월드의 업적만 넣었다(모듈 업적은 모두 자기 월드 완료 조건이라 결과가 같다).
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
	i.achievements.append_array(all_achievements())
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
	var before := ProgressView.new(data)
	var deltas: Dictionary = RewardCalculator.success_stat_deltas(before, result)
	var new_gems: PackedStringArray = RewardCalculator.new_gem_ids(before, result)   # (P6-PR) 엔티티당 평생 1회 — 통계 delta와 같은 값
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
	if not new_gems.is_empty():                                      # (P6-PR) 저장 stages[].gems_collected(DATA_MODEL §12.3)
		var gems: Array = _list(rec.get("gems_collected", []))
		for gid: String in new_gems:
			if not gems.has(gid):
				gems.append(gid)
		rec["gems_collected"] = gems
	var stamps: Array = _list(rec.get("process_stamps", []))
	_add_unique(stamps, "fixed_after_failure", result.fixed_after_failure)
	_add_unique(stamps, "used_step", result.step_mode_used)
	_add_unique(stamps, "used_hint", result.hints_used_max_level > 0)
	if not stamps.is_empty() or rec.has("process_stamps"):
		rec["process_stamps"] = stamps
	data.stages[sid] = rec
	for k: String in deltas.keys():
		if typeof(deltas[k]) == TYPE_INT and int(deltas[k]) > 0:
			_add_stat(data, k, int(deltas[k]))
	var fresh_blocks: PackedStringArray = deltas.get(RewardCalculator.STAT_BLOCKS, PackedStringArray())
	if not fresh_blocks.is_empty():                                  # (P6-PR) stats.blocks_succeeded_with — 목록 통계, 중복 없음
		var blocks: Array = Array(before.get_stat_list(StringName(RewardCalculator.STAT_BLOCKS)))
		for b: String in fresh_blocks:
			if not blocks.has(b):
				blocks.append(b)
		data.stats[RewardCalculator.STAT_BLOCKS] = blocks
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
## 한 단계로 시작(started_by = step)이면 step_mode_runs_total += 1. 즉시 실행(instant — exploration)은 세지 않는다(ST-2). mark_dirty.
## (P6-PR — PS-5) 끝에 evaluate_achievements(&"run_started")(runs_total·step_mode_runs_total이 오른 뒤) → mark_dirty → 새 업적마다 알림
func record_run_started(_stage_id_arg: StringName, started_by: StringName) -> void:
	var data: SaveData = _data()
	if data == null or started_by == &"instant":
		return
	_add_stat(data, "runs_total", 1)
	if started_by == &"step":
		_add_stat(data, "step_mode_runs_total", 1)
	var before: Dictionary = _wallet_state(data)
	var fresh: Array[StringName] = evaluate_achievements(&"run_started")
	# (P6-F2 BUG-0086 · RA-07) 새 업적이 열렸으면 알림 **전에** 바로 쓴다 — 디바운스(30 s) 안 강제 종료로 기록만 사라져
	# 다음 실행에서 같은 "새 배지"가 또 뜨는 일이 없게(규칙 11 "한 기록"). 쓰기 실패 = 메모리에 두고 mark_dirty(다음 저장에)
	if fresh.is_empty() or _save.save_now(&"achievement") != OK:
		_save.mark_dirty(&"run_started")
	_announce_achievements(fresh, before, data, &"")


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
# P6 공개 API(ARCHITECTURE §5.14.10 "P6 더하기" — 시그니처 = P6-S 단계 0 계약, 본문 = P6-PR)

## Core 카탈로그 넣기(조립 루트가 core/data/progression/cosmetics.json·achievements.json을 CoreProgressionCatalog로 읽어 부팅 1회).
## 부르지 않으면 모듈 정의(WorldRegistry)만 본다(시험·옛 조립). 다시 부르면 바꾼다. null·빈 id·같은 id 둘째는 버린다
func set_core_catalog(cosmetics: Array[CosmeticDefinition], achievements: Array[AchievementDefinition]) -> void:
	_core_cosmetics.clear()
	_core_cosmetic_index.clear()
	_core_achievements.clear()
	_core_achievement_index.clear()
	for c: CosmeticDefinition in cosmetics:
		if c != null and c.cosmetic_id != &"" and not _core_cosmetic_index.has(c.cosmetic_id):
			_core_cosmetics.append(c)
			_core_cosmetic_index[c.cosmetic_id] = c
	for a: AchievementDefinition in achievements:
		if a != null and a.achievement_id != &"" and not _core_achievement_index.has(a.achievement_id):
			_core_achievements.append(a)
			_core_achievement_index[a.achievement_id] = a
	_log_info("core progression catalog set", {"cosmetics": _core_cosmetics.size(), "achievements": _core_achievements.size()})


## 꾸미기 정의(Core 카탈로그 먼저, 없으면 WorldRegistry.get_cosmetic). 없으면 null
func get_cosmetic(cosmetic_id: StringName) -> CosmeticDefinition:
	if cosmetic_id == &"":
		return null
	if _core_cosmetic_index.has(cosmetic_id):
		return _core_cosmetic_index[cosmetic_id]
	return _registry.get_cosmetic(cosmetic_id) if _registry != null else null


## 공개 보조(P6-PR — 정본에 없는 이름, 메모 N-PR): 꾸미기 정의 전부(카탈로그 순 — Core → 모듈 등록 순 = WorldRegistry.list_worlds)
func all_cosmetics() -> Array[CosmeticDefinition]:
	var out: Array[CosmeticDefinition] = []
	out.append_array(_core_cosmetics)
	if _registry != null:
		for w: RegisteredWorld in _registry.list_worlds():
			for cid: StringName in w.world.cosmetic_ids:
				var c: CosmeticDefinition = _registry.get_cosmetic(cid)
				if c != null and not _core_cosmetic_index.has(cid):
					out.append(c)
	return out


## 공개 보조(P6-PR — 정본에 없는 이름, 메모 N-PR): 업적 판정 대상 전부(DATA_MODEL §11.1 규칙 11 — Core 카탈로그 + 등록된 모듈 업적,
## 카탈로그 순). 평가 사슬 입력(reward_input)과 evaluate_achievements가 **같은 목록**을 본다. 업적 화면(P6-CS)도 이 순서
func all_achievements() -> Array[AchievementDefinition]:
	var out: Array[AchievementDefinition] = []
	out.append_array(_core_achievements)
	if _registry != null:
		for w: RegisteredWorld in _registry.list_worlds():
			for aid: StringName in w.world.achievement_ids:
				var a: AchievementDefinition = _registry.get_achievement(aid)
				if a != null and not _core_achievement_index.has(aid):
					out.append(a)
	return out


## 공개 보조(P6-PR): 업적 정의(Core 카탈로그 먼저, 없으면 WorldRegistry). 없으면 null
func get_achievement(achievement_id: StringName) -> AchievementDefinition:
	if _core_achievement_index.has(achievement_id):
		return _core_achievement_index[achievement_id]
	return _registry.get_achievement(achievement_id) if _registry != null else null


## 옷장·상점 목록(카탈로그 순 — Core → 모듈 등록 순). slot = &""이면 전부. 원소 = {cosmetic_id: StringName, slot: StringName, owned: bool,
##   equipped: bool(= get_loadout()의 그 칸 — 빈 칸이면 기본 꾸미기가 equipped), price_coins: int(−1 = 살 수 없음),
##   can_buy: bool(안 가짐 ∧ 값 있음 ∧ 잠금 풀림 ∧ 코인 충분 — 읽기 전용은 보지 않는다: 누르면 save_read_only 안내),
##   locked: UnlockStatus | null(안 가졌고 unlock 미충족일 때만)}. source = default = 늘 가진 것(저장에 쓰지 않음)
func list_cosmetics(slot: StringName = &"") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var view: ProgressView = _view()
	var ctx: UnlockContext = UnlockEvaluator.make_context(view, _registry)
	var loadout: Dictionary = get_loadout()
	var coins: int = view.get_coins()
	for c: CosmeticDefinition in all_cosmetics():
		if slot != &"" and c.slot != slot:
			continue
		var owned: bool = _owns(view, c)
		var worn: CosmeticDefinition = loadout.get(c.slot, null)
		var locked: UnlockStatus = null
		if not owned and c.unlock != null:
			var st: UnlockStatus = UnlockEvaluator.evaluate(c.unlock, ctx)
			if not st.unlocked:
				locked = st
		out.append({"cosmetic_id": c.cosmetic_id, "slot": c.slot, "owned": owned,
				"equipped": worn != null and worn.cosmetic_id == c.cosmetic_id, "price_coins": c.price_coins,
				"can_buy": not owned and c.price_coins >= 0 and locked == null and coins >= c.price_coins, "locked": locked})
	return out


## 사기: 지갑 −price_coins · inventory.cosmetics_owned += id → save_now(&"cosmetic_bought") **한 번**(PS-7). ok → value = 남은 코인(int).
## 실패 code: &"save_unavailable" | &"save_read_only" | &"cosmetic_unknown" | &"not_for_sale"(price null) | &"already_owned" |
##   &"cosmetic_locked"(unlock 미충족 — args.unmet) | &"not_enough_coins"(args.price·coins) | &"save_write_failed"(쓰기 실패 — 되돌림, E-7)
func buy_cosmetic(cosmetic_id: StringName) -> Result:
	var guard: Result = _writable("buy_cosmetic")
	if guard != null:
		return guard
	var data: SaveData = _data()
	var c: CosmeticDefinition = get_cosmetic(cosmetic_id)
	if c == null:
		return Result.failure_code(&"cosmetic_unknown", "no cosmetic \"%s\"" % cosmetic_id, "", {"cosmetic_id": String(cosmetic_id)})
	if c.price_coins < 0:
		return Result.failure_code(&"not_for_sale", "cosmetic \"%s\" has no price" % cosmetic_id, "", {"cosmetic_id": String(cosmetic_id)})
	var view := ProgressView.new(data)
	if _owns(view, c):
		return Result.failure_code(&"already_owned", "cosmetic \"%s\" is already owned" % cosmetic_id, "",
				{"cosmetic_id": String(cosmetic_id)})
	if c.unlock != null:
		var st: UnlockStatus = UnlockEvaluator.evaluate(c.unlock, UnlockEvaluator.make_context(view, _registry))
		if not st.unlocked:
			return Result.failure_code(&"cosmetic_locked", "cosmetic \"%s\" is still locked" % cosmetic_id, "",
					{"cosmetic_id": String(cosmetic_id), "unmet": st.unmet.size()})
	if data.coins < c.price_coins:
		return Result.failure_code(&"not_enough_coins", "cosmetic \"%s\" costs %d" % [cosmetic_id, c.price_coins], "",
				{"cosmetic_id": String(cosmetic_id), "price": c.price_coins, "coins": data.coins})
	var undo: Dictionary = _undo_point(data)
	data.coins = clampi(data.coins - c.price_coins, 0, SaveData.COINS_MAX)
	data.cosmetics_owned.append(String(cosmetic_id))
	var err: Error = _save.save_now(&"cosmetic_bought")
	if err != OK:
		_roll_back(data, undo)
		return _write_failed("buy_cosmetic", err, {"cosmetic_id": String(cosmetic_id)})
	_log_info("cosmetic bought", {"cosmetic_id": String(cosmetic_id), "price": c.price_coins, "coins": data.coins})
	_change(&"wallet", &"", &"")
	_change(&"cosmetic", cosmetic_id, &"")
	return Result.success(data.coins)


## 입기: 가진 것만(source = default 포함). 그 slot을 이 id로 → save_now(&"cosmetic_equipped") 한 번. 이미 그 칸에 입은 것이면 ok(쓰기 없음).
## 기본 꾸미기(source = default — 저장 소유 목록 밖)를 입기 = 그 칸을 null로(보이는 모습 = 기본 — DATA_MODEL §12 `equipped`는 `cosmetics_owned` 안)
## ok → value = null. 실패 code: &"save_unavailable" | &"save_read_only" | &"cosmetic_unknown" | &"not_owned" | &"save_write_failed"(되돌림)
func equip_cosmetic(cosmetic_id: StringName) -> Result:
	var guard: Result = _writable("equip_cosmetic")
	if guard != null:
		return guard
	var data: SaveData = _data()
	var c: CosmeticDefinition = get_cosmetic(cosmetic_id)
	if c == null or not SaveData.EQUIP_SLOTS.has(String(c.slot)):
		return Result.failure_code(&"cosmetic_unknown", "no cosmetic \"%s\"" % cosmetic_id, "", {"cosmetic_id": String(cosmetic_id)})
	if not _owns(ProgressView.new(data), c):
		return Result.failure_code(&"not_owned", "cosmetic \"%s\" is not owned" % cosmetic_id, "", {"cosmetic_id": String(cosmetic_id)})
	var slot: String = String(c.slot)
	var value: Variant = String(cosmetic_id)
	if c.source == &"default" and not data.cosmetics_owned.has(String(cosmetic_id)):
		value = null
	if data.equipped.get(slot, null) == value:
		return Result.success(null)
	var undo: Dictionary = _undo_point(data)
	data.equipped[slot] = value
	var err: Error = _save.save_now(&"cosmetic_equipped")
	if err != OK:
		_roll_back(data, undo)
		return _write_failed("equip_cosmetic", err, {"cosmetic_id": String(cosmetic_id)})
	_change(&"cosmetic", cosmetic_id, &"")
	return Result.success(null)


## 벗기: 그 slot을 null로(보이는 모습 = 그 칸 기본 — get_loadout) → save_now(&"cosmetic_equipped") 한 번. 이미 비었으면 ok(쓰기 없음).
## 실패 code: &"save_unavailable" | &"save_read_only" | &"bad_slot" | &"save_write_failed"(되돌림)
func unequip_slot(slot: StringName) -> Result:
	var guard: Result = _writable("unequip_slot")
	if guard != null:
		return guard
	if not SaveData.EQUIP_SLOTS.has(String(slot)):
		return Result.failure_code(&"bad_slot", "unknown equip slot \"%s\"" % slot, "", {"slot": String(slot)})
	var data: SaveData = _data()
	var was: Variant = data.equipped.get(String(slot), null)
	if was == null:
		return Result.success(null)
	var undo: Dictionary = _undo_point(data)
	data.equipped[String(slot)] = null
	var err: Error = _save.save_now(&"cosmetic_equipped")
	if err != OK:
		_roll_back(data, undo)
		return _write_failed("unequip_slot", err, {"slot": String(slot)})
	_change(&"cosmetic", StringName(String(was)), &"")
	return Result.success(null)


## 장착 꼴(읽기만 — PS-8: 화면·리그는 이것 하나만 본다): {&"hat", &"outfit", &"body_color", &"accessory"} → CosmeticDefinition | null.
## 해석할 수 없는 id(모듈이 빠짐)·다른 칸의 정의·null = 그 칸 기본(Core 카탈로그의 source = default 꾸미기 중 그 칸 첫 것 —
## hat = core.cos_hat_explorer · body_color = core.cos_color_coral · 그 밖 null, N-S-10). 저장은 그대로(해석 안 되는 id를 지우지 않는다)
func get_loadout() -> Dictionary:
	var view: ProgressView = _view()
	var worn: Dictionary = {}
	for slot: String in SaveData.EQUIP_SLOTS:
		worn[slot] = view.get_equipped(StringName(slot))
	return loadout_of(worn)


## (0.6.0 — ADR-0031) slot(String) → cosmetic_id로 적힌 장착(지금 친구가 아닌 저장 — ProfileCard.loadout)을 get_loadout과 같은 꼴로. 빈 칸 · 모르는 id = 그 칸 기본
func loadout_of(worn: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for slot: String in SaveData.EQUIP_SLOTS:
		var sn := StringName(slot)
		var def: CosmeticDefinition = get_cosmetic(StringName(String(worn.get(slot, ""))))
		if def == null or def.slot != sn:
			def = _slot_default(sn)
		out[sn] = def
	return out


## 바람방울 줍기(DATA_MODEL §8.2.2·§11.1 규칙 12): 처음이면 hub_collectibles += id · stats.hub_collectibles_total +1 · 지갑 + coins ·
## 그 월드 배열을 이번에 다 모았으면 + hub_collectibles_complete(rewards.json) · evaluate_achievements(&"collectible") →
## save_now(&"collectible_picked") **한 번**. ok → value = {coins: int, bonus_coins: int, world_done: bool, achievements: Array[StringName]}.
## 이미 주운 것 = ok(전부 0·false·[], 쓰기 없음). 실패 code: &"save_unavailable" | &"save_read_only" | &"collectible_unknown" |
## &"collectible_hidden"(visible_when 미충족 — 다른 모듈 대상이 없으면 충족 간주 U-DM-09) | &"save_write_failed"(되돌림 — 업적 기록 포함)
func pick_collectible(world_id: StringName, collectible_id: StringName) -> Result:
	var guard: Result = _writable("pick_collectible")
	if guard != null:
		return guard
	var data: SaveData = _data()
	var c: HubCollectible = _find_collectible(world_id, collectible_id)
	if c == null:
		return Result.failure_code(&"collectible_unknown", "no collectible \"%s\" in world \"%s\"" % [collectible_id, world_id], "",
				{"world_id": String(world_id), "collectible_id": String(collectible_id)})
	var view := ProgressView.new(data)
	var none: Array[StringName] = []
	if view.has_hub_collectible(world_id, collectible_id):
		return Result.success({"coins": 0, "bonus_coins": 0, "world_done": false, "achievements": none})
	if not _collectible_visible(c, view):
		return Result.failure_code(&"collectible_hidden", "collectible \"%s\" is not visible yet" % collectible_id, "",
				{"world_id": String(world_id), "collectible_id": String(collectible_id)})
	var undo: Dictionary = _undo_point(data)
	var before: Dictionary = _wallet_state(data)
	var picked: Array = Array(view.get_hub_collectibles(world_id))
	picked.append(String(collectible_id))
	_world_record_set(data, String(world_id), "hub_collectibles", picked)
	_add_stat(data, RewardCalculator.STAT_BELLS, 1)
	data.coins = clampi(data.coins + c.coins, 0, SaveData.COINS_MAX)
	var done: bool = _all_collectibles_picked(world_id, picked)
	var bonus: int = _settle_bell_bonus(data, world_id, done)
	var fresh: Array[StringName] = evaluate_achievements(&"collectible")
	var err: Error = _save.save_now(&"collectible_picked")
	if err != OK:
		_roll_back(data, undo)
		return _write_failed("pick_collectible", err, {"world_id": String(world_id), "collectible_id": String(collectible_id)})
	_log_info("collectible picked", {"world_id": String(world_id), "collectible_id": String(collectible_id), "coins": c.coins,
			"bonus_coins": bonus, "achievements": fresh.size()})
	_change(&"world", world_id, world_id)
	_announce_achievements(fresh, before, data, world_id)
	if c.coins + bonus > 0 and not bool(before.get("announced_wallet", false)):
		_change(&"wallet", &"", world_id)
	return Result.success({"coins": c.coins, "bonus_coins": bonus, "world_done": done, "achievements": fresh})


## 허브 그리기용(읽기만): 그 월드 hub.collectibles 순서대로 {collectible_id: StringName, marker: String, collected: bool, visible: bool}.
## visible = visible_when 충족(없으면 늘 — 다른 모듈 대상이 없으면 충족 간주). 주운 것도 목록에 있다(collected = true — 그리지 않는 것은 허브 몫)
func hub_collectibles(world_id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null or w.world == null:
		return out
	var view: ProgressView = _view()
	var picked: PackedStringArray = view.get_hub_collectibles(world_id)
	for c: HubCollectible in w.world.hub_collectibles:
		out.append({"collectible_id": c.collectible_id, "marker": c.marker, "collected": picked.has(String(c.collectible_id)),
				"visible": _collectible_visible(c, view)})
	return out


## 업적 평가 — 스테이지 밖 판정의 **유일한 자리**(PS-5). trigger = &"run_started" | &"collectible" | &"load".
##   기록(achievements)에 없는 업적 중 조건이 참인 것(RewardCalculator.achievement_met — 스테이지 성공 규칙 6과 같은 함수,
##   before = after = 지금 진행, deltas 없음) → achievements[id] = {unlocked_at} · reward(코인·XP·꾸미기) 지급 → 반환(새로 단 id, 카탈로그 순).
##   저장 쓰기·알림은 부른 쪽(PS-5). 읽기 전용(PS-6)·불러오기 전 = 빈 목록. 기록이 열쇠라 두 번 주지 않는다(E-6).
##   XP를 주는 업적이 레벨을 넘겨도 레벨 보상(규칙 10)은 여기서 주지 않는다(지금 카탈로그에 XP 업적 없음 — 메모 N-PR)
func evaluate_achievements(trigger: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	var data: SaveData = _data()
	if data == null or _save.is_read_only():
		return out
	var view := ProgressView.new(data)
	var now: int = _now()
	for a: AchievementDefinition in all_achievements():
		if a.achievement_id == &"" or view.has_achievement(a.achievement_id):
			continue
		if not RewardCalculator.achievement_met(a.condition, view, view, {}):
			continue
		data.achievements[String(a.achievement_id)] = {"unlocked_at": now}
		_grant(data, a.reward)
		out.append(a.achievement_id)
	if not out.is_empty():
		var names := PackedStringArray()
		for x: StringName in out:
			names.append(String(x))
		_log_info("achievements unlocked", {"trigger": String(trigger), "ids": names})
	return out


## (P6-I0 CR-PR-3 — PS-5) 저장을 불러온 직후 한 번(App.boot — 메인 메뉴 전): evaluate_achievements(&"load") → 새 업적이 있으면
## save_now(&"achievement") 한 번 → id마다 achievement_unlocked + progress_changed(achievement·wallet·xp·cosmetic — 스테이지 밖 알림과 같은 길).
## 옛 저장이 이미 조건을 채웠던 업적은 이때 한 번만 열린다(다음 부팅부터는 저장에 있어 다시 열리지 않음). 읽기 전용·불러오기 전 = 빈 목록(PS-6).
## 쓰기가 실패해도(≠ OK) 업적은 메모리에 남고 mark_dirty — 다음 저장 기회에 쓰인다(되돌리지 않음: 이미 채운 조건이라 다시 열면 알림이 겹친다)
func evaluate_achievements_after_load() -> Array[StringName]:
	var none: Array[StringName] = []
	var data: SaveData = _data()
	if data == null or _save.is_read_only() or _save.is_save_unavailable():
		return none
	var before: Dictionary = _wallet_state(data)
	var bonus_worlds: Array[StringName] = _settle_bell_bonuses_at_load(data)
	var fresh: Array[StringName] = evaluate_achievements(&"load")
	if fresh.is_empty() and bonus_worlds.is_empty():
		return fresh
	var err: Error = _save.save_now(&"achievement" if not fresh.is_empty() else &"collectible_bonus")
	if err != OK:
		_warn("achievements unlocked at load could not be saved now — kept for the next save", {"error": err})
		_save.mark_dirty(&"achievement")
	_announce_achievements(fresh, before, data, &"")
	for wid: StringName in bonus_worlds:
		_change(&"world", wid, wid)
	if not bonus_worlds.is_empty() and not bool(before.get("announced_wallet", false)) and data.coins != int(before.get("coins", data.coins)):
		_change(&"wallet", &"", &"")
	return fresh


## (P6-I0 CR-CS-4) 레벨 진행(보코 상태 화면 — 화면이 Core 레벨 표를 직접 읽지 않게): {level, xp_total, floor_xp(이번 레벨 문턱),
## next_xp(다음 레벨 문턱 — 최대 레벨이면 -1), remaining(다음 레벨까지 남은 XP — 최대 레벨이면 0), ratio(이번 레벨 안 진행 0~1 — 최대 레벨 1),
## max_level}. 레벨 표가 없으면 level 0 · ratio 0
func level_progress() -> Dictionary:
	var xp: int = _view().get_xp_total()
	var out: Dictionary = {"level": 0, "xp_total": xp, "floor_xp": 0, "next_xp": -1, "remaining": 0, "ratio": 0.0,
			"max_level": _xp.max_level() if _xp != null else 0}
	if _xp == null or _xp.max_level() <= 0:
		return out
	var level: int = _xp.level_for(xp)
	out["level"] = level
	if level < 1:
		return out
	var floor_xp: int = int(_xp.levels[level - 1].get("xp_required", 0))
	out["floor_xp"] = floor_xp
	if level >= _xp.max_level():
		out["ratio"] = 1.0
		return out
	var next_xp: int = int(_xp.levels[level].get("xp_required", 0))
	out["next_xp"] = next_xp
	out["remaining"] = maxi(0, next_xp - xp)
	var ratio: float = float(xp - floor_xp) / float(maxi(1, next_xp - floor_xp))
	out["ratio"] = 0.0 if ratio < 0.0 else (1.0 if ratio > 1.0 else ratio)   # (R-4 — 응용 계층은 실수 전역 함수 없이)
	return out


## (P6-I0 CR-CS-4) 이 꾸미기를 레벨 보상(Core 레벨 표 reward.items)으로 주는 가장 낮은 레벨 — 없으면 0
func reward_level_of(cosmetic_id: StringName) -> int:
	if _xp == null:
		return 0
	for lv: int in range(1, _xp.max_level() + 1):
		var items: Variant = _xp.reward_for(lv).get("items", [])
		if typeof(items) == TYPE_ARRAY and (items as Array).has(String(cosmetic_id)):
			return lv
	return 0


## 플레이 시간 누적(DATA_MODEL §12.3 — stats.play_time_sec += seconds, seconds ≤ 0 무시) → mark_dirty(&"play_time").
## 읽기 전용(PS-6)·불러오기 전 = 아무것도 안 함. 부르는 곳 = PlayTimeClock(조립 루트가 만든 시계 하나)
func add_play_time(seconds: int) -> void:
	if seconds <= 0:
		return
	var data: SaveData = _data()
	if data == null or _save.is_read_only():
		return
	_add_stat(data, "play_time_sec", seconds)
	_save.mark_dirty(&"play_time")


# --- P6 내부 ---------------------------------------------------------------------------------------
## 바꾸는 API 공통 문(PS-6): 불러오기 전·저장 안 하는 실행(SM-11) = save_unavailable · 읽기 전용(M-5·충돌) = save_read_only. 통과 = null
func _writable(api: String) -> Result:
	if _save == null or _data() == null or _save.is_save_unavailable():
		return Result.failure_code(&"save_unavailable", "progress cannot be saved in this run", "", {"api": api})
	if _save.is_read_only():
		return Result.failure_code(&"save_read_only", "the save is read-only", "", {"api": api})
	return null


func _write_failed(api: String, err: Error, args: Dictionary) -> Result:
	var a: Dictionary = args.duplicate()
	a["api"] = api
	a["error"] = err
	_warn("save write failed — change rolled back", a)
	return Result.failure_code(&"save_write_failed", "save write failed (%d) — nothing changed" % err, "", a)


## 되돌릴 지점(사기·입기·벗기·줍기가 바꾸는 칸 전부 — 깊은 사본). 업적 평가가 더한 기록·보상까지 함께 되돌린다
static func _undo_point(data: SaveData) -> Dictionary:
	return {"coins": data.coins, "xp_total": data.xp_total, "cosmetics_owned": data.cosmetics_owned.duplicate(true),
			"equipped": data.equipped.duplicate(true), "worlds": data.worlds.duplicate(true), "stats": data.stats.duplicate(true),
			"achievements": data.achievements.duplicate(true)}


static func _roll_back(data: SaveData, undo: Dictionary) -> void:
	data.coins = undo["coins"]
	data.xp_total = undo["xp_total"]
	data.cosmetics_owned = undo["cosmetics_owned"]
	data.equipped = undo["equipped"]
	data.worlds = undo["worlds"]
	data.stats = undo["stats"]
	data.achievements = undo["achievements"]


## 업적 보상(Reward 정규형 {coins, xp, items} — {} = 없음) 지급. 이미 가진 꾸미기는 다시 넣지 않는다(규칙 7)
static func _grant(data: SaveData, reward: Dictionary) -> void:
	if reward.is_empty():
		return
	var r: Dictionary = RewardCalculator.merge_reward({}, reward, true)
	data.coins = clampi(data.coins + int(r["coins"]), 0, SaveData.COINS_MAX)
	data.xp_total = maxi(0, data.xp_total + int(r["xp"]))
	for it: Variant in (r["items"] as Array):
		if not data.cosmetics_owned.has(String(it)):
			data.cosmetics_owned.append(String(it))


static func _wallet_state(data: SaveData) -> Dictionary:
	return {"coins": data.coins, "xp_total": data.xp_total, "owned": data.cosmetics_owned.duplicate()}


## 스테이지 밖 업적 알림(PS-5): 저장(또는 mark_dirty) 뒤 id마다 achievement_unlocked 한 번 + progress_changed(achievement) +
## 업적 보상으로 바뀐 지갑·XP·꾸미기의 progress_changed. before = 평가 전 _wallet_state(지갑을 알렸으면 announced_wallet = true를 적는다)
func _announce_achievements(ids: Array[StringName], before: Dictionary, data: SaveData, world_id: StringName) -> void:
	if ids.is_empty() or _events == null:
		return
	for aid: StringName in ids:
		_change(&"achievement", aid, world_id)
		_events.achievement_unlocked.emit(aid)
	if data.coins != int(before.get("coins", data.coins)):
		_change(&"wallet", &"", world_id)
		before["announced_wallet"] = true
	if data.xp_total != int(before.get("xp_total", data.xp_total)):
		_change(&"xp", &"", world_id)
	var owned_before: Array = before.get("owned", [])
	for it: Variant in data.cosmetics_owned:
		if not owned_before.has(it):
			_change(&"cosmetic", StringName(String(it)), world_id)


func _change(kind: StringName, id: StringName, world_id: StringName) -> void:
	if _events == null:
		return
	var c := ProgressChange.new()
	c.kind = kind
	c.id = id
	c.world_id = world_id
	_events.progress_changed.emit(c)


## source = default = 늘 가진 것(저장에 쓰지 않음 — §5.14.10)
static func _owns(view: ProgressView, c: CosmeticDefinition) -> bool:
	return c.source == &"default" or view.owns_cosmetic(c.cosmetic_id)


## 그 칸의 기본 = Core 카탈로그에서 source = default인 그 칸 첫 꾸미기(없으면 null)
func _slot_default(slot: StringName) -> CosmeticDefinition:
	for c: CosmeticDefinition in _core_cosmetics:
		if c.source == &"default" and c.slot == slot:
			return c
	return null


func _find_collectible(world_id: StringName, collectible_id: StringName) -> HubCollectible:
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null or w.world == null:
		return null
	return w.world.find_collectible(collectible_id)


func _collectible_visible(c: HubCollectible, view: ProgressView) -> bool:
	if c.visible_when.is_empty():
		return true
	return UnlockEvaluator.evaluate_dict(c.visible_when, UnlockEvaluator.make_context(view, _registry)).unlocked


func _all_collectibles_picked(world_id: StringName, picked: Array) -> bool:
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null or w.world == null or w.world.hub_collectibles.is_empty():
		return false
	for c: HubCollectible in w.world.hub_collectibles:
		if not picked.has(String(c.collectible_id)):
			return false
	return true


## (P6-F2 BUG-0081 · RA-01) 월드 바람방울 보너스 = **월드마다 한 번**(DATA_MODEL §8.2.2 · §11.1 규칙 12). 지금 목록을 다 모았고(done)
## 선택 필드 progress.worlds.<id>.hub_collectibles_bonus가 true가 아니면 hub_collectibles_complete(rewards.json)를 주고 표시를 true로.
## 모듈이 나중에 방울을 더해도 다시 주지 않는다. 준 코인(0 = 안 줌 · 이미 줌). 쓰기는 부르는 쪽
func _settle_bell_bonus(data: SaveData, world_id: StringName, done: bool) -> int:
	if not done or _bell_bonus_paid(data, world_id):
		return 0
	var bonus: int = maxi(0, _rewards.hub_collectibles_complete_coins) if _rewards != null else 0
	data.coins = clampi(data.coins + bonus, 0, SaveData.COINS_MAX)
	_world_record_set(data, String(world_id), "hub_collectibles_bonus", true)
	return bonus


static func _bell_bonus_paid(data: SaveData, world_id: StringName) -> bool:
	var rec: Variant = data.worlds.get(String(world_id), {})
	return typeof(rec) == TYPE_DICTIONARY and (rec as Dictionary).get("hub_collectibles_bonus", false) == true


## (P6-F2 BUG-0081) 불러온 직후: 등록된 월드 중 **지금 목록**을 다 모았는데 표시가 없는 월드에 한 번 보충(옛 0.3.0 저장 ·
## 안 주운 방울을 모듈 새 판이 뺀 경우 — 영영 못 받는 일 없게). 준 월드 목록(쓰기는 부르는 쪽)
func _settle_bell_bonuses_at_load(data: SaveData) -> Array[StringName]:
	var out: Array[StringName] = []
	if _registry == null:
		return out
	var view := ProgressView.new(data)
	for w: RegisteredWorld in _registry.list_worlds():
		if w == null or w.world == null or w.world.hub_collectibles.is_empty():
			continue
		var wid: StringName = w.module_id   # 등록 키(v1 = world_id)
		var done: bool = _all_collectibles_picked(wid, Array(view.get_hub_collectibles(wid)))
		if done and not _bell_bonus_paid(data, wid):
			var paid: int = _settle_bell_bonus(data, wid, true)
			_log_info("wind bell world bonus settled at load", {"world_id": String(wid), "bonus_coins": paid})
			out.append(wid)
	return out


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


## (P6-F2 BUG-0085) 누적값은 저장 int 상한(SaveData.INT_MAX)에서 멈춘다 — 넘으면 쓰기 전 검증·옛 Core가 저장을 막지 않게
static func _add_stat(data: SaveData, key: String, n: int) -> void:
	data.stats[key] = clampi(maxi(0, Ids.to_json_int(data.stats.get(key, 0), 0)) + n, 0, SaveData.INT_MAX)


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
