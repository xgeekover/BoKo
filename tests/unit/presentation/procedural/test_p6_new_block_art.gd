extends GdUnitTestSuite
## (P6-AR — 계획 ID 없음) 새 블록 카드 그림 NewBlockArt(GAME_DESIGN §5.3 "움직이는 미리보기" · NewBlockCard 머리 주석 "NEW 리본 = P6 연출"):
## 블록 id → 동작 종류, 장면이 한 주기마다 이음매 없이 되풀이, 동작 한가운데에서 실제로 움직임, 움직임 줄이기 = 멈춘 한 장, 리본 글자 = 부르는 쪽 값,
## 칩 색 = 블록 범주 색(BlockStyles). **실물**: NewBlockArt · BlockStyles · Core blocks.json(블록 id 목록). 대역 없음. 실제 그림 확인 = 창 실행 대기.

const BLOCKS_FILE: String = "res://core/data/blocks/blocks.json"


func test_every_core_block_gets_a_known_action_kind() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_FILE))).is_equal(OK)
	var raw: Variant = j.data
	var list: Array = (raw as Dictionary).get("blocks", []) if raw is Dictionary else raw as Array
	assert_int(list.size()).is_greater(20)
	for b: Variant in list:
		var icon: String = String((b as Dictionary).get("icon", ""))
		var id := StringName(icon.get_file().get_basename())
		assert_bool(NewBlockArt.KINDS.has(NewBlockArt.kind_of(id))).override_failure_message(String(id)).is_true()
	assert_str(String(NewBlockArt.kind_of(&"move_forward"))).is_equal("step")
	assert_str(String(NewBlockArt.kind_of(&"move_backward"))).is_equal("step")
	assert_str(String(NewBlockArt.kind_of(&"turn_left"))).is_equal("turn")
	assert_str(String(NewBlockArt.kind_of(&"jump"))).is_equal("jump")
	assert_str(String(NewBlockArt.kind_of(&"wait"))).is_equal("wait")
	assert_str(String(NewBlockArt.kind_of(&"interact"))).is_equal("interact")
	assert_str(String(NewBlockArt.kind_of(&"repeat_times"))).is_equal("repeat")
	assert_str(String(NewBlockArt.kind_of(&"if_else"))).is_equal("sense")
	assert_str(String(NewBlockArt.kind_of(&"sense_goal"))).is_equal("sense")
	assert_str(String(NewBlockArt.kind_of(&"function_call"))).is_equal("think")


func test_scene_loops_seamlessly_and_moves_mid_action() -> void:
	for id: StringName in [&"move_forward", &"move_backward", &"turn_right", &"jump", &"wait", &"interact", &"repeat_times", &"if", &"op_add"]:
		var art: NewBlockArt = auto_free(NewBlockArt.new())
		art.setup(id)
		var a: Dictionary = art.pose_at(0.0)
		var b: Dictionary = art.pose_at(0.9999)
		for k: String in a.keys():
			assert_float(float(a[k])).override_failure_message("%s %s seam" % [id, k]).is_equal_approx(float(b[k]), 0.01)
		var mid: Dictionary = art.pose_at(0.7)
		var moved: bool = false
		for k2: String in a.keys():
			moved = moved or absf(float(mid[k2]) - float(a[k2])) > 0.05
		assert_bool(moved).override_failure_message("%s does not act" % id).is_true()
	# 방향: 뒤로 = 왼쪽(−x) · 오른쪽 돌기 = 화살이 시계 방향(화면 좌표 y 아래 — +)
	var back: NewBlockArt = auto_free(NewBlockArt.new())
	back.setup(&"move_backward")
	assert_float(float(back.pose_at(0.7)["x"])).is_less(-0.5)
	var right: NewBlockArt = auto_free(NewBlockArt.new())
	right.setup(&"turn_right")
	assert_float(float(right.pose_at(0.7)["arrow"])).is_greater(1.0)
	var left: NewBlockArt = auto_free(NewBlockArt.new())
	left.setup(&"turn_left")
	assert_float(float(left.pose_at(0.7)["arrow"])).is_less(-1.0)


func test_reduce_motion_freezes_one_picture_and_ribbon_and_chip_follow_the_caller() -> void:
	var art: NewBlockArt = auto_free(NewBlockArt.new())
	art.setup(&"repeat_times")
	add_child(art)
	assert_bool(art.is_processing()).is_true()
	art._process(0.6)
	assert_float(art.get_phase()).is_equal_approx(0.6 / NewBlockArt.LOOP_SEC, 0.0001)
	art.set_reduce_motion(true)
	assert_bool(art.is_processing()).is_false()
	assert_float(art.get_phase()).is_equal(NewBlockArt.STILL_PHASE)
	await get_tree().process_frame
	assert_float(art.get_phase()).is_equal(NewBlockArt.STILL_PHASE)
	art.set_reduce_motion(false)
	assert_bool(art.is_processing()).is_true()
	assert_float(art.get_phase()).is_equal(0.0)
	# 리본 글자 = 부르는 쪽(번역 키는 카드 몫) · 기본은 빈 띠
	assert_str(art.get_ribbon_text()).is_empty()
	art.set_ribbon_text("NEW")
	assert_str(art.get_ribbon_text()).is_equal("NEW")
	# 칩 색 = 범주 색(주면 그것, 안 주면 동작 종류의 기본 범주)
	assert_bool(art.get_chip_color().is_equal_approx(BlockStyles.fill_of(&"loop"))).is_true()
	art.setup(&"op_add", &"math")
	assert_bool(art.get_chip_color().is_equal_approx(BlockStyles.fill_of(&"math"))).is_true()
	assert_int(art.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_vector(art.custom_minimum_size).is_equal(NewBlockArt.ART_SIZE)
	# (1b) 노드 크기에 맞춰 같은 비율로 줄이고 가운데 — 카드 칸 240 × 160
	var fit: Transform2D = NewBlockArt.fit_transform(Vector2(240.0, 160.0))
	assert_float(fit.get_scale().x).is_equal_approx(0.75, 0.0001)
	assert_float(fit.get_scale().y).is_equal_approx(0.75, 0.0001)
	var far: Vector2 = fit * NewBlockArt.ART_SIZE
	assert_float(far.x).is_less_equal(240.0 + 0.001)
	assert_float(far.y).is_less_equal(160.0 + 0.001)
	assert_vector(fit.origin).is_equal_approx(Vector2(0.0, 5.0), Vector2.ONE * 0.001)
	assert_bool(NewBlockArt.fit_transform(Vector2.ZERO) == Transform2D.IDENTITY).is_true()
	await get_tree().process_frame
