# expect: get_hook_kind @9
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	pass


func get_hook_kind() -> StringName:
	return &"cutscene"
