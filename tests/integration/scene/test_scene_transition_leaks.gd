extends GdUnitTestSuite
## 씬 전환 누수(TEST_PLAN §3.9 LK — P1-E 몫 LK-T01·T03·T05) — headless. 지표 = Performance OBJECT_NODE_COUNT·OBJECT_ORPHAN_NODE_COUNT
## (PERFORMANCE_PLAN §1.2), EventManager.connection_count()(§4.4). **실물**: 셸 전부(main.tscn·App.boot·SceneManager S1~S7·UIManager·
## 화면·시험 씬) + GodotTranslationAdapter·CoreDataLoader·제품 ResourceManager. **대역**: TestServices(FakeClock·FakePlatform·
## InMemorySaveStorage·MemoryLogSink). 전환 연출 길이 0(같은 S1~S7 순서). (LK-T08·T09 = P1-D, LK-T10 = P1-C — 다른 파일)
## **P4-G 단계 3 — LK-T02·T04·T07**: P4 흐름 셸(tests/support/p4_shell.gd — 실제 res://modules W1 + 견본 W2 robo_factory, SceneManager HUB·WORLD_MAP·
##   PUZZLE 실제 전환). W2 해금 = 저장 견본 tests/fixtures/saves/v1/p4_w1_through_s10.json. LK-T07의 두 처리 중지 규칙(OFF-1 가려진 화면 = UIManager
##   P4-U · OFF-2 화면 밖 NPC = 허브 NPC P4-H)은 둘 다 생겨 늘 단언한다(P4-I1 — 단계 3의 `LK_T07 PENDING` 보고 갈래는 지웠다, Queen D-084 묶음 E).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
const SAVE_S10: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"


## EV-1 위반 견본(B-05 회귀용 — 검사기의 판별력): 원본 SaveManager.write_failed와 중계 EventManager.save_failed를 둘 다 구독하는 화면
class DoubleSubscriber extends Control:
	var hits: int = 0

	func subscribe(services: AppServices) -> void:
		services.save.write_failed.connect(_on_save_failed)
		services.events.save_failed.connect(_on_save_failed)

	func _on_save_failed(_error: BokoError) -> void:
		hits += 1


var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _nodes() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))


func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


## EV-1(ARCHITECTURE §4.4 — 수정 라운드 B-05): 중계되는 사실의 **원본** 서비스 신호 4개는 application 안 구독자 전용 —
## presentation(Core 밖 모든 객체)의 연결이 하나라도 있으면 그 화면은 원본·중계를 이중으로 받을 수 있다. → "신호 ← 구독자" 목록
func _origin_subscriptions_outside_core() -> Array[String]:
	var s: AppServices = _sh.services
	var origins: Dictionary = {"save.write_failed": s.save.write_failed, "localization.locale_changed": s.localization.locale_changed,
			"settings.changed": s.settings.changed, "modules.report_updated": s.modules.report_updated}
	# 조립 루트가 이은 중계(`원본.connect(events.<신호>.emit)` — 신호 emit 호출 가능 객체는 대상 객체가 없다)는 허용
	var relays: Array[Callable] = [s.events.save_failed.emit, s.events.locale_changed.emit, s.events.settings_changed.emit,
			s.events.module_report_ready.emit]
	var out: Array[String] = []
	for name: String in origins.keys():
		var sig: Signal = origins[name]
		for c: Dictionary in sig.get_connections():
			if relays.has(c["callable"] as Callable):
				continue
			var target: Object = (c["callable"] as Callable).get_object()
			var script: Script = target.get_script() as Script if target != null else null
			var path: String = script.resource_path if script != null else ""
			if not path.begins_with("res://core/"):
				out.append("%s <- %s (%s)" % [name, str(target), path])
	return out


