extends GdUnitTestSuite
## ES-T12(TEST_PLAN §3.9 ES, P1 — R3 AR3-003·QD-11): 트리 일시정지 중 셸이 계속 돈다 + 일시정지 메뉴에서 메인 메뉴로 전환 완료.
## (표의 파일 이름 test_execution_safety.gd는 P3 실행 엔진 suite — P1 셸 몫은 이 파일에 둔다.)
## **실물**: 셸 전부 + 시험 씬(GameManager.open_test_scene) + 일시정지 메뉴 + Main의 트리 일시정지 적용(GM-7·R-18).
## **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink). 전환 연출 0.
## 전제: GameManager가 시험 씬(T13 — Flow MAIN_MENU 유지)에서 set_overlay(PAUSED, true)를 받아야 한다 — Queen 결정 Q-E1(PHASE1_NOTES_E).
## 수정 라운드 B-07: "켜고 끈 주체 = 한 곳"을 Main 자기 기록만으로 보지 않는다 — PauseWatch가 ① 프레임마다(process·physics)
## 실제 get_tree().paused와 GameManager PAUSED 겹침을 대조하고 ② 트리 일시정지가 **실제로 바뀌는 순간**(PAUSABLE 탐침이 받는
## NOTIFICATION_PAUSED/UNPAUSED — 쓰기와 같은 호출 안에서 동기)마다 Main 적용 기록이 같은 값으로 함께 늘었는지 본다.
## 다른 코드가 트리를 직접(별칭·set(&"paused")·Callable 등 어떤 꼴이든) 멈추거나 풀면 ②가, 어긋난 채 남으면 ①이 잡는다.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")


## 트리 일시정지 관찰자(ALWAYS — 일시정지 중에도 돈다)
class PauseWatch extends Node:
	var game: GameManager = null
	var main: Node = null
	var compared_frames: int = 0
	var changes: int = 0
	var _seen_applied: int = 0   # 지난 대조·변화 때 본 Main 적용 기록 길이
	var mismatches: Array[String] = []
	var foreign_writes: Array[String] = []

	func _init(p_game: GameManager, p_main: Node) -> void:
		game = p_game
		main = p_main
		name = "PauseWatch"
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_physics_priority = 1000
		process_priority = 1000   # 같은 프레임의 다른 노드 처리 뒤에 대조

	func _ready() -> void:
		var probe := PauseProbe.new()
		probe.watch = self
		probe.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(probe)

	func _process(_delta: float) -> void:
		_compare("process")

	func _physics_process(_delta: float) -> void:
		_compare("physics")

	func _compare(where: String) -> void:
		compared_frames += 1
		_seen_applied = (main.call(&"get_pause_log") as Array).size()
		var want: bool = game.has_overlay(GameState.Overlay.PAUSED)
		if get_tree().paused != want:
			mismatches.append("%s #%d: tree.paused=%s but GameManager PAUSED=%s" % [where, compared_frames, get_tree().paused, want])

	## 트리 일시정지가 실제로 바뀐 순간(쓰기와 같은 호출 안) — Main이 방금(지난번 뒤로) 같은 값을 적용 기록에 더했어야 한다
	## (Main._apply_pause는 기록에 더한 뒤 get_tree().paused를 쓴다 → 이 알림은 그 쓰기 안에서 온다)
	func on_tree_pause_changed(now_paused: bool) -> void:
		changes += 1
		var applied: Array = main.call(&"get_pause_log")
		var paired: bool = applied.size() > _seen_applied and bool(applied[applied.size() - 1]) == now_paused
		_seen_applied = applied.size()
		if not paired:
			foreign_writes.append("change #%d to paused=%s not applied by Main (Main log %s)\n%s" % [changes, now_paused, str(applied),
					"\n".join(PackedStringArray(get_stack().map(func(f: Dictionary) -> String: return "  %s:%d %s" % [f["source"], f["line"], f["function"]])))])

	func problems() -> Array[String]:
		var out: Array[String] = []
		out.append_array(foreign_writes)
		out.append_array(mismatches)
		return out


## PAUSABLE 탐침: 트리가 멈출 때 NOTIFICATION_PAUSED, 풀릴 때 NOTIFICATION_UNPAUSED를 받는다(SceneTree.paused 쓰기 → 동기 전파)
class PauseProbe extends Node:
	var watch: PauseWatch = null

	func _notification(what: int) -> void:
		if watch == null:
			return
		if what == NOTIFICATION_PAUSED:
			watch.on_tree_pause_changed(true)
		elif what == NOTIFICATION_UNPAUSED:
			watch.on_tree_pause_changed(false)


var _sh: ShellFixture = null
var _watch: PauseWatch = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	_watch = PauseWatch.new(_sh.services.game, _sh.main)
	add_child(_watch)


func after_test() -> void:
	if _watch != null and is_instance_valid(_watch):
		_watch.free()
	_watch = null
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
	# 바깥 관찰(B-07): 실제 트리 일시정지 변화 = 2(켬·끔)이고 둘 다 Main 적용과 짝, 매 프레임 트리 상태 = GameManager 겹침 상태
	await _sh.frames(2)
	assert_array(_watch.problems()).override_failure_message("\n".join(_watch.problems())).is_empty()
	assert_int(_watch.changes).is_equal(2)
	assert_int(_watch.compared_frames).is_greater(10)


# 관찰자 자체의 판별력(계획 표 밖 회귀 — B-07): 두 번째 작성자가 트리를 직접 멈추거나 풀면 잡는다.
func test_pause_watch_catches_a_second_tree_pause_writer() -> void:
	var game: GameManager = _sh.services.game
	assert_bool(game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _sh.idle(3)
	# ① 별칭으로 트리를 멈춤(GameManager는 모름) — 검토자의 우회 꼴
	var tree: SceneTree = get_tree()
	tree.set(&"paused", true)
	await _sh.frames(2)
	assert_int(_watch.foreign_writes.size()).is_equal(1)
	assert_bool(_watch.mismatches.is_empty()).is_false()
	tree.set(&"paused", false)   # 푸는 것도 Main이 아니다
	await _sh.frames(1)
	assert_int(_watch.foreign_writes.size()).is_equal(2)
	# ② 정상 일시정지(Main 적용) 뒤 다른 코드가 스스로 풀기(P3 퍼즐 화면 시나리오) → 변화 짝 없음 + 프레임 대조 어긋남
	var before_foreign: int = _watch.foreign_writes.size()
	var before_mismatch: int = _watch.mismatches.size()
	game.set_overlay(GameState.Overlay.PAUSED, true)
	await _sh.frames(2)
	assert_int(_watch.foreign_writes.size()).is_equal(before_foreign)   # Main 적용은 짝 맞음
	tree.set(&"paused", false)
	await _sh.frames(2)
	assert_int(_watch.foreign_writes.size()).is_equal(before_foreign + 1)
	assert_int(_watch.mismatches.size()).is_greater(before_mismatch)
	# 정리: 겹침을 닫아 Main이 해제 쪽을 적용하게(트리는 이미 풀림 — 적용 기록만 늘고 변화 없음)
	game.set_overlay(GameState.Overlay.PAUSED, false)
	await _sh.idle(2)
	assert_bool(get_tree().paused).is_false()
