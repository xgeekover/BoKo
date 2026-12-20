extends GdUnitTestSuite
## (P7 — Queen D-142, 사용자 결정 · 계획 ID 없음) 발자국 번호(UI_UX_SPEC §6.3 "발자국 길")는 **원판 없이 숫자만** 그린다:
##   22 px 숫자(caption — 최소 글자 UX-R09) + 종이색 테두리, 불투명도 OverlayMarks.NUMBER_ALPHA(< 1) · 고대비 테마에서는 1.0.
## 예전 모양(흰 원판 지름 28 + 잉크 테두리)은 칸을 가려 보드 그림을 해친다는 사용자 의견으로 뺐다.
## 판별: 예전 코드는 발자국 길만 있어도 그림 묶음(CanvasBatch)에 원판·테두리 삼각형을 냈다 → 이 시험의 "삼각형 0"에서 실패한다.
## 실물: OverlayMarks · CanvasBatch(기록만 더한 하위 클래스) · ThemeFactory(고대비 테마). 대역 없음(투영 = 시험 함수).

const CELL: float = 80.0
const ORIGIN: Vector2 = Vector2(100.0, 100.0)


class RecBatch:
	extends CanvasBatch
	var draws: Array[Dictionary] = []

	func draw_into(ci: CanvasItem) -> void:
		if not points.is_empty():
			draws.append({"points": points.duplicate(), "colors": colors.duplicate()})
		super.draw_into(ci)


func _marks(hc: bool) -> OverlayMarks:
	var m: OverlayMarks = auto_free(OverlayMarks.new())
	m.theme = ThemeFactory.build(ThemeOptions.for_settings("normal", hc))
	m.size = Vector2(1000.0, 800.0)
	add_child(m)
	m.set("_batch", RecBatch.new())
	m.set_projector(func(cell: Vector2i) -> Vector2: return ORIGIN + Vector2(cell) * CELL)
	return m


func _redraw(m: OverlayMarks) -> void:
	(m.get("_batch") as RecBatch).draws.clear()
	m.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame


func test_path_numbers_are_drawn_without_a_disc() -> void:
	var m: OverlayMarks = _marks(false)
	var path: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 0)]
	m.set_path(path)
	await _redraw(m)
	assert_dict(m.get_path_numbers()).is_equal({Vector2i(0, 0): 1, Vector2i(1, 0): 4, Vector2i(1, 1): 3})
	assert_int(m.drawn_path_number_count()).override_failure_message("one number per visited cell (latest only)").is_equal(3)
	assert_int((m.get("_batch") as RecBatch).draws.size()) \
			.override_failure_message("footprint numbers must not draw a disc/edge (D-142) — only the number text").is_equal(0)


func test_path_number_alpha_is_translucent_and_opaque_in_high_contrast() -> void:
	assert_float(OverlayMarks.NUMBER_ALPHA).is_less(1.0)
	assert_float(OverlayMarks.NUMBER_ALPHA).is_greater_equal(0.5)
	assert_int(OverlayMarks.NUMBER_OUTLINE).is_greater(0)
	var normal: OverlayMarks = _marks(false)
	var hc: OverlayMarks = _marks(true)
	await _redraw(normal)
	assert_float(normal.path_number_alpha()).is_equal(OverlayMarks.NUMBER_ALPHA)
	assert_float(hc.path_number_alpha()).override_failure_message("high contrast keeps numbers opaque (§8)").is_equal(1.0)


func test_failure_rings_still_draw_after_the_numbers() -> void:
	var m: OverlayMarks = _marks(false)
	var path: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]
	m.set_path(path)
	var rings: Array[Vector2i] = [Vector2i(1, 0)]
	m.set_failure_rings(rings, &"")
	await _redraw(m)
	assert_int(m.drawn_path_number_count()).is_equal(2)
	assert_int((m.get("_batch") as RecBatch).draws.size()).override_failure_message("failure ring layer only").is_equal(1)
