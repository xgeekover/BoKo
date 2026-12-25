extends GdUnitTestSuite
## PB-T10 — 퍼즐 SubViewport 픽셀 상한(SV-1)·갱신 정책(SV-2 — C-9: PERFORMANCE_PLAN이 정본) · BoardFrame 디바운스. P3-C 단계 2.
## 실물 BoardFrame(headless — 렌더 없이 크기·모드만). 퍼즐 화면 전체(CodingEditorScreen 배치)는 P3-V(단계 3) 몫이라, 화면 사각형은
## UI_UX_SPEC §4.2 배치 식으로 이 파일이 계산하고(창·UI 배율 → 논리 화면 → Regular/Compact → BoardFrame 칸), 캔버스 최종 배율은
## BoardFrame.canvas_scale_override로 준다(headless 창은 크기를 흉내 낼 수 없다 — UIManager.window_size_override와 같은 이유).

const QUALITY_CAPS_MP: Dictionary = {&"low": 1.6, &"medium": 2.1, &"high": 3.7}   # PERFORMANCE_PLAN §5.10 SV-1·§6 표


## D-036 캔버스 최종 배율 = min(창W/1920, 창H/1080) × max(자동, 수동)
func _canvas_scale(window: Vector2, manual_ui_scale: float) -> float:
	var base: float = minf(window.x / 1920.0, window.y / 1080.0)
	return base * maxf(UIManager.auto_scale_for(window), manual_ui_scale)


## UI_UX_SPEC §4.2 표: 논리 화면 → BoardFrame 칸(너비 V = W − 2m − 2g − P − L, 높이 = H − T − B − 2m)
func _board_rect(logical: Vector2) -> Vector2:
	var regular: bool = logical.x >= 1760.0 and logical.y >= 900.0
	var m: float = 16.0 if regular else 12.0
	var t: float = 88.0 if regular else 72.0
	var b: float = 112.0 if regular else 88.0
	var p: float = clampf(roundf((0.30 if regular else 0.33) * logical.x), 576.0 if regular else 424.0, 720.0 if regular else 576.0)
	var l: float = clampf(roundf((0.1417 if regular else 0.156) * logical.x), 272.0 if regular else 200.0, 320.0 if regular else 272.0)
	return Vector2(logical.x - 4.0 * m - p - l, logical.y - t - b - 2.0 * m)


func _frame(window: Vector2, manual_ui_scale: float, quality: StringName) -> Array:
	var cs: float = _canvas_scale(window, manual_ui_scale)
	var rect: Vector2 = _board_rect(window / cs)
	var f: BoardFrame = auto_free(BoardFrame.new())
	f.canvas_scale_override = cs
	add_child(f)
	f.size = rect
	f.set_quality(quality)
	f.update_render_size()
	return [f, rect, cs]


