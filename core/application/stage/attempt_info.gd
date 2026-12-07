class_name AttemptInfo
extends RefCounted
## StageEvaluator 입력(ARCHITECTURE §5.14.5, §13.0 "P1 실제 — 필드만"). 필드 뜻의 정본은 CODING_ENGINE §12.
var attempt_index: int = 0           # 저장 attempts + 1
var failures_before_success: int = 0 # 이 세션에서 성공 전 실패 수
var step_mode_used: bool = false
var hints_used_max_level: int = 0


## [P3 단계 0 스텁 — ARCHITECTURE v0.9.5 §5.14.5, Queen D-056 C-5] domain StageEvaluator에 넘길 값 객체.
## attempt_id는 비워 두고 StageManager가 채운다("<session_serial>:<generation>" — ST-5). 구현 = P3 평가 연결.
func to_facts() -> AttemptFacts:
	return null
