# expect: ClassDB @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	ClassDB.instantiate("HTTPRequest")
