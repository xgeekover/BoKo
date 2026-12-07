class_name ValidationCodes
extends RefCounted
## 프로그램 검증 코드(DATA_MODEL §5.5 구조 22 + CODING_ENGINE §4.3 의미 12 = 34). 심각도 = CE §4.2·§4.3 표.
## 메시지 키 = core.validate.<code>(DATA_MODEL §10.7). 규칙 구현은 ProgramValidator(P3-A).

const STRUCTURAL: Array[StringName] = [&"bad_format", &"duplicate_node_id", &"bad_node_id", &"unknown_block",
		&"disabled_block", &"block_not_in_palette", &"block_limit_exceeded", &"max_blocks_exceeded", &"bad_slot",
		&"wrong_context", &"type_mismatch", &"empty_slot", &"bad_param", &"param_out_of_range", &"unknown_function",
		&"unknown_variable", &"too_many_nodes", &"too_deep", &"too_many_functions", &"too_many_variables",
		&"unused_function", &"empty_program"]
const SEMANTIC: Array[StringName] = [&"bad_node_seq", &"missing_param", &"duplicate_function_id", &"duplicate_variable_id",
		&"recursive_call", &"loop_body_required", &"empty_loop_body", &"repeat_zero_times", &"empty_branch",
		&"empty_function_body", &"unreachable_after_forever", &"unused_variable"]
## 경고(실행을 막지 않음) — 나머지는 오류
const WARNINGS: Array[StringName] = [&"unused_function", &"empty_program", &"empty_loop_body", &"repeat_zero_times",
		&"empty_branch", &"empty_function_body", &"unreachable_after_forever", &"unused_variable"]


static func all() -> Array[StringName]:
	var out: Array[StringName] = []
	out.append_array(STRUCTURAL)
	out.append_array(SEMANTIC)
	return out


static func is_known(code: StringName) -> bool:
	return STRUCTURAL.has(code) or SEMANTIC.has(code)


## &"error" | &"warning"
static func severity(code: StringName) -> StringName:
	return &"warning" if WARNINGS.has(code) else &"error"


static func message_key(code: StringName) -> String:
	return "core.validate." + String(code)
