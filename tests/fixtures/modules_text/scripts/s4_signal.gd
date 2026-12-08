# expect: signal @3
extends HubPresentationHook
signal boom


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
