# expect: for @8
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	for a in range(2):
		for b in range(2):
			for c in range(2):
				pass
