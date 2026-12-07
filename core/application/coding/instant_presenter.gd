class_name InstantPresenter
extends CommandPresenterPort
## present() 안에서 바로 완료 신호를 보내는 CommandPresenterPort 구현(ARCHITECTURE §3.2·§5.3·v0.9.6 §5.11, CODING_ENGINE §6.12) — P3 척추.
## **제품 코드**(테스트 대역 아님 — QD-1). clock이 있으면 완료 신호 **직전**에 명목 1배속 표현 시간(LIM-T6)만큼 VirtualClock을 앞당긴다
## (headless ≥ 화면 보증 LIM-T8). 결과 연출(present_outcome)은 시간을 더하지 않는다(ENDING은 시간 한도를 세지 않음 — LIM-T3).
## 포트 계약: 요청마다 완료 신호 정확히 1회 — 단 cancel(g)로 취소된 세대 g 이하의 요청은 보내지 않는다.

# LIM-T6 명목 1배속 표현 시간(ms) — CODING_ENGINE §7.3
const NOMINAL_BASE_MS: int = 600          # ① 이동·점프·회전·기다리기·상호작용·막힘
const NOMINAL_TERMINAL_MS: int = 1500     # ② 종료 실패 명령(actor_fell·out_of_fuel이 있음)이면 ① 대신
const NOMINAL_CONVEY_MS: int = 500        # ③ actor_conveyed 1개마다 더함
const NOMINAL_FRAME_MS: int = 100         # ④ 프레임 여유(30 FPS 33 ms × 최고 속도 3.0)

var presented: int = 0                    # present 호출 수(진단)
var _clock: VirtualClock = null
var _cancelled_upto: int = -1
var _speed: float = 1.0


## clock == null이면 시계를 앞당기지 않는다(단위 시험)
func _init(clock: VirtualClock = null) -> void:
	_clock = clock


## LIM-T6 명목 1배속 표현 시간(ms) — BoardPresenterAdapter·IT-CE-14도 이 함수를 읽는다
static func present_nominal_ms(events: Array[SimulationEvent]) -> int:
	var terminal: bool = false
	var conveyed: int = 0
	for e: SimulationEvent in events:
		if e == null:
			continue
		if e.type == SimulationEventTypes.ACTOR_FELL or e.type == SimulationEventTypes.OUT_OF_FUEL:
			terminal = true
		elif e.type == SimulationEventTypes.ACTOR_CONVEYED:
			conveyed += 1
	var base: int = NOMINAL_TERMINAL_MS if terminal else NOMINAL_BASE_MS
	return base + NOMINAL_CONVEY_MS * conveyed + NOMINAL_FRAME_MS


func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
	presented += 1
	if generation <= _cancelled_upto:
		return
	if _clock != null:
		_clock.advance(present_nominal_ms(events))
	presentation_completed.emit(generation, command_seq)


func present_outcome(_success: bool, _failure: FailureInfo, generation: int) -> void:
	if generation <= _cancelled_upto:
		return
	presentation_completed.emit(generation, -1)


func sync_to(_snapshot: BoardSnapshot) -> void:
	pass


func cancel(generation: int) -> void:
	_cancelled_upto = maxi(_cancelled_upto, generation)


func set_speed(multiplier: float) -> void:
	_speed = multiplier


func get_speed() -> float:
	return _speed


func is_alive() -> bool:
	return true
