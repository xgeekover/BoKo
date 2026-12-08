class_name HubFacadeImpl
extends HubFacade
## HubFacade 구현(ARCHITECTURE §5.12.2 · MODULE_SYSTEM §6.4 H-4·H-5 — P4-H). 허브 씬 하나만 감싼다. Node 참조를 돌려주지 않는다.
## 무효(session.valid == false) 뒤 모든 호출 = false/기본값. 사용량 상한·거부 기록·예약은 HookHost가 한다(HOOK_FACADE_REJECTED — 경고).
## 마커 = 허브 씬(모듈 entry_scene 인스턴스) 안 이름(`^[A-Z][A-Za-z0-9]*$`). 효과 = Core 키 core.fx.*만. 소리 = core.sfx.* 또는 이 모듈 assets/ 상대 경로.
## 말풍선 키 = 이 모듈 이름 영역(`<module_id>.`)만.

var _host: HookHost = null
var _session: HookSession = null


func _init(host: HookHost, session: HookSession) -> void:
	_host = host
	_session = session


func is_valid() -> bool:
	return _session != null and _session.valid and _host != null and is_instance_valid(_host)


func has_marker(marker: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_find_marker(marker) != null


func get_marker_position(marker: StringName) -> Vector3:
	if not is_valid():
		return Vector3.ZERO
	var m: Node3D = _host.facade_find_marker(marker)
	return m.global_position if m != null and m.is_inside_tree() else (m.position if m != null else Vector3.ZERO)


func set_marker_visible(marker: StringName, visible: bool) -> bool:
	if not is_valid():
		return false
	var m: Node3D = _host.facade_find_marker(marker)
	if m == null:
		return _host.facade_reject(_session, &"set_marker_visible", "unknown marker %s" % String(marker))
	HubProps.set_subtree_enabled(m, visible)
	return true


func play_scene_animation(player_node: StringName, animation: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_play_scene_animation(_session, player_node, animation)


func spawn_effect(effect_key: StringName, at_marker: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_spawn_effect(_session, effect_key, at_marker)


func play_sfx(sound_ref: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_play_sfx(_session, sound_ref)


func show_bubble(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool:
	if not is_valid():
		return false
	return _host.facade_show_bubble(_session, speaker, loc_key, args)


func schedule(seconds: float, callback: Callable) -> bool:
	if not is_valid():
		return false
	return _host.facade_schedule(_session, &"schedule", seconds, callback)
