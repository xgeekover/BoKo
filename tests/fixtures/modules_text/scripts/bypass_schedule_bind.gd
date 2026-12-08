# expect: _tick @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.schedule(1.0, _tick.bind(1))


func _tick() -> void:
	pass
