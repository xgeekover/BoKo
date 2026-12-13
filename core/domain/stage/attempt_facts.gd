class_name AttemptFacts
extends RefCounted
## [P3 단계 0 — 값 객체(필드만)] StageEvaluator 입력(ARCHITECTURE v0.9.5 §5.14.5, Queen D-056 C-5). domain → application 금지(§2)라
## application의 AttemptInfo 대신 이것을 받는다. 만드는 곳 = AttemptInfo.to_facts()(attempt_id는 StageManager가 채운다 — ST-5).
## 메모리 전용 — 저장하지 않는다.

var attempt_index: int = 0
var hints_used_max_level: int = 0
var step_mode_used: bool = false
var failures_before_success: int = 0
var attempt_id: String = ""      # "<session_serial>:<generation>" → StageResult.attempt_id(DATA_MODEL §10.9)
## (P6-PR) 이번 실행 프로그램의 블록 종류(StageEvaluator.block_ids_of — 중복 없음·정렬) → StageResult.blocks_used_ids.
## 채우는 곳 = 평가 사슬(StageOutcomeService.conclude가 session.get_program()으로 — 변경 요청 PHASE6_NOTES_PR). 비면 블록 업적 판정 근거 없음
var blocks_used_ids: PackedStringArray = PackedStringArray()
