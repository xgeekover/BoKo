extends Node
## R-14 ② 위반 견본: HUD(보드 오버레이)도 같은 규칙 — 월드를 받아 스냅숏·목표를 직접 질의
var session: Object
func show_goals() -> void:
	print(session.get_world().evaluate_goals())
