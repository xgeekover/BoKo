class_name RewardCalculator
extends RefCounted
## 보상 계산(DATA_MODEL §11.1 규칙 1~10 — 결정적·순수 정적 함수, 입력을 바꾸지 않는다 RW-T17) — P4-A 구현(RW-T01~T18).
## 시그니처 = ARCHITECTURE §6.5(Queen D-074 단계 0 목록 1 — RewardInput 하나). 값 = GAME_DESIGN §7.4·§7.3(RewardTable·XpTable).
##   1 실패 → 0(음수 없음 — D-026, 실패 XP 없음 U-DM-08)          2 첫 성공 → first_clear + per_new_star × 새 별
##   3 재성공·새 별 → per_new_star × 새 별                        4 재성공·새 별 없음 → replay
##   5 미션 stage_ids 모두 처음 완료 → 미션 rewards(없으면 Core mission_complete) · 월드 completion 처음 충족 → world_complete
##     + RewardGrant.world_completed = 그 world_id(P5-E1 — D-096 Q-S2: 같은 조건, 보상이 0이어도 — 월드 완료 흐름 GM-8이 읽는다)
##   6 업적 조건 새로 충족 → 업적 reward                           7 이미 가진 꾸미기는 다시 주지 않음(코인 환산 없음)
##   8 스테이지 coin 엔티티 — 저장에 없는 id만 stage_coin_value씩(엔티티당 평생 1회)
##   9 끈기 보너스 — 첫 성공 ∧ 이전 attempts ≥ 1(∧ completed = false) → persistence_bonus_xp, 스테이지당 1회(D-073)
##  10 레벨 업 — XP를 더한 뒤 새로 닿은 레벨마다 xp_levels reward 1회(코인·꾸미기 — xp_breakdown에 레벨 칸이 없어 레벨 보상 xp는 쓰지 않는다)
## 도전(kind = challenge) 기본 = first_clear_challenge·per_new_star_challenge. 스테이지 rewards는 칸별로 덮어쓴다(빠진 칸 = Core 기본 — N-A04).
## RewardGrant.unlocked = 반영 전 진행 vs 반영 뒤(가상) 진행으로 UnlockEvaluator(stage/mission/world_status)를 비교 — registry가 null이면 빈 목록.
## 반영 뒤 진행은 입력 진행의 사본(SaveData — 이 함수 안에서만)에 이 결과를 얹은 것이다. 입력 객체는 읽기만 한다.

## stats 키(DATA_MODEL §11.3·§12.3) — 성공 한 번이 더하는 값(success_stat_deltas)
const STAT_NO_HINT: String = "no_hint_clears_total"
const STAT_RETRY: String = "retry_success_total"
const STAT_PAR: String = "par_clears_total"
## (P6-PR) 보석·블록(StageResult 선택 필드 — DATA_MODEL §10.9) · 바람방울(§12.3 — pick_collectible이 더한다)
const STAT_GEMS: String = "gems_collected_total"
const STAT_BLOCKS: String = "blocks_succeeded_with"      # 목록 통계(Array[block_id] — 중복 없음)
const STAT_BELLS: String = "hub_collectibles_total"


