extends GdUnitTestSuite
## ES-T12(TEST_PLAN §3.9 ES, P1 — R3 AR3-003·QD-11): 트리 일시정지 중 셸이 계속 돈다 + 일시정지 메뉴에서 메인 메뉴로 전환 완료.
## (표의 파일 이름 test_execution_safety.gd는 P3 실행 엔진 suite — P1 셸 몫은 이 파일에 둔다.)
## **실물**: 셸 전부 + 시험 씬(GameManager.open_test_scene) + 일시정지 메뉴 + Main의 트리 일시정지 적용(GM-7·R-18).
## **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink). 전환 연출 0.
## 전제: GameManager가 시험 씬(T13 — Flow MAIN_MENU 유지)에서 set_overlay(PAUSED, true)를 받아야 한다 — Queen 결정 Q-E1(PHASE1_NOTES_E).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	await _sh.close()
	assert_bool(get_tree().paused).is_false()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## @test-id ES-T12
func test_shell_keeps_processing_while_tree_paused() -> void:
	var game: GameManager = _sh.services.game
	assert_bool(game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _sh.idle(3)
	var scene: Node = _sh.scenes().get_current_content()
	assert_object(scene).is_not_null()
	var frames_running: int = int(scene.get(&"processed_frames"))
	await _sh.frames(3)
	assert_int(int(scene.get(&"processed_frames"))).is_greater(frames_running)   # 멈추기 전에는 돈다
	# 시험 씬에서 일시정지(T14) — 아이가 Esc를 누른 것과 같은 길(UIManager 뒤로 규칙 → 시험 씬 handle_back → GameManager)
	assert_bool(_sh.input().trigger(&"ui_back")).is_true()
	await _sh.frames(2)
	assert_bool(game.has_overlay(GameState.Overlay.PAUSED)).is_true()
	assert_bool(get_tree().paused).is_true()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("pause")
	# §7.1 process_mode 표: 셸은 ALWAYS, 콘텐츠는 PAUSABLE
	var main: Node = _sh.main
	var always: Array[Node] = [_sh.app, main, main.get_node(^"SceneManager"), main.get_node(^"UIRoot"), main.get_node(^"OverlayRoot"),
			main.get_node(^"InputManager"), main.get_node(^"AudioManager"), main.get_node(^"DebugRoot")]
	for n: Node in always:
		assert_bool(n.can_process()).override_failure_message("%s must keep processing while paused" % n.name).is_true()
	assert_bool(_sh.content_root().can_process()).is_false()
	assert_bool(scene.can_process()).is_false()
	var frames_paused: int = int(scene.get(&"processed_frames"))
	await _sh.frames(5)
	assert_int(int(scene.get(&"processed_frames"))).is_equal(frames_paused)   # 콘텐츠는 멈춤
	# 일시정지 중에도 Main 프레임 구동(assets·save poll)과 잠금 하트비트는 돈다
	var p: FakePlatform = _sh.services.platform as FakePlatform
	(_sh.services.clock as FakeClock).advance(5000)
	await _sh.frames(2)
	assert_int(p.refresh_calls).is_equal(1)
	# 일시정지 메뉴 「메인 메뉴」 → T14 떠나는 순서(① 메뉴 닫음 ③ 트리 해제 ④ 전환) → 메인 메뉴 전환 완료
	var pause_menu: Control = _sh.ui().get_top_screen()
	(pause_menu.find_child("ToMain", true, false) as Button).pressed.emit()
	await _sh.idle(3)
	assert_bool(get_tree().paused).is_false()
	assert_int(game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("main_menu")
	assert_bool(is_instance_valid(scene)).is_false()
	# 트리 일시정지를 켜고 끈 주체 = Main 한 곳(GameManager.overlay_changed를 받아서) — 켬 1·끔 1
	assert_array(Array(main.call(&"get_pause_log"))).is_equal([true, false])
