# expect: /= @7
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var x: int = 4
	x /= 2