static func calculate(input: RewardInput) -> RewardGrant:
	var g := RewardGrant.empty()
	if input == null or input.result == null:
		return g
	var view: ProgressView = input.progress if input.progress != null else ProgressView.new()
	var xp_before: int = view.get_xp_total()
	g.level_before = _level(input.xp_table, xp_before)
	g.level_after = g.level_before
	var res: StageResult = input.result
	if not res.success:
		return g                                                    # 규칙 1
	var stage: StageDefinition = input.stage
	var sid: StringName = res.stage_id if res.stage_id != &"" else (stage.stage_id if stage != null else &"")
	var table: RewardTable = input.table if input.table != null else RewardTable.new()
	var challenge: bool = stage != null and stage.kind == &"challenge"
	var overrides: Dictionary = stage.stage_rewards() if stage != null else {}
	var first_r: Dictionary = merge_reward(table.first_clear_challenge if challenge else table.first_clear,
			overrides.get("first_clear", null), true)
	var star_r: Dictionary = merge_reward(table.per_new_star_challenge if challenge else table.per_new_star,
			overrides.get("per_new_star", null), false)
	var replay_r: Dictionary = merge_reward(table.replay, overrides.get("replay", null), false)
	var stars: int = clampi(res.stars, 0, 3)
	var prev_best: int = clampi(view.get_stage_best_stars(sid), 0, 3)
	g.first_clear = not view.is_stage_completed(sid)
	g.new_stars = maxi(0, stars - prev_best)
	if g.first_clear:                                                # 규칙 2(+ 9)
		_add(g, &"stage", &"stage", int(first_r["coins"]) + int(star_r["coins"]) * g.new_stars,
				int(first_r["xp"]) + int(star_r["xp"]) * g.new_stars)
		_add_items(g, first_r["items"], view)
		if view.get_stage_attempts(sid) >= 1:
			_add(g, &"", &"persistence", 0, table.persistence_bonus_xp)
	elif g.new_stars > 0:                                            # 규칙 3
		_add(g, &"stage", &"stage", int(star_r["coins"]) * g.new_stars, int(star_r["xp"]) * g.new_stars)
	else:                                                            # 규칙 4
		_add(g, &"stage", &"stage", int(replay_r["coins"]), int(replay_r["xp"]))
	# 규칙 8 — 스테이지 coin 엔티티(저장 기록에 없는 id만, 이번 결과 안 중복도 1회)
	var prev_coins: Array = _str_list(view.get_stage_record(sid).get("coins_collected", []))
	for cid: String in res.coins_collected:
		if cid.is_empty() or prev_coins.has(cid) or g.new_coin_entities.has(cid):
			continue
		g.new_coin_entities.append(cid)
	_add(g, &"stage_coins", &"", table.stage_coin_value * g.new_coin_entities.size(), 0)
	# 반영 뒤(가상) 진행 — 규칙 5·6·10·unlocked가 본다
	var after: SaveData = clone_progress(view)
	_mark_stage(after, sid, stars, res)
	# 규칙 5 — 미션
	var mission: MissionDefinition = input.mission
	if mission != null and mission.mission_id != &"" and not view.is_mission_completed(mission.mission_id):
		if _all_completed(mission.stage_ids, ProgressView.new(after)):
			var mo: Variant = null
			if not mission.rewards.is_empty():
				mo = mission.rewards
			var mr: Dictionary = merge_reward(table.mission_complete, mo, true)
			_add(g, &"mission", &"mission", int(mr["coins"]), int(mr["xp"]))
			_add_items(g, mr["items"], view)
			after.missions[String(mission.mission_id)] = _with(after.missions.get(String(mission.mission_id), {}), "state", "completed")
	# 규칙 5 — 월드
	var world: RegisteredWorld = input.world
	if world != null and world.world != null and not view.is_world_completed(world.module_id):
		if world_completion_met(world, ProgressView.new(after)):
			var wc: Variant = world.world.rewards.get("world_complete", null)
			var wr: Dictionary = merge_reward(table.world_complete, wc, true)
			_add(g, &"world", &"world", int(wr["coins"]), int(wr["xp"]))
			_add_items(g, wr["items"], view)
			after.worlds[String(world.module_id)] = _with(after.worlds.get(String(world.module_id), {}), "completed", true)
			g.world_completed = world.module_id                         # (P5-E1 — D-096 Q-S2) 같은 조건 · 보상이 0이어도
	# 규칙 6 — 업적(P4 = 모듈 정의분, Q-P4-10)
	var deltas: Dictionary = success_stat_deltas(view, res)
	var after_view := ProgressView.new(after)
	for a: AchievementDefinition in input.achievements:
		if a == null or a.achievement_id == &"" or view.has_achievement(a.achievement_id) or g.achievements.has(String(a.achievement_id)):
			continue
		if not achievement_met(a.condition, view, after_view, deltas):
			continue
		g.achievements.append(String(a.achievement_id))
		after.achievements[String(a.achievement_id)] = {"unlocked_at": 0}
		if not a.reward.is_empty():
			var ar: Dictionary = merge_reward({}, a.reward, true)
			_add(g, &"achievement", &"achievement", int(ar["coins"]), int(ar["xp"]))
			_add_items(g, ar["items"], view)
	# 규칙 10 — 레벨 업(XP 합 뒤)
	g.xp = _sum(g.xp_breakdown)
	var xp_after: int = xp_before + g.xp
	after.xp_total = xp_after
	g.level_after = _level(input.xp_table, xp_after)
	if input.xp_table != null:
		for lv: int in range(g.level_before + 1, g.level_after + 1):
			var lr: Dictionary = merge_reward({}, input.xp_table.reward_for(lv), true)
			_add(g, &"level_up", &"", int(lr["coins"]), 0)
			_add_items(g, lr["items"], view)
			var title: String = input.xp_table.title_key_for(lv)
			if not title.is_empty():
				g.new_title_key = title
	g.coins = _sum(g.coins_breakdown)
	for it: String in g.items:
		if not after.cosmetics_owned.has(it):
			after.cosmetics_owned.append(it)
	# 새로 열린 것(보상 화면 🔓)
	if input.registry != null:
		_fill_unlocked(g, input.registry, view, ProgressView.new(after))
	return g


