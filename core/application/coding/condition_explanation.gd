class_name ConditionExplanation
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-E] "왜 이 조건이 참/거짓이었나" 조건 설명 트리(CODING_ENGINE §9.3 DBG-W) —
## ExecutionDebugger.get_condition_explanation(statement_id)의 값. 트리 노드마다 {node_id, block_id, value, reason_key, args}(§9.3).
## 트리를 담는 필드 이름·모양은 정본에 없다 → PHASE3_NOTES_S "계약 변경 요청" CR-4. Queen 결정 전에는 필드를 두지 않는다.
