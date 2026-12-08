# expect: @warning_ignore @5
extends HubPresentationHook


@warning_ignore("unused_parameter")
func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	pass
