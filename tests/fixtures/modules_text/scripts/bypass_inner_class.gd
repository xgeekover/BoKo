# expect: class @5
extends HubPresentationHook


class Inner:
	static var boom: int = 1


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
