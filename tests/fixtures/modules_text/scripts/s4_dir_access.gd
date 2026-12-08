# expect: DirAccess @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	DirAccess.dir_exists_absolute("x")
