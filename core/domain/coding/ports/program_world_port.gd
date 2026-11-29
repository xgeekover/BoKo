@abstract
class_name ProgramWorldPort
extends RefCounted
## 인터프리터·디스패처가 보는 월드 — 감지·명령 적용 (ARCHITECTURE §5.2, D-005, ADR-0004). domain 안 포트.
## 퍼즐 모드 실구현 = BoardSimulation. v1 액터는 1명(boko)이라 actor 인수 없음.
## 모든 메서드는 동기·결정적(같은 상태 + 같은 입력 → 같은 출력). 시간·난수·I/O 금지.

## 감지 블록 평가. sensor ∈ {&"blocked", &"item", &"goal"} (BlockDefinition.execution.sensor)
@abstract func sense(sensor: StringName) -> SenseResult

## 단위 명령 1개를 보드에 적용하고 결과를 돌려준다(상태가 바뀐다).
@abstract func apply_command(command: Command) -> CommandOutcome

## 현재 목표 충족 상태(StageDefinition.goals 순서).
@abstract func evaluate_goals() -> Array[GoalStatus]

## 초기화·표현 동기화·테스트 비교용 상태 사진(tick 포함, DATA_MODEL §10.5).
@abstract func snapshot() -> BoardSnapshot
@abstract func restore(snapshot: BoardSnapshot) -> void

## 무한 반복 감지(endless_loop) 열쇠의 보드 부분 — 같은 문자열 ⇔ 이후 동작이 같은 보드 상태.
## = snapshot에서 tick을 빼고 (tick mod L)을 넣은 것, L = 이 보드 구름 발판 period의 최소공배수(없으면 1).
## v0.5 정의(AR3-020): state_key() == canonical(snapshot().to_dict() 에서 "tick" 값만 tick mod L 로 바꾼 것)
##   canonical = 키 정렬·정수 그대로의 결정적 직렬화. 별도 직렬화 금지.
@abstract func state_key() -> String
