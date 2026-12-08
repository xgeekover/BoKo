# expect: JavaScriptBridge @6
extends HubPresentationHook


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	JavaScriptBridge.eval("x")
