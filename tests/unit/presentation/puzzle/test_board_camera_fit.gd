extends GdUnitTestSuite
## 보드 카메라 맞춤 = 투영한 상자가 화면 가운데(Queen 지시 — P3-V 실측 "상자 가운데를 바라봐 원근 때문에 BoardFrame 높이의 약 79 %만 채움",
## P3-G 단계 3). 계획 ID 없음. 실물 CameraController(BOARD 모드)·BoardView(N×N 보드의 get_board_aabb — PuzzleStage와 같은 맞춤 상자 입력).
## 프레임 = BoardFrame 사각형: 창 1280×720 → Compact 608×536 · 1920×1080 → Regular 1008×848(UI_UX_SPEC §4.2 — PB-T10이 같은 값을 계산)
## + 창 전체 비율(1280×720·1920×1080 = 16:9)도. 기대: ① 8꼭짓점 투영 범위의 세로 가운데 어긋남 ≤ 프레임 높이의 2 %(가로도 ≤ 너비의 2 %)
## ② 8꼭짓점 모두 안 + 가장자리 여백 ≥ 6 %(CameraTuning.BOARD_MIN_MARGIN) ③ 맞춤이 빡빡함(묶는 축이 여백에 닿음)
## ④ 프리셋 yaw·pitch·fov 그대로, 북쪽이 화면 위.

const FRAMES: Array[Vector2] = [Vector2(608, 536), Vector2(1008, 848), Vector2(1280, 720), Vector2(1920, 1080)]
const SIZES: Array[int] = [5, 8, 12]


func _board_view(n: int) -> BoardView:
	var bv: BoardView = auto_free(BoardView.new())
	var rows: Array = []
	for z: int in range(n):
		rows.append(".".repeat(n))
	bv.build({"size": [n, n], "tiles": rows}, ProceduralAssetLibrary.new())
	return bv


func test_projected_board_box_is_centred_and_inside_margin() -> void:
	var cam: CameraController = auto_free(CameraController.new())
	add_child(cam)
	var lim: float = 1.0 - 2.0 * CameraTuning.BOARD_MIN_MARGIN
	for frame: Vector2 in FRAMES:
		cam.aspect_override = frame.x / frame.y
		for n: int in SIZES:
			var bv: BoardView = _board_view(n)
			cam.set_board_bounds(bv.get_board_aabb())
			for preset: StringName in CameraTuning.BOARD_PRESETS.keys():
				cam.frame_board(preset, Vector2i(n, n))
				var tag: String = "%s %dx%d frame %dx%d" % [preset, n, n, frame.x, frame.y]
				var xf: Transform3D = cam.get_board_xform()
				var lo := Vector2(INF, INF)
				var hi := Vector2(-INF, -INF)
				for c: Vector3 in cam.board_fit_corners():
					var p: Vector3 = cam.board_ndc(c, xf)
					assert_float(p.z).override_failure_message(tag).is_greater(0.0)
					lo = lo.min(Vector2(p.x, p.y))
					hi = hi.max(Vector2(p.x, p.y))
				# ① 가운데: 정규 좌표 범위 2 = 프레임 한 변 → 어긋남(프레임 비율) = 가운데 ÷ 2
				assert_float(absf(hi.y + lo.y) * 0.25).override_failure_message("%s vertical centre off %.4f" % [tag, (hi.y + lo.y) * 0.25]) \
						.is_less_equal(0.02)
				assert_float(absf(hi.x + lo.x) * 0.25).override_failure_message("%s horizontal centre off" % tag).is_less_equal(0.02)
				# ② 모두 안, 여백 ≥ 6 %
				assert_float(maxf(maxf(-lo.x, hi.x), maxf(-lo.y, hi.y))).override_failure_message("%s outside margin" % tag) \
						.is_less_equal(lim + 1e-4)
				# ③ 빡빡함: 묶는 축이 여백에 닿는다(더 가까이 갈 수 없을 만큼)
				assert_float(maxf(hi.x - lo.x, hi.y - lo.y) * 0.5).override_failure_message("%s not tight" % tag).is_greater(lim - 0.01)
				# ④ 프리셋 방향 그대로(yaw·pitch — 카메라 앞 방향 = −팔), fov 그대로, 북쪽(z 작음)이 위
				var preset_v: Array = CameraTuning.BOARD_PRESETS[preset]
				var yaw: float = deg_to_rad(float(preset_v[0]))
				var pitch: float = deg_to_rad(float(preset_v[1]))
				var arm := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
				assert_vector(-xf.basis.z).override_failure_message("%s direction" % tag).is_equal_approx(-arm, Vector3.ONE * 1e-4)
				assert_float(cam.get_camera().fov).is_equal_approx(float(preset_v[2]), 1e-4)
				var north: Vector3 = cam.board_ndc(Vector3(float(n) * 0.5, 0.0, -0.5), xf)
				var south: Vector3 = cam.board_ndc(Vector3(float(n) * 0.5, 0.0, float(n) - 0.5), xf)
				assert_float(north.y).override_failure_message("%s north up" % tag).is_greater(south.y)


## 맞춤은 정해진 순간에만(frame_board·상자·돌리기·크기 바뀜) — 실행 중 프레임이 흘러도 보드 시점은 그대로(UI_UX_SPEC §4.7)
func test_board_view_does_not_move_while_frames_pass() -> void:
	var cam: CameraController = auto_free(CameraController.new())
	add_child(cam)
	cam.aspect_override = 1008.0 / 848.0
	cam.set_board_bounds(_board_view(8).get_board_aabb())
	cam.frame_board(&"iso_default", Vector2i(8, 8))
	var before: Transform3D = cam.get_board_xform()
	for i: int in range(30):
		cam.step(0.033)
	assert_bool(cam.get_board_xform().is_equal_approx(before)).is_true()
	assert_bool(cam.get_camera().global_transform.is_equal_approx(before)).is_true()
