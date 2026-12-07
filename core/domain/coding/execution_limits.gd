class_name ExecutionLimits
extends RefCounted
## 실행 한도(DATA_MODEL §7.11 — 값 정본 CODING_ENGINE §7.1 LIM-1). 위치 정본 DATA_MODEL §14(domain/coding). P3 척추(단계 1).
## 스테이지는 FIELDS의 [하한, 상한] 안에서만 덮어쓴다(빠진 필드 = Core 기본, 범위 밖 = STAGE_LIMITS_INVALID).
## 덮어쓸 수 없는 Core 상수(LIM-2)는 아래 const.

## 필드 → [Core 기본, 스테이지 하한, 스테이지 상한]
const FIELDS: Dictionary = {
	"max_steps": [10000, 1, 20000],
	"max_commands": [300, 1, 1000],
	"max_call_depth": [16, 1, 32],
	"max_run_ms": [240000, 1000, 600000],
	"frame_step_budget": [200, 10, 2000],
}
# --- LIM-2 Core 상수(덮어쓰기 없음 — DATA_MODEL §1.5·§7.11·§10.8) ---
const MAX_NODES: int = 300
const MAX_DEPTH: int = 12
const MAX_FUNCTIONS: int = 8
const MAX_VARIABLES: int = 8
const TRACE_MAX: int = 2000
const INT_MIN: int = -9999
const INT_MAX: int = 9999
const WATCHDOG_MIN_MS: int = 8000          # 표현 감시 max(8000, 8000/속도) ms
## C6-4 제품 기본 tick 시간 상한(ms) — PERFORMANCE_PLAN §5.7 AP-PP-3
const FRAME_TIME_CAP_DEFAULT_MS: float = 2.0

var max_steps: int = 10000
var max_commands: int = 300
var max_call_depth: int = 16
var max_run_ms: int = 240000
var frame_step_budget: int = 200
## C6-4: 한 tick() 안의 VM 실행 시간 상한(ms, 루프 시작부터 ClockPort로 잰 경과가 이 값 이상이면 그 tick을 끝내고 다음 프레임에 이어
## 간다 — 결과·단계 순서 불변, DET-4, 1 ms 해상도 — CE §6.7). 0 = 끔(HeadlessRunner — VirtualClock이 tick 안에서 흐르므로). **Core 기본값만** — 스테이지 JSON의
## execution_limits로 덮어쓰지 않는다(FIELDS 밖 — merge는 바탕 한도의 값을 그대로 옮긴다)
var frame_time_cap_ms: float = FRAME_TIME_CAP_DEFAULT_MS


static func core_defaults() -> ExecutionLimits:
	return ExecutionLimits.new()


## 완전한 한도 사전(다섯 필드 모두 정수, 각각 FIELDS의 하한~상한) → ExecutionLimits. 부분 덮어쓰기는 merge.
static func from_dict(d: Dictionary) -> Result:
	var out := ExecutionLimits.new()
	for key: String in FIELDS.keys():
		var v: Variant = d.get(key, null)
		if not Ids.is_json_int(v):
			return Result.failure_code(&"limits_invalid", "execution limit %s must be an integer" % key, "", {"field": key})
		var n: int = Ids.to_json_int(v)
		var spec: Array = FIELDS[key]
		if n < int(spec[1]) or n > int(spec[2]):
			return Result.failure_code(&"limits_invalid", "execution limit %s out of range" % key, "",
					{"field": key, "value": n, "min": int(spec[1]), "max": int(spec[2])})
		out._set_field(key, n)
	return Result.success(out)


func to_dict() -> Dictionary:
	return {"max_steps": max_steps, "max_commands": max_commands, "max_call_depth": max_call_depth, "max_run_ms": max_run_ms,
			"frame_step_budget": frame_step_budget}


## Core 기본 + 스테이지 부분 덮어쓰기(StageDefinition.execution_limits 원본). 모르는 키·정수 아님·범위 밖 = STAGE_LIMITS_INVALID
## (MODULE_SYSTEM의 같은 코드). 결과는 새 객체 — 입력을 바꾸지 않는다.
static func merge(core: ExecutionLimits, stage_partial: Dictionary) -> Result:
	var base: ExecutionLimits = core if core != null else ExecutionLimits.new()
	var out := ExecutionLimits.new()
	for key: String in FIELDS.keys():
		out._set_field(key, base._get_field(key))
	out.frame_time_cap_ms = base.frame_time_cap_ms                   # C6-4 — 스테이지가 바꾸지 않는다
	for k: Variant in stage_partial.keys():
		var key: String = String(k)
		if not FIELDS.has(key):
			return Result.failure_code(&"STAGE_LIMITS_INVALID", "unknown execution limit %s" % key, "", {"field": key})
		var v: Variant = stage_partial[k]
		if not Ids.is_json_int(v):
			return Result.failure_code(&"STAGE_LIMITS_INVALID", "execution limit %s must be an integer" % key, "", {"field": key})
		var n: int = Ids.to_json_int(v)
		var spec: Array = FIELDS[key]
		if n < int(spec[1]) or n > int(spec[2]):
			return Result.failure_code(&"STAGE_LIMITS_INVALID", "execution limit %s out of stage range" % key, "",
					{"field": key, "value": n, "min": int(spec[1]), "max": int(spec[2])})
		out._set_field(key, n)
	return Result.success(out)


func _set_field(key: String, n: int) -> void:
	match key:
		"max_steps":
			max_steps = n
		"max_commands":
			max_commands = n
		"max_call_depth":
			max_call_depth = n
		"max_run_ms":
			max_run_ms = n
		"frame_step_budget":
			frame_step_budget = n


func _get_field(key: String) -> int:
	match key:
		"max_steps":
			return max_steps
		"max_commands":
			return max_commands
		"max_call_depth":
			return max_call_depth
		"max_run_ms":
			return max_run_ms
		"frame_step_budget":
			return frame_step_budget
	return 0
