extends RefCounted
# builtin Script Hook 견본 — 파사드 show_bubble(·show_line(의 키 인수도 표시 지점이다.


func on_entered(facade: Variant) -> void:
	facade.show_bubble(&"npc_pip", "demo_isle.npc.npc_pip.idle.1")
	facade.show_bubble(&"npc_pip", "Hi there!")
	facade.show_line(&"boko", "안녕!")
