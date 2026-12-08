# expect: map @7
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var steps: Array = [1, 2]
	steps.map(func(x: int) -> int: return x)
