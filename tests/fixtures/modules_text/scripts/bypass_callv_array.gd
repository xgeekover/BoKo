# expect: callv @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.callv("show_" + "bubble", [&"x", "y"])
