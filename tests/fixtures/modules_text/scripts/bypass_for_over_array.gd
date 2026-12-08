# expect: [ @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	for k in [1, 2]:
		pass
