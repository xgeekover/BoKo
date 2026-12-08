# expect: . @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.get_marker_position(&"A").length()
