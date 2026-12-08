# expect: Vector3 @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var z: Vector3 = Vector3.ZERO