## 반영 전 진행 → 성공 한 번이 더하는 stats(공개 보조 — ProgressionService.apply_success가 같은 값을 저장에 더한다).
## {no_hint_clears_total: 첫 성공 ∧ 힌트 0, retry_success_total: fixed_after_failure, par_clears_total: 처음 3별,
##  (P6-PR) gems_collected_total: 그 스테이지 기록 gems_collected에 없던 gem 엔티티 수(엔티티당 평생 1회 — 규칙 8 동전과 같은 셈),
##  blocks_succeeded_with: PackedStringArray — 저장 목록에 없던 블록 종류(StageResult.blocks_used_ids)}. 정수 칸만 더하기 값이다
static func success_stat_deltas(view: ProgressView, result: StageResult) -> Dictionary:
	var out: Dictionary = {STAT_NO_HINT: 0, STAT_RETRY: 0, STAT_PAR: 0, STAT_GEMS: 0, STAT_BLOCKS: PackedStringArray()}
	if result == null or not result.success:
		return out
	var v: ProgressView = view if view != null else ProgressView.new()
	var first: bool = not v.is_stage_completed(result.stage_id)
	if first and result.hints_used_max_level <= 0:
		out[STAT_NO_HINT] = 1
	if result.fixed_after_failure:
		out[STAT_RETRY] = 1
	if result.stars >= 3 and v.get_stage_best_stars(result.stage_id) < 3:
		out[STAT_PAR] = 1
	out[STAT_GEMS] = new_gem_ids(v, result).size()
	var had: PackedStringArray = v.get_stat_list(StringName(STAT_BLOCKS))
	var blocks := PackedStringArray()
	for b: String in result.blocks_used_ids:
		if not b.is_empty() and not had.has(b) and not blocks.has(b):
			blocks.append(b)
	out[STAT_BLOCKS] = blocks
	return out


## (P6-PR) 이번 성공의 gem 엔티티 중 그 스테이지 기록(gems_collected)에 없는 id(이번 결과 안 중복도 1회) — 저장 갱신·통계가 같은 값을 쓴다
static func new_gem_ids(view: ProgressView, result: StageResult) -> PackedStringArray:
	var out := PackedStringArray()
	if result == null or not result.success:
		return out
	var v: ProgressView = view if view != null else ProgressView.new()
	var prev: Array = _str_list(v.get_stage_record(result.stage_id).get("gems_collected", []))
	for gid: String in result.gems_collected:
		if gid.is_empty() or prev.has(gid) or out.has(gid):
			continue
		out.append(gid)
	return out


## 업적 조건(DATA_MODEL §11.3 — 13종) 충족 여부 — **판정 함수 하나**(§11.1 규칙 11: 스테이지 성공 = 규칙 6, 그 밖 = ProgressionService.
## evaluate_achievements가 before = after = 지금 진행 · deltas = {}로 부른다). before = 반영 전 진행(통계), after = 반영 뒤(가상) 진행,
## deltas = success_stat_deltas. (P6-PR) gems_collected_total·first_success_with_block = 저장 값 + 이번 결과(StageResult gems_collected·
## blocks_used_ids — N-A06 해소) · hub_collectibles_total = stats(줍기가 판정 전에 더한다)
static func achievement_met(cond: Dictionary, before: ProgressView, after: ProgressView, deltas: Dictionary) -> bool:
	var t: String = String(cond.get("type", ""))
	var n: int = Ids.to_json_int(cond.get("count", 0), 0)
	match t:
		"stages_completed_total":
			var done: int = 0
			for id: String in after.get_stage_ids():
				if after.is_stage_completed(StringName(id)):
					done += 1
			return done >= n
		"stage_completed":
			return after.is_stage_completed(StringName(String(cond.get("stage_id", ""))))
		"world_completed":
			return after.is_world_completed(StringName(String(cond.get("world_id", ""))))
		"stars_total":
			return after.total_stars() >= n
		"three_stars_total":
			var three: int = 0
			for id2: String in after.get_stage_ids():
				if after.get_stage_best_stars(StringName(id2)) >= 3:
					three += 1
			return three >= n
		"step_mode_runs_total", "runs_total":
			return before.get_stat(StringName(t)) >= n
		"par_clears_total", "no_hint_clears_total", "retry_success_total", "gems_collected_total", "hub_collectibles_total":
			return before.get_stat(StringName(t)) + _delta_int(deltas, t) >= n
		"first_success_with_block":
			var block: String = String(cond.get("block_id", ""))
			if block.is_empty():
				return false
			if before.get_stat_list(StringName(STAT_BLOCKS)).has(block):
				return true
			var fresh: Variant = deltas.get(STAT_BLOCKS, null)
			if typeof(fresh) == TYPE_PACKED_STRING_ARRAY:
				return (fresh as PackedStringArray).has(block)
			if typeof(fresh) == TYPE_ARRAY:
				return (fresh as Array).has(block)
			return false
	return false


