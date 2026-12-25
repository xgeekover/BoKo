extends GdUnitTestSuite
## 허브에서 친구 · 게시판 · 바람길 문이 광장을 본다(그래픽 점검 0.5.0 — ART_POLISH §7).
## 회전 부호가 거꾸로 들어가면 광장에서 뒷면만 보인다 — 공장섬 · 별항구에서 실제로 있던 일. 마커의 앞 = −Z(DATA_MODEL §8.2).

const WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]
const MAX_DEG: float = 60.0
const FACING: Array[String] = ["Npc*", "MissionBoard", "WindRoadGate"]


## @test-id BUG-0146
func test_friends_boards_and_gates_face_the_plaza() -> void:
	for w: String in WORLDS:
		var hub: Node3D = (load("res://modules/%s/scenes/hub.tscn" % w) as PackedScene).instantiate() as Node3D
		add_child(hub)
		var plaza: Vector3 = (hub.get_node(^"PlayerSpawn") as Node3D).global_position
		var seen: int = 0
		for pattern: String in FACING:
			for n: Node in hub.find_children(pattern, "Marker3D", false, false):
				var m: Node3D = n as Node3D
				var to: Vector3 = plaza - m.global_position
				to.y = 0.0
				var deg: float = rad_to_deg((-m.global_basis.z).angle_to(to.normalized()))
				assert_float(deg).override_failure_message("%s/%s faces %.0f degrees away from the plaza" % [w, m.name, deg]).is_less(MAX_DEG)
				seen += 1
		assert_int(seen).override_failure_message("%s: no friend, board or gate marker found" % w).is_greater_equal(4)
		hub.free()


## 바람개비 날개는 탑과 같은 쪽을 보고, 도는 날개의 움직임도 그 방향 그대로다(날개가 탑을 가르지 않게)
func test_windmill_blades_face_the_same_way_as_the_tower() -> void:
	var hub: Node3D = (load("res://modules/robo_factory/scenes/hub.tscn") as PackedScene).instantiate() as Node3D
	add_child(hub)
	var tower: Node3D = hub.get_node(^"WindmillTower") as Node3D
	for blades: String in ["WindmillBladesStill", "WindmillBladesSpin"]:
		var b: Node3D = hub.get_node(NodePath(blades)) as Node3D
		var off: Vector3 = b.global_position - tower.global_position
		off.y = 0.0
		assert_float(rad_to_deg((-tower.global_basis.z).angle_to(off.normalized()))).override_failure_message("%s is not in front of the tower" % blades).is_less(2.0)
		assert_float(rad_to_deg((-b.global_basis.z).angle_to(-tower.global_basis.z))).override_failure_message("%s is turned away from the tower" % blades).is_less(2.0)
	var spun: bool = false
	for p: Node in hub.find_children("*", "AnimationPlayer", true, false):
		for a: String in (p as AnimationPlayer).get_animation_list():
			var an: Animation = (p as AnimationPlayer).get_animation(a)
			for t: int in range(an.get_track_count()):
				if String(an.track_get_path(t)).begins_with("WindmillBladesSpin:rotation"):
					spun = true
					assert_float(angle_difference((an.track_get_key_value(t, 0) as Vector3).y, tower.rotation.y)).is_equal_approx(0.0, 0.01)
	assert_bool(spun).is_true()
	hub.free()
