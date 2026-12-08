# expect: call_deferred @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.call_deferred("is_valid")
