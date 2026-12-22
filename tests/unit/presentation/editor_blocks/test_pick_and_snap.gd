extends GdUnitTestSuite
## 블록을 집고 끼울 때의 반응(P8-L BUG-0131 — UI_UX_SPEC §6.14 "블록 집기" · "블록 끼움" 행): 끄는 블록 = 큰 그림자 + 손 모양 커서 · 끼운 자리 = 레일 점 반짝 한 번
## (움직임 줄이기 = 번지지 않는 테두리 한 번). 소리를 꺼도 눈으로 안다(REQ-UI-806).
## **실물**: 블록 편집기 · 편집 모델 · 실제 GUI 경로의 끌기(editor_driver.gd). **대역**: 없음.

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "repeat_times", "sense_blocked", "if"]}

var _d: D = null


func before_test() -> void:
	_d = D.new()
	await _d.open(self, PALETTE, P.main([P.move(1), P.right(), P.repeat(2, [P.move(1)])]))


func after_test() -> void:
	await _d.close()
	_d = null


func _ghost() -> BlockView:
	return _d.editor.find_child("Ghost", true, false) as BlockView


## 반짝이는 점 노드들(이름 DotSpark — 고치기 전 코드에는 없다)
func _sparks() -> Array[Node]:
	return _d.editor.find_children("DotSpark", "Node2D", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())


func _drag(from: Control, at: Vector2, to: Vector2) -> void:
	_d.press(at)
	await _d.frames(1)
	for i: int in range(1, 7):
		_d.move(at.lerp(to, float(i) / 6.0))
		await _d.frames(1)
	assert_object(from).is_not_null()


## @test-id BUG-0131
func test_a_picked_block_is_lifted_and_its_new_place_sparkles() -> void:
	for reduce: bool in [false, true]:
		_d.editor.set_reduce_motion(reduce)
		var head: Control = _d.editor.block_head("n1")
		var below: Rect2 = _d.editor.block_head("n2").get_global_rect()
		assert_int(head.mouse_default_cursor_shape).is_equal(Control.CURSOR_ARROW)
		var at: Vector2 = head.get_global_rect().position + Vector2(40.0, 30.0)
		await _drag(head, at, below.position + Vector2(40.0, below.size.y + 8.0))
		await _d.seconds(0.15)
		var ghost: BlockView = _ghost()
		assert_object(ghost).is_not_null()
		assert_int(head.mouse_default_cursor_shape).override_failure_message("the pointer is not a hand while dragging").is_equal(Control.CURSOR_POINTING_HAND)
		assert_float(float(ghost.get(&"lift") if ghost.get(&"lift") != null else 0.0)).override_failure_message("the dragged block has no lifted shadow").is_equal(1.0)
		assert_array(_sparks()).is_empty()
		_d.release(below.position + Vector2(40.0, below.size.y + 8.0))
		await _d.frames(3)
		assert_str(_d.editor.get_program().get_main()[1].node_id).override_failure_message("the drop itself failed").is_equal("n1")
		if is_instance_valid(head):
			assert_int(head.mouse_default_cursor_shape).is_equal(Control.CURSOR_ARROW)
		var sparks: Array[Node] = _sparks()
		assert_int(sparks.size()).override_failure_message("reduce=%s: the rail dot of the new place must sparkle once" % reduce).is_equal(1)
		var spark: Node2D = sparks[0] as Node2D
		var dot: Rect2 = _d.editor.block_head("n1").get_global_rect()
		assert_float(absf(spark.global_position.y - (dot.position.y + (dot.size.y - 6.0) * 0.5))).override_failure_message("it sparkles at another block").is_less(2.0)
		assert_float(spark.global_position.x).is_less(dot.position.x)
		var size0: Vector2 = spark.scale
		await _d.seconds(0.12)
		if is_instance_valid(spark):
			assert_bool(spark.scale == size0).override_failure_message("reduce=%s" % reduce).is_equal(reduce)
		await _d.seconds(0.4)
		assert_array(_sparks()).override_failure_message("it must go away by itself").is_empty()
		_d.editor.get_program().undo()
		await _d.frames(3)


## 놓을 수 없는 곳에 놓거나 끌기를 그만두면 손 모양이 남지 않고 반짝이지 않는다
func test_a_cancelled_drag_leaves_nothing_behind() -> void:
	var head: Control = _d.editor.block_head("n1")
	var at: Vector2 = head.get_global_rect().position + Vector2(40.0, 30.0)
	await _drag(head, at, at + Vector2(-600.0, 0.0))
	_d.release(at + Vector2(-600.0, 0.0))
	await _d.frames(2)
	assert_int(head.mouse_default_cursor_shape).is_equal(Control.CURSOR_ARROW)
	assert_array(_sparks()).is_empty()
	await _d.seconds(0.4)
	assert_object(_ghost()).is_null()


## 눌러서 넣어도 날아가 앉은 자리의 점이 반짝인다(ㄷ자 안에 넣어도 그 안쪽 레일의 점)
func test_a_tapped_block_sparkles_where_it_lands() -> void:
	_d.editor._select("n4")
	var at: Vector2 = await _d.tile_center(&"turn_right")
	_d.press(at)
	await _d.frames(1)
	_d.release(at)
	var seen: bool = false
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1500:                              # 날아가는 데 0.25 s
		await _d.frames(1)
		var sparks: Array[Node] = _sparks()
		if not sparks.is_empty():
			seen = true
			assert_str(String(sparks[0].get_parent().get_parent().get(&"parent_id"))).is_equal("n3")
			break
	assert_bool(seen).is_true()
