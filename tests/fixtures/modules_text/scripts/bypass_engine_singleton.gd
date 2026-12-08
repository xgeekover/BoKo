# expect: Engine @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	Engine.get_singleton("OS")
