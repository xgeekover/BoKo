extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-2 기존 결함, 계획 ID 없음) 칩 = 탭 삽입 대상 — 편집기 조각 수준(BlockEditor + 실제 blocks.json + ProgramModel,
## 입력 = 실제 GUI 길 Viewport.push_input — editor_driver.gd). 실제 셸·W4 데이터 길은 tests/integration/ui/test_p5_f1_chip_tap_target.gd.
##   ① 말풍선 안내 줄 = 그 칩 자리에 넣을 값·계산 블록이 팔레트에 있을 때만(W1 꼴 팔레트 = 없음)
##   ② 말풍선이 팔레트 위에 떠도(지나가는 사각형과 겹침) 말풍선 단추 누름은 말풍선이 받는다 — 값이 바뀌고 닫히지 않는다(W4 s06 대본이 잡은 꼴)
##   ③ 지나가는 사각형 안·말풍선 밖 누름 = 말풍선만 닫히고 그 누름은 아래 컨트롤로 간다
##   ④ 힌트 3단계 유령의 식(칩 자리 변수 · 미리 채운 숫자 자리 계산 · 계산 안 변수)이 유령 누름만으로 제자리에 — 아이가 칩을 고르고 누르는 길과 같다
## 대역: 없음(문장 카탈로그 없음 — 라벨은 키).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const VARS_PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "variable_set", "value_variable", "value_number", "op_add"],
		"preset_variables": [{"variable_id": "v1", "label_key": "core.var.preset_a", "initial": 1}]}
const PLAIN_PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "repeat_times"]}

var _d: D = null


func before_test() -> void:
	_d = D.new()


func after_test() -> void:
	await _d.close()
	_d = null


static func _with_v1(main: Array) -> Dictionary:
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": 20,
			"variables": [{"variable_id": "v1", "label_key": "core.var.preset_a", "initial": 1}], "functions": [], "main": main}


func _chip(node_id: String, input_name: String) -> Control:
	return _d.head(node_id).get_node_or_null(NodePath("Chip_" + input_name)) as Control


## ① 안내 줄: 값 블록이 있는 팔레트 = 키 · 없는 팔레트(W1 꼴) = 없음. 어느 쪽이든 커서는 칩 자리로
func test_chip_hint_only_when_a_value_block_fits() -> void:
	await _d.open(self, PLAIN_PALETTE, {"format": "boko.program", "schema_version": 1, "next_node_seq": 2, "variables": [], "functions": [],
			"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}}]})
	await _d.click(_chip("n1", "steps"))
	assert_bool(_d.editor.popover.is_open()).is_true()
	assert_str(_d.editor.popover.hint_key()).is_equal("")
	assert_bool(_d.editor.popover.hint_label().visible).is_false()
	assert_str(String(_d.editor.get_program().get_cursor().slot)).is_equal("input:steps")
	await _d.close()
	_d = D.new()
	await _d.open(self, VARS_PALETTE, _with_v1([{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}}]))
	await _d.click(_chip("n1", "steps"))
	assert_str(_d.editor.popover.hint_key()).is_equal("core.editor.chip.tap_value")
	assert_bool(_d.editor.popover.hint_label().is_visible_in_tree()).is_true()
	var pr: Rect2 = _d.editor.popover.pass_rect()
	var pal: Rect2 = Rect2(_d.editor.palette_view.position, _d.editor.palette_view.size)
	assert_bool(pr.is_equal_approx(pal)).override_failure_message("pass %s palette %s" % [pr, pal]).is_true()


## ② 지나가는 사각형이 말풍선을 덮어도 말풍선 단추 누름은 말풍선 몫(닫히지 않고 값이 바뀜)
func test_popover_buttons_work_where_the_popover_floats_over_the_palette() -> void:
	await _d.open(self, VARS_PALETTE, _with_v1([{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}}]))
	var pop: ParamPopover = _d.editor.popover
	var whole := Rect2(Vector2.ZERO, _d.editor.size)
	pop.open(Rect2(Vector2(300.0, 300.0), Vector2(56.0, 48.0)), whole, "n1", &"steps", 2, 1, 9, "", whole)   # 지나가는 사각형 = 편집기 전체(말풍선도 그 안)
	await _d.frames(2)
	var got: Array[int] = []
	pop.value_changed.connect(func(v: int) -> void: got.append(v))
	await _d.click(pop.step_button(1))
	assert_bool(pop.is_open()).override_failure_message("a press on the bubble's own button closed it").is_true()
	assert_array(got).is_equal([3])


