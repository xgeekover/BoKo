extends GdUnitTestSuite
## 셸에서 조립된 시험 허브 열기(P2-D — 계획 표 밖 회귀 시험이라 ID 태그가 없다).
## ① 디버그 빌드 메인 메뉴 「탐험 시험」 → T13 open_test_scene(시험 허브) → SceneManager S5가 **셸 InputManager·AudioManager**를
##   args로 넘긴다(Queen Q-B1 — 허브는 자기 InputManager를 만들지 않는다) → 보코 절차 리그·효과음 노드 · 버튼 소리 · 메인 메뉴로 돌아가면 허브 해제
## ② 셸 모달(UI_MODAL)이 열리면 셸 입력 문맥이 탐험 이동을 막는다(Q-B1을 한 까닭) ③ 릴리스 빌드 메뉴에는 버튼이 없다
## ④ CompositionRoot: Core 자산 키 표가 없으면 boot_errors(core_data_missing) · 빌드 프로필(bench·debug·release)
## **실물**: main.tscn·App.boot·SceneManager·UIManager·메인 메뉴·InputManager·AudioManager·시험 허브 전체·ResourceManager·CoreDataLoader.
## **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink — ShellFixture 기본).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ROOT: String = "user://test/explore_hub_shell/"

var _shells: Array = []


func after_test() -> void:
	for sh: Variant in _shells:
		await (sh as ShellFixture).close()
	_shells.clear()
	for a: StringName in [&"walk_forward", &"run"]:
		Input.action_release(a)


func _open(overrides: Dictionary = {}) -> ShellFixture:
	var o: Dictionary = overrides.duplicate()
	if not o.has("config"):
		o["config"] = TestServices.default_config(ROOT)
	var sh := ShellFixture.new()
	_shells.append(sh)
	await sh.open(self, o)
	return sh


func _button(sh: ShellFixture, button_name: String) -> Button:
	return sh.ui().find_child(button_name, true, false) as Button


func test_debug_menu_opens_the_assembled_hub_with_shell_input_and_audio() -> void:
	var sh: ShellFixture = await _open()
	var audio: AudioManager = sh.main.call(&"audio_manager")
	audio.clear_play_log()
	var btn: Button = _button(sh, "ExploreTest")
	assert_object(btn).is_not_null()
	btn.pressed.emit()
	await sh.idle(4)
	assert_int(audio.played_count(&"core.sfx.ui_tap")).is_equal(1)                 # 버튼 소리(AudioManager가 모든 버튼을 받는다)
	var hub := sh.scenes().get_current_content() as WorldHubController
	assert_object(hub).is_not_null()
	assert_object(hub.get_input()).is_same(sh.input())                              # Q-B1: 셸 InputManager
	assert_object(hub.find_child("HubInput", false, false)).is_null()               # 허브 전용 InputManager를 만들지 않았다
	assert_object(hub.get_sfx()).is_not_null()                                      # args["audio"] → ExploreSfx
	assert_bool(hub.get_player().get_rig() is ProceduralBokoRig).is_true()          # RigFactory(services.assets) 경유
	assert_bool(sh.input().has_context()).is_true()
	assert_int(sh.input().top_context()).is_equal(InputManager.Context.EXPLORE)
	var args: Dictionary = sh.scenes().content_args(Route.test_scene("res://x.tscn"))
	assert_object(args.get("input")).is_same(sh.input())
	assert_object(args.get("audio")).is_same(audio)
	# 메인 메뉴로 돌아가면 허브·리그 해제, 탐험 문맥이 빠진다
	var rig: CharacterRig = hub.get_player().get_rig()
	assert_bool(sh.services.game.back_to_main_menu().ok).is_true()
	await sh.idle(4)
	assert_bool(is_instance_valid(hub)).is_false()
	assert_bool(is_instance_valid(rig)).is_false()
	assert_bool(sh.input().has_context()).is_false()
	assert_str(String(sh.ui().top_screen_id())).is_equal("main_menu")
	assert_array(sh.mem_log.unconsumed_errors()).is_empty()


