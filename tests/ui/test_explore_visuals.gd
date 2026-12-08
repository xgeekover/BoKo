extends GdUnitTestSuite
## 창 모드 suite(W1 — 실제 창·렌더러): 시험 허브 화면 결함 회귀(Phase 2 수정 라운드 V-1·V-2, 계획 ID 없음 — Queen D-051 E-4·E-5).
## V-1: 품질 medium·high(주 방향광 그림자 켬)도 low와 **같은 색감** — 그림자 없는 열린 땅의 실제 화면 색(가운데 영역 중앙값)이 low와 채널마다
##   VISUAL_TOLERANCE 안. 고치기 전: Compatibility가 그림자 광원을 따로 그려 sRGB로 더해 (199,255,214) 대 low (138,230,148).
## V-2: 남쪽 열린 가장자리 너머 지평선 아래(구름 바다) 띠가 하얗게 타지 않는다 — 띠 중앙값의 가장 어두운 채널 ≤ SEA_MAX_MIN_CHANNEL.
##   고치기 전: 빛 받는 #E4F2FF 판이 255로 타서 울타리·가장자리 너머 "흰 띠".
## 카메라는 따라가기를 멈추고 정해 둔 자리에서 본다(장면이 창 크기와 무관하게 같은 곳을 담게). 보코는 화면 밖 구석에 둔다(그림자가 표본에 안 들게).
## **실물**: 실제 창·gl_compatibility 렌더러, 시험 허브 씬(지형·꾸미기·조명·QualityPresets), CameraController의 Camera3D. **대역**: FakeRig.

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const VISUAL_TOLERANCE: int = 14          # /255 — 품질 사이 같은 땅의 화면 색 차이 상한(MSAA·필터 차이 여유)
const SEA_MAX_MIN_CHANNEL: int = 238      # 구름 바다 띠 중앙값의 가장 어두운 채널 상한(하늘 #BDE0FE의 가장 어두운 채널 189 · 순백 255)

var _d: Driver = null
var _drawn: bool = false
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())   # GdUnit 명령줄 도구는 창을 최소화한다 — 최소화된 창은 그리지 않는다(되살리고 앞으로)
	if not _draw.is_empty():
		return
	_d = Driver.new()
	await _d.open(self)
	_d.player().place_at(Vector3(-17.0, 0.0, -16.0), Vector3.FORWARD)   # 표본 밖 구석
	await _d.physics(3)
	_d.camera().set_physics_process(false)                             # 따라가기 멈춤 — 카메라를 정해 둔 자리에


func after_test() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	if _d == null:
		return
	if _d.camera() != null:
		_d.camera().set_physics_process(true)
	await _d.close()
	_d = null


func _look(eye: Vector3, at: Vector3) -> void:
	var cam: Camera3D = _d.camera().get_camera()
	cam.global_transform = Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)


func _on_drawn() -> void:
	_drawn = true


## 실제로 그려진 다음 화면(최대 240 프레임 기다림 — 그리지 못하면 null: 시험이 실패로 알린다)
func _grab() -> Image:
	for i: int in range(6):
		await get_tree().process_frame
	_drawn = false
	RenderingServer.frame_post_draw.connect(_on_drawn)
	for i: int in range(240):
		await get_tree().process_frame
		if _drawn:
			break
	RenderingServer.frame_post_draw.disconnect(_on_drawn)
	if not _drawn:
		return null
	return get_viewport().get_texture().get_image()


## 화면 사각형(비율) 안 격자 표본의 채널별 중앙값(풀·꽃 몇 개가 섞여도 땅 색). 그리지 못하면 검정
func _median(rect: Rect2) -> Color:
	var img: Image = await _grab()
	assert_object(img).override_failure_message("window never drew a frame (can_draw=%s)" % DisplayServer.window_can_draw()).is_not_null()
	if img == null:
		return Color.BLACK
	var rs := PackedFloat32Array()
	var gs := PackedFloat32Array()
	var bs := PackedFloat32Array()
	for yi: int in range(16):
		for xi: int in range(16):
			var x: int = clampi(int((rect.position.x + rect.size.x * (xi + 0.5) / 16.0) * img.get_width()), 0, img.get_width() - 1)
			var y: int = clampi(int((rect.position.y + rect.size.y * (yi + 0.5) / 16.0) * img.get_height()), 0, img.get_height() - 1)
			var c: Color = img.get_pixel(x, y)
			rs.append(c.r)
			gs.append(c.g)
			bs.append(c.b)
	rs.sort()
	gs.sort()
	bs.sort()
	var m: int = rs.size() / 2
	return Color(rs[m], gs[m], bs[m])


static func _c8(c: Color) -> Vector3i:
	return Vector3i(roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0))


func test_shadowed_qualities_keep_the_low_quality_colours() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("needs a real window (W1)").is_true()
	_look(Vector3(-8.0, 6.0, 16.5), Vector3(-8.0, 0.0, 13.5))           # 남서쪽 열린 땅(구조물·나무 그림자 없음)
	var patch := Rect2(0.3, 0.3, 0.4, 0.4)
	var seen: Dictionary = {}
	for q: StringName in [&"low", &"medium", &"high"]:
		_d.hub.apply_quality(q)
		seen[q] = _c8(await _median(patch))
	var low: Vector3i = seen[&"low"]
	prints("FX1VIS ground low %s medium %s high %s" % [str(seen[&"low"]), str(seen[&"medium"]), str(seen[&"high"])])
	for q: StringName in [&"medium", &"high"]:
		var c: Vector3i = seen[q]
		var diff: int = maxi(maxi(absi(c.x - low.x), absi(c.y - low.y)), absi(c.z - low.z))
		assert_int(diff).override_failure_message("ground colour %s %s vs low %s (max channel diff %d)" % [q, str(c), str(low), diff]) \
				.is_less_equal(VISUAL_TOLERANCE)
	_d.hub.apply_quality(&"low")


func test_cloud_sea_beyond_the_edge_is_not_a_white_band() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("needs a real window (W1)").is_true()
	for q: StringName in [&"low", &"medium"]:
		_d.hub.apply_quality(q)
		_look(Vector3(0.0, 3.0, 19.0), Vector3(0.0, 3.0, 40.0))          # 남쪽 가장자리 위에서 수평으로 바깥(지평선 = 화면 가운데)
		var band: Color = await _median(Rect2(0.1, 0.7, 0.8, 0.2))        # 지평선 아래 12°~24° = 74~155 m 앞 구름 바다(옛 판 끝 200 m 안쪽)
		var c: Vector3i = _c8(band)
		var darkest: int = mini(mini(c.x, c.y), c.z)
		prints("FX1VIS sea band %s %s" % [q, str(c)])
		assert_int(darkest).override_failure_message("cloud sea band below the horizon %s at %s is (near) white" % [str(c), q]) \
				.is_less_equal(SEA_MAX_MIN_CHANNEL)
	_d.hub.apply_quality(&"low")
