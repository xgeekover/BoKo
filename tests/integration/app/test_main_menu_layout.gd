extends GdUnitTestSuite
## 메인 메뉴 배경 섬 ↔ 글자 겹침(수정 라운드 F-08 — Queen 스크린샷: 1280×720에서 3D 섬이 한국어 슬로건 줄과 겹침). 계획 표 밖 회귀(ID 없음).
## headless 창(1280×720 — 엔진이 이 크기로 고정, 자동 UI 배율 1.5 = 글자가 화면에서 가장 크게 차지하는 경우)에서 실제 셸·실제 배경 씬을 띄워
## 섬의 투영 사각형이 보이는 Label·Button·로고 상자와 만나지 않는지 ko·en으로 잰다. 1920×1080 실제 창은 tests/ui(W1)가 같은 도우미로 잰다.
## **실물**: 셸 전부 + menu_backdrop(카메라·섬) + 실제 테마·글꼴·Core 카탈로그. **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Overlap = preload("res://tests/integration/app/backdrop_overlap.gd")

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func test_backdrop_island_clear_of_menu_text() -> void:
	var problems: Array[String] = []
	for loc: String in ["ko", "en"]:
		assert_bool(_sh.services.settings.set_locale(loc).ok).is_true()
		await _sh.frames(3)
		var size: Vector2 = _sh.ui().get_viewport().get_visible_rect().size
		problems.append_array(Overlap.overlaps(_sh.scenes().get_current_content(), _sh.ui().get_top_screen(),
				"%s %dx%d scale %.2f" % [loc, int(size.x), int(size.y), _sh.ui().get_ui_scale()]))
		# 섬은 화면 안에 다 보인다(잘려 나가지 않게 옮겼는지)
		var isl: Rect2 = Overlap.island_rect(_sh.scenes().get_current_content())
		if not _sh.ui().get_viewport().get_visible_rect().encloses(isl):
			problems.append("%s: island %s leaves the screen %s" % [loc, isl, _sh.ui().get_viewport().get_visible_rect()])
	_sh.services.settings.set_locale("ko")
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
