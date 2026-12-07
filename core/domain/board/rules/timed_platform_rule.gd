class_name TimedPlatformRule
extends RefCounted
## [P3 단계 0 스텁 — 시그니처만. 구현 = P3 단계 1(척추 — DATA_MODEL §6.3 TP-8)] 구름 발판 판정 순수 정적 함수(D-031).
## BoardSimulation과 화면 박자 표시(UI_UX_SPEC §6.15)가 같은 함수를 부른다(규칙 중복 금지). params = 엔티티 params
## {period, solid_ticks, phase}(DATA_MODEL §6.4). solid ⇔ ((tick + phase) mod period) < solid_ticks.


static func is_solid(_params: Dictionary, _tick: int) -> bool:
	return false


## &"solid" | &"gone"
static func state_at(_params: Dictionary, _tick: int) -> StringName:
	return &""


## 이 스테이지 모든 구름 발판 period의 최소공배수(없으면 1) — 무한 반복 열쇠 `tick mod L`(TP-7)
static func cycle_lcm(_stage: StageDefinition) -> int:
	return 1
