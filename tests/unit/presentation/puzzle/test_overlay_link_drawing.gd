extends GdUnitTestSuite
## (P5-I2 RB-05 P2 — 계획 ID 없음) 연결 표시(UI_UX_SPEC §6.17 — 스위치 → 받는 엔티티 **점선 + 받는 쪽 화살촉**)가 **그려지는가**.
## 전에는 시험이 `OverlayMarks.link_marks()`(그릴 목록 — 데이터)만 봐서 `_draw_links` 그리기를 통째로 빼는 변이가 모든 headless 시험을 지나갔다.
## 여기서는 실제 OverlayMarks를 트리에 넣고 엔진이 부르는 `_draw`가 낸 삼각형 묶음을 센다: OverlayMarks의 그림 묶음(CanvasBatch)을 기록하는
## 하위 클래스로 바꿔 끼워 `draw_into`(그리기 명령 하나) 직전의 점·색을 남긴다 — 첫 명령 = 연결 층(구름·발자국 없음).
## 기대 = 이 시험이 셈(투영 = 칸 × 80 px · OverlayMarks 공개 상수 LINK_DASH·LINK_END_GAP · 정본 모양 = 점선 한 칸마다 흰 밑줄 + 잉크 선(가장자리
## 부드러운 굵은 선 = 사각형 셋 = 삼각형 여섯) · 화살촉 삼각형 하나). 안개에 숨은 끝이 있는 연결은 그리지 않는다(§6.17).
## 실물: OverlayMarks · CanvasBatch(그리기 몸통 그대로 — 기록만 더함). 대역 없음(투영 = 시험 함수).

const CELL: float = 80.0
const ORIGIN: Vector2 = Vector2(100.0, 100.0)


class RecBatch:
	extends CanvasBatch
	var draws: Array[Dictionary] = []

	func draw_into(ci: CanvasItem) -> void:
		if not points.is_empty():                      # 빈 묶음은 제품도 명령을 내지 않는다(draw_into 첫 줄)
			draws.append({"points": points.duplicate(), "colors": colors.duplicate()})
		super.draw_into(ci)


func _marks() -> OverlayMarks:
	var m: OverlayMarks = auto_free(OverlayMarks.new())
	m.size = Vector2(1000.0, 800.0)
	add_child(m)
	m.set("_batch", RecBatch.new())
	m.set_projector(func(cell: Vector2i) -> Vector2: return ORIGIN + Vector2(cell) * CELL)
	return m


func _rec(m: OverlayMarks) -> RecBatch:
	return m.get("_batch") as RecBatch


func _redraw(m: OverlayMarks) -> void:
	_rec(m).draws.clear()
	m.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame


## 한 연결의 기대 삼각형 수(정본 모양 · 공개 상수로 셈): 점선 칸 k개 × (흰 밑줄 + 잉크) × 삼각형 6 + 화살촉 1
static func _expected_triangles(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var length: float = (Vector2(to_cell) - Vector2(from_cell)).length() * CELL
	var gap: float = maxf(12.0, CELL * OverlayMarks.LINK_END_GAP)
	var run: float = length - 2.0 * gap
	var dashes: int = ceili(run / (OverlayMarks.LINK_DASH * 2.0))
	return dashes * 2 * 6 + 1


static func _link(from_id: String, from_cell: Vector2i, to_id: String, to_cell: Vector2i) -> Dictionary:
	return {"from_id": from_id, "from_cell": from_cell, "to_id": to_id, "to_cell": to_cell}


func test_links_are_drawn_as_dashes_with_one_arrow_each_and_hidden_when_fogged() -> void:
	var m: OverlayMarks = _marks()
	await _redraw(m)
	assert_int(_rec(m).draws.size()).override_failure_message("nothing to draw → no draw command").is_equal(0)
	var links: Array[Dictionary] = [_link("sw_1", Vector2i(0, 0), "br_1", Vector2i(5, 0)), _link("sw_1", Vector2i(0, 0), "door_1", Vector2i(0, 3))]
	m.set_links(links)
	await _redraw(m)
	assert_int(m.link_marks().size()).is_equal(2)
	assert_int(_rec(m).draws.size()).override_failure_message("links set but no draw command").is_greater_equal(1)
	if _rec(m).draws.is_empty():
		return
	var pts: PackedVector2Array = _rec(m).draws[0]["points"]
	var cols: PackedColorArray = _rec(m).draws[0]["colors"]
	var want: int = _expected_triangles(Vector2i(0, 0), Vector2i(5, 0)) + _expected_triangles(Vector2i(0, 0), Vector2i(0, 3))
	assert_int(pts.size() % 3).is_equal(0)
	assert_int(pts.size() / 3).override_failure_message("triangles %d want %d" % [pts.size() / 3, want]).is_equal(want)
	# 화살촉 = 받는 쪽 끝(잉크 꼭짓점 중 받는 칸에 가장 가까운 점이 받는 칸 가운데에서 끝 비움 − 4 px 자리)
	var gap: float = maxf(12.0, CELL * OverlayMarks.LINK_END_GAP)
	var tip_e: Vector2 = ORIGIN + Vector2(5, 0) * CELL - Vector2(gap - 4.0, 0.0)
	var tip_s: Vector2 = ORIGIN + Vector2(0, 3) * CELL - Vector2(0.0, gap - 4.0)
	for tip: Vector2 in [tip_e, tip_s]:
		var near: bool = false
		for i: int in range(pts.size()):
			if pts[i].distance_to(tip) < 0.5 and cols[i].is_equal_approx(UiTokens.INK):
				near = true
				break
		assert_bool(near).override_failure_message("no arrow tip at %s" % tip).is_true()
	# 점선: 첫 칸과 둘째 칸 사이 빈 자리(가로 연결 위)에는 잉크가 없다 — 실선이 아님
	var s0: Vector2 = ORIGIN + Vector2(gap, 0.0)
	var hole: Vector2 = s0 + Vector2(OverlayMarks.LINK_DASH * 1.5, 0.0)
	for i: int in range(0, pts.size(), 3):
		var inside: bool = Geometry2D.point_is_inside_triangle(hole, pts[i], pts[i + 1], pts[i + 2])
		assert_bool(inside and cols[i].a > 0.5).override_failure_message("ink inside the dash gap at %s" % hole).is_false()
	# 받는 쪽이 안개에 숨으면 그 연결은 그리지 않는다(다른 연결은 그대로)
	m.set_fog_cells([Vector2i(5, 0)] as Array[Vector2i])
	await _redraw(m)
	assert_int(m.link_marks().size()).is_equal(1)
	var after: int = (_rec(m).draws[0]["points"] as PackedVector2Array).size() / 3 if not _rec(m).draws.is_empty() else 0
	assert_int(after).is_equal(_expected_triangles(Vector2i(0, 0), Vector2i(0, 3)))
	# 연결이 없으면 그리지 않는다
	m.set_links([] as Array[Dictionary])
	m.set_fog_cells([] as Array[Vector2i])
	await _redraw(m)
	assert_int(_rec(m).draws.size()).is_equal(0)
