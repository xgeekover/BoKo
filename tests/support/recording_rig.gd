class_name RecordingRig
extends CharacterRig
## [테스트 대역 — tests/support 전용 · P3 단계 0 API 스텁, 구현 = P3 단계 1(척추)] CharacterRig 대역(TEST_PLAN §1.4 (나) —
## `play_state` 호출 기록, IT-CE-03). 기록 필드 이름은 FakeRig 관례(`calls`)를 따른다 — 나머지 API는 PHASE3_NOTES_S CR-16.

var calls: Array[Dictionary] = []   # {"method": StringName, "args": Array}


func play_state(_state: StringName, _params: Dictionary = {}) -> void:
	pass


func get_state_duration(_state: StringName) -> float:
	return 0.0


func set_locomotion(_speed_ratio: float) -> void:
	pass


func set_playback_speed(_multiplier: float) -> void:
	pass


func apply_cosmetics(_loadout: Dictionary) -> void:
	pass


func get_socket(_socket: StringName) -> Node3D:
	return null
