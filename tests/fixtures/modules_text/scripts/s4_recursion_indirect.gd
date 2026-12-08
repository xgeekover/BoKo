# expect: _ping @14
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	_ping()


func _ping() -> void:
	_pong()


func _pong() -> void:
	_ping()
