class_name DialogueFacadeImpl
extends DialogueFacade
## DialogueFacade 구현(ARCHITECTURE §5.12.2 — P4-H). 대사 순서·내용(키)은 데이터가 정하고 훅은 표정·카메라·동작만 바꾼다.
## emote ∈ core/data/presentation/presets.json "emote"(WF-04의 8종 — DialogueBox.EMOTES와 같은 목록, 이름 일치 시험). 모르는 값 = neutral + 경고.
## 무효(대화 끝·훅 끔) 뒤 모든 호출 = false. 실사용 연출은 P6(Queen D-074 Q-P4-6) — P4는 견본 훅으로 시험.

var _host: HookHost = null
var _session: HookSession = null


func _init(host: HookHost, session: HookSession) -> void:
	_host = host
	_session = session


func is_valid() -> bool:
	return _session != null and _session.valid and _host != null and is_instance_valid(_host)


func set_emote(actor: StringName, emote: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_set_emote(_session, actor, emote)


func focus_camera(actor: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_focus_camera(_session, actor)


func play_actor_state(actor: StringName, state: StringName) -> bool:
	if not is_valid():
		return false
	return _host.facade_actor_state(_session, actor, state)
