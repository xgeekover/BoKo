# expect: """ @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	var s: String = """abc
def""" + "x"; static var y: int = 1
