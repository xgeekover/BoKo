# expect: user:// @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.show_bubble(&"a", "user://save.json")
