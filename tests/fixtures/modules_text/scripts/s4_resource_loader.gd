# expect: ResourceLoader @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	ResourceLoader.exists("x")
