class_name AttemptInfo
extends RefCounted
## StageEvaluator 입력(ARCHITECTURE §5.14.5, §13.0 "P1 실제 — 필드만"). 필드 뜻의 정본은 CODING_ENGINE §12.
var attempt_index: int = 0           # 저장 attempts + 1
var failures_before_success: int = 0 # 이 세션에서 성공 전 실패 수
var step_mode_used: bool = false
var hints_used_max_level: int = 0


## domain StageEvaluator에 넘길 값 객체(ARCHITECTURE v0.9.5 §5.14.5, Queen D-056 C-5 — P3-G 단계 3 구현).
## attempt_id는 비워 두고 StageManager가 채운다("<session_serial>:<generation>" — ST-5).
func to_facts() -> AttemptFacts:
	var f := AttemptFacts.new()
	f.attempt_index = attempt_index
	f.hints_used_max_level = hints_used_max_level
	f.step_mode_used = step_mode_used
	f.failures_before_success = failures_before_success
	return f
