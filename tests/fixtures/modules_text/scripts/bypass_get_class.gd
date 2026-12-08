# expect: get_class @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.get_class()
