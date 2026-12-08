# expect: @onready @3
extends HubPresentationHook
@onready var cam: int = 1


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
