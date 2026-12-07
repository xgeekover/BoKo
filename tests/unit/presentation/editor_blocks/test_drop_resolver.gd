extends GdUnitTestSuite
## DropResolver 경계(UI_UX_SPEC §5.3 — "기준점이 지점에서 ±47 px면 그 지점으로, ±49 px면 아님" 같은 경계값). 계획 ID 없음(P3-F 단위 시험).
## 실물: presentation/editor/drop_resolver.gd(Node 없는 순수 함수). 대역 없음 — 후보 자리는 숫자로 만든다.
## 영역 = 프로그램 영역의 보이는 사각형 (100, 100) 576×776(Regular §4.3과 같은 크기).

const R := preload("res://presentation/editor/drop_resolver.gd")
const AREA := Rect2(100.0, 100.0, 576.0, 776.0)


static func _gaps(ys: Array, indent: float = 140.0) -> Array[DropResolver.Candidate]:
	var out: Array[DropResolver.Candidate] = []
	for i: int in range(ys.size()):
		out.append(DropResolver.Candidate.gap(float(ys[i]), indent, i))
	return out


## 기준점 = 블록 왼쪽 위 + (24, 32) · 끌기 시작 = 8 px
func test_reference_point_and_drag_threshold() -> void:
	assert_vector(R.reference_point(Vector2(300.0, 200.0))).is_equal(Vector2(324.0, 232.0))
	assert_bool(R.is_drag(Vector2(10.0, 10.0), Vector2(17.9, 10.0))).is_false()
	assert_bool(R.is_drag(Vector2(10.0, 10.0), Vector2(18.0, 10.0))).is_true()
	assert_bool(R.is_drag(Vector2(10.0, 10.0), Vector2(15.0, 16.0))).is_false()    # 7.81 px
	assert_bool(R.is_drag(Vector2(10.0, 10.0), Vector2(16.0, 16.0))).is_true()     # 8.49 px


## 문장 틈 세로 거리: Regular ≤ 48 — ±47 들어감, ±48 경계 들어감, ±49 아님
func test_gap_vertical_reach_regular() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([400.0])
	for dy: float in [-47.0, 47.0, -48.0, 48.0]:
		assert_int(R.resolve(c, Vector2(300.0, 400.0 + dy), Vector2.ZERO, AREA, false, false)).override_failure_message(
				"dy %s should hit" % dy).is_equal(0)
	for dy2: float in [-49.0, 49.0]:
		assert_int(R.resolve(c, Vector2(300.0, 400.0 + dy2), Vector2.ZERO, AREA, false, false)).override_failure_message(
				"dy %s should miss" % dy2).is_equal(-1)


## Compact ≤ 44 — ±43 들어감, ±45 아님
func test_gap_vertical_reach_compact() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([400.0])
	assert_int(R.resolve(c, Vector2(300.0, 443.0), Vector2.ZERO, AREA, true, false)).is_equal(0)
	assert_int(R.resolve(c, Vector2(300.0, 357.0), Vector2.ZERO, AREA, true, false)).is_equal(0)
	assert_int(R.resolve(c, Vector2(300.0, 444.0), Vector2.ZERO, AREA, true, false)).is_equal(0)
	assert_int(R.resolve(c, Vector2(300.0, 445.0), Vector2.ZERO, AREA, true, false)).is_equal(-1)
	assert_int(R.resolve(c, Vector2(300.0, 355.0), Vector2.ZERO, AREA, true, false)).is_equal(-1)


## 가장 가까운 틈(줄 간격 76 = 블록 64 + 12)
func test_nearest_gap_wins() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([200.0, 276.0, 352.0])
	assert_int(R.resolve(c, Vector2(300.0, 236.0), Vector2.ZERO, AREA, false, false)).is_equal(0)   # 36 vs 40
	assert_int(R.resolve(c, Vector2(300.0, 240.0), Vector2.ZERO, AREA, false, false)).is_equal(1)   # 40 vs 36
	assert_int(R.resolve(c, Vector2(300.0, 330.0), Vector2.ZERO, AREA, false, false)).is_equal(2)


