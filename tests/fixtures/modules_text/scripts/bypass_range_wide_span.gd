# expect: range @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	for i in range(-1000, 1000):
		pass
