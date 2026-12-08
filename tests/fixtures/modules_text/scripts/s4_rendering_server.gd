# expect: RenderingServer @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	RenderingServer.force_draw()
