class_name StageEvaluator
extends RefCounted
## 목표 판정(ARCHITECTURE v0.9.5 §5.14.5, CODING_ENGINE §12.1) — P3-B. 순수 정적 함수: 결정적이고 입력을 바꾸지 않는다(SC-T16).
## 성공 = report.failure == null ∧ ended_by ∈ {finished, goals_met} ∧ goal_status 모두 충족(빈 목록 = 충족 — ScriptedWorld 기본, C-12).
## goal_status의 원천은 RunReport(끝 시점 목표 상태 — 컨트롤러가 world.evaluate_goals()로 채운다, §12.1)다. 여기서 보드를 다시 돌리지 않는다.
## 별(stars)은 StarRater(P4 — Queen D-056 C-6): evaluate는 stars를 0으로 두고, 평가 사슬(ST-1)이 성공이면 StarRater.rate로 채운다.

## 코드가 판정할 수 있는 목표 종류(DATA_MODEL §7.5 — 7종). TEST_PLAN SC-T17이 종류마다 성공·실패 행을 요구한다.
const KNOWN_GOAL_TYPES: Array[StringName] = [&"reach", &"collect_all", &"collect_count", &"deliver", &"activate_all",
		&"entity_state", &"resource_at_least"]
## 성공으로 끝날 수 있는 ended_by(§12.1)
const SUCCESS_ENDINGS: Array[StringName] = [&"finished", &"goals_met"]


## ended_by == stopped인 보고서 → null(평가·보상 대상 아님 — ARCHITECTURE ST-2, TEST_PLAN SC-T11, Queen D-056 C-5).
## 즉시 실행 보고서(exploration = true)도 null(CODING_ENGINE §12.3 "StageResult 없음" — ST-2와 같은 거름, N-B05).
## 필드 출처(§12.1·DATA_MODEL §10.9): 집계 3개·goal_status = report, attempt_index·hints_used_max_level·attempt_id = attempt,
## step_mode_used = report.mode ≠ run ∨ attempt.step_mode_used, fixed_after_failure = 성공 ∧ attempt.failures_before_success > 0,
## coins_collected = final_snapshot에서 수집된 coin 엔티티 id(지갑 반영은 성공만 — 보상 계산 몫), failure_code = report.failure.code,
## (P6-PR) gems_collected = 수집된 gem 엔티티 id · blocks_used_ids = attempt.blocks_used_ids(정렬·중복 제거)
## (failure가 없는데 목표 미달이면 goals_not_met).
static func evaluate(stage: StageDefinition, report: RunReport, attempt: AttemptFacts) -> StageResult:
	if report == null or report.ended_by == &"stopped" or report.exploration:
		return null
	var r := StageResult.new()
	r.stage_id = stage.stage_id if stage != null else &""
	var all_met: bool = true
	for g: Variant in report.goal_status:
		if typeof(g) != TYPE_DICTIONARY or not bool((g as Dictionary).get("satisfied", false)):
			all_met = false
	r.success = report.failure == null and SUCCESS_ENDINGS.has(report.ended_by) and all_met
	r.stars = 0
	r.blocks_used = report.blocks_used
	r.commands_executed = report.commands_executed
	r.steps_executed = report.steps_executed
	r.step_mode_used = report.mode != &"run"
	if attempt != null:
		r.attempt_id = attempt.attempt_id
		r.attempt_index = attempt.attempt_index
		r.hints_used_max_level = attempt.hints_used_max_level
		r.step_mode_used = r.step_mode_used or attempt.step_mode_used
		r.fixed_after_failure = r.success and attempt.failures_before_success > 0
	if report.failure != null:
		r.failure_code = report.failure.code
	elif not r.success and not all_met:
		r.failure_code = FailureCodes.GOALS_NOT_MET
	r.goal_status = report.goal_status.duplicate(true)
	if report.final_snapshot != null:
		for e: Variant in report.final_snapshot.entities:
			var ed: Dictionary = e
			if not bool(ed.get("collected", false)):
				continue
			match String(ed.get("type", "")):
				"coin":
					r.coins_collected.append(String(ed.get("id", "")))
				"gem":                                                  # (P6-PR) DATA_MODEL §10.9 gems_collected — coins_collected와 같은 꼴
					r.gems_collected.append(String(ed.get("id", "")))
	if attempt != null:
		r.blocks_used_ids = _sorted_unique(attempt.blocks_used_ids)
	return r