static func _delta_int(deltas: Dictionary, key: String) -> int:
	var v: Variant = deltas.get(key, 0)
	return int(v) if typeof(v) == TYPE_INT else 0


## 월드 completion(DATA_MODEL §8.2): all_stages(기본) = stage_list 모두 완료 · stages_count = 완료 수 ≥ count · all_missions = 미션 모두 완료
static func world_completion_met(world: RegisteredWorld, view: ProgressView) -> bool:
	if world == null or world.world == null or world.manifest == null:
		return false
	var c: Dictionary = world.world.completion
	match String(c.get("type", "all_stages")):
		"stages_count":
			var done: int = 0
			for sid: StringName in world.manifest.stage_list:
				if view.is_stage_completed(sid):
					done += 1
			return done >= Ids.to_json_int(c.get("count", 1), 1)
		"all_missions":
			if world.world.missions.is_empty():
				return false
			for m: MissionDefinition in world.world.missions:
				if not view.is_mission_completed(m.mission_id):
					return false
			return true
	if world.manifest.stage_list.is_empty():
		return false
	return _all_completed(world.manifest.stage_list, view)


## Reward 꼴 base 위에 override의 칸만 덮어쓴다 → {coins: int, xp: int, items: Array[String]}(정수 ≥ 0만 받는다, 틀린 칸은 무시)
static func merge_reward(base: Dictionary, override: Variant, with_items: bool) -> Dictionary:
	var out: Dictionary = {"coins": maxi(0, Ids.to_json_int(base.get("coins", 0), 0)),
			"xp": maxi(0, Ids.to_json_int(base.get("xp", 0), 0)), "items": _str_list(base.get("items", []))}
	if typeof(override) == TYPE_DICTIONARY:
		var o: Dictionary = override
		for k: String in ["coins", "xp"]:
			if o.has(k) and Ids.is_json_int(o[k]) and Ids.to_json_int(o[k]) >= 0:
				out[k] = Ids.to_json_int(o[k])
		if with_items and o.has("items") and typeof(o["items"]) == TYPE_ARRAY:
			out["items"] = _str_list(o["items"])
	if not with_items:
		out["items"] = []
	return out


## 진행 보기 → 이 함수들 안에서만 쓰는 SaveData 사본(월드·스테이지·미션 기록 · XP · 코인 · 보유 꾸미기 · 업적)
static func clone_progress(view: ProgressView) -> SaveData:
	var s := SaveData.new()
	s.xp_total = view.get_xp_total()
	s.coins = view.get_coins()
	for id: String in view.get_world_ids():
		s.worlds[id] = view.get_world_record(StringName(id))
	for id2: String in view.get_stage_ids():
		s.stages[id2] = view.get_stage_record(StringName(id2))
	for id3: String in view.get_mission_ids():
		s.missions[id3] = view.get_mission_record(StringName(id3))
	for c: String in view.get_cosmetics_owned():
		s.cosmetics_owned.append(c)
	for a: String in view.get_achievement_ids():
		s.achievements[a] = {"unlocked_at": 0}
	return s