## @test-id LK-T01
func test_menu_scene_menu_no_residual_nodes() -> void:
	var game: GameManager = _sh.services.game
	assert_int(game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	var menu_screen: Control = _sh.ui().get_top_screen()
	var backdrop: Node = _sh.scenes().get_current_content()
	assert_object(backdrop).is_not_null()
	await _sh.frames(3)
	var nodes_menu: int = _nodes()
	var orphans_menu: int = _orphans()
	# 메인 메뉴 → 시험 씬
	assert_bool(game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _sh.idle(3)
	var test_scene: Node = _sh.scenes().get_current_content()
	assert_object(test_scene).is_not_null()
	assert_str(test_scene.scene_file_path).is_equal(ShellFixture.TEST_SCENE)
	assert_bool(is_instance_valid(menu_screen)).override_failure_message("previous menu screen still alive").is_false()
	assert_bool(is_instance_valid(backdrop)).override_failure_message("previous menu backdrop still alive").is_false()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("")   # TEST_SCENE: UIRoot clear()
	# 시험 씬 → 메인 메뉴(T13 돌아오기)
	assert_bool(game.back_to_main_menu().ok).is_true()
	await _sh.idle(3)
	assert_int(game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("main_menu")
	assert_bool(is_instance_valid(test_scene)).override_failure_message("test scene still alive").is_false()
	assert_int(_nodes()).override_failure_message("node_count %d != first menu %d" % [_nodes(), nodes_menu]).is_equal(nodes_menu)
	assert_int(_orphans()).override_failure_message("orphans %d (menu %d)" % [_orphans(), orphans_menu]).is_equal(orphans_menu)
	# 자원 범위: 시험 씬은 stage 범위였고 떠나면서 풀렸다(§7.3)
	assert_array(Array(_sh.services.assets.list_scope(AssetLoaderPort.SCOPE_STAGE))).is_empty()


## @test-id LK-T03
func test_event_bus_connections_restored() -> void:
	var events: EventManager = _sh.services.events
	var game: GameManager = _sh.services.game
	await _sh.frames(2)
	var before: int = events.connection_count()
	var before_each: Dictionary = events.connection_counts()
	assert_int(before).is_greater(0)   # 셸·메인 메뉴가 메서드 Callable로 구독 중
	# 원본·중계 이중 구독(EV-1 — §4.4 "LK-T03 연결 수 검사가 원본·중계 이중 구독을 잡는다"): 화면이 열릴 때마다 원본 신호의
	# Core 밖 구독 0 — 셸·메인 메뉴(지금), 설정, 모달 둘, 시험 씬, 돌아온 메인 메뉴
	var doubles: Array[String] = []
	doubles.append_array(_origin_subscriptions_outside_core())
	# 설정(T15) 열고 닫기
	assert_bool(game.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await _sh.frames(2)
	assert_int(events.connection_count()).is_greater(before)   # 설정 화면 구독이 붙었다
	doubles.append_array(_origin_subscriptions_outside_core())
	assert_bool(game.set_overlay(GameState.Overlay.SETTINGS, false).ok).is_true()
	await _sh.frames(2)
	# 모달 열고 닫기
	_sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	doubles.append_array(_origin_subscriptions_outside_core())
	_sh.ui().close_modal()
	_sh.ui().open_modal(&"notice", {"key": "core.ui.notice.recovered_backup"})
	doubles.append_array(_origin_subscriptions_outside_core())
	_sh.ui().close_modal()
	# 주 화면 교체(메인 메뉴 → 시험 씬 → 메인 메뉴)
	game.open_test_scene(ShellFixture.TEST_SCENE)
	await _sh.idle(2)
	doubles.append_array(_origin_subscriptions_outside_core())
	game.back_to_main_menu()
	await _sh.idle(3)
	doubles.append_array(_origin_subscriptions_outside_core())
	assert_array(doubles).override_failure_message("origin signals subscribed outside Core (EV-1):\n" + "\n".join(doubles)).is_empty()
	assert_dict(events.connection_counts()).is_equal(before_each)
	assert_int(events.connection_count()).is_equal(before)


# LK-T03 이중 구독 검사의 판별력(계획 표 밖 회귀 — B-05): 원본·중계를 둘 다 구독한 화면은 잡히고, 실제로 두 번 받는다
func test_origin_and_relay_double_subscription_is_caught() -> void:
	var probe := DoubleSubscriber.new()
	add_child(probe)
	probe.subscribe(_sh.services)
	var found: Array[String] = _origin_subscriptions_outside_core()
	assert_int(found.size()).override_failure_message("\n".join(found)).is_equal(1)
	assert_str(found[0]).starts_with("save.write_failed <- ")
	# 실제 증상: 저장 실패 한 번(SaveManager가 원본·중계 두 신호를 보낸다)에 두 번 받는다(토스트 두 번)
	var err := BokoError.make(&"save_failed", "probe", "core.ui.toast.save_failed")
	_sh.services.save.write_failed.emit(err)
	_sh.services.events.save_failed.emit(err)
	assert_int(probe.hits).is_equal(2)
	probe.free()
	assert_array(_origin_subscriptions_outside_core()).is_empty()   # 메서드 Callable — 해제와 함께 끊김


## @test-id LK-T05
func test_ui_stack_push_pop() -> void:
	var ui: UIManager = _sh.ui()
	var events: EventManager = _sh.services.events
	var err := BokoError.make(&"boot_failed", "x", "core.ui.notice.boot_failed")
	# P4 화면(단계 0 args 표 — PHASE4_NOTES_S §3, 등록 = P4-U 단계 3): 표에 오르면 같은 push/pop 20회 대상이 된다(모르는 ID = 빈 args)
	var screen_args: Dictionary = {&"boot": {}, &"main_menu": {}, &"settings": {}, &"boot_error": {"error": err}, &"coding_editor": {},
			&"world_map": {}, &"stage_select": {"world_id": &""}, &"first_run": {}, &"explore_hud": {"world_id": &""},
			&"mission_panel": {"offer": null, "mode": &"offer", "stage_id": &""}, &"reward": {"stage_id": &""},
			&"dialogue": {"npc_id": &"", "line_keys": [], "mission_id": &""}, &"cutscene": {"world_id": &"", "script_id": &"", "context": null},
			&"coach": {"stage_id": &""}, &"new_block_card": {"block_id": &"", "stage_id": &""}}
	var modal_args: Dictionary = {&"pause": {}, &"notice": {"key": "core.ui.notice.read_only"},
			&"confirm": {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
				"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"}}
	await _sh.frames(3)
	var base_nodes: int = _nodes()
	var base_conn: int = events.connection_count()
	var base_stack: PackedStringArray = ui.get_stack_ids()
	for id: Variant in UIManager.SCREENS.keys():
		for i: int in range(20):
			assert_object(ui.push(StringName(id), screen_args.get(id, {}))).is_not_null()
			ui.pop()
		await _sh.frames(2)
		assert_array(Array(ui.get_stack_ids())).is_equal(Array(base_stack))
		assert_int(_nodes()).override_failure_message("%s: nodes %d != %d" % [id, _nodes(), base_nodes]).is_equal(base_nodes)
		assert_int(events.connection_count()).override_failure_message("%s: connections" % id).is_equal(base_conn)
	for id: Variant in UIManager.MODALS.keys():
		for i: int in range(20):
			assert_object(ui.open_modal(StringName(id), modal_args.get(id, {}))).is_not_null()
			ui.close_modal()
		await _sh.frames(2)
		assert_array(Array(ui.get_stack_ids())).is_equal(Array(base_stack))
		assert_int(_nodes()).override_failure_message("%s: nodes %d != %d" % [id, _nodes(), base_nodes]).is_equal(base_nodes)
		assert_int(events.connection_count()).override_failure_message("%s: connections" % id).is_equal(base_conn)
	assert_bool(_sh.input().has_context()).is_false()   # 모달 문맥(UI_MODAL)도 남지 않음


# ------------------------------------------------------------------------------------------------ P4(P4-G 단계 3)
## 기본 셸(before_test)을 닫고 P4 흐름 셸로 바꾼다 — after_test가 이 셸(_sh)을 닫고 ERROR 0을 본다
func _p4(roots: Array = [P4Shell.W1_ROOT], save_text: String = "") -> P4Shell:
	await _sh.close()
	var p := P4Shell.new()
	await p.open(self, {}, roots, save_text)
	_sh = p.sh
	return p


func _objects() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_COUNT))


## 검사점: node_count·object_count가 연속 20프레임 같을 때까지(벽시계 상한 6 s) — 끝난 트윈·타이머처럼 시간이 지나야 풀리는 것을 기다린다
## (진단 실측: 프레임 3개만 기다리면 수가 회차마다 늘어 보이지만, 가라앉힌 뒤에는 같다 — 메모 N-G10). 상한을 넘으면 그때 값
func _settle() -> void:
	var t0: int = Time.get_ticks_msec()
	var same: int = 0
	var last: Array[int] = [_nodes(), _objects()]
	while same < 20 and Time.get_ticks_msec() - t0 < 6000:
		await get_tree().process_frame
		var now: Array[int] = [_nodes(), _objects()]
		same = same + 1 if now == last else 0
		last = now


## (P4-FT — D-088 CR-FP4) 예전 측정 전 예열(P4-I1 — 앞 시험이 남긴 성공 배너 → 보상 지연 SceneTree 타이머가 측정 회차 사이에 풀려 object_count가 1
## 주던 것)을 지웠다 — P4-FP CR-I1-1이 그 지연을 화면 자식 Timer로 묶어 화면과 함께 풀린다. 판정 기준(2회차부터 1회차와 같음)·허용 오차 없음은 그대로.


## @test-id LK-T02
## 허브 → 퍼즐 → 허브 10회(실제 W1 허브 ↔ s01 퍼즐 — T7·T11, 허브 인스턴스는 캐시하지 않고 world 범위 PackedScene으로 다시 만든다 SC-3):
## 2회차 이후 검사점(허브로 돌아와 가라앉은 뒤) node_count·object_count 같음
func test_hub_puzzle_hub_cycles() -> void:
	var p: P4Shell = await _p4()
	assert_bool(await p.enter_world(P4Shell.W1)).override_failure_message(str(p.transitions)).is_true()
	var nodes: Array[int] = []
	var objects: Array[int] = []
	var problems: Array[String] = []
	# 회차 안에서는 단언을 부르지 않는다 — GdUnit 단언 객체가 시험 함수가 끝날 때까지 남아 object_count가 단언 수만큼 는다(진단 실측 — N-G10).
	# 회차마다의 문제는 모아 두었다가 끝에 단언한다
	for i: int in range(10):
		var hub: Node = p.hub()
		if not await p.enter_stage(P4Shell.W1_S01):
			problems.append("round %d: puzzle did not open" % i)
		if is_instance_valid(hub):
			problems.append("round %d: hub instance survived the puzzle entry" % i)
		hub = null
		if not p.game().leave_stage(Route.Kind.HUB).ok:
			problems.append("round %d: leave_stage rejected" % i)
		await p.idle(3)
		if p.flow() != GameState.Flow.HUB:
			problems.append("round %d: flow %s" % [i, p.flow()])
		await _settle()
		nodes.append(_nodes())
		objects.append(_objects())
	print("LK_T02 nodes=%s objects=%s" % [nodes, objects])
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
	for i: int in range(2, nodes.size()):
		assert_int(nodes[i]).override_failure_message("round %d node_count %s" % [i + 1, nodes]).is_equal(nodes[1])
		assert_int(objects[i]).override_failure_message("round %d object_count %s" % [i + 1, objects]).is_equal(objects[1])
	assert_array(Array(p.services().assets.list_scope(AssetLoaderPort.SCOPE_STAGE))).is_empty()   # 퍼즐을 떠나면 stage 범위 비움
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id LK-T04
## (P5-I 원형 — VR-4) A·B = 실제 W1 ↔ **실제 W2**(res://modules/robo_factory — 해금 = 저장 견본 p4_w1_through_s10). A → B(월드맵 경유 T5·T6): A 범위
## (world:adventure_island)에 있던 경로 전부 ResourceLoader.has_cached false · A 범위 목록 비움(PERF-008, SC-4) · B 범위는 B 경로만 — B 폴더 =
## 레지스트리 root = `res://modules/<W2>/`(원형 단언 — 견본 루트 아님)
func test_world_switch_releases_scope() -> void:
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	var p: P4Shell = await _p4([P4Shell.W1_ROOT], FileAccess.get_file_as_string(SAVE_S10))
	var a_scope: StringName = AssetLoaderPort.world_scope(P4Shell.W1)
	var b_scope: StringName = AssetLoaderPort.world_scope(P4Shell.w2())
	assert_bool(await p.enter_world(P4Shell.W1)).override_failure_message(str(p.transitions)).is_true()
	var a_paths: PackedStringArray = p.services().assets.list_scope(a_scope)
	assert_bool(a_paths.is_empty()).override_failure_message("A scope holds nothing").is_false()
	for path: String in a_paths:
		assert_bool(ResourceLoader.has_cached(path)).override_failure_message("%s not cached while in A" % path).is_true()
	assert_bool(await p.enter_world(P4Shell.w2())).override_failure_message(str(p.transitions)).is_true()
	await p.sh.frames(3)
	assert_array(Array(p.services().assets.list_scope(a_scope))).is_empty()
	for path: String in a_paths:
		assert_bool(ResourceLoader.has_cached(path)).override_failure_message("%s still cached after A → B" % path).is_false()
	# B 모듈 폴더 = 레지스트리 root(상수 경로 접두 아님 — P5-T) = 실제 res://modules/<W2>/(원형 — P5-I)
	var b_root: String = p.services().worlds.get_world(P4Shell.w2()).root.trim_suffix("/") + "/"
	assert_str(b_root).is_equal(TestModuleRoots.REAL_ROOT.path_join(String(P4Shell.w2())) + "/")
	var b_paths: PackedStringArray = p.services().assets.list_scope(b_scope)
	print("LK_T04 a_paths=%d b_root=%s b_paths=%d" % [a_paths.size(), b_root, b_paths.size()])
	assert_bool(b_paths.is_empty()).override_failure_message("B scope holds nothing").is_false()
	for path: String in b_paths:
		assert_bool(path.begins_with(b_root)).override_failure_message("%s not under %s" % [path, b_root]).is_true()
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id LK-T07
## 가려진 UI 화면·화면 밖 NPC는 처리하지 않는다(PERF-007 — PERFORMANCE_PLAN OFF-1·OFF-2): ① 메인 메뉴 위에 설정(T15 push) → 가려진 메인 메뉴
## can_process() false ② 실제 W1 허브에서 카메라 시야 밖 NPC(NpcView) can_process() false, 시야 안 NPC는 돈다.
## (P4-I1 — Queen D-084 묶음 E) 두 규칙이 모두 생겼다(OFF-1 = UIManager P4-U · OFF-2 = 허브 P4-H) → 예전 PENDING 갈래(규칙이 없을 때 보고 줄)를 지우고
## 늘 단언한다. ② 상황은 시험이 만든다: 이 섬에 이미 들어와 오프닝을 본 아이(허브가 첫 진입 때 남기는 같은 기록 — mark_world_entered)로 들어가면
## 오프닝 컷신(카메라가 하늘에서 섬 전체를 봄 · 컷신 동안은 모든 NPC가 돈다 — 배우 트윈)이 없고 보코는 생성 지점에서 북쪽을 본다 → 솔 할머니는 등 뒤
## (시야 밖), 루미·바우는 앞(test_w1_hub.gd OFF-2와 같은 자리). 시야 밖·안 NPC가 둘 다 있어야 판정할 수 있다 — 없으면 실패(조용히 건너뛰지 않는다)
func test_hidden_and_offscreen_not_processing() -> void:
	var p: P4Shell = await _p4()
	var ui: UIManager = p.sh.ui()
	var menu: Control = ui.get_top_screen()
	assert_str(String(ui.top_screen_id())).is_equal("main_menu")
	assert_bool(menu.can_process()).is_true()                                        # 보이는 화면은 돈다(대조)
	assert_bool(p.game().set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await p.sh.frames(2)
	assert_str(String(ui.top_screen_id())).is_equal("settings")
	assert_bool(menu.is_visible_in_tree()).is_false()                                # 가려짐(UIManager 스택 규칙)
	assert_bool(menu.can_process()).override_failure_message("OFF-1: hidden main menu still processes").is_false()
	assert_bool(p.game().set_overlay(GameState.Overlay.SETTINGS, false).ok).is_true()
	await p.sh.frames(2)
	assert_bool(menu.can_process()).is_true()                                        # 다시 보이면 돈다
	# ② 화면 밖 NPC — 오프닝을 이미 본 아이로(머리 주석)
	assert_bool(p.services().progression.mark_world_entered(P4Shell.W1)).is_true()
	assert_bool(await p.enter_world(P4Shell.W1)).override_failure_message(str(p.transitions)).is_true()
	await p.sh.frames(3)
	var hub: WorldHubController = p.hub()
	assert_str(String(hub.get_busy())).override_failure_message("no opening for a kid who already entered").is_not_equal("cutscene")
	var cam: Camera3D = hub.get_camera_controller().get_camera()
	var off: Array[NpcView] = []
	var on: Array[NpcView] = []
	for id: StringName in hub.get_npc_ids():
		var npc: NpcView = hub.get_npc(id)
		if cam.is_position_in_frustum(npc.global_position):
			on.append(npc)
		else:
			off.append(npc)
	assert_int(off.size()).override_failure_message("OFF-2 situation: no off-screen NPC (npcs=%d)" % hub.get_npc_ids().size()).is_greater(0)
	assert_int(on.size()).override_failure_message("OFF-2 situation: no on-screen NPC (contrast)").is_greater(0)
	var processing: Array[String] = []
	for npc: NpcView in off:
		if npc.can_process():
			processing.append(String(npc.npc_id))
	assert_array(processing).override_failure_message("OFF-2: off-screen NPCs still process %s" % str(processing)).is_empty()
	for npc: NpcView in on:
		assert_bool(npc.can_process()).override_failure_message("on-screen %s" % String(npc.npc_id)).is_true()
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
