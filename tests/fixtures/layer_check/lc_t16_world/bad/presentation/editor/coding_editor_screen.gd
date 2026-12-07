extends Node
## R-14 ② 위반 견본(Queen D-065 C6-7 · R-α A3): 편집기가 세션의 월드 포트를 받는다 — 이름 기준(호출·저장한 참조·이름 문자열)
var _session: Object
func refresh_goal_chip() -> void:
	var world = _session.get_world()
	var later: Callable = _session.get_world
	var by_name = _session.call(&"get_world")
	print(world, later, by_name)
