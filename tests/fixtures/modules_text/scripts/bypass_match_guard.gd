# expect: when @7
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	match progress.stages_total:
		1 when hub.is_valid():
			pass
