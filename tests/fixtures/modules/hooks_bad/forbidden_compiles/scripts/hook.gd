extends HubPresentationHook
## hooks_bad: 컴파일은 되지만 금지 식별자(OS)를 쓴다 — S-4 거부, 로드 관문이 로드하지 않는다


func on_hub_entered(hub: HubFacade, _progress: HubProgressView) -> void:
	hub.show_bubble(&"lumi", OS.get_name())
