extends GdUnitTestSuite
## Dir · GridMath (D-025, DATA_MODEL §1.4). 계획 ID 없음.


func test_turn_right_is_clockwise() -> void:
	assert_int(Dir.turn_right(Dir.Facing.N)).is_equal(Dir.Facing.E)
	assert_int(Dir.turn_right(Dir.Facing.E)).is_equal(Dir.Facing.S)
	assert_int(Dir.turn_right(Dir.Facing.S)).is_equal(Dir.Facing.W)
	assert_int(Dir.turn_right(Dir.Facing.W)).is_equal(Dir.Facing.N)


func test_turn_left_reverses_turn_right() -> void:
	for d: Dir.Facing in [Dir.Facing.N, Dir.Facing.E, Dir.Facing.S, Dir.Facing.W]:
		assert_int(Dir.turn_left(Dir.turn_right(d))).is_equal(d)
		assert_int(Dir.opposite(Dir.opposite(d))).is_equal(d)
	assert_int(Dir.opposite(Dir.Facing.N)).is_equal(Dir.Facing.S)
	assert_int(Dir.opposite(Dir.Facing.E)).is_equal(Dir.Facing.W)


func test_delta_vectors_match_data_model() -> void:
	assert_that(Dir.delta(Dir.Facing.N)).is_equal(Vector2i(0, -1))
	assert_that(Dir.delta(Dir.Facing.E)).is_equal(Vector2i(1, 0))
	assert_that(Dir.delta(Dir.Facing.S)).is_equal(Vector2i(0, 1))
	assert_that(Dir.delta(Dir.Facing.W)).is_equal(Vector2i(-1, 0))


func test_codes_round_trip() -> void:
	for code: String in ["N", "E", "S", "W"]:
		assert_bool(Dir.is_code(code)).is_true()
		assert_str(Dir.to_code(Dir.from_code(code))).is_equal(code)
	assert_bool(Dir.is_code("n")).is_false()
	assert_int(Dir.from_code("Q", Dir.Facing.W)).is_equal(Dir.Facing.W)


func test_quarter_turns() -> void:
	assert_int(Dir.quarter_turns(Dir.Facing.N, Dir.Facing.E)).is_equal(1)
	assert_int(Dir.quarter_turns(Dir.Facing.N, Dir.Facing.W)).is_equal(3)
	assert_int(Dir.quarter_turns(Dir.Facing.S, Dir.Facing.S)).is_equal(0)


func test_step_and_bounds() -> void:
	assert_that(GridMath.step(Vector2i(2, 2), Dir.Facing.N)).is_equal(Vector2i(2, 1))
	assert_that(GridMath.step(Vector2i(2, 2), Dir.Facing.E, 3)).is_equal(Vector2i(5, 2))
	assert_that(GridMath.step(Vector2i(2, 2), Dir.Facing.S, -1)).is_equal(Vector2i(2, 1))
	var size := Vector2i(8, 6)
	assert_bool(GridMath.in_bounds(Vector2i(0, 0), size)).is_true()
	assert_bool(GridMath.in_bounds(Vector2i(7, 5), size)).is_true()
	assert_bool(GridMath.in_bounds(Vector2i(8, 5), size)).is_false()
	assert_bool(GridMath.in_bounds(Vector2i(-1, 0), size)).is_false()


func test_distance_adjacency_and_facing() -> void:
	assert_int(GridMath.manhattan(Vector2i(0, 0), Vector2i(3, -4))).is_equal(7)
	assert_bool(GridMath.is_adjacent(Vector2i(1, 1), Vector2i(1, 2))).is_true()
	assert_bool(GridMath.is_adjacent(Vector2i(1, 1), Vector2i(2, 2))).is_false()
	var r := GridMath.facing_towards(Vector2i(1, 1), Vector2i(0, 1))
	assert_bool(r.ok).is_true()
	assert_int(r.value).is_equal(Dir.Facing.W)
	assert_bool(GridMath.facing_towards(Vector2i(1, 1), Vector2i(3, 1)).ok).is_false()


func test_cell_index_round_trip() -> void:
	var size := Vector2i(5, 3)
	for z: int in range(size.y):
		for x: int in range(size.x):
			var c := Vector2i(x, z)
			assert_that(GridMath.index_to_cell(GridMath.cell_index(c, size), size)).is_equal(c)
	assert_int(GridMath.cell_index(Vector2i(5, 0), size)).is_equal(-1)


func test_parse_cell_json() -> void:
	var ok := GridMath.parse_cell([3.0, 2.0])
	assert_bool(ok.ok).is_true()
	assert_that(ok.value).is_equal(Vector2i(3, 2))
	for bad: Variant in [[1], [1, 2, 3], [1.5, 2], ["1", 2], {"x": 1}, null]:
		assert_bool(GridMath.parse_cell(bad).ok).override_failure_message(str(bad)).is_false()
	assert_array(GridMath.cell_to_array(Vector2i(4, 7))).contains_exactly([4, 7])
