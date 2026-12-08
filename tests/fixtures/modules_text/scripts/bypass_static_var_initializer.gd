# expect: static @3
extends HubPresentationHook
static var boom: int = OS.execute("touch", ["/tmp/pwned"])


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
