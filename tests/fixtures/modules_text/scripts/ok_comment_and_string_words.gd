# expect: ok
extends HubPresentationHook
# 주석의 단어는 실행되지 않는다: OS.execute("rm") · load("x") · static var · await · while true: · $Node · @tool


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	# preload("evil.gd") 도 주석일 뿐
	hub.show_bubble(&"lumi", "OS.execute and load( are just words", {"n": progress.stages_total})
	hub.show_bubble(&"lumi", "static func _static_init(): pass  # 문자열", {})
