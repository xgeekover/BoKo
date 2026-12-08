# expect: _tick @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var d: Dictionary = {"f": _tick}


func _tick() -> void:
	pass
