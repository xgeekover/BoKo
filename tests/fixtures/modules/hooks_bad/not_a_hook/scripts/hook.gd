extends RefCounted
## hooks_bad: 훅 기반 클래스를 상속하지 않는다(S-5 · MT-084) — S-4도 extends에서 거부


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
