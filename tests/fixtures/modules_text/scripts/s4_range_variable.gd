# expect: progress @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	for i in range(progress.stages_total):
		pass
