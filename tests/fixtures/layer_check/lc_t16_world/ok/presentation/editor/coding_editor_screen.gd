extends Node
## R-14 ② 통과 견본: 목표 진행·박자는 디버거·세션 질의(C6-1) · 비슷하지만 다른 이름(get_world_3d·get_world_environment·변수 world_size)
var _session: Object
var _debugger: Object
var _stage: Node3D
func refresh_goal_chip() -> void:
	var goals = _debugger.get_goal_status()
	var cloud = _session.cloud_params()
	var space = _stage.get_world_3d()
	var env = _stage.call(&"get_world_environment")
	var world_size := 3
	print(goals, cloud, space, env, world_size)
