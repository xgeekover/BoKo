extends GdUnitTestSuite
## UI 정적 검사기 `tools/development/ui_check.gd`의 판정 몸통 — 계획 표 밖 회귀 시험(ID 없음 — 계획 ID UX-A01·A02·A04·A05·A06·A11은
## `tests/integration/ui/`가 실제 화면에 같은 함수를 쓴다). 지금 화면에 없는 경우(편집기 보조 48 · 제어 바 16 · 겹침 · 좁은 주 행동 · 덮어쓴 글자
## 크기 · 모르는 글자)를 손으로 만든 컨트롤 나무로 경계 양쪽에서 확인한다. CIEDE2000은 Sharma·Wu·Dalal(2005) 시험 자료로 확인.
## **실물만**(대역 없음): 검사기 정적 함수 + 같은 파일 CLI를 하위 프로세스로 한 번.

const UiCheck = preload("res://tools/development/ui_check.gd")

var _root: Control = null


func before_test() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.size = Vector2(1920.0, 1080.0)
	add_child(_root)


func after_test() -> void:
	_root.queue_free()
	await get_tree().process_frame


func _button(button_name: String, rect: Rect2, variation: StringName = &"SecondaryButton", parent: Node = null) -> Button:
	var b := Button.new()
	b.name = button_name
	b.theme_type_variation = variation
	(parent if parent != null else _root).add_child(b)
	b.position = rect.position
	b.size = rect.size
	return b


# ------------------------------------------------------------------------------------------------ UX-A01 · A06 몸통
func test_pressable_controls_are_collected_and_measured() -> void:
	var ok := _button("Ok", Rect2(0, 0, 64, 64))
	var small := _button("Small", Rect2(100, 0, 63, 64))
	var label := Label.new()
	label.text = "x"
	_root.add_child(label)
	var slider := HSlider.new()
	_root.add_child(slider)
	slider.position = Vector2(0, 200)
	slider.size = Vector2(480, 64)
	var hidden := _button("Hidden", Rect2(0, 400, 10, 10))
	hidden.visible = false
	var tile := Control.new()          # 포커스를 받는 사용자 컨트롤(블록 타일 같은) = 누를 수 있음
	tile.name = "Tile"
	tile.focus_mode = Control.FOCUS_ALL
	_root.add_child(tile)
	tile.position = Vector2(600, 0)
	tile.size = Vector2(47, 47)
	var aux := Control.new()           # 편집기 보조 대상 — 48 기준
	aux.name = "Aux"
	aux.add_to_group(UiCheck.AUX_GROUP)
	_root.add_child(aux)
	aux.position = Vector2(800, 0)
	aux.size = Vector2(48, 48)
	var inner := _button("Inner", Rect2(4, 4, 20, 20), &"SecondaryButton", ok)   # 버튼 안 버튼 = 바깥 버튼의 일부(더 보지 않음)
	await get_tree().process_frame
	var found: Array[Control] = UiCheck.hit_controls(_root)
	assert_array(found).contains_exactly_in_any_order([ok, small, slider, tile, aux])
	assert_bool(found.has(label) or found.has(hidden) or found.has(inner)).is_false()
	var probs := UiCheck.min_size_problems(found, _root, "w")
	assert_array(Array(probs)).contains_exactly_in_any_order(["w: Small hit area 63.0x64.0 < 64x64", "w: Tile hit area 47.0x47.0 < 64x64"])
	aux.size = Vector2(47, 48)
	assert_array(Array(UiCheck.min_size_problems(found, _root, "w"))).contains(["w: Aux hit area 47.0x48.0 < 48x48"])
	# 예외 목록(경로 → 이유)
	var only_small: Array[Control] = [small]
	assert_array(Array(UiCheck.min_size_problems(only_small, _root, "w", {"Small": "test"}))).is_empty()


func test_primary_action_size_and_count() -> void:
	var p := _button("Go", Rect2(0, 0, 200, 80), &"PrimaryButton")
	var run := _button("Run", Rect2(300, 0, 199, 96), &"RunButton")
	_button("Other", Rect2(600, 0, 200, 64))
	await get_tree().process_frame
	assert_bool(UiCheck.is_primary(p)).is_true()
	assert_int(UiCheck.primary_count(_root)).is_equal(2)
	var probs := UiCheck.min_size_problems(UiCheck.hit_controls(_root), _root, "w")
	assert_array(Array(probs)).is_equal(["w: Run primary action 199.0x96.0 < 200x80 (UX-R08)"])
	p.size = Vector2(240, 79)
	assert_int(UiCheck.min_size_problems(UiCheck.hit_controls(_root), _root, "w").size()).is_equal(2)
	run.visible = false
	assert_int(UiCheck.primary_count(_root)).is_equal(1)


