# expect: items @9
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	if progress.world_completed:
		var items: Array = []
		items.append(1)
	items.clear()