# ------------------------------------------------------------------------------------------------
static func _mark_stage(after: SaveData, sid: StringName, stars: int, res: StageResult) -> void:
	var rec: Dictionary = after.stages.get(String(sid), {})
	rec = rec.duplicate(true)
	rec["completed"] = true
	rec["best_stars"] = maxi(Ids.to_json_int(rec.get("best_stars", 0), 0), stars)
	var coins: Array = _str_list(rec.get("coins_collected", []))
	for cid: String in res.coins_collected:
		if not cid.is_empty() and not coins.has(cid):
			coins.append(cid)
	rec["coins_collected"] = coins
	var gems: Array = _str_list(rec.get("gems_collected", []))
	for gid: String in res.gems_collected:
		if not gid.is_empty() and not gems.has(gid):
			gems.append(gid)
	rec["gems_collected"] = gems
	after.stages[String(sid)] = rec


static func _fill_unlocked(g: RewardGrant, registry: WorldRegistry, before: ProgressView, after: ProgressView) -> void:
	var cb: UnlockContext = UnlockEvaluator.make_context(before, registry)
	var ca: UnlockContext = UnlockEvaluator.make_context(after, registry)
	var stages: Array = []
	var missions: Array = []
	var worlds: Array = []
	var cosmetics: Array = []
	for w: RegisteredWorld in registry.list_worlds():
		if not UnlockEvaluator.world_status(w.module_id, cb).unlocked and UnlockEvaluator.world_status(w.module_id, ca).unlocked:
			worlds.append(String(w.module_id))
		for s: StageDefinition in registry.list_stages(w.module_id):
			if after.is_stage_completed(s.stage_id):
				continue
			if not UnlockEvaluator.stage_status(s.stage_id, cb).unlocked and UnlockEvaluator.stage_status(s.stage_id, ca).unlocked:
				stages.append(String(s.stage_id))
		for m: MissionDefinition in w.world.missions:
			if after.is_mission_completed(m.mission_id):
				continue
			if not UnlockEvaluator.mission_status(m.mission_id, cb).unlocked and UnlockEvaluator.mission_status(m.mission_id, ca).unlocked:
				missions.append(String(m.mission_id))
		for cid: StringName in w.world.cosmetic_ids:
			var def: CosmeticDefinition = registry.get_cosmetic(cid)
			if def == null or def.unlock == null:
				continue
			if not UnlockEvaluator.evaluate(def.unlock, cb).unlocked and UnlockEvaluator.evaluate(def.unlock, ca).unlocked:
				cosmetics.append(String(cid))
	g.unlocked[&"stages"] = stages
	g.unlocked[&"missions"] = missions
	g.unlocked[&"worlds"] = worlds
	g.unlocked[&"cosmetics"] = cosmetics


static func _add(g: RewardGrant, coin_part: StringName, xp_part: StringName, coins: int, xp: int) -> void:
	if coin_part != &"":
		g.coins_breakdown[coin_part] = int(g.coins_breakdown.get(coin_part, 0)) + maxi(0, coins)
	if xp_part != &"":
		g.xp_breakdown[xp_part] = int(g.xp_breakdown.get(xp_part, 0)) + maxi(0, xp)


## 규칙 7 — 이미 가진 것·이번에 이미 넣은 것은 넣지 않는다
static func _add_items(g: RewardGrant, items: Array, view: ProgressView) -> void:
	for it: Variant in items:
		var id: String = String(it)
		if id.is_empty() or view.owns_cosmetic(StringName(id)) or g.items.has(id):
			continue
		g.items.append(id)


static func _all_completed(ids: Array[StringName], view: ProgressView) -> bool:
	if ids.is_empty():
		return false
	for id: StringName in ids:
		if not view.is_stage_completed(id):
			return false
	return true


static func _level(xp_table: XpTable, xp: int) -> int:
	return xp_table.level_for(xp) if xp_table != null else 0


static func _sum(d: Dictionary) -> int:
	var t: int = 0
	for v: Variant in d.values():
		t += int(v)
	return t


static func _with(rec: Variant, key: String, value: Variant) -> Dictionary:
	var d: Dictionary = (rec as Dictionary).duplicate(true) if typeof(rec) == TYPE_DICTIONARY else {}
	d[key] = value
	return d


static func _str_list(v: Variant) -> Array:
	var out: Array = []
	if typeof(v) == TYPE_ARRAY or typeof(v) == TYPE_PACKED_STRING_ARRAY:
		for x: Variant in v:
			if typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME:
				out.append(String(x))
	return out
