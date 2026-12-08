class_name UnlockEvaluator
extends RefCounted
## UnlockSpec 평가(MODULE_SYSTEM §5.5 · DATA_MODEL §8.4 — 순수 정적 함수, 결정적, 입력을 바꾸지 않는다) — P4-A 구현.
## 규칙(U-DM-09):
##   · 다른 모듈을 가리키는 조건은 대상 모듈이 **부팅에서 등록되지 않았으면**(context.registry에 그 네임스페이스가 없음) 충족 간주 → assumed.
##     단 **저장에 그 대상의 기록이 있으면** 간주하지 않고 기록으로 판정한다(이미 깬 아이는 모듈이 잠시 빠져도 같은 결과).
##   · 런타임 unavailable(그 실행에서 진입만 실패)은 "없음"이 아니다 — 레지스트리에 있으므로 평소대로 계산한다.
##   · registry가 null이면 등록 여부를 알 수 없으므로 간주하지 않는다(모든 조건을 기록으로).
##   · mode all = 모든 조건 충족(또는 간주) / any = 하나라도. requires가 비면 열림.
##   · unmet = 남은 조건(열렸으면 비움 — 안내 문장 키 core.unlock.<type>), assumed = 간주한 조건(열림 여부와 무관하게 보고).
## 공개 보조(정본에 없는 이름 — PHASE4_NOTES_A 기록 요청): 스테이지·미션·월드 잠금 판정 규칙을 한 곳에 둔다 —
##   StageManager(카드·check_open) · MissionService(오퍼) · WorldManager(카드·check_enter) · RewardCalculator(RewardGrant.unlocked)가
##   같은 함수를 쓴다(값이 서로 어긋나지 않게).


static func evaluate(spec: UnlockSpec, context: UnlockContext) -> UnlockStatus:
	var st := UnlockStatus.new()
	if spec == null or spec.requires.is_empty():
		st.unlocked = true
		return st
	var view: ProgressView = _view(context)
	var registry: WorldRegistry = context.registry if context != null else null
	var met: int = 0
	var not_met: Array[UnlockCondition] = []
	for c: UnlockCondition in spec.requires:
		var r: StringName = condition_state(c, view, registry)
		if r == &"assumed":
			st.assumed.append(c)
			met += 1
		elif r == &"met":
			met += 1
		else:
			not_met.append(c)
	if spec.mode == &"any":
		st.unlocked = met > 0
	else:
		st.unlocked = not_met.is_empty()
	if not st.unlocked:
		st.unmet = not_met
	return st


## 조건 하나의 상태: &"met" | &"assumed" | &"unmet"(공개 보조 — RewardCalculator 업적·시험이 같은 규칙을 쓴다)
static func condition_state(c: UnlockCondition, view: ProgressView, registry: WorldRegistry) -> StringName:
	if c == null:
		return &"unmet"
	var v: ProgressView = view if view != null else ProgressView.new()
	var p: Dictionary = c.params
	match c.type:
		&"always":
			return &"met"
		&"stage_completed":
			var sid := StringName(String(p.get("stage_id", "")))
			if _assume(Ids.namespace_of(String(sid)), v.has_stage_record(sid), registry):
				return &"assumed"
			return &"met" if v.is_stage_completed(sid) else &"unmet"
		&"stage_stars_at_least":
			var sid2 := StringName(String(p.get("stage_id", "")))
			if _assume(Ids.namespace_of(String(sid2)), v.has_stage_record(sid2), registry):
				return &"assumed"
			return &"met" if v.get_stage_best_stars(sid2) >= int(p.get("stars", 0)) else &"unmet"
		&"mission_completed":
			var mid := StringName(String(p.get("mission_id", "")))
			if _assume(Ids.namespace_of(String(mid)), v.get_mission_state(mid) != &"", registry):
				return &"assumed"
			return &"met" if v.is_mission_completed(mid) else &"unmet"
		&"world_completed":
			var wid := String(p.get("world_id", ""))
			if _assume(wid, _has_world_records(v, wid), registry):
				return &"assumed"
			return &"met" if v.is_world_completed(StringName(wid)) else &"unmet"
		&"world_stars_at_least":
			var wid2 := String(p.get("world_id", ""))
			if _assume(wid2, _has_world_records(v, wid2), registry):
				return &"assumed"
			return &"met" if v.stars_in_world(StringName(wid2)) >= int(p.get("stars", 0)) else &"unmet"
		&"stages_completed_in_world":
			var wid3 := String(p.get("world_id", ""))
			if _assume(wid3, _has_world_records(v, wid3), registry):
				return &"assumed"
			return &"met" if v.stages_completed_in_world(StringName(wid3)) >= int(p.get("count", 0)) else &"unmet"
		&"stars_total_at_least":
			return &"met" if v.total_stars() >= int(p.get("stars", 0)) else &"unmet"
		&"xp_at_least":
			return &"met" if v.get_xp_total() >= int(p.get("xp", 0)) else &"unmet"
	return &"unmet"


