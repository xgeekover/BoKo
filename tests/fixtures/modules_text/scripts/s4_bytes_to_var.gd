# expect: bytes_to_var @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	bytes_to_var([])
