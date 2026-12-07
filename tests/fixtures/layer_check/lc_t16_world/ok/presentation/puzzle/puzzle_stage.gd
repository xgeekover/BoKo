extends Node3D
## R-14 ② 대상 밖: PuzzleStage는 3D 보드를 세션 월드에서 만든다(presentation/puzzle/** — ARCHITECTURE §2.4 R-14 ②)
var _session: Object
func build() -> void:
	var world = _session.get_world()
	print(world)