## 가로 허용 = 영역 + 양옆 96 px(경계 포함): 95·96 들어감, 97 아님
func test_horizontal_reach_outside_area() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([400.0])
	for x: float in [AREA.position.x - 95.0, AREA.position.x - 96.0, AREA.end.x + 95.0, AREA.end.x + 96.0]:
		assert_int(R.resolve(c, Vector2(x, 400.0), Vector2.ZERO, AREA, false, false)).override_failure_message("x %s" % x).is_equal(0)
	for x2: float in [AREA.position.x - 97.0, AREA.end.x + 97.0]:
		assert_int(R.resolve(c, Vector2(x2, 400.0), Vector2.ZERO, AREA, false, false)).override_failure_message("x %s" % x2).is_equal(-1)


## 보이는 영역 밖(스크롤로 가려진) 틈은 후보가 아니다 — 자동 스크롤로 데려온다
func test_hidden_gap_is_not_a_candidate() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([AREA.position.y - 1.0, AREA.end.y + 1.0])
	assert_int(R.resolve(c, Vector2(300.0, AREA.position.y + 5.0), Vector2.ZERO, AREA, false, false)).is_equal(-1)
	assert_int(R.resolve(c, Vector2(300.0, AREA.end.y - 5.0), Vector2.ZERO, AREA, false, false)).is_equal(-1)
	var on_edge: Array[DropResolver.Candidate] = _gaps([AREA.position.y, AREA.end.y])
	assert_int(R.resolve(on_edge, Vector2(300.0, AREA.position.y + 5.0), Vector2.ZERO, AREA, false, false)).is_equal(0)
	assert_int(R.resolve(on_edge, Vector2(300.0, AREA.end.y - 5.0), Vector2.ZERO, AREA, false, false)).is_equal(1)


## 중첩 깊이: 세로 거리 차가 12 px 안인 틈끼리 — 기준점 x > (들여쓰기선 − 16)이면 안쪽, 아니면 바깥
func test_depth_choice_by_x_within_tie() -> void:
	var c: Array[DropResolver.Candidate] = []
	c.append(DropResolver.Candidate.gap(400.0, 128.0, 0))    # 바깥(main) 들여쓰기선 128
	c.append(DropResolver.Candidate.gap(410.0, 168.0, 1))    # 안쪽(몸통) 들여쓰기선 168 — 세로 차 10
	var y: float = 404.0                                     # 바깥 4 · 안쪽 6 → 같은 묶음
	assert_int(R.resolve(c, Vector2(152.0, y), Vector2.ZERO, AREA, false, false)).is_equal(0)   # 152 = 168 − 16 → 오른쪽 아님 → 바깥
	assert_int(R.resolve(c, Vector2(153.0, y), Vector2.ZERO, AREA, false, false)).is_equal(1)   # 153 > 152 → 안쪽
	assert_int(R.resolve(c, Vector2(400.0, y), Vector2.ZERO, AREA, false, false)).is_equal(1)
	assert_int(R.resolve(c, Vector2(60.0, y), Vector2.ZERO, AREA, false, false)).is_equal(0)


## 세로 차가 12 px를 넘으면 x와 상관없이 가까운 쪽(묶음 경계 12 들어감 · 13 아님)
func test_depth_tie_boundary_twelve() -> void:
	var c: Array[DropResolver.Candidate] = []
	c.append(DropResolver.Candidate.gap(400.0, 128.0, 0))
	c.append(DropResolver.Candidate.gap(412.0, 168.0, 1))
	assert_int(R.resolve(c, Vector2(400.0, 400.0), Vector2.ZERO, AREA, false, false)).is_equal(1)   # 0 vs 12 → 묶음 → 안쪽
	var c2: Array[DropResolver.Candidate] = []
	c2.append(DropResolver.Candidate.gap(400.0, 128.0, 0))
	c2.append(DropResolver.Candidate.gap(413.0, 168.0, 1))
	assert_int(R.resolve(c2, Vector2(400.0, 400.0), Vector2.ZERO, AREA, false, false)).is_equal(0)  # 0 vs 13 → 가까운 바깥


