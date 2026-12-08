# expect: FileAccess @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	FileAccess.file_exists("x")
