extends GdUnitTestSuite
## 상호작용 대상 고르기(InteractionArea.pick — 순수 함수, 실물만). 규칙 = GAME_DESIGN §4.1.2: 수평 거리 ≤ 1.6 m · 정면 ±60° ·
## (보충) 높이 차 ≤ 1.5 m · 가장 가까운 하나 · 지금 고른 대상은 0.25 m 더 멀어도 유지(두 대상 사이 깜빡임 방지).

const ORIGIN := Vector3(0.0, 0.6, 0.0)
const FWD := Vector3(0.0, 0.0, -1.0)


func _c(id: StringName, pos: Vector3) -> Dictionary:
	return {"id": id, "position": pos}


func test_nearest_in_front_within_range_wins() -> void:
	var cands: Array[Dictionary] = [_c(&"far", Vector3(0.0, 0.6, -1.5)), _c(&"near", Vector3(0.3, 0.6, -1.0))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands))).is_equal("near")


func test_out_of_range_is_ignored() -> void:
	var cands: Array[Dictionary] = [_c(&"a", Vector3(0.0, 0.6, -1.7))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands))).is_equal("")
	cands = [_c(&"a", Vector3(0.0, 0.6, -1.55))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands))).is_equal("a")


func test_behind_or_beside_beyond_60_degrees_is_ignored() -> void:
	var behind: Array[Dictionary] = [_c(&"b", Vector3(0.0, 0.6, 1.0))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, behind))).is_equal("")
	var side70: Array[Dictionary] = [_c(&"s", Vector3(sin(deg_to_rad(70.0)), 0.6, -cos(deg_to_rad(70.0))))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, side70))).is_equal("")
	var side50: Array[Dictionary] = [_c(&"s", Vector3(sin(deg_to_rad(50.0)), 0.6, -cos(deg_to_rad(50.0))))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, side50))).is_equal("s")


func test_large_height_difference_is_ignored() -> void:
	var cands: Array[Dictionary] = [_c(&"up", Vector3(0.0, 2.5, -1.0))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands))).is_equal("")


func test_current_target_is_kept_a_little_longer() -> void:
	var cands: Array[Dictionary] = [_c(&"a", Vector3(0.0, 0.6, -1.75))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands, &""))).is_equal("")
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands, &"a"))).is_equal("a")


func test_equal_distance_prefers_straight_ahead() -> void:
	var r: float = 1.2
	var cands: Array[Dictionary] = [_c(&"side", Vector3(sin(deg_to_rad(40.0)) * r, 0.6, -cos(deg_to_rad(40.0)) * r)),
			_c(&"ahead", Vector3(0.0, 0.6, -r))]
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, cands))).is_equal("ahead")


func test_no_candidates_gives_none() -> void:
	var none: Array[Dictionary] = []
	assert_str(String(InteractionArea.pick(ORIGIN, FWD, none))).is_equal("")
