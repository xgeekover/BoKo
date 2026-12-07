class_name ConditionExplanation
extends RefCounted
## "왜 이 조건이 참/거짓이었나" 조건 설명 트리(CODING_ENGINE v0.4.1 §9.3 DBG-W, Queen D-057 CR-4) —
## ExecutionDebugger.get_condition_explanation(statement_id)의 값. 채우는 곳 = ExecutionDebugger(P3-E).

var statement_id: String = ""           # 판단한 문장(if·if_else·repeat_until 머리)
var value: bool = false                 # 조건 값
var branch: StringName = &""            # &"then" | &"else" | &"enter" | &"exit" …(StepResult.branch와 같은 값)
var nodes: Array[Dictionary] = []       # {node_id, block_id, value, reason_key, args} — 화면에 보일 순서(위에서 아래)
