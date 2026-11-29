extends GdUnitTestSuite
## 끼임 감시(StuckWatchdog — 순수 판정, 실물만). "끼임" = 움직이려는데 0.6 s 동안 못 움직이고 벽에 막힌 것도 아님 / 공중에 걸려 멈춤.
## 벽 밀기(창 모드 충돌 시나리오의 "벽 5 s 밀기")는 끼임이 아니다 — 여기서 끼임으로 보면 플레이어가 벽 앞에서 순간 이동한다.

const DT: float = 1.0 / 60.0


func _run(w: StuckWatchdog, seconds: float, wants: bool, moved_per_frame: float, blocked: bool, on_floor: bool, vertical: bool) -> int:
	var trips: int = 0
	for i: int in range(int(round(seconds / DT))):
		if w.update(DT, wants, moved_per_frame, blocked, on_floor, vertical):
			trips += 1
	return trips


func test_pushing_a_wall_is_not_stuck() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, 5.0, true, 0.0, true, true, false)).is_equal(0)


func test_input_without_motion_and_no_wall_trips_after_limit() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, PlayerTuning.STUCK_SEC - 0.1, true, 0.0, false, true, false)).is_equal(0)
	assert_int(_run(w, 0.2, true, 0.0, false, true, false)).is_equal(1)
	assert_int(w.trips).is_equal(1)


func test_normal_walking_never_trips() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, 3.0, true, PlayerTuning.WALK_SPEED * DT, false, true, false)).is_equal(0)
	# 느리게라도 1 cm 넘게 움직이면 끼임 아님
	assert_int(_run(w, 3.0, true, 0.0005, false, true, false)).is_equal(0)


func test_standing_still_without_input_never_trips() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, 3.0, false, 0.0, false, true, false)).is_equal(0)


func test_hanging_mid_air_trips_even_without_input() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, 1.0, false, 0.0, false, false, false)).is_equal(1)


func test_jumping_or_falling_is_not_stuck() -> void:
	var w := StuckWatchdog.new()
	assert_int(_run(w, 2.0, true, 0.0, false, false, true)).is_equal(0)