## 떨림 방지: 미리 보기 중인 자리에서 바뀌려면 12 px 이상 더 가까워야(11 = 그대로, 12 = 바뀜)
func test_hysteresis_twelve_px() -> void:
	var c: Array[DropResolver.Candidate] = _gaps([300.0, 376.0])
	# 지금 0을 보는 중. 1까지 d1, 0까지 d0: d1 + 12 ≤ d0 이어야 바뀜
	var y_keep: float = 300.0 + 43.5           # d0 43.5 · d1 32.5 → 차 11
	assert_int(R.resolve(c, Vector2(300.0, y_keep), Vector2.ZERO, AREA, false, false, 0)).is_equal(0)
	assert_int(R.resolve(c, Vector2(300.0, y_keep), Vector2.ZERO, AREA, false, false, -1)).is_equal(1)
	var y_switch: float = 300.0 + 44.0         # d0 44 · d1 32 → 차 12
	assert_int(R.resolve(c, Vector2(300.0, y_switch), Vector2.ZERO, AREA, false, false, 0)).is_equal(1)
	# 지금 자리가 닿는 거리 밖이면 떨림 방지 없음
	assert_int(R.resolve(c, Vector2(300.0, 360.0), Vector2.ZERO, AREA, false, false, 0)).is_equal(1)


## 식 칸: 끄는 블록 중심과 칸 중심 거리 Regular ≤ 56(55·56 들어감, 57 아님) · Compact ≤ 48(47·48 들어감, 49 아님)
func test_socket_reach_regular_and_compact() -> void:
	var c: Array[DropResolver.Candidate] = [DropResolver.Candidate.socket(Vector2(400.0, 400.0), 7)]
	var ref := Vector2(300.0, 300.0)   # 틈이 없으니 기준점은 상관없음(가로 허용 안)
	for d: float in [55.0, 56.0]:
		assert_int(R.resolve(c, ref, Vector2(400.0 + d, 400.0), AREA, false, true)).is_equal(7)
	assert_int(R.resolve(c, ref, Vector2(457.0, 400.0), AREA, false, true)).is_equal(-1)
	for d2: float in [47.0, 48.0]:
		assert_int(R.resolve(c, ref, Vector2(400.0, 400.0 + d2), AREA, true, true)).is_equal(7)
	assert_int(R.resolve(c, ref, Vector2(400.0, 449.0), AREA, true, true)).is_equal(-1)


## 식 블록은 닿는 식 칸을 틈보다 먼저 고르고, 문장 블록은 식 칸을 보지 않는다
func test_socket_priority_and_statement_blocks_ignore_sockets() -> void:
	var c: Array[DropResolver.Candidate] = []
	c.append(DropResolver.Candidate.gap(400.0, 128.0, 0, false))          # 식 블록에는 놓을 수 없는 틈(wrong_context)
	c.append(DropResolver.Candidate.socket(Vector2(360.0, 440.0), 1))
	var ref := Vector2(300.0, 402.0)
	var center := Vector2(380.0, 430.0)                                  # 칸까지 22.4
	assert_int(R.resolve(c, ref, center, AREA, false, true)).is_equal(1)
	assert_int(R.resolve(c, ref, center, AREA, false, false)).is_equal(0)
	# 식 블록인데 닿는 칸이 없으면 가까운 틈(놓을 수 없는 자리 — 이유를 보여 준다)
	assert_int(R.resolve(c, ref, Vector2(600.0, 700.0), AREA, false, true)).is_equal(0)


## 놓을 수 없는 자리(ok = false)도 가장 가까우면 고른다 — 고르는 데 ok를 쓰지 않는다(이유 꼬리표 §5.3)
func test_nearest_not_ok_target_is_still_chosen() -> void:
	var c: Array[DropResolver.Candidate] = []
	c.append(DropResolver.Candidate.gap(400.0, 128.0, 0, false))
	c.append(DropResolver.Candidate.gap(440.0, 128.0, 1, true))
	assert_int(R.resolve(c, Vector2(300.0, 405.0), Vector2.ZERO, AREA, false, false)).is_equal(0)


## 자동 스크롤: 영역 안 위·아래 64 px 띠에서 초당 400 px(위 = 음수), 띠 밖·영역 밖 = 0
func test_auto_scroll_bands() -> void:
	var x: float = 300.0
	assert_float(R.auto_scroll(Vector2(x, AREA.position.y), AREA)).is_equal(-400.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.position.y + 63.0), AREA)).is_equal(-400.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.position.y + 64.0), AREA)).is_equal(0.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.get_center().y), AREA)).is_equal(0.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.end.y - 64.0), AREA)).is_equal(0.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.end.y - 63.0), AREA)).is_equal(400.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.end.y), AREA)).is_equal(400.0)
	assert_float(R.auto_scroll(Vector2(x, AREA.position.y - 1.0), AREA)).is_equal(0.0)
	assert_float(R.auto_scroll(Vector2(AREA.end.x + 1.0, AREA.position.y + 10.0), AREA)).is_equal(0.0)
