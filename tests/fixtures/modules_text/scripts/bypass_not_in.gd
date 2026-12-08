# expect: not @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var x: bool = "a" not in ["b"]
