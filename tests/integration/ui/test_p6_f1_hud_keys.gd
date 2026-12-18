extends GdUnitTestSuite
## (P6-F1 — Phase 6 단계 6 수정, Core 0.3.1 PATCH · 계획 ID 없음 — 결함 회귀) 탐험 HUD의 키보드 길(BUG-0079 · R-β RB-06):
##   「조작 안내」 카드(첫 방문) — Esc가 먼저 카드를 닫는다(뒤로 규칙 — 맨 위 것부터 · ✕와 같은 길), 그다음 Esc = 일시정지.
##   길 안내 켜기/끄기 = G(InputManager.GUIDE_TOGGLE — 미션 추적 카드 누름과 같은 길 · Space 점프와 겹치지 않음) · 카드 둘째 줄에 「G 길 안내」.
##   일시정지 중에는 G가 길 안내를 바꾸지 않는다(EXPLORE 맨 위일 때만).
## 키는 실제 입력 길(Viewport.push_input — GUI → InputManager._unhandled_input → UIManager · 허브).
## **실물**: 셸 전부(ShellFixture — main.tscn · App.boot · SceneManager · UIManager · InputManager · 일시정지 메뉴) · W1 모듈 · 허브 · 탐험 HUD.
## **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink).
## **잠깐 세우는 줄**: 액션 `guide_toggle`(G)의 project.godot [input] 줄은 I1이 넣는다(PHASE6_NOTES_F1 요청 R-F1-1 — 그 파일은 F1 소유 밖).
##   그 줄이 아직 없으면 이 시험이 같은 줄(G 한 개)을 InputMap에 세웠다가 끝에 지운다(PS-T14 InputMap 대조에 남지 않게). 줄이 들어온 뒤엔 아무 일도 안 함.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const W1: StringName = &"adventure_island"

var _p: P4Shell = null
var _added_action: bool = false


func before_test() -> void:
	_added_action = false
	if not InputMap.has_action(InputManager.GUIDE_TOGGLE):
		InputMap.add_action(InputManager.GUIDE_TOGGLE)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_G
		InputMap.action_add_event(InputManager.GUIDE_TOGGLE, ev)
		_added_action = true


func after_test() -> void:
	if _p != null:
		_p.game().set_overlay(GameState.Overlay.PAUSED, false)
		_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	if _added_action and InputMap.has_action(InputManager.GUIDE_TOGGLE):
		InputMap.erase_action(InputManager.GUIDE_TOGGLE)
	_added_action = false


## 키 하나를 실제 입력 길로(누름 → 뗌)
func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev)
		await _p.sh.frames(1)
	await _p.sh.frames(1)


## 첫 방문 허브(오프닝 컷신 Esc로 건너뜀) → 조작 안내 카드가 뜬 HUD
func _first_visit_hud() -> ExploreHud:
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(await _p.enter_world(W1)).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var ui: UIManager = _p.sh.ui()
	var guard: int = 0
	while String(ui.top_screen_id()) != "explore_hud" and guard < 10:          # 오프닝 컷신(첫 방문) — Esc = 건너뛰기
		await _key(KEY_ESCAPE)
		await _p.sh.frames(2)
		guard += 1
	assert_str(String(ui.top_screen_id())).is_equal("explore_hud")
	var hud: ExploreHud = ui.get_top_screen() as ExploreHud
	assert_object(hud).is_not_null()
	assert_bool(_p.hub().is_first_entry()).is_true()
	return hud


## @test-id BUG-0079
## 첫 방문 허브에서 키보드만으로: ① G = 길 안내 켜기/끄기(추적 카드 누름과 같은 일 — 카드가 떠 있어도) ② Esc → 「조작 안내」 카드만 닫힘(일시정지 아님 ·
## 허브 그대로) → 다시 Esc → 일시정지 ③ 일시정지 위에서 G = 아무 일 없음 ④ 카드 글(ko · en)에 G 안내.
## 변이: HUD handle_back이 카드를 닫지 않음 → 첫 Esc가 일시정지 / InputManager EXPLORE 액션에서 guide_toggle 뺌 · 허브가 그 액션을 받지 않음 → G로 안 바뀜
func test_hud_keyboard_closes_the_controls_card_and_toggles_the_way_guide() -> void:
	var hud: ExploreHud = await _first_visit_hud()
	var hub: WorldHubController = _p.hub()
	assert_bool(hud.is_controls_card_visible()).override_failure_message("first visit shows the controls card").is_true()
	get_viewport().gui_release_focus()
	# ① G
	var before: bool = hub.is_guide_visible()
	await _key(KEY_G)
	assert_bool(hub.is_guide_visible()).override_failure_message("G did not toggle the guide (was %s)" % before).is_equal(not before)
	await _key(KEY_G)
	assert_bool(hub.is_guide_visible()).is_equal(before)
	if not hub.is_guide_visible():
		await _key(KEY_G)
	assert_bool(hub.is_guide_visible()).override_failure_message("guide target = %s" % hub.guide_target()).is_true()
	await _key(KEY_G)
	assert_bool(hub.is_guide_visible()).is_false()
	# ② Esc = 카드 먼저, 그다음 일시정지
	assert_bool(hud.is_controls_card_visible()).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(hud.is_controls_card_visible()).override_failure_message("Esc did not close the controls card").is_false()
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("Esc with the card open must not pause").is_equal("explore_hud")
	assert_bool(_p.game().has_overlay(GameState.Overlay.PAUSED)).is_false()
	await _key(KEY_ESCAPE)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("pause")
	# ③ 일시정지 위에서는 G가 아무 일도 하지 않는다(EXPLORE가 맨 위가 아님)
	await _key(KEY_G)
	assert_bool(hub.is_guide_visible()).is_false()
	# ④ HUD 안내(조작 안내 카드 둘째 줄)에 길 안내 키 — 카드 안 줄 · ko · en 글
	var guide_line: Label = hud.find_child("Controls", true, false).find_child("GuideKey", true, false) as Label
	assert_object(guide_line).override_failure_message("controls card has no guide key line").is_not_null()
	assert_str(guide_line.text).is_equal(ExploreHud.KEY_CONTROLS_GUIDE)
	for loc: String in ["ko", "en"]:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/explore.json" % loc)) as Dictionary
		var text: String = String((d["messages"] as Dictionary)[ExploreHud.KEY_CONTROLS_GUIDE])
		assert_bool(text.begins_with("G ")).override_failure_message("%s controls card does not show the guide key: %s" % [loc, text]).is_true()
