# expect: str_to_var @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	str_to_var("Object(Node,\"script\":null)")
