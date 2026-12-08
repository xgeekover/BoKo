# expect: func @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.schedule(1.0, func() -> void: pass)
