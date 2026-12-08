# expect: res:// @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	hub.play_sfx(&"res://core/evil.ogg")
