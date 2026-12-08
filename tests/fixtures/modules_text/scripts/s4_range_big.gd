# expect: 5000 @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	for i in range(5000):
		pass