## 원본 UnlockSpec 사전(DATA_MODEL §8.4 — 모듈 문서가 보관하는 꼴)을 평가한다. 꼴이 틀리면 잠김(unlocked false, unmet 비움 — 모듈 검증이 이미 거른다)
static func evaluate_dict(spec_dict: Dictionary, context: UnlockContext) -> UnlockStatus:
	var r: Result = UnlockSpec.from_dict(spec_dict)
	if not r.ok:
		return UnlockStatus.new()
	return evaluate(r.value, context)


## 스테이지 잠금(DATA_MODEL §7.2 · GAME_DESIGN §7.1): 이미 완료 → 열림 / unlock이 있으면 그 평가 / 없으면 stage_list 첫 스테이지는 열림,
## 그 밖은 바로 앞 스테이지 완료. 레지스트리에 없는 스테이지 = 잠김(빈 상태)
static func stage_status(stage_id: StringName, context: UnlockContext) -> UnlockStatus:
	var registry: WorldRegistry = context.registry if context != null else null
	var view: ProgressView = _view(context)
	var st := UnlockStatus.new()
	if registry == null:
		return st
	var stage: StageDefinition = registry.get_stage(stage_id)
	if stage == null:
		return st
	if view.is_stage_completed(stage_id):
		st.unlocked = true
		return st
	if stage.has_unlock:
		return evaluate_dict(stage.unlock, context)
	var world_id: StringName = registry.get_stage_world_id(stage_id)
	var idx: int = registry.get_stage_index(stage_id)
	if idx <= 0:
		st.unlocked = idx == 0
		return st
	var stages: Array[StageDefinition] = registry.list_stages(world_id)
	if idx >= stages.size():
		return st
	var prev: StageDefinition = stages[idx - 1]
	st.unlocked = view.is_stage_completed(prev.stage_id)
	if not st.unlocked:
		var c := UnlockCondition.new()
		c.type = &"stage_completed"
		c.params = {"stage_id": String(prev.stage_id)}
		st.unmet.append(c)
	return st


## 미션 잠금(DATA_MODEL §8.3): unlock이 있으면 그 평가, 없으면 "첫 스테이지가 열리면 열림"(GAME_DESIGN §7.1). 저장 상태가 이미
## available·accepted·completed면 열림(한 번 열린 미션은 닫지 않는다 — SV-4와 같은 정신)
static func mission_status(mission_id: StringName, context: UnlockContext) -> UnlockStatus:
	var registry: WorldRegistry = context.registry if context != null else null
	var view: ProgressView = _view(context)
	var st := UnlockStatus.new()
	if registry == null:
		return st
	var m: MissionDefinition = registry.get_mission(mission_id)
	if m == null:
		return st
	var saved: StringName = view.get_mission_state(mission_id)
	if saved == &"available" or saved == &"accepted" or saved == &"completed":
		st.unlocked = true
		return st
	if not m.unlock.is_empty():
		return evaluate_dict(m.unlock, context)
	if m.stage_ids.is_empty():
		return st
	return stage_status(m.stage_ids[0], context)


## 월드 잠금(MODULE_SYSTEM §5.5): 저장 progress.worlds[id].unlocked(SV-4 — 한 번 열린 월드는 닫지 않음) ∨ world.json unlock 평가.
## 미등록 월드 = 잠김(빈 상태)
static func world_status(world_id: StringName, context: UnlockContext) -> UnlockStatus:
	var registry: WorldRegistry = context.registry if context != null else null
	var view: ProgressView = _view(context)
	var st := UnlockStatus.new()
	var w: RegisteredWorld = registry.get_world(world_id) if registry != null else null
	if w == null or w.world == null:
		return st
	var evaluated: UnlockStatus = evaluate_dict(w.world.unlock, context) if not w.world.unlock.is_empty() else null
	if evaluated == null:
		evaluated = UnlockStatus.new()
		evaluated.unlocked = true
	if view.is_world_unlocked(world_id) and not evaluated.unlocked:
		var kept := UnlockStatus.new()
		kept.unlocked = true
		kept.assumed = evaluated.assumed
		return kept
	return evaluated


static func make_context(view: ProgressView, registry: WorldRegistry) -> UnlockContext:
	var c := UnlockContext.new()
	c.progress = view
	c.registry = registry
	return c


# ------------------------------------------------------------------------------------------------
static func _view(context: UnlockContext) -> ProgressView:
	if context == null or context.progress == null:
		return ProgressView.new()
	return context.progress


## 간주 조건: 레지스트리를 알고 · 대상 네임스페이스가 등록되지 않았고 · 저장에 그 대상 기록이 없음
static func _assume(target_module: String, has_record: bool, registry: WorldRegistry) -> bool:
	if registry == null or target_module.is_empty():
		return false
	if registry.is_registered_namespace(StringName(target_module)):
		return false
	return not has_record


## 월드 대상 조건의 "그 대상의 기록": progress.worlds[id] 또는 그 네임스페이스의 스테이지 기록
static func _has_world_records(view: ProgressView, world_id: String) -> bool:
	if view.has_world_record(StringName(world_id)):
		return true
	for id: String in view.get_stage_ids():
		if Ids.namespace_of(id) == world_id:
			return true
	return false
