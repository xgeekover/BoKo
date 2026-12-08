# expect: _spin @11
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	_spin(3)


func _spin(n: int) -> void:
	if n > 0:
		_spin(n - 1)
