class_name CutsceneFacadeImpl
extends CutsceneFacade
## CutsceneFacade 구현(ARCHITECTURE §5.12.2 — P4-H). 무효(건너뛰기·끝·강제 종료·훅 끔) 뒤 모든 호출 = false/기본값.
## 배우(actor) = &"boko" · 이 월드 npc_id · Core 리그 키 core.rig.*(Queen D-074 Q-P4-18 — 컷신 동안만 Core가 만들고 끝나면 지운다).
## state ∈ CharacterRig.STATES(아니면 거부). 카메라 = 마커의 전역 변환(자리 + 마커 −Z 방향을 바라봄) — 움직임 줄이기면 컷(UX-R20).
## 자막 = 이 모듈 이름 영역 키(`<module_id>.…`)만 — 컷신 오버레이(CutsceneOverlay)가 그린다. 사용량 상한·예약 = HookHost(H-5).

var _host: HookHost = null
var _session: HookSession = null


func _init(host: HookHost, session: HookSession) -> void:
	_host = host
	_session = session


func is_valid() -> bool:
	return _session != null and _session.valid and _host != null and is_instance_valid(_host)


func move_camera_to(marker: StringName, duration_sec: float) -> bool:
	if not is_valid():
		return false
	return _host.facade_move_camera(_session, marker, duration_sec)


func play_actor_state(actor: StringName, state: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_actor_state(_session, actor, state)


func move_actor_to(actor: StringName, marker: StringName, duration_sec: float) -> bool:
	if not is_valid():
		return false
	return _host.facade_move_actor(_session, actor, marker, duration_sec)


func show_line(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool:
	if not is_valid():
		return false
	return _host.facade_show_line(_session, speaker, loc_key, args)


func fade(to_black: bool, duration_sec: float) -> bool:
	if not is_valid():
		return false
	return _host.facade_fade(_session, to_black, duration_sec)


func schedule(seconds: float, callback: Callable) -> bool:
	if not is_valid():
		return false
	return _host.facade_schedule(_session, &"schedule", seconds, callback)


func finish() -> void:
	if not is_valid():
		return
	_host.facade_finish(_session)
