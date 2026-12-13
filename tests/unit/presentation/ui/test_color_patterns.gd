extends GdUnitTestSuite
## 색 보조 무늬(UI_UX_SPEC §7.2 마지막 열 · §8 accessibility.color_patterns · REQ-UI-801 — P6-AX, 계획 ID 없음).
## ① 블록 9색(BlockStyles.names) 모두 무늬가 있고, 다른 무리는 다른 무늬(condition·감지만 같은 ◇ — 정본 표) ② 무늬 모양 자료가 단위 칸 안 ·
## §7.2 글자 모양과 짝 ③ 칸 나누기(띠 높이 · 너비) ④ 무늬 글자색 = 띠(옆면 색) 위에서 대비가 큰 쪽 — 모든 9색에서 ≥ 4.5 ⑤ 그리기 경로가
## 9색 × 보통·고대비에서 돈다(headless = 픽셀 없음 — 모양 판정은 ①~④ 자료) ⑥ PatternBand = 설정 color_patterns를 따라 보임/숨김 · 입력·포커스 없음.
## **실물**: ColorPatterns · BlockStyles · PatternBand · 셸 없는 AppServices 조각(SettingsService — TestServices). **대역**: TestServices 기본.

const UiCheck = preload("res://tools/development/ui_check.gd")


func test_every_block_color_has_a_pattern() -> void:
	var seen: Dictionary = {}
	for style: StringName in BlockStyles.names():
		var p: StringName = ColorPatterns.pattern_of(style)
		assert_str(String(p)).override_failure_message("%s has no pattern" % style).is_not_empty()
		assert_bool(ColorPatterns.SYMBOLS.has(p)).is_true()
		assert_array(ColorPatterns.shapes_of(p)).is_not_empty()
		if seen.has(p):
			assert_array([seen[p], style]).override_failure_message("%s shares %s with %s" % [style, p, seen[p]]) \
					.contains_exactly_in_any_order([&"condition", &"sensor"])
		seen[p] = style
	assert_int(seen.size()).is_equal(8)
	# 정본 §7.2 마지막 열 글자 모양
	var expect: Dictionary = {&"motion": "›››", &"action": "•••", &"loop": "↻", &"condition": "◇", &"sensor": "◇", &"function": "✦",
			&"variable": "▪", &"math": "＋", &"logic": "∧"}
	for k: Variant in expect.keys():
		assert_str(String(ColorPatterns.SYMBOLS[ColorPatterns.pattern_of(k as StringName)])).is_equal(String(expect[k]))
	assert_str(String(ColorPatterns.pattern_of(&"unknown"))).is_empty()


func test_shapes_stay_inside_the_unit_cell() -> void:
	for p: Variant in ColorPatterns.SHAPES.keys():
		for shape: Variant in ColorPatterns.shapes_of(p as StringName):
			var d: Dictionary = shape
			assert_array(["poly", "line", "ring", "dot"]).contains([String(d["kind"])])
			var pts: Array = d.get("points", [])
			for v: Variant in pts:
				var q: Vector2 = v
				assert_bool(q.x >= 0.0 and q.x <= 1.0 and q.y >= 0.0 and q.y <= 1.0).override_failure_message("%s %s" % [p, q]).is_true()
			if d.has("center"):
				var c: Vector2 = d["center"]
				var r: float = float(d["radius"])
				assert_bool(c.x - r >= 0.0 and c.x + r <= 1.0 and c.y - r >= 0.0 and c.y + r <= 1.0).is_true()


func test_cells_fill_the_band() -> void:
	var cells: Array[Rect2] = ColorPatterns.cells(Rect2(10, 20, 14, 64))
	assert_int(cells.size()).is_equal(4)
	for c: Rect2 in cells:
		assert_vector(c.size).is_equal(Vector2(14, 14))
		assert_bool(Rect2(10, 20, 14, 64).encloses(c)).is_true()
	assert_float(cells[0].position.y - 20.0).is_equal_approx(20.0 + 64.0 - cells[3].end.y, 0.001)   # 위아래 같은 여유
	assert_array(ColorPatterns.cells(Rect2(0, 0, 0, 40))).is_empty()
	assert_int(ColorPatterns.cells(Rect2(0, 0, 48, 14)).size()).is_equal(1)                         # 가로 칩 — 정사각 1칸


func test_pattern_ink_contrasts_on_every_band() -> void:
	for style: StringName in BlockStyles.names():
		var bg: Color = BlockStyles.side_of(style)
		var ink: Color = ColorPatterns.ink_on(bg)
		var r: float = UiCheck.contrast_ratio(ink, bg)
		assert_float(r).override_failure_message("%s pattern %.2f" % [style, r]).is_greater_equal(4.5)
		assert_float(ColorPatterns.contrast_ratio(ink, bg)).is_equal_approx(r, 0.001)   # 위젯의 계산 = 검사 도구의 계산


## 그리기 경로가 9색 × 보통·고대비에서 오류 없이 돈다(headless는 픽셀을 만들지 않아 모양은 위 자료 시험이 맡는다 — 눈 확인은 UX-H07 회색조 리뷰)
func test_bands_draw_without_errors() -> void:
	var host := Control.new()
	add_child(host)
	var styles: Array[StringName] = BlockStyles.names()
	for i: int in range(styles.size()):
		var band := PatternBand.new()
		band.style_name = styles[i]
		band.position = Vector2(20.0 * float(i), 0.0)
		band.size = Vector2(ColorPatterns.BAND_WIDTH, 64.0)
		band.visible = true
		host.add_child(band)
	await get_tree().process_frame
	host.theme = ThemeFactory.build(ThemeOptions.for_settings("normal", true))
	for c: Node in host.get_children():
		(c as CanvasItem).queue_redraw()
	await get_tree().process_frame
	assert_int(host.get_child_count()).is_equal(9)
	host.queue_free()
	await get_tree().process_frame


func test_pattern_band_follows_the_setting() -> void:
	var s: AppServices = TestServices.build({})
	s.settings.load_or_default()
	var band: PatternBand = PatternBand.create(s, &"loop")
	add_child(band)
	assert_bool(band.visible).is_false()                                   # 기본 꺼짐(DATA_MODEL — color_patterns false)
	assert_int(band.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_int(band.focus_mode).is_equal(Control.FOCUS_NONE)
	assert_vector(band.custom_minimum_size).is_equal(ColorPatterns.CHIP_BAND_SIZE)
	s.settings.set_value(&"accessibility", &"color_patterns", true)
	assert_bool(band.visible).is_true()
	s.settings.set_value(&"accessibility", &"color_patterns", false)
	assert_bool(band.visible).is_false()
	band.queue_free()
	await get_tree().process_frame
	s.dispose()
