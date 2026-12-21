extends GdUnitTestSuite
## (P7-F — Phase 7 단계 6) 메뉴 화면 첫 열기 멈칫(BUG-0098 설정 · BUG-0099 배움 노트)의 headless 대리 판별.
## 원인(메모 PHASE7_NOTES_F.md 5절): 처음 여는 틀의 대부분이 ① 그 화면 씬 · 스크립트를 디스크에서 읽고 컴파일하는 일(UIManager._instance의 load — headless
##   M4 탐침: 배움 노트 38 ms · 설정 22 ms)과 ② 배움 노트가 다섯 탭 쪽을 한 틀에 모두 짓는 일(노드 616개 — 보이는 것은 여는 탭 하나)이었다.
## 고침: ① SceneManager가 처음 덮개 연출이 있는 전환의 덮개 아래에서 그 화면 씬들을 core 범위로 스레드 로딩(머리 주석 ④) ② 배움 노트는 여는 탭 쪽만
##   짓고 나머지는 처음 고를 때.
## 여기서 보는 것(창 시간은 재지 않는다 — 같은 시각 A/B는 메모): 덮개 연출이 있는 첫 전환 뒤 세 화면 씬이 core 범위에 있고 캐시에 있음(여는 틀에 디스크
##   로드 없음) · 연출이 없는 전환(시험 셸 배율 0)은 예전 그대로(미리 읽기 없음) · 배움 노트를 열면 여는 탭 쪽만 있고 다른 탭은 고를 때 한 번 지어짐.
## **실물**: 셸(main.tscn + App.boot · SceneManager · UIManager · 제품 ResourceManager(instrument)) · 실제 화면 씬. **대역**: TestServices(ShellFixture 기본).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const GUIDE_PATH: String = "res://presentation/menus/learning_guide/learning_guide_screen.tscn"
const SETTINGS_PATH: String = "res://presentation/menus/settings/settings_screen.tscn"
const STATUS_PATH: String = "res://presentation/menus/character_status/character_status_screen.tscn"
const WAIT_MAX_MS: int = 20000
## 여는 틀에 짓는 배움 노트 노드 상한(이 시험의 저장 — 진행 없음: 고친 뒤 32 · 고치기 전 = 다섯 쪽 모두 118. 다섯 쪽 수는 시험 안에서도 함께 셈)
const GUIDE_OPEN_NODES_MAX: int = 60

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	_sh.scenes().transition_time_scale = 0.0
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _warmed() -> PackedStringArray:
	var sm: SceneManager = _sh.scenes()
	return sm.call(&"get_warmed_screens") as PackedStringArray if sm.has_method(&"get_warmed_screens") else PackedStringArray()


## 메인 → 월드맵(덮개 연출 있음 — 제품 길이) 뒤 미리 읽기가 core 범위에 다 들어올 때까지(스레드 로딩 → Main이 틀마다 poll)
func _animated_map_then_wait_loads() -> void:
	_sh.scenes().transition_time_scale = 1.0
	assert_bool(_sh.services.game.open_world_map().ok).is_true()
	await _sh.idle()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < WAIT_MAX_MS:
		var core: PackedStringArray = _sh.services.assets.list_scope(AssetLoaderPort.SCOPE_CORE)
		if core.has(GUIDE_PATH) and core.has(SETTINGS_PATH) and core.has(STATUS_PATH):
			break
		await get_tree().process_frame


