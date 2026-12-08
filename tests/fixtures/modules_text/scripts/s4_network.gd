# expect: HTTPRequest @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var h: HTTPRequest = null
