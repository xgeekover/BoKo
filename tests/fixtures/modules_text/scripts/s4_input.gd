# expect: Input @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	Input.is_key_pressed(1)
