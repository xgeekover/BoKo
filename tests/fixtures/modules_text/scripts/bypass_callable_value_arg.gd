# expect: _tick @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	_store(_tick)


func _store(v: int) -> void:
	pass


func _tick() -> void:
	pass
