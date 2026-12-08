# expect: is @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var ok: bool = hub is HubFacade