func test_shell_modal_blocks_hub_movement() -> void:
	var sh: ShellFixture = await _open()
	assert_bool(sh.services.game.open_test_scene("res://presentation/explore/test_hub/test_hub.tscn").ok).is_true()
	await sh.idle(4)
	var hub := sh.scenes().get_current_content() as WorldHubController
	var p: PlayerController = hub.get_player()
	await get_tree().physics_frame
	var dialog: Control = sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	assert_object(dialog).is_not_null()
	assert_int(sh.input().top_context()).is_equal(InputManager.Context.UI_MODAL)
	var start: Vector3 = p.global_position
	Input.action_press(&"walk_forward")
	for i: int in range(30):
		await get_tree().physics_frame
	assert_float(p.global_position.distance_to(start)).is_less(0.01)              # 모달 아래로 이동 입력이 새지 않는다
	sh.ui().close_modal()
	for i: int in range(30):
		await get_tree().physics_frame
	Input.action_release(&"walk_forward")
	assert_float(p.global_position.distance_to(start)).is_greater(0.5)            # 모달을 닫으면 다시 걷는다
	assert_array(sh.mem_log.unconsumed_errors()).is_empty()


func test_release_menu_has_no_explore_test_button() -> void:
	var platform := FakePlatform.new()
	platform.debug_build = false
	var sh: ShellFixture = await _open({"platform": platform})
	assert_object(_button(sh, "ExploreTest")).is_null()
	assert_object(_button(sh, "TestScene")).is_null()
	assert_object(_button(sh, "Settings")).is_not_null()


func test_missing_core_asset_key_table_is_a_boot_error() -> void:
	var data := InMemoryCoreData.new()          # Core 데이터 없음(카탈로그도 없음 — 조립만 본다)
	var s: AppServices = TestServices.build({"core_data": data})
	var codes: Array[String] = []
	for e: BokoError in s.boot_errors:
		codes.append(String(e.code))
	assert_array(codes).contains(["core_data_missing"])
	s.dispose()
	# 실제 파일이 있으면 boot_errors 0 · ResourceManager가 core.rig·core.sfx 키를 푼다 · 모듈 검증기가 그 표로 core.* 참조를 본다
	var real: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true})
	assert_array(real.boot_errors).is_empty()
	assert_str(real.assets.resolve("core.rig.npc_cylinder", "")).is_equal("procedural:npc_cylinder")
	assert_str(real.assets.resolve("core.sfx.foot_grass", "")).is_equal("res://assets/audio/sfx/foot_grass.tres")
	assert_str(real.assets.resolve("core.rig.no_such_rig", "")).is_equal("")
	real.dispose()


func test_build_profile_follows_build_features() -> void:
	var p := FakePlatform.new()
	p.debug_build = false
	p.build_features = PackedStringArray(["bench"])
	assert_str(String(CompositionRoot.build_profile(p))).is_equal("bench")         # 벤치 빌드(릴리스 템플릿 + bench 태그)
	p.build_features = PackedStringArray()
	assert_str(String(CompositionRoot.build_profile(p))).is_equal("release")
	p.debug_build = true
	assert_str(String(CompositionRoot.build_profile(p))).is_equal("debug")
	assert_object(PerfOverlay.create_if_allowed(&"release")).is_null()
	var o: PerfOverlay = PerfOverlay.create_if_allowed(&"bench")
	assert_object(o).is_not_null()
	o.free()


func test_f3_toggles_the_debug_overlay_through_the_shell_input() -> void:
	# 디버그·벤치 프로필의 오버레이: F3(debug_overlay)는 셸 InputManager가 먼저 받는다 → action_triggered → 오버레이 toggle(N-D15).
	# ShellFixture는 test 프로필이라 오버레이가 없다 → App의 붙이기 단계를 debug 프로필로 직접 부른다(제품 부팅과 같은 함수)
	var sh: ShellFixture = await _open()
	sh.app.call(&"_attach_debug_overlay", sh.main, &"debug")
	var overlay: PerfOverlay = sh.app.call(&"get_debug_overlay") as PerfOverlay
	assert_object(overlay).is_not_null()
	assert_object(overlay.get_parent()).is_same(sh.main.call(&"debug_root"))
	assert_bool(overlay.visible).is_false()
	assert_object(sh.scenes().content_args(Route.main_menu()).get("perf_sampler")).is_same(overlay.sampler())
	for i: int in range(2):
		var ev := InputEventKey.new()
		ev.keycode = KEY_F3
		ev.pressed = true
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		await sh.frames(2)
		var up := InputEventKey.new()
		up.keycode = KEY_F3
		up.pressed = false
		Input.parse_input_event(up)
		Input.flush_buffered_events()
		await sh.frames(2)
		assert_bool(overlay.visible).is_equal(i == 0)       # 한 번 = 켜짐, 두 번 = 꺼짐
