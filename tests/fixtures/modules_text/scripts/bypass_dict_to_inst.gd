# expect: dict_to_inst @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	dict_to_inst({})
