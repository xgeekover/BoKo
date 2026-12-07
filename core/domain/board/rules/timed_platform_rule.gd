class_name TimedPlatformRule
extends RefCounted
## 구름 발판 판정 순수 정적 함수(DATA_MODEL §6.3 TP-8, D-031) — P3 척추(단계 1). BoardSimulation과 화면 박자 표시(UI_UX_SPEC §6.15)가
## **이 함수만** 부른다(규칙 중복 금지). params = 엔티티 params {period, solid_ticks, phase}(DATA_MODEL §6.4 — 생략 시 4·2·0).
## solid ⇔ ((tick + phase) mod period) < solid_ticks(§6.2 CycleSpec). 파라미터 범위 검사는 모듈 검증기(MODULE_SYSTEM TPV-2).

const MECHANIC_ID: String = "timed_platform"
const DEFAULT_PERIOD: int = 4
const DEFAULT_SOLID_TICKS: int = 2
const DEFAULT_PHASE: int = 0
const STATE_ON: StringName = &"solid"
const STATE_OFF: StringName = &"gone"


static func is_solid(params: Dictionary, tick: int) -> bool:
	var period: int = _int_param(params, "period", DEFAULT_PERIOD)
	if period < 1:
		return false
	var on: int = _int_param(params, "solid_ticks", DEFAULT_SOLID_TICKS)
	var phase: int = _int_param(params, "phase", DEFAULT_PHASE)
	return posmod(tick + phase, period) < on


## &"solid" | &"gone"
static func state_at(params: Dictionary, tick: int) -> StringName:
	return STATE_ON if is_solid(params, tick) else STATE_OFF


## 이 스테이지 모든 구름 발판 period의 최소공배수(없으면 1) — 무한 반복 열쇠 `tick mod L`(TP-7, 최대 lcm(2..8) = 840)
static func cycle_lcm(stage: StageDefinition) -> int:
	var out: int = 1
	if stage == null:
		return out
	var ents: Variant = stage.to_dict().get("entities", [])
	if typeof(ents) != TYPE_ARRAY:
		return out
	for e: Variant in (ents as Array):
		if typeof(e) != TYPE_DICTIONARY or (e as Dictionary).get("type", "") != MECHANIC_ID:
			continue
		var pv: Variant = (e as Dictionary).get("params", {})
		var period: int = _int_param(pv if typeof(pv) == TYPE_DICTIONARY else {}, "period", DEFAULT_PERIOD)
		if period >= 1:
			out = _lcm(out, period)
	return out


static func _int_param(params: Dictionary, key: String, fallback: int) -> int:
	var v: Variant = params.get(key, null)
	return Ids.to_json_int(v) if Ids.is_json_int(v) else fallback


static func _lcm(a: int, b: int) -> int:
	var x: int = a
	var y: int = b
	while y != 0:
		var t: int = posmod(x, y)
		x = y
		y = t
	return a / x * b