## @test-id BUG-0099
## 덮개 연출이 있는 첫 전환이 배움 노트 씬을 미리 읽어(core 범위 · 캐시 — 여는 틀에 디스크 로드 없음), 열면 여는 탭 쪽만 짓는다(다른 탭 = 고를 때 한 번).
func test_learning_guide_opens_from_a_read_ahead_scene_and_builds_only_its_tab() -> void:
	await _animated_map_then_wait_loads()
	assert_bool(_warmed().has(GUIDE_PATH)).override_failure_message("the guide scene was not read ahead %s" % str(_warmed())).is_true()
	assert_array(Array(_sh.services.assets.list_scope(AssetLoaderPort.SCOPE_CORE))).contains([GUIDE_PATH])
	assert_bool(ResourceLoader.has_cached(GUIDE_PATH)).override_failure_message("opening the guide would read it from disk").is_true()
	var screen: Control = _sh.ui().push(&"learning_guide", {"tab": &"blocks", "stage_id": ""})
	assert_object(screen).is_not_null()
	var at_open: int = screen.find_children("*", "", true, false).size() + 1
	assert_object(screen.find_child("Page_blocks", true, false)).is_not_null()
	for tab: String in ["learned", "journal", "parents", "tutorial"]:
		assert_object(screen.find_child("Page_" + tab, true, false)).override_failure_message(
				"the %s page was built in the opening frame" % tab).is_null()
	assert_int(at_open).override_failure_message("guide built %d nodes in the opening frame" % at_open).is_less_equal(GUIDE_OPEN_NODES_MAX)
	await _sh.frames(2)
	# 다른 탭은 처음 고를 때 지어지고, 다시 골라도 같은 쪽(다시 짓지 않음)
	screen.call(&"select_tab", &"parents")
	var parents: Control = screen.find_child("Page_parents", true, false) as Control
	assert_object(parents).is_not_null()
	assert_bool(parents.visible).is_true()
	assert_bool((screen.find_child("Page_blocks", true, false) as Control).visible).is_false()
	screen.call(&"select_tab", &"blocks")
	screen.call(&"select_tab", &"parents")
	assert_object(screen.find_child("Page_parents", true, false)).is_same(parents)
	for tab2: StringName in [&"learned", &"journal", &"tutorial"]:
		screen.call(&"select_tab", tab2)
	var all_built: int = screen.find_children("*", "", true, false).size() + 1
	assert_int(all_built).override_failure_message("all five pages = %d nodes, opening frame = %d" % [all_built, at_open]).is_greater(at_open * 2)
	print("P7F guide nodes: opening frame %d, all five pages %d" % [at_open, all_built])
	_sh.ui().pop()
	await _sh.frames(2)


## @test-id BUG-0098
## 덮개 연출이 있는 첫 전환이 설정 · 보코 상태 씬도 미리 읽는다 — 설정을 여는 틀(GameManager 겹창 — 제품 길)에 디스크 로드 없음. 음성 목록은 여전히 여는 틀에
## 묻지 않는다(BUG-0089 설정 몫 — 「보기 편하게」 탭에서만, 그 시험은 test_p7_o2_settings_status).
func test_settings_scene_is_read_ahead_under_the_first_cover() -> void:
	await _animated_map_then_wait_loads()
	var warm: PackedStringArray = _warmed()
	assert_array(Array(warm)).override_failure_message("read-ahead list %s" % str(warm)).contains_exactly_in_any_order([GUIDE_PATH, SETTINGS_PATH, STATUS_PATH])
	assert_array(Array(_sh.services.assets.list_scope(AssetLoaderPort.SCOPE_CORE))).contains([SETTINGS_PATH, STATUS_PATH])
	assert_bool(ResourceLoader.has_cached(SETTINGS_PATH)).override_failure_message("opening settings would read it from disk").is_true()
	_sh.services.game.set_overlay(GameState.Overlay.SETTINGS, true)
	var settings: Control = _sh.ui().get_screen(&"settings")
	assert_object(settings).is_not_null()
	assert_str(String(settings.call(&"get_tab"))).is_equal("sound")
	await _sh.frames(2)
	_sh.ui().back()
	await _sh.frames(2)
	# 다음 전환은 다시 요청하지 않는다(앱에서 한 번)
	assert_bool(_sh.services.game.back_to_main_menu().ok).is_true()
	await _sh.idle()
	assert_array(Array(_warmed())).contains_exactly_in_any_order([GUIDE_PATH, SETTINGS_PATH, STATUS_PATH])


## 덮개 연출이 없는 전환(시험 셸 배율 0 · none)은 예전 그대로 — 미리 읽기를 하지 않는다(덮개 아래 숨길 곳이 없다 · 머리 주석 ④)
func test_no_read_ahead_without_an_animated_cover() -> void:
	assert_bool(_sh.services.game.open_world_map().ok).is_true()
	await _sh.idle()
	assert_array(Array(_warmed())).is_empty()
	assert_bool(_sh.scenes().has_method(&"get_warmed_screens")).override_failure_message("no read-ahead seam on SceneManager").is_true()
