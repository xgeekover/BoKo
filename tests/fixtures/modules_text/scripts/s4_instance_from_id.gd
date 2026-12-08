# expect: instance_from_id @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	instance_from_id(1)