# ------------------------------------------------------------------------------------------------ UX-A02 몸통
func test_rect_gap_and_spacing_rules() -> void:
	assert_float(UiCheck.rect_gap(Rect2(0, 0, 10, 10), Rect2(22, 0, 10, 10))).is_equal(12.0)
	assert_float(UiCheck.rect_gap(Rect2(0, 0, 10, 10), Rect2(13, 14, 10, 10))).is_equal_approx(5.0, 0.0001)
	assert_float(UiCheck.rect_gap(Rect2(0, 0, 10, 10), Rect2(10, 0, 10, 10))).is_equal(0.0)
	assert_float(UiCheck.rect_gap(Rect2(0, 0, 10, 10), Rect2(5, 5, 10, 10))).is_equal(-1.0)
	_button("A", Rect2(0, 0, 64, 64))
	_button("B", Rect2(76, 0, 64, 64))          # 12 — 통과
	_button("C", Rect2(151, 0, 64, 64))         # B와 11 — 실패
	_button("D", Rect2(0, 100, 64, 64))
	_button("E", Rect2(30, 120, 64, 64))        # D와 겹침
	_button("Bar1", Rect2(0, 300, 96, 96), &"ControlBarButton")
	_button("Bar2", Rect2(111, 300, 96, 96), &"RunButton")     # 제어 바끼리 15 — 실패(16)
	_button("Bar3", Rect2(223, 300, 96, 96), &"ControlBarButton")   # Bar2와 16 — 통과
	await get_tree().process_frame
	var probs := UiCheck.spacing_problems(UiCheck.hit_controls(_root), _root, "w")
	assert_array(Array(probs)).contains_exactly_in_any_order(["w: B and C only 11.0 px apart (< 12)", "w: D overlaps E",
			"w: Bar1 and Bar2 only 15.0 px apart (< 16)"])
	assert_array(Array(UiCheck.spacing_problems(UiCheck.hit_controls(_root), _root, "w", {"C | B": "x", "D | E": "x", "Bar1 | Bar2": "x"}))).is_empty()


# ------------------------------------------------------------------------------------------------ UX-A04 몸통
func test_font_size_roles_and_overrides() -> void:
	var t := Theme.new()
	t.default_font_size = 24
	t.set_font_size("font_size", "Label", 24)
	t.set_type_variation("CaptionLabel", "Label")
	t.set_font_size("font_size", "CaptionLabel", 22)
	t.set_font_size("font_size", "Button", 26)
	t.set_type_variation("FancyButton", "Button")       # 표에 없는 버튼 변형 → 바탕 타입으로 button 역할
	t.set_font_size("font_size", "FancyButton", 25)
	t.set_type_variation("TitleLabel", "Label")
	t.set_font_size("font_size", "TitleLabel", 60)
	var checked: Array[String] = []
	var probs := UiCheck.theme_font_problems(t, checked)
	assert_array(Array(probs)).contains_exactly_in_any_order(["FancyButton.font_size button font_size 25 < 26",
			"TitleLabel.font_size title font_size 60 outside 40~56"])
	assert_int(checked.size()).is_equal(6)
	t.default_font_size = 23
	assert_array(Array(UiCheck.theme_font_problems(t))).contains(["Theme default body font_size 23 < 24"])
	# 화면 나무: 덮어쓴 크기도 잰다 · 빈 글자는 재지 않는다
	_root.theme = t
	var l := Label.new()
	l.name = "Small"
	l.text = "hello"
	l.add_theme_font_size_override("font_size", 20)
	_root.add_child(l)
	var empty := Label.new()
	empty.add_theme_font_size_override("font_size", 8)
	_root.add_child(empty)
	var ok := Label.new()
	ok.text = "ok"
	_root.add_child(ok)
	await get_tree().process_frame
	var count: Array[int] = [0]
	assert_array(Array(UiCheck.control_font_problems(_root, "w", count))).is_equal(["w: Small font_size 20 < 22"])
	assert_int(count[0]).is_equal(2)


