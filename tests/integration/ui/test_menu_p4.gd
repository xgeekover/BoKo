extends GdUnitTestSuite
## 메뉴 흐름 화면 P4(P4-U 단계 3 — PHASE4_STEP3_BRIEF §3.2) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**:
## ① UIManager 화면 표에 새 화면 10종이 단계 0 스텁 경로·레이어 그대로 올라 있다(PHASE4_NOTES_S §3 표) ② 메인 메뉴 P4 — 「🗺 월드맵」은 저장이 있고
## 월드맵 목적지(SceneManager.has_destination(WORLD_MAP) — 경로는 P4-G)가 있을 때만 · 「보호자 공간」(P6 — P6-PC)은 그 화면이 등록돼 있을 때만 보인다.
## 이 파일은 다른 P4-U 화면 시험이 쓰는 **조립 도우미**(static — Rig)도 둔다: 셸(Main·SceneManager) 없이 제품 CompositionRoot 조립(TestServices) +
##   실제 Core 카탈로그 + **실제 W1 모듈**(res://modules) + 견본 W2(tests/fixtures/modules/p4_w2 — 부록 B-2) + 제품 UIManager 하나. 흐름은
##   GameManager에 공개 요청을 보내고 SceneManager 대신 on_route_finished로 끝낸다(월드맵·허브 경로가 아직 없어도 — P4-G — 흐름 상태를 만든다).
## **실물**: CompositionRoot·GameManager·WorldManager·StageManager·MissionService·ProgressionService·SettingsService·UIManager·화면·실제 모듈.
## **대역**: TestServices 기본(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink).

const W1_ROOT: String = "res://modules"
## 견본 W2 루트(P5-T — 견본 id sample_w2). 실제 W2(robo_factory)가 res://modules에 있으면 쓰지 않는다(TestModuleRoots)
const W2_ROOT: String = TestModuleRoots.SAMPLE_W2_ROOT
const NEW_SCREENS: Dictionary = {   # 화면 ID → [표, 경로](PHASE4_NOTES_S §3 — 단계 0 스텁 경로 그대로)
	&"world_map": ["SCREENS", "res://presentation/menus/world_map/world_map_screen.tscn"],
	&"stage_select": ["SCREENS", "res://presentation/menus/stage_select/stage_select_screen.tscn"],
	&"first_run": ["SCREENS", "res://presentation/menus/first_run/first_run_screen.tscn"],
	&"explore_hud": ["SCREENS", "res://presentation/hud/explore_hud.tscn"],
	&"mission_panel": ["MODALS", "res://presentation/hud/mission_panel.tscn"],
	&"reward": ["MODALS", "res://presentation/menus/reward/reward_screen.tscn"],
	&"dialogue": ["MODALS", "res://presentation/hud/dialogue_box.tscn"],
	&"cutscene": ["MODALS", "res://presentation/hud/cutscene_overlay.tscn"],
	&"coach": ["MODALS", "res://presentation/ui/overlays/coach_overlay.tscn"],
	&"new_block_card": ["MODALS", "res://presentation/editor/new_block_card.tscn"],
}

var _rig: Dictionary = {}


# ================================================================================================ 조립 도우미(Rig — 다른 시험이 preload)
## with: "w1"·"w2"를 담은 배열(기본 둘 다). 반환 {services, ui, overlay, nodes: Array[Node]}
## (P5-T) 루트 = TestModuleRoots 규칙(실제 W2가 있으면 견본 루트를 빼고 실제 루트에서 W2를 찾는다) · 발견은 고른 월드만(module_filter —
## 제품 --only-module과 같은 길) — res://modules에 W3·W4가 있어도 "W1 + W2" 시험의 뜻이 그대로다.
static func open_rig(suite: Node, with: Array = ["w1", "w2"]) -> Dictionary:
	var roots: Array = []
	var ids: Array = []
	if with.has("w1"):
		roots.append(W1_ROOT)
		ids.append("adventure_island")
	if with.has("w2"):
		roots.append(TestModuleRoots.w2_root())
		ids.append(String(TestModuleRoots.w2_id()))
	var s: AppServices = TestServices.build({"real_catalogs": true, "module_sources": TestModuleRoots.sources(roots), "module_filter": ids})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	s.save.load_or_create()
	var overlay := CanvasLayer.new()
	overlay.layer = 50
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	suite.add_child(overlay)
	var ui := UIManager.new()
	ui.layer = 10
	suite.add_child(ui)
	ui.setup(s, null, overlay)
	return {"services": s, "ui": ui, "overlay": overlay, "nodes": [ui, overlay]}


static func close_rig(rig: Dictionary) -> void:
	if rig.is_empty():
		return
	var ui: UIManager = rig["ui"]
	if is_instance_valid(ui):
		ui.clear()
	for n: Variant in rig["nodes"]:
		if is_instance_valid(n):
			(n as Node).free()
	var s: AppServices = rig["services"]
	s.dispose()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")


