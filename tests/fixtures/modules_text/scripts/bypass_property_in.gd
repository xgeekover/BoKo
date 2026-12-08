# expect: in @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var has: bool = "_impl" in hub