# ------------------------------------------------------------------------------------------------ UX-A05 몸통
func test_contrast_and_ciede2000_reference_values() -> void:
	assert_float(UiCheck.contrast_ratio(Color.BLACK, Color.WHITE)).is_equal_approx(21.0, 0.001)
	assert_float(UiCheck.contrast_ratio(Color.WHITE, Color.WHITE)).is_equal_approx(1.0, 0.0001)
	assert_float(UiCheck.contrast_ratio(Color("#1E2A3B"), Color("#FFFFFF"))).is_equal_approx(14.49, 0.01)   # UI_UX_SPEC §7.1 ink
	# Sharma·Wu·Dalal(2005) 표 1 — 쌍 1 · 7 · 17 · 25
	for row: Array in [[[50.0, 2.6772, -79.7751], [50.0, 0.0, -82.7485], 2.0425], [[50.0, 0.0, 0.0], [50.0, -1.0, 2.0], 2.3669],
			[[50.0, 2.5, 0.0], [73.0, 25.0, -18.0], 27.1492], [[60.2574, -34.0099, 36.2677], [60.4626, -34.1751, 39.4387], 1.2644]]:
		var a := PackedFloat64Array(row[0] as Array)
		var b := PackedFloat64Array(row[1] as Array)
		assert_float(UiCheck.ciede2000(a, b)).override_failure_message(str(row)).is_equal_approx(float(row[2]), 0.0001)
		assert_float(UiCheck.ciede2000(b, a)).is_equal_approx(float(row[2]), 0.0001)
	# 색각 모사: 빨강·초록은 정상 시각에서 멀고 적색맹·녹색맹 모사에서 가까워진다
	var rg: Dictionary = {"red": Color("#D03030"), "green": Color("#30A030")}
	assert_float(float(UiCheck.min_delta_e(rg, "normal")["value"])).is_greater(float(UiCheck.min_delta_e(rg, "deutan")["value"]))
	assert_float(float(UiCheck.min_delta_e(rg, "normal")["value"])).is_greater(float(UiCheck.min_delta_e(rg, "protan")["value"]))
	assert_str(String(UiCheck.min_delta_e(rg, "tritan")["a"])).is_equal("green")


# ------------------------------------------------------------------------------------------------ UX-A11 몸통 · CLI
func test_glyph_coverage_and_cli() -> void:
	var chars: Dictionary = UiCheck.text_codepoints({"ko:a": "가 나\n", "en:b": "Ab ✕"})
	assert_array(chars.keys()).contains_exactly_in_any_order(["가".unicode_at(0), "나".unicode_at(0), 65, 98, 0x2715])
	assert_str(String(chars[0x2715])).is_equal("en:b")
	var pre := load("res://assets/fonts/Pretendard-Regular.otf") as Font
	assert_array(Array(UiCheck.missing_glyphs(pre, chars))).is_equal(["U+2715 '✕' (en:b)"])
	var texts: Dictionary = UiCheck.core_catalog_texts(true)
	assert_bool(texts.has("ko:core.ui.ok") and texts.has("en:core.ui.ok") and texts.has("xx:core.ui.ok")).is_true()
	var r := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "-s",
			"res://tools/development/ui_check.gd"]), 120)
	var out := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "UI_CHECK RESULT: PASS missing=0"))).has_size(1)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "UI_CHECK_FONT "))).has_size(3)
	assert_str(out).not_contains("UI_CHECK_MISSING")


# ------------------------------------------------------------------------------------------------ P3-K 단계 6b — D3 · CR-F4
## (Queen D-066 D3 — P3-J CR-J5) 넘기는 글 영역(ScrollContainer)은 키보드 초점을 받아도(넘친 실패 패널 몸통 — R18) 누를 것이 아니다:
## 세지 않고 그 안을 본다(안의 단추는 센다). 넘기는 영역 밖의 초점 컨트롤(타일)은 그대로 누를 것
func test_scroll_text_area_is_not_a_pressable_control() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Body"
	scroll.focus_mode = Control.FOCUS_ALL
	_root.add_child(scroll)
	scroll.position = Vector2(0, 0)
	scroll.size = Vector2(400, 40)                          # 64보다 낮은 넘기는 영역(패널 상한 — WF-08)
	var col := VBoxContainer.new()
	scroll.add_child(col)
	var text := Label.new()
	text.text = "보코가 구멍에 빠졌어."
	col.add_child(text)
	var inside := Button.new()
	inside.name = "Inside"
	inside.custom_minimum_size = Vector2(64, 64)
	col.add_child(inside)
	await get_tree().process_frame
	var found: Array[Control] = UiCheck.hit_controls(_root)
	assert_bool(UiCheck.is_pressable(scroll)).is_false()
	assert_bool(found.has(scroll)).override_failure_message("scroll area counted as pressable").is_false()
	assert_bool(found.has(inside)).override_failure_message("button inside the scroll area not checked").is_true()
	assert_array(Array(UiCheck.min_size_problems([scroll] as Array[Control], _root, "w"))).is_not_empty()   # 셌다면 40 < 64로 실패했을 것