## ③ 지나가는 사각형 안 · 말풍선 밖 누름 = 말풍선만 닫히고 그 누름은 아래 컨트롤이 받는다(팔레트 타일처럼 gui_input으로 누름을 받는 조각).
## 지나가는 사각형이 없으면 전과 같이 바깥 누름은 닫기만(아래로 안 감)
func test_a_press_in_the_pass_area_closes_and_reaches_the_control_below() -> void:
	await _d.open(self, VARS_PALETTE, _with_v1([{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}}]))
	var below := Control.new()
	below.mouse_filter = Control.MOUSE_FILTER_STOP
	below.position = Vector2(8.0, 8.0)
	below.size = Vector2(80.0, 80.0)
	_d.editor.add_child(below)
	_d.editor.move_child(below, _d.editor.popover.get_index())              # 편집기 조각들 위 · 말풍선(ParamPopover) 바로 아래
	var hits: Array[int] = []
	below.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			hits.append(1))
	var pop: ParamPopover = _d.editor.popover
	pop.open(Rect2(Vector2(500.0, 400.0), Vector2(56.0, 48.0)), Rect2(Vector2.ZERO, _d.editor.size), "n1", &"steps", 2, 1, 9, "",
			Rect2(Vector2.ZERO, Vector2(120.0, 120.0)))
	await _d.frames(2)
	await _d.click(below)
	assert_bool(pop.is_open()).is_false()
	assert_array(hits).override_failure_message("the press did not reach the control under the bubble").is_equal([1])
	pop.open(Rect2(Vector2(500.0, 400.0), Vector2(56.0, 48.0)), Rect2(Vector2.ZERO, _d.editor.size), "n1", &"steps", 2, 1, 9, "", Rect2())
	await _d.frames(2)
	await _d.click(below)
	assert_bool(pop.is_open()).is_false()
	assert_array(hits).is_equal([1])


## ④ 유령: 앞으로 가기(칸 수 = 변수) · 변수 정하기(값 = 1 + 1 → 계산(변수 + 1)) — 유령을 차례로 누르기만 하면 식이 제자리에
func test_ghost_expressions_land_in_their_chip_and_slot() -> void:
	await _d.open(self, VARS_PALETTE, _with_v1([]))
	var main: Array = [
		{"block_id": "move_forward", "params": {"steps": {"block_id": "value_variable", "params": {"variable_id": "v1"}}}},
		{"block_id": "variable_set", "params": {"variable_id": "v1"}, "value": {"block_id": "op_add",
				"left": {"block_id": "value_variable", "params": {"variable_id": "v1"}}, "right": {"block_id": "value_number", "params": {"value": 1}}}},
	]
	var ghosts: Array[Dictionary] = GhostStrip.prefix_of(main, 99, _d.registry)
	assert_int(ghosts.size()).is_equal(5)
	assert_dict(ghosts[1].get("into", {}) as Dictionary).is_equal({"ghost": 0, "slot": "input:steps"})
	assert_dict(ghosts[3].get("into", {}) as Dictionary).is_equal({"ghost": 2, "slot": "value"})
	assert_dict(ghosts[4].get("into", {}) as Dictionary).is_equal({"ghost": 3, "slot": "left"})
	assert_bool(ghosts[0].has("into") or ghosts[2].has("into")).is_false()
	_d.editor.show_ghosts(ghosts)
	await _d.frames(3)
	var strip: GhostStrip = _d.editor.ghost_strip() as GhostStrip
	for i: int in range(ghosts.size()):
		assert_int(strip.turn()).is_equal(i)
		await _d.click(strip.slot(i))
		await _d.frames(2)
		assert_str(_d.editor.ghost_node_id(i)).override_failure_message("ghost %d was refused: %s" % [i, _d.editor.last_notice_key()]).is_not_empty()
	var pm: ProgramModel = _d.editor.get_program()
	assert_int(pm.get_main().size()).is_equal(2)
	var steps: Variant = pm.get_main()[0].params.get("steps", null)
	assert_bool(steps is ProgramNode and String((steps as ProgramNode).block_id) == "value_variable").override_failure_message(str(steps)).is_true()
	var val: ProgramNode = pm.get_main()[1].value
	assert_str(String(val.block_id)).is_equal("op_add")
	assert_str(String(val.left.block_id)).is_equal("value_variable")
	assert_str(String(val.right.block_id)).is_equal("value_number")
