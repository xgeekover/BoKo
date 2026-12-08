# expect: var @7
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	match progress.stages_total:
		var n:
			pass