## (CR-F4 — UI_UX_SPEC §11.2 UX-A01·A03 "보이는 사각형") 자르는 조상(clip_contents)으로 다 가려진 컨트롤은 판정 밖, 일부 보이면 보이는 부분으로 잰다.
## 가려진 두 단추가 서로 겹쳐도 겹침이 아니다(보이지 않으니 누를 수 없다)
func test_hit_rects_are_clipped_by_clipping_ancestors() -> void:
	var clip := Control.new()
	clip.name = "Clip"
	clip.clip_contents = true
	_root.add_child(clip)
	clip.position = Vector2(0, 0)
	clip.size = Vector2(200, 100)
	var shown := _button("Shown", Rect2(0, 0, 64, 64), &"SecondaryButton", clip)
	var half := _button("Half", Rect2(170, 10, 64, 64), &"SecondaryButton", clip)        # 보이는 폭 30
	var gone_a := _button("GoneA", Rect2(0, 120, 64, 64), &"SecondaryButton", clip)      # 다 가려짐
	var gone_b := _button("GoneB", Rect2(10, 130, 64, 64), &"SecondaryButton", clip)     # 다 가려짐 + GoneA와 겹침
	await get_tree().process_frame
	var found: Array[Control] = UiCheck.hit_controls(_root)
	assert_array(found).contains_exactly_in_any_order([shown, half])
	assert_bool(UiCheck.visible_rect(gone_a, _root).has_area()).is_false()
	assert_vector(UiCheck.visible_rect(half, _root).size).is_equal(Vector2(30, 64))
	assert_array(Array(UiCheck.min_size_problems(found, _root, "w"))).contains_exactly(["w: Clip/Half hit area 30.0x64.0 < 64x64"])
	var both: Array[Control] = [gone_a, gone_b]
	assert_array(Array(UiCheck.spacing_problems(both, _root, "w"))).override_failure_message("hidden overlap counted").is_empty()
	# (P4-D — CR-J2-2) 그러나 Clip은 넘겨 보는 영역이 아니다 — 다 가려진 두 단추는 볼 길이가 없어 따로 실패 줄이 된다
	assert_array(UiCheck.clipped_away_controls(_root)).contains_exactly_in_any_order([gone_a, gone_b])


# ------------------------------------------------------------------------------------------------ P4-D — CR-J2-2(볼 길이 없이 다 가려진 누를 것)
## 변이 J01 재현 견본(PHASE3_NOTES_J2 7절): 프로그램 영역(clip_contents — 넘겨 보는 스크롤이 아님) 머리줄에서 칩이 넓어져 ↷가 영역 밖으로
## **다** 밀린다. 보이는 사각형 규칙(CR-F4)만으로는 ↷가 판정 목록에서 빠져 크기 검사가 보지 못한다(옛 사각지대) → 새 규칙은 실패 줄을 낸다.
## 조금만 밀리면(일부 보임) 옛 크기 검사가 잡고 새 규칙은 조용하다(같은 일을 두 번 세지 않음)
func test_j01_fully_pushed_button_in_non_scroll_area_fails() -> void:
	var area := Control.new()
	area.name = "ProgramAreaView"
	area.clip_contents = true
	_root.add_child(area)
	area.position = Vector2(100, 100)
	area.size = Vector2(424, 600)                      # Compact 머리줄 폭(N-J01)
	var header := HBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override(&"separation", 12)
	area.add_child(header)
	var chip := Button.new()                           # 🔒 칩(글이 보이면 넓어짐 — K-D1·J01의 원인)
	chip.name = "Record"
	chip.custom_minimum_size = Vector2(200, 64)
	header.add_child(chip)
	var undo := Button.new()
	undo.name = "Undo"
	undo.custom_minimum_size = Vector2(64, 64)
	header.add_child(undo)
	var redo := Button.new()
	redo.name = "Redo"
	redo.custom_minimum_size = Vector2(64, 64)
	header.add_child(redo)
	await get_tree().process_frame
	# 들어맞을 때: 셋 다 보이고 새 규칙은 조용
	assert_array(Array(UiCheck.clipped_away_problems(_root, "w"))).is_empty()
	# 칩이 넓어져 ↷가 다 밀림(J01 — en ↷ 0 px): 옛 규칙은 ↷를 못 봄, 새 규칙이 잡는다
	chip.custom_minimum_size = Vector2(340, 64)          # ↷ 시작 = 100 + 340 + 12 + 64 + 12 = 528 ≥ 영역 끝 524
	await get_tree().process_frame
	assert_float(redo.get_global_rect().position.x).is_greater_equal(area.get_global_rect().end.x)
	var listed: Array[Control] = UiCheck.hit_controls(_root)
	assert_bool(listed.has(redo)).override_failure_message("CR-F4 drops a fully hidden control from the list").is_false()
	for line: String in UiCheck.min_size_problems(listed, _root, "w"):
		assert_str(line).not_contains("Redo")           # 옛 크기 검사는 ↷를 보지 못한다(사각지대 재현)
	var probs := UiCheck.clipped_away_problems(_root, "w")
	assert_array(Array(probs)).has_size(1)
	assert_str(probs[0]).starts_with("w: ProgramAreaView/Header/Redo is hidden by ProgramAreaView which does not scroll")
	assert_array(UiCheck.clipped_away_controls(_root)).contains_exactly([redo])
	assert_object(UiCheck.hidden_by(redo, _root)).is_same(area)
	# 조금만 밀림(일부 보임 — J01b·K-D1 ko): 옛 크기 검사가 잡고 새 규칙은 조용
	chip.custom_minimum_size = Vector2(280, 64)          # ↷ 468~532 — 보이는 폭 56
	await get_tree().process_frame
	assert_array(Array(UiCheck.clipped_away_problems(_root, "w"))).is_empty()
	var small := UiCheck.min_size_problems(UiCheck.hit_controls(_root), _root, "w")
	assert_bool(Array(small).any(func(l: String) -> bool: return l.contains("Redo hit area"))).is_true()
	# 쪽 넘김 영역 예외 표(경로 → 근거) — 그 아래는 보지 않는다
	chip.custom_minimum_size = Vector2(340, 64)
	await get_tree().process_frame
	assert_array(Array(UiCheck.clipped_away_problems(_root, "w", {"ProgramAreaView": "paged by ▲▼ (test)"}))).is_empty()
	assert_array(Array(UiCheck.clipped_away_problems(_root, "w", {"ProgramAreaView/Header/Redo": "test"}))).is_empty()