## 흐름 끝내기: 기다리는 Route를 SceneManager 대신 끝낸다(S7 → on_route_finished). 기다리는 Route가 없으면 false
static func finish_route(s: AppServices) -> bool:
	var r: Route = s.game.get_pending_route()
	if r == null:
		return false
	s.game.on_route_finished(r)
	return true


## BOOT → MAIN_MENU(T1)
static func to_main_menu(s: AppServices) -> void:
	s.game.start()
	finish_route(s)


## → WORLD_MAP(T1 → T5)
static func to_world_map(s: AppServices) -> void:
	to_main_menu(s)
	s.game.open_world_map()
	finish_route(s)


## 진행 기록 한 줄(시험 — 저장 SaveData를 직접 채운다)
static func put_stage(s: AppServices, stage_id: String, stars: int) -> void:
	s.save.get_data().stages[stage_id] = {"completed": true, "best_stars": stars, "attempts": 1}


static func put_world(s: AppServices, world_id: String, rec: Dictionary) -> void:
	s.save.get_data().worlds[world_id] = rec


static func frames(suite: Node, n: int = 2) -> void:
	for i: int in range(n):
		await suite.get_tree().process_frame


# ================================================================================================ 시험
func after_test() -> void:
	close_rig(_rig)
	_rig = {}


func test_new_screens_are_registered_with_stub_paths_and_layers() -> void:
	for id: Variant in NEW_SCREENS.keys():
		var want: Array = NEW_SCREENS[id]
		var table: Dictionary = UIManager.SCREENS if String(want[0]) == "SCREENS" else UIManager.MODALS
		assert_bool(table.has(id)).override_failure_message("%s not in UIManager.%s" % [id, want[0]]).is_true()
		assert_str(String(table.get(id, ""))).is_equal(String(want[1]))
		var other: Dictionary = UIManager.MODALS if table == UIManager.SCREENS else UIManager.SCREENS
		assert_bool(other.has(id)).override_failure_message("%s is in both tables" % id).is_false()
		var packed: PackedScene = load(String(want[1])) as PackedScene
		assert_object(packed).override_failure_message("%s scene does not load" % id).is_not_null()
		var node: Node = packed.instantiate()
		assert_bool(node.has_method(&"setup")).is_true()   # 화면 계약 setup(services, args)
		node.free()


func test_every_new_screen_opens_through_the_ui_manager() -> void:
	_rig = open_rig(self)
	var ui: UIManager = _rig["ui"]
	to_main_menu(_rig["services"])
	ui.replace(&"main_menu", {})
	for id: Variant in NEW_SCREENS.keys():
		var modal: bool = String((NEW_SCREENS[id] as Array)[0]) == "MODALS"
		var node: Control = ui.open_modal(id, {}) if modal else ui.push(id, {})
		assert_object(node).override_failure_message("%s did not open" % id).is_not_null()
		assert_str(String(ui.top_screen_id())).is_equal(String(id))
		await frames(self, 1)
		if modal:
			ui.close_modal(id)
		else:
			ui.pop()
		assert_str(String(ui.top_screen_id())).is_equal("main_menu")


func test_main_menu_world_map_button_needs_save_and_destination() -> void:
	_rig = open_rig(self)
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	to_main_menu(s)
	var menu: Control = ui.replace(&"main_menu", {})
	assert_object(menu.find_child("WorldMap", true, false)).is_null()        # 저장 없음 → 숨김(WF-02)
	var parent: Button = menu.find_child("Parent", true, false) as Button    # (P6-PC — C-3 "없음 단언" 뒤집기) 👪 단추는 있고,
	assert_object(parent).is_not_null()
	assert_bool(parent.visible).is_equal(ui.has_screen(&"parent_corner"))  # 화면이 등록돼 있을 때만 보인다(D-061)
	put_stage(s, "adventure_island.s01", 2)
	assert_bool(s.game.has_save()).is_true()
	menu = ui.replace(&"main_menu", {})
	var btn: Button = menu.find_child("WorldMap", true, false) as Button
	var want: bool = SceneManager.has_destination(Route.Kind.WORLD_MAP)    # 경로(P4-G)가 있을 때만 — 목적지 없음 = 숨김(D-061)
	assert_bool(btn != null).override_failure_message("world map button shown=%s, destination=%s" % [btn != null, want]).is_equal(want)
	if btn != null:
		btn.pressed.emit()
		assert_int(s.game.get_pending_route().kind).is_equal(Route.Kind.WORLD_MAP)   # T5


func test_main_menu_buttons_have_icons() -> void:
	_rig = open_rig(self)
	to_main_menu(_rig["services"])
	var menu: Control = (_rig["ui"] as UIManager).replace(&"main_menu", {})
	for n: String in ["Start", "Settings", "Quit"]:
		var b: Button = menu.find_child(n, true, false) as Button
		assert_object(b).is_not_null()
		assert_object(b.icon).override_failure_message("%s has no icon (UI_UX_SPEC §1.5)" % n).is_not_null()


