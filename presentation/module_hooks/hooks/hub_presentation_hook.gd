@abstract
class_name HubPresentationHook
extends ModuleScriptHook
## 허브 연출 훅(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). world.json `hub.presentation_hook`이 가리키는 모듈 스크립트가 상속한다.
## 연출만 — 진행·저장·판정을 바꿀 길이 없다(파사드에 그런 메서드가 없다, §5.12.2). 퍼즐 모드에서는 부르지 않는다(S-8).


func get_hook_kind() -> StringName:
	return &"hub_presentation"


## 허브 씬이 트리에 붙고 마커 배치가 끝난 직후 1회.
@abstract func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void


## 허브에 돌아왔을 때 진행이 바뀌었으면(스테이지 완료 등) — 허브 변화 연출.
func on_progress_changed(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass


## 허브를 떠나기 직전 1회. 이 뒤로 hub는 무효.
func on_hub_exiting() -> void:
	pass
