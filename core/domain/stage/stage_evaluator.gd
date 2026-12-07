class_name StageEvaluator
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-B] 목표 판정(ARCHITECTURE v0.9.5 §5.14.5, CODING_ENGINE §12.1) — 순수 정적 함수(결정적, 입력을 바꾸지 않는다).
## 성공 = report.failure == null ∧ ended_by ∈ {finished, goals_met} ∧ goal_status 모두 충족. 별(stars)은 StarRater(P4 — C-6).

## 코드가 판정할 수 있는 목표 종류(DATA_MODEL §7.5 — 7종). TEST_PLAN SC-T17이 종류마다 성공·실패 행을 요구한다.
const KNOWN_GOAL_TYPES: Array[StringName] = [&"reach", &"collect_all", &"collect_count", &"deliver", &"activate_all",
		&"entity_state", &"resource_at_least"]


## ended_by == stopped인 보고서 → null(평가·보상 대상 아님 — ARCHITECTURE ST-2, TEST_PLAN SC-T11, Queen D-056 C-5)
static func evaluate(_stage: StageDefinition, _report: RunReport, _attempt: AttemptFacts) -> StageResult:
	return null


## 프로그램 끝 목표 미달의 FailureInfo(goals_not_met — CODING_ENGINE EC-G2, DATA_MODEL §10.6)
static func goals_not_met_failure(_goal_status: Array[GoalStatus], _snapshot: BoardSnapshot) -> FailureInfo:
	return null
