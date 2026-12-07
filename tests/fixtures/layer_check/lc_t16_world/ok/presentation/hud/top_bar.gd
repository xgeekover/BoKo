extends Node
## R-14 ② 통과 견본: HUD가 디버거 한 단계 정보만 읽는다
var debugger: Object
func show_tick() -> void:
	print(debugger.get_step_info().tick)
