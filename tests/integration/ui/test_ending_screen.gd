extends GdUnitTestSuite
## (P5-E1 — 화면 시험, 계획 ID 없음) 끝 화면 `ending`(UI_UX_SPEC §2.1 #21 · §2.4 끝 화면 행) 화면 몫 — 흐름은 test_world_complete_flow.gd:
##   · 움직임 줄이기(accessibility.reduce_motion) = 멈춘 그림(열자마자 별 크기 1·불투명 · 연출 없음) / 끄면 연출(차례로 튀어 오름) 뒤 같은 끝 모양
##   · 그려진 자리: 카드·「월드맵」 단추가 화면 안 · 단추 280×88 이상 · 초점 = 「월드맵」
##   · 「월드맵」 실제 클릭(지킴이 뒤) = 모달 닫힘 + closed 1회 · 받는 쪽(허브)이 없으면 흐름 요청 0(메인 메뉴 그대로)
## 실물: 셸(App.boot·UIManager·SettingsService)·EndingScreen. 대역: TestServices(InMemory 저장·FakeClock).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open() -> EndingScreen:
	var node: Control = _sh.ui().open_modal(&"ending", {"world_id": &"some_world"})
	await _sh.frames(2)
	return node as EndingScreen


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(3)


## 움직임 줄이기 = 열자마자 끝 모양(연출 없음) · 끄면 연출 중으로 열려 끝나면 같은 모양
func test_reduce_motion_shows_a_still_picture() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var still: EndingScreen = await _open()
	assert_object(still).is_not_null()
	assert_bool(still.is_animating()).is_false()
	assert_bool(still.is_picture_settled()).is_true()
	_sh.ui().close_modal(&"ending")
	await _sh.frames(2)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var moving: EndingScreen = await _open()
	assert_bool(moving.is_animating()).is_true()
	assert_bool(moving.is_picture_settled()).override_failure_message("the picture did not move").is_false()
	var t0: int = Time.get_ticks_msec()
	while moving.is_animating() and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
	assert_bool(moving.is_animating()).is_false()
	assert_bool(moving.is_picture_settled()).is_true()


## 그려진 자리(카드·단추 화면 안 · 단추 크기) · 초점 · 실제 클릭 = 닫힘 + closed 1회 · 허브가 없으면 흐름 요청 없음
func test_layout_focus_and_the_map_button_closes() -> void:
	var ending: EndingScreen = await _open()
	var view := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	var card: Control = ending.find_child("Card", true, false) as Control
	var button: Button = ending.get_map_button()
	assert_bool(view.encloses(card.get_global_rect())).override_failure_message("card %s outside %s" % [card.get_global_rect(), view]).is_true()
	assert_bool(card.get_global_rect().encloses(button.get_global_rect())).is_true()
	assert_bool(button.size.x >= 280.0 and button.size.y >= 88.0).override_failure_message("button %s" % button.size).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(button)
	assert_str(tr(button.text)).is_equal("월드맵")
	var closed: Array[int] = [0]
	ending.closed.connect(func() -> void: closed[0] += 1)
	var t0: int = Time.get_ticks_msec()
	while not ending.accepts_input() and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
	await _click(button)
	assert_int(closed[0]).is_equal(1)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("main_menu")
	assert_bool(_sh.services.game.is_transitioning()).is_false()
	assert_int(_sh.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)


## (Core 0.2.1 — CD-7 기존 결함) 연출 중 끝내기 = 바로 끝 모양이고 **그대로 머문다** — 별마다 따로 도는 튀어 오름(UiMotion.pop_in)도 멈춰야 한다.
## 전에는 finish_animation이 화면 Tween만 멈춰 별의 pop_in이 한 박자 더 돌며 크기를 1 너머(out_back)로 되돌렸다 —
## 부하 걸린 CI(8439da9)에서 위 시험이 끝난 직후 is_picture_settled=false로 가끔 실패. 여기서는 첫 별이 튀는 중에 끝내 결정적으로 본다.
func test_finish_mid_pop_stays_settled() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var moving: EndingScreen = await _open()
	var star: TextureRect = moving.find_child("Star1", true, false) as TextureRect
	assert_object(star).is_not_null()
	# 튀는 중 = 보이고(a 1) 크기가 시작값 0.6도 끝값 1도 아님 — Tween은 첫 걸음에서 시작값을 잡으므로 0.6 그대로면 아직 안 돈 것(그때 끝내면 변이가 살아남는다)
	var t0: int = Time.get_ticks_msec()
	while not _mid_pop(star) and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
	assert_bool(_mid_pop(star)).override_failure_message("first star never seen mid-pop: a=%s scale=%s" % [star.modulate.a, star.scale]).is_true()
	moving.finish_animation()
	assert_bool(moving.is_animating()).is_false()
	assert_bool(moving.is_picture_settled()).is_true()
	var moved: Array[String] = []
	for f: int in range(6):
		await get_tree().process_frame
		if not moving.is_picture_settled():
			moved.append("frame %d scale=%s" % [f + 1, star.scale])
	assert_array(moved).override_failure_message("picture moved after finish_animation: %s" % [moved]).is_empty()


## (Core 0.2.2 — RA-05) 두 별이 **함께** 튀는 창(별 간격 0.25 s < 튀어 오름 0.3 s — 50 ms)에서 끝내기: 위 시험은 별 하나만 튀는 중이라
## "마지막 pop만 멈춤"·"첫 pop만 멈춤" 변이가 살아남았다(R-α M2·M3). 두 별 모두 그대로 머물러야 한다
func test_finish_while_two_stars_pop() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var moving: EndingScreen = await _open()
	var s1: TextureRect = moving.find_child("Star1", true, false) as TextureRect
	var s2: TextureRect = moving.find_child("Star2", true, false) as TextureRect
	assert_object(s1).is_not_null()
	assert_object(s2).is_not_null()
	var t0: int = Time.get_ticks_msec()
	while not (_mid_pop(s1) and _mid_pop(s2)) and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
	assert_bool(_mid_pop(s1) and _mid_pop(s2)).override_failure_message(
			"two stars never seen popping together: s1 a=%s %s · s2 a=%s %s" % [s1.modulate.a, s1.scale, s2.modulate.a, s2.scale]).is_true()
	moving.finish_animation()
	assert_bool(moving.is_animating()).is_false()
	var moved: Array[String] = []
	for f: int in range(7):
		for pair: Array in [["s1", s1], ["s2", s2]]:
			var t: TextureRect = pair[1]
			if not t.scale.is_equal_approx(Vector2.ONE) or t.modulate.a < 1.0:
				moved.append("frame %d %s scale=%s" % [f, pair[0], t.scale])
		await get_tree().process_frame
	assert_array(moved).override_failure_message("a star moved after finish_animation: %s" % [moved]).is_empty()
	assert_bool(moving.is_picture_settled()).is_true()


static func _mid_pop(star: TextureRect) -> bool:
	return star.modulate.a >= 1.0 and not star.scale.is_equal_approx(Vector2.ONE) and not star.scale.is_equal_approx(Vector2(0.6, 0.6))