## (P6-PR — DATA_MODEL §10.9 blocks_used_ids) 프로그램에 쓴 블록 종류(functions·main·식 노드 모두, 중복 없음·정렬).
## 평가 사슬이 AttemptFacts.blocks_used_ids에 넣는다. program이 null이면 빈 목록
static func block_ids_of(program: ProgramModel) -> PackedStringArray:
	var seen: Dictionary = {}
	if program != null:
		_collect_block_ids(program.to_dict(), seen)
	var out := PackedStringArray()
	for k: Variant in seen.keys():
		out.append(String(k))
	out.sort()
	return out


static func _collect_block_ids(v: Variant, seen: Dictionary) -> void:
	match typeof(v):
		TYPE_DICTIONARY:
			var d: Dictionary = v
			var bid: Variant = d.get("block_id", null)
			if (typeof(bid) == TYPE_STRING or typeof(bid) == TYPE_STRING_NAME) and not String(bid).is_empty():
				seen[String(bid)] = true
			for k: Variant in d.keys():
				_collect_block_ids(d[k], seen)
		TYPE_ARRAY:
			for item: Variant in (v as Array):
				_collect_block_ids(item, seen)


static func _sorted_unique(ids: PackedStringArray) -> PackedStringArray:
	var seen: Dictionary = {}
	for id: String in ids:
		if not id.is_empty():
			seen[id] = true
	var out := PackedStringArray()
	for k: Variant in seen.keys():
		out.append(String(k))
	out.sort()
	return out


## 프로그램 끝 목표 미달의 FailureInfo(goals_not_met — CODING_ENGINE EC-G2·§10.3, DATA_MODEL §10.6). 모두 충족이면 null.
## 첫 미충족 목표 기준: message_key = core.fail.goals_not_met.<goal_type>, message_args = {goal_index, goal_type, current, required, left}
## (+ resource_at_least는 need·have, + 그 GoalStatus의 문장 인수 — reach n · collect_* item · deliver item·npc, P3-I 단계 6 Q6·R-β ⑤).
## 어디서 = 끝 스냅숏의 보코 칸·높이·방향. node_id·command_seq는 컨트롤러가 채운다(마지막 블록).
static func goals_not_met_failure(goal_status: Array[GoalStatus], snapshot: BoardSnapshot) -> FailureInfo:
	var miss: GoalStatus = null
	for g: GoalStatus in goal_status:
		if g != null and not g.satisfied:
			miss = g
			break
	if miss == null:
		return null
	var f := FailureInfo.make(FailureCodes.GOALS_NOT_MET)
	f.message_key = FailureCodes.message_key(FailureCodes.GOALS_NOT_MET) + "." + String(miss.type)
	if miss.type == &"entity_state" and bool(miss.message_args.get("keep", false)):
		f.message_key += ".keep"                                     # (P5-I0 CR-C4-8) "그대로 둬야 할 것을 바꿨어" — 바꾸지 못했다가 아니다
	f.message_args = {"goal_index": miss.goal_index, "goal_type": String(miss.type), "current": miss.current,
			"required": miss.required, "left": maxi(0, miss.required - miss.current)}
	for k: Variant in miss.message_args.keys():                      # 목표 종류별 문장 인수(reach n · collect item · deliver item·npc — Q6·R-β ⑤)
		f.message_args[k] = miss.message_args[k]
	if miss.type == &"resource_at_least":
		f.message_args["need"] = miss.required
		f.message_args["have"] = miss.current
	if snapshot != null and not snapshot.actor.is_empty():
		var c: Variant = MsgCodec.cell_from_json(snapshot.actor.get("cell", null))
		f.cell = c
		f.h = int(snapshot.actor.get("h", 0))
		f.facing = StringName(String(snapshot.actor.get("facing", "")))
	return f