## 넘겨 보는 영역(ScrollContainer — 팔레트 타일 목록 같은)에 가려진 누를 것은 넘겨서 볼 수 있어 통과. 스크롤 자신이 넘기지 않는 조상에
## 다 가려진 경우, 스크롤 안쪽의 넘기지 않는 영역에 가려진 경우는 볼 길이가 없어 실패
func test_scroll_hidden_controls_pass_but_dead_scrolls_fail() -> void:
	var panel := Control.new()
	panel.name = "Palette"
	panel.clip_contents = true
	_root.add_child(panel)
	panel.position = Vector2(0, 0)
	panel.size = Vector2(300, 300)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	scroll.position = Vector2(0, 0)
	scroll.size = Vector2(300, 200)
	var list := VBoxContainer.new()
	list.name = "Tiles"
	list.add_theme_constant_override(&"separation", 12)
	scroll.add_child(list)
	var tiles: Array[Control] = []
	for i: int in range(6):                              # 6 × 76 = 456 > 200 — 아래 타일은 넘겨야 보인다
		var t := Button.new()
		t.name = "Tile%d" % i
		t.custom_minimum_size = Vector2(240, 64)
		list.add_child(t)
		tiles.append(t)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(UiCheck.visible_rect(tiles[5], _root).has_area()).override_failure_message("fixture: last tile should be scrolled away").is_false()
	assert_bool(UiCheck.reachable_by_scrolling(tiles[5], _root)).is_true()
	assert_array(Array(UiCheck.clipped_away_problems(_root, "w"))).is_empty()
	# 스크롤 자신이 넘기지 않는 패널 밖으로 다 밀림 → 안의 타일은 볼 길이 없음
	scroll.position = Vector2(0, 320)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(UiCheck.clipped_away_controls(_root)).contains_exactly_in_any_order(tiles)
	scroll.position = Vector2(0, 0)
	# 스크롤 안쪽의 넘기지 않는 영역(clip)에 가려짐 → 스크롤을 넘겨도 함께 움직여 볼 수 없다
	var inner := Control.new()
	inner.name = "Inner"
	inner.clip_contents = true
	inner.custom_minimum_size = Vector2(240, 64)
	list.add_child(inner)
	list.move_child(inner, 0)
	var trapped := Button.new()
	trapped.name = "Trapped"
	inner.add_child(trapped)
	trapped.position = Vector2(0, 100)                   # Inner(높이 64) 밖
	trapped.size = Vector2(64, 64)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(UiCheck.clipped_away_controls(_root)).contains_exactly([trapped])
	assert_str(UiCheck.clipped_away_problems(_root, "w")[0]).contains("Palette/Scroll/Tiles/Inner/Trapped is hidden by Palette/Scroll/Tiles/Inner")