## @test-id PB-T10
func test_puzzle_subviewport_pixel_cap_and_update_policy() -> void:
	# 배치 식이 정본 표와 같은지(1280×720 Compact 608×536 · 1920×1080 Regular 1008×848)
	assert_vector(_board_rect(Vector2(1280, 720))).is_equal(Vector2(608, 536))
	assert_vector(_board_rect(Vector2(1920, 1080))).is_equal(Vector2(1008, 848))
	for q: StringName in QualityPresets.QUALITIES:
		var cap: float = float(QUALITY_CAPS_MP[q]) * 1000000.0
		var render_scale: float = float(QualityPresets.values(q)["puzzle_render_scale"])
		# ① 4K(3840×2160)·UI 배율 1.5 → 논리 1280×720 Compact, 캔버스 배율 3.0
		var a: Array = _frame(Vector2(3840, 2160), 1.5, q)
		var f: BoardFrame = a[0]
		var rect: Vector2 = a[1]
		assert_float(float(a[2])).is_equal_approx(3.0, 1e-6)
		var got: Vector2i = f.get_render_size()
		assert_vector(f.get_board_viewport().size).is_equal(got)
		assert_float(float(got.x) * float(got.y)).override_failure_message("%s: %s = %.0f px > cap %.0f" % [q, got, float(got.x * got.y), cap]) \
				.is_less_equal(cap)
		# 가로세로 비율 = BoardFrame 사각형 비율(±1 px)
		assert_float(absf(float(got.y) - float(got.x) * rect.y / rect.x)).override_failure_message("%s aspect %s vs %s" % [q, got, rect]) \
				.is_less_equal(1.0)
		var raw: Vector2 = rect * 3.0 * render_scale
		if raw.x * raw.y > cap:
			assert_float(float(got.x) * float(got.y)).override_failure_message("%s: cap not tight" % q).is_greater(cap * 0.99)
		else:
			assert_vector(got).is_equal(Vector2i(roundi(raw.x), roundi(raw.y)))
		# ② 1280×720(UI 배율 자동 1.5 → 캔버스 1.0): 상한에 안 걸리고 render_scale 그대로
		var b: Array = _frame(Vector2(1280, 720), 1.0, q)
		var f2: BoardFrame = b[0]
		assert_float(float(b[2])).is_equal_approx(1.0, 1e-6)
		assert_vector(f2.get_render_size()).is_equal(Vector2i(roundi(608.0 * render_scale), roundi(536.0 * render_scale)))
		# ③ 갱신 모드(SV-2): 실행 중 = 매 프레임
		f.set_render_state(&"running")
		for _i: int in range(4):
			f.step_frame()
			assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ALWAYS)
		# 편집 중: low·medium = 30 Hz(두 프레임에 한 번 ONCE, 사이는 DISABLED) / high = 매 프레임
		f.set_render_state(&"editing")
		var once: int = 0
		var always: int = 0
		var modes: Array[int] = []
		for _i: int in range(6):
			f.step_frame()
			var mode: int = f.get_update_mode()
			modes.append(mode)
			once += 1 if mode == SubViewport.UPDATE_ONCE else 0
			always += 1 if mode == SubViewport.UPDATE_ALWAYS else 0
		if q == &"high":
			assert_int(always).override_failure_message("high editing %s" % [modes]).is_equal(6)
		else:
			assert_int(once).override_failure_message("%s editing %s" % [q, modes]).is_equal(3)
			for i: int in range(5):
				assert_bool(modes[i] != modes[i + 1]).override_failure_message("%s not alternating %s" % [q, modes]).is_true()
		# 보상 모달 아래 = 멈춤(마지막 그림 유지)
		f.set_render_state(&"suspended")
		f.step_frame()
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_DISABLED)
		# 트리 일시정지 중 = 멈춤(실행 중이어도) → 풀리면 원래 모드
		f.set_render_state(&"running")
		f.notification(Node.NOTIFICATION_PAUSED)
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_DISABLED)
		f.notification(Node.NOTIFICATION_UNPAUSED)
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ALWAYS)
		# (P3-J — R-β B11·R14) SV-2 ② 움직임 줄이기: 편집 중 = 상태가 바뀔 때 한 번(ONCE)만 — 프레임이 흘러도 30 Hz 교대·매 프레임으로 가지 않고,
		# 크기·3D 내용이 바뀌면(request_redraw) 다시 한 번. 실행 중은 그대로 매 프레임. 소개 중(set_live — SV-2 ①, B22)은 편집이어도 매 프레임
		f.set_reduce_motion(true)
		f.set_render_state(&"editing")
		assert_int(f.get_update_mode()).override_failure_message("%s reduce-motion editing" % q).is_equal(SubViewport.UPDATE_ONCE)
		for _i: int in range(4):
			f.step_frame()
			assert_int(f.get_update_mode()).override_failure_message("%s reduce-motion editing must not tick" % q).is_equal(SubViewport.UPDATE_ONCE)
		f.get_board_viewport().render_target_update_mode = SubViewport.UPDATE_DISABLED     # 한 번 그린 뒤(엔진이 DISABLED로 돌림)
		f.step_frame()
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_DISABLED)
		f.request_redraw()
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ONCE)
		f.set_live(true)
		f.step_frame()
		assert_int(f.get_update_mode()).override_failure_message("%s intro must draw every frame" % q).is_equal(SubViewport.UPDATE_ALWAYS)
		f.set_live(false)
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ONCE)
		f.set_render_state(&"running")
		assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ALWAYS)
		f.set_reduce_motion(false)


func test_frame_structure_own_world_and_no_stretch_container() -> void:
	var f: BoardFrame = auto_free(BoardFrame.new())
	add_child(f)
	var vp: SubViewport = f.get_board_viewport()
	assert_bool(vp.own_world_3d).is_true()
	assert_bool(vp.transparent_bg).is_false()
	assert_object(f.get_overlay()).is_not_null()
	assert_object((f.get_node(^"BoardTexture") as TextureRect).texture).is_not_null()
	assert_int(_count_class(f, "SubViewportContainer")).is_equal(0)        # stretch 컨테이너 금지(ADR-0020)
	# 품질별 MSAA(§6 표)
	f.set_quality(&"medium")
	assert_int(vp.msaa_3d).is_equal(Viewport.MSAA_2X)
	f.set_quality(&"low")
	assert_int(vp.msaa_3d).is_equal(Viewport.MSAA_2X)     # 낮음도 2×(D-194 — 가벼운 낮음만 끔)
	# 움직임 줄이기: 편집 중에는 상태가 바뀔 때 한 번만(프레임이 지나도 교대하지 않음)
	f.set_reduce_motion(true)
	f.set_render_state(&"editing")
	assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ONCE)
	f.step_frame()
	f.step_frame()
	assert_int(f.get_update_mode()).is_equal(SubViewport.UPDATE_ONCE)
	# 한 변 최소 64 px
	assert_vector(BoardFrame.capped_size(Vector2(10, 5), 0.0)).is_equal(Vector2i(64, 64))


func test_resize_is_debounced_100ms() -> void:
	var f: BoardFrame = auto_free(BoardFrame.new())
	f.canvas_scale_override = 1.0
	add_child(f)
	f.set_quality(&"high")
	var before: int = f.resize_count
	f.size = Vector2(700, 500)
	f.size = Vector2(710, 510)
	f.size = Vector2(720, 520)
	assert_int(f.resize_count).is_equal(before)                            # 연속 변경 중에는 다시 계산하지 않음
	await get_tree().create_timer(0.25).timeout
	assert_int(f.resize_count).is_equal(before + 1)                        # 멈춘 뒤 한 번
	assert_vector(f.get_render_size()).is_equal(Vector2i(720, 520))


func _count_class(node: Node, cls: String) -> int:
	var n: int = 1 if node.is_class(cls) else 0
	for c: Node in node.get_children():
		n += _count_class(c, cls)
	return n
