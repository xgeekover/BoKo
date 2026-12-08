# expect: ProjectSettings @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	ProjectSettings.get_setting("x")
