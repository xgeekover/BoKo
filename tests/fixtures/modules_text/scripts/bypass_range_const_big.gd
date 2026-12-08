# expect: BIG @7
extends HubPresentationHook
const BIG: int = 100000


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	for i in range(BIG):
		pass
