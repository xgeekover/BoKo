@abstract
class_name CommandPresenterPort
extends RefCounted
## 명령 결과를 3D로 보여 주기 — 애니메이션 재생·완료 대기 (ARCHITECTURE §5.3).
## 실구현: presentation/puzzle/board_presenter_adapter.gd (BoardPresenter(Node3D)를 감쌈)
## 계약: present()/present_outcome() 한 번에 presentation_completed를 정확히 1회 보낸다
##       — 단, cancel(g)로 취소된 세대 g 이하의 요청은 완료 신호를 보내지 않는다.

## command_seq = -1 은 성공/실패 연출(present_outcome)의 완료.
signal presentation_completed(generation: int, command_seq: int)

@abstract func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void
@abstract func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void
## 애니메이션 없이 즉시 배치(Reset·취소 후·세션 시작).
@abstract func sync_to(snapshot: BoardSnapshot) -> void
## generation 이하의 진행 중 표현을 즉시 멈춘다(트윈 kill). 완료 신호 없음.
@abstract func cancel(generation: int) -> void
## 1.0 = 기본 속도. 설정 gameplay.execution_speed.
@abstract func set_speed(multiplier: float) -> void
## 감싼 Node가 아직 유효한가(씬 전환 뒤 false).
@abstract func is_alive() -> bool
