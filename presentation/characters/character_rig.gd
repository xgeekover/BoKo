@abstract
class_name CharacterRig
extends Node3D
## 캐릭터 모델 + 애니메이션의 유일한 경계(ARCHITECTURE §9.1, ADR-0010). 탐험(PlayerController)과 퍼즐(ActorView)이 같은 리그를 쓴다.
## 규칙: 제자리(in-place) 애니메이션만 — 위치 이동은 리그 밖(물리 또는 트윈)이 한다(루트 모션 금지).
## [Phase 2 단계 0 — Queen이 정본 §9.1을 그대로 옮긴 계약 파일. 구현은 ProceduralBokoRig·ProceduralNpcRig(P2-A)]
## (P6-I0 — ARCHITECTURE v0.9.18 §9.1, Queen D-114 Q-AR-2·Q-AR-3) set_reduce_motion · reset_idle_timer = 계약 메서드, 기본 = 아무것도 하지 않음
## (추상 아님 — 옛 리그·시험 대역이 그대로 맞는다). 절차 리그(ProceduralRig)가 실제 동작을 갖는다. 부르는 쪽은 has_method 없이 부른다.

signal state_finished(state: StringName)   # 한 번 재생 상태(turn/jump/interact/success/fail)가 끝났을 때

const STATES: Array[StringName] = [&"idle", &"walk", &"run", &"turn", &"jump", &"interact", &"success", &"fail"]

## state ∈ STATES. params 예: {"direction": &"right"}(turn), {"height_delta": 1}(jump),
## {"bump": true}(walk 끝에 부딪힘), {"kind": &"fall"}(fail)
@abstract func play_state(state: StringName, params: Dictionary = {}) -> void
## 1.0배속 기준 길이(초). 퍼즐 트윈 길이를 맞출 때 쓴다. 반복 상태(idle/walk/run)는 한 주기.
@abstract func get_state_duration(state: StringName) -> float
## 탐험 모드 이동 혼합: 0 = idle, 0~1 = walk, 1~2 = run
@abstract func set_locomotion(speed_ratio: float) -> void
@abstract func set_playback_speed(multiplier: float) -> void
## slot(hat/outfit/body_color/accessory) → CosmeticDefinition.visual (DATA_MODEL §11.2). visual.socket이 있으면 그 소켓에 붙인다
@abstract func apply_cosmetics(loadout: Dictionary) -> void
## 부착 지점: &"head", &"back", &"hand_r", &"face". 모든 리그 구현이 4개를 다 가진다
@abstract func get_socket(socket: StringName) -> Node3D
## 움직임 줄이기(accessibility.reduce_motion — UI_UX_SPEC §7.7): 켜면 꾸미기 움직임·두리번을 멈춘다(쉬는 자리). 상태 연출(걷기·성공·실패)은 그대로
func set_reduce_motion(_on: bool) -> void:
	pass
## 두리번 시계를 처음부터 — 아이 입력(누름·끌기·키, 마우스 올림은 세지 않음) 때 리그를 가진 쪽이 부른다
func reset_idle_timer() -> void:
	pass