## LK-T05(test_scene_transition_leaks — 화면 표 열거)와 같은 잣대를 P4-U 화면에 미리: 20번 열고 닫아도 노드·이벤트 연결이 남지 않는다
func test_new_menu_screens_push_pop_without_leaks() -> void:
	_rig = open_rig(self)
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	to_main_menu(s)
	ui.replace(&"main_menu", {})
	await frames(self, 3)
	var base_nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var base_conn: int = s.events.connection_count()
	for id: StringName in [&"world_map", &"stage_select", &"first_run", &"settings"]:
		for i: int in range(20):
			assert_object(ui.push(id, {})).is_not_null()
			ui.pop()
		await frames(self, 2)
		assert_array(Array(ui.get_stack_ids())).is_equal(["main_menu"])
		assert_int(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))).override_failure_message("%s leaks nodes" % id).is_equal(base_nodes)
		assert_int(s.events.connection_count()).override_failure_message("%s leaks connections" % id).is_equal(base_conn)
	for i: int in range(20):
		assert_object(ui.open_modal(&"pause", {})).is_not_null()
		ui.close_modal()
	await frames(self, 2)
	assert_int(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))).is_equal(base_nodes)


## CR-G1 ③(PERFORMANCE_PLAN OFF-1 · TEST_PLAN LK-T07의 UI 몫): push로 덮인 화면은 처리를 멈추고(can_process false) 다시 드러나면 돈다.
## 모달 아래 화면은 덮인 것이 아니다(보상 모달 아래 퍼즐 3D가 계속 돈다).
func test_covered_screen_stops_processing() -> void:
	_rig = open_rig(self)
	var ui: UIManager = _rig["ui"]
	to_main_menu(_rig["services"])
	var menu: Control = ui.replace(&"main_menu", {})
	await frames(self, 1)
	assert_bool(menu.can_process()).is_true()
	var map: Control = ui.push(&"world_map", {})
	assert_bool(menu.can_process()).is_false()
	assert_bool(map.can_process()).is_true()
	var stages: Control = ui.push(&"stage_select", {})
	assert_bool(map.can_process()).is_false()
	ui.open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	assert_bool(stages.can_process()).is_true()                               # 모달 아래 = 덮이지 않음
	ui.close_modal()
	ui.pop()
	assert_bool(map.can_process()).is_true()
	assert_bool(map.visible).is_true()
	ui.pop()
	assert_bool(menu.can_process()).is_true()


## CR-G1 ②: 전환 덮개 모양(set_transition) — 타일 넘김·구름 와이프는 진행(0 → 1)으로 덮고, 움직임 줄이기·none·모르는 값은 페이드.
## 모양과 무관하게 다 덮인 뒤에만 covered, 걷히면 uncovered(SceneManager S1·S7 순서 불변)
func test_transition_overlay_styles() -> void:
	var cover: Control = (load("res://presentation/ui/overlays/loading_overlay.gd") as GDScript).new() as Control
	add_child(cover)
	var events: Array[String] = []
	cover.connect(&"covered", func() -> void: events.append("covered"))
	cover.connect(&"uncovered", func() -> void: events.append("uncovered"))
	cover.call(&"set_transition", &"tile_flip")
	assert_str(String(cover.call(&"get_transition"))).is_equal("tile_flip")
	cover.call(&"cover", 0.05)
	assert_array(events).is_empty()
	await get_tree().create_timer(0.3).timeout
	assert_array(events).contains_exactly(["covered"])
	assert_float(float(cover.call(&"get_progress"))).is_equal_approx(1.0, 0.001)
	cover.call(&"uncover", 0.05)
	await get_tree().create_timer(0.3).timeout
	assert_array(events).contains_exactly(["covered", "uncovered"])
	assert_float(float(cover.call(&"get_progress"))).is_equal_approx(0.0, 0.001)
	assert_bool(cover.visible).is_false()
	cover.call(&"set_transition", &"cloud_wipe")
	assert_str(String(cover.call(&"get_transition"))).is_equal("cloud_wipe")
	var r: Route = Route.world_map()                                        # Route도 받는다(그 transition 값)
	r.transition = &"tile_flip"
	cover.call(&"set_transition", r)
	assert_str(String(cover.call(&"get_transition"))).is_equal("tile_flip")
	cover.call(&"set_transition", &"cloud_wipe", true)                      # 움직임 줄이기 = 페이드(UX-R20)
	assert_str(String(cover.call(&"get_transition"))).is_equal("fade")
	cover.call(&"set_transition", &"no_such_style", false)
	assert_str(String(cover.call(&"get_transition"))).is_equal("fade")
	cover.call(&"cover", 0.0)
	assert_array(events).contains_exactly(["covered", "uncovered", "covered"])
	cover.free()
