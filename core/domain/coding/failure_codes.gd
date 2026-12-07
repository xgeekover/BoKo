class_name FailureCodes
extends RefCounted
## 실패·경고 코드(DATA_MODEL §10.6 — 종료 12 + 경고 4 = 16, D-032). 메시지 키 규칙: 종료 core.fail.<code> / 경고 core.warn.<code>,
## 힌트 core.fail.<code>.hint. 변형 키(goals_not_met.<goal_type> 등)는 만드는 곳이 정한다(§10.6 "메시지 키 규칙").

const FELL_VOID: StringName = &"fell_void"
const FELL_WATER: StringName = &"fell_water"
const OUT_OF_FUEL: StringName = &"out_of_fuel"
const CONVEYOR_LOOP: StringName = &"conveyor_loop"
const GOALS_NOT_MET: StringName = &"goals_not_met"
const STEP_LIMIT: StringName = &"step_limit"
const COMMAND_LIMIT: StringName = &"command_limit"
const CALL_DEPTH_LIMIT: StringName = &"call_depth_limit"
const TIME_LIMIT: StringName = &"time_limit"
const ENDLESS_LOOP: StringName = &"endless_loop"
const VALUE_OUT_OF_RANGE: StringName = &"value_out_of_range"
const INTERNAL_ERROR: StringName = &"internal_error"
const BLOCKED: StringName = &"blocked"
const TOO_HIGH: StringName = &"too_high"
const INTERACTED_NOTHING: StringName = &"interacted_nothing"
const DOOR_LOCKED: StringName = &"door_locked"

const TERMINAL: Array[StringName] = [&"fell_void", &"fell_water", &"out_of_fuel", &"conveyor_loop", &"goals_not_met",
		&"step_limit", &"command_limit", &"call_depth_limit", &"time_limit", &"endless_loop", &"value_out_of_range",
		&"internal_error"]
const WARNINGS: Array[StringName] = [&"blocked", &"too_high", &"interacted_nothing", &"door_locked"]
const ALL: Array[StringName] = [&"fell_void", &"fell_water", &"out_of_fuel", &"conveyor_loop", &"goals_not_met",
		&"step_limit", &"command_limit", &"call_depth_limit", &"time_limit", &"endless_loop", &"value_out_of_range",
		&"internal_error", &"blocked", &"too_high", &"interacted_nothing", &"door_locked"]


static func is_known(code: StringName) -> bool:
	return ALL.has(code)


static func is_terminal(code: StringName) -> bool:
	return TERMINAL.has(code)


## 기본 메시지 키(종료 core.fail.<code> / 경고 core.warn.<code>)
static func message_key(code: StringName) -> String:
	return ("core.warn." if WARNINGS.has(code) else "core.fail.") + String(code)


static func hint_key(code: StringName) -> String:
	return "core.fail." + String(code) + ".hint"
