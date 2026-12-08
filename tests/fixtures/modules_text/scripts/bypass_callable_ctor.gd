# expect: Callable @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var c: Callable = Callable(hub, "is_valid")
