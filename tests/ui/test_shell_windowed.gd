extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/).
## IT-SL-04(창 닫기 요청 → 동기 저장) · IT-LO-06(화면 순회 — 키 모양 글자 0) · **IT-LO-08**(수정 라운드 F-10 — Queen D-046 Q-E6: Phase 1
## **실제 화면**을 실제 테마·의사 로케일 xx로 1920×1080·1280×720 실제 창에서 잰 기하 검사. 계획 ID를 P1-C 대체 배치(와이어프레임 상자)에서
## 이 함수로 옮겼고, 대체 배치는 test_localization_flow.gd의 ID 없는 보조 검사로 남았다) · 메인 메뉴 배경 섬 ↔ 글자 겹침(F-08, ID 없음).
## **실물**: 실제 창·셸 전부(App.boot·SceneManager·UIManager·화면·테마·글꼴)·GodotTranslationAdapter·CoreDataLoader·FileSaveStorage(IT-SL-04)·
##   GodotPlatformAdapter·InstanceLock(IT-SL-04 — 종료 처리기만 기록용). **대역**: TestServices의 FakeClock·MemoryLogSink(+ IT-LO-06·08은
##   FakePlatform·InMemorySaveStorage). **IT-LO-06 — P3 몫 원형 재실행(TEST_PLAN §5.7 VR-4, P3-H 단계 4)**: P1 화면·상태 13 + **퍼즐 화면 5상태**
##   (실제 셸 PUZZLE 경로 — 시험 씬 「견본 퍼즐」 engine_lab.s01: 준비·실행(걷는 중)·실패(실패 패널)·둘러보기(즉시 실행)·퍼즐 일시정지 메뉴) × ko·en.
##   화면 19종 중 남은 화면(월드맵·허브·보상·미션 …)은 그 화면이 생기는 P4·P6에 같은 순회에 더한다(PHASE1_REPORT §3 "P3·P4·P6").
## **(P4-U 단계 3)** 첫 실행 화면(first_run)이 화면 표에 올라 저장 없는 셸은 메인 메뉴 위에 first_run을 띄운다 — _open이 그것을 닫아 메인 메뉴부터
##   시작하고(시험들의 뜻 그대로), 순회(_tour)에 first_run 두 단계(언어·별명)를 더했다(P1 화면·상태 13 → 15). 월드맵·스테이지 선택 등 나머지 P4
##   화면의 창 순회는 단계 4 원형 재실행(P4-I)에서 W1 흐름으로.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const P = preload("res://tests/support/program_builder.gd")
const PUZZLE_STATES: int = 5
const Overlap = preload("res://tests/integration/app/backdrop_overlap.gd")
const KEY_RE: String = "^[a-z0-9_]+(\\.[a-z0-9_]+)+$"
const ROOT_SL04: String = "user://test/it_sl_04/"
const DRAFT: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 2, "variables": [], "functions": [],
		"main": [{"node_id": 1, "block": "move_forward"}]}

var _shells: Array = []
var _quit_codes: Array[int] = []
var _re := RegEx.new()
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


func before_test() -> void:
	_re.compile(KEY_RE)
	_draw = await WindowDrawGuard.restore(get_tree())


func after_test() -> void:
	for sh: Variant in _shells:
		await (sh as ShellFixture).close()
		assert_array((sh as ShellFixture).mem_log.unconsumed_errors()).is_empty()
	_shells.clear()
	get_window().size = Vector2i(1920, 1080)
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT_SL04))


func _record_quit(code: int) -> void:
	_quit_codes.append(code)


func _open(overrides: Dictionary = {}) -> ShellFixture:
	var sh := ShellFixture.new()
	_shells.append(sh)
	await sh.open(self, overrides)
	if sh.ui().top_screen_id() == &"first_run":   # (P4-U) 저장 없음 → 첫 실행 화면 — 메인 메뉴부터(순회가 first_run을 따로 연다)
		sh.ui().pop()
		await sh.frames(1)
	return sh


## @test-id IT-SL-04
func test_quit_request_saves_synchronously() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	SubprocessRunner.fresh_dir("test/it_sl_04")
	var clock := SystemClock.new()
	var sh: ShellFixture = await _open({"config": TestServices.default_config(ROOT_SL04), "clock": clock,
			"platform": GodotPlatformAdapter.new(clock, _record_quit), "save_storage": FileSaveStorage.new(ROOT_SL04, SystemClock.delay_msec)})
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	var path: String = ROOT_SL04 + "saves/slot_1.json"
	assert_int(sh.services.save.save_now(&"it_sl_04")).is_equal(OK)
	var mtime_before: int = FileAccess.get_modified_time(path)
	var text_before: String = FileAccess.get_file_as_string(path)
	OS.delay_msec(1100)   # 파일 수정 시각 해상도(초)를 넘긴다
	# 더러운 진행(디바운스 30 s 대기 중 — 아직 디스크에 없음)
	sh.services.save.put_draft(&"alpha_world.s01", DRAFT)
	assert_str(FileAccess.get_file_as_string(path)).is_equal(text_before)
	# 창 닫기 요청 — 엔진이 루트 창에서 하는 것과 같은 전파(App은 auto_accept_quit = false로 받아 T16)
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	# 종료 전에 동기 저장(같은 호출 안 — 프레임을 돌리기 전에 이미 디스크에 있다)
	assert_int(FileAccess.get_modified_time(path)).is_greater(mtime_before)
	assert_str(FileAccess.get_file_as_string(path)).contains("alpha_world.s01")
	assert_array(_quit_codes).is_equal([0])                                       # T16 끝 = request_quit(0)
	assert_bool(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(ROOT_SL04 + "boko.lock"))).is_false()   # 잠금 해제


## 화면 하나의 보이는 글자(UIRoot·OverlayRoot·콘텐츠)
func _texts(sh: ShellFixture) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append_array(ShellFixture.visible_texts(sh.ui()))
	out.append_array(ShellFixture.visible_texts(sh.main.call(&"overlay_root")))
	out.append_array(ShellFixture.visible_texts(sh.content_root()))
	return out


func _raw_key_hits(texts: Array[Dictionary], where: String) -> Array:
	var hits: Array = []
	for d: Dictionary in texts:
		if String(d["key"]) == "core.ui.menu.version":
			continue   # "v0.1.0"은 키 정규식에 걸리지만 키가 아니다
		if _re.search(String(d["shown"])) != null:
			hits.append("%s: %s" % [where, d["shown"]])
	return hits


## P1 화면을 차례로 열며 visit(이름)을 부른다 — 열고 닫는 길은 UIManager·GameManager 공개 API.
## with_puzzle = 시험 씬에서 「견본 퍼즐」로 퍼즐 화면 5상태도(셸에 견본 모듈 engine_lab이 있어야 — IT-LO-06)
func _tour(sh: ShellFixture, visit: Callable, with_puzzle: bool = false) -> void:
	var ui: UIManager = sh.ui()
	var err_boot := BokoError.make(&"core_catalog_invalid", "x", "core.ui.notice.boot_failed")
	var err_run := BokoError.make(&"already_running", "x", "core.ui.notice.already_running")
	await sh.frames(2)
	await visit.call("main_menu")
	var first_run: Control = ui.push(&"first_run", {})
	await visit.call("first_run_language")
	first_run.call(&"press_next")
	await visit.call("first_run_nickname")
	ui.pop()
	ui.push(&"boot", {})
	await visit.call("boot")
	ui.pop()
	var settings: Control = ui.push(&"settings", {})
	await visit.call("settings_sound")
	settings.call(&"select_tab", &"language")
	await visit.call("settings_language")
	ui.pop()
	ui.push(&"boot_error", {"error": err_boot})
	await visit.call("boot_error_failed")
	ui.pop()
	ui.push(&"boot_error", {"error": err_run})
	await visit.call("boot_error_running")
	ui.pop()
	for key: String in ["core.ui.notice.read_only", "core.ui.notice.recovered_backup", "core.ui.notice.created_after_corrupt"]:
		ui.open_modal(&"notice", {"key": key})
		await visit.call("notice:" + key)
		ui.close_modal()
	ui.open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	await visit.call("confirm_quit")
	ui.close_modal()
	ui.open_modal(&"pause", {})
	await visit.call("pause")
	ui.close_modal()
	ui.show_toast("core.ui.toast.save_failed", {}, 0.5)
	await sh.frames(2)
	await visit.call("toast")
	assert_bool(sh.services.game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await sh.idle(3)
	await visit.call("test_scene")
	if with_puzzle:
		await _puzzle_tour(sh, visit)
		return
	sh.services.game.back_to_main_menu()
	await sh.idle(2)


## 퍼즐 화면 5상태(시험 씬 「견본 퍼즐」 → SceneManager PUZZLE): 준비 → 실행(걷는 중) → 실패(높은 칸에 막혀 목표 미달 — 실패 패널) →
## 둘러보기(▶ 해 보기 즉시 실행 — EXPLORED) → 퍼즐 일시정지 메뉴(다시 실행·처음 자리로) → 메인 메뉴
func _puzzle_tour(sh: ShellFixture, visit: Callable) -> void:
	var scene: Node = sh.scenes().get_current_content()
	assert_bool((scene.call(&"open_sample") as Result).ok).is_true()
	await sh.idle(3)
	var screen: CodingEditorScreen = sh.ui().get_top_screen() as CodingEditorScreen
	assert_object(screen).override_failure_message("puzzle screen did not open").is_not_null()
	var session: StageSession = sh.services.stage_manager.get_session()
	Puzzle.set_program(session, Puzzle.S01_BLOCKED)
	sh.services.settings.set_value(&"gameplay", &"execution_speed", 1.0)
	var c: ExecutionController = screen.get_controller()
	await visit.call("puzzle_ready")
	screen.control_bar.run_button.pressed.emit()
	assert_bool(await _wait(func() -> bool: return c.get_state() == ExecutionController.State.WAITING_PRESENTATION)).is_true()
	await visit.call("puzzle_running")
	assert_bool(await _wait(func() -> bool: return c.get_state() == ExecutionController.State.FAILED)).is_true()
	assert_bool(screen.board_frame.get_overlay().failure_panel.visible).is_true()
	await visit.call("puzzle_failed")
	screen.editor.instant_requested.emit(P.program(P.main([P.move(1)])))
	assert_bool(await _wait(func() -> bool: return c.get_state() == ExecutionController.State.EXPLORED)).is_true()
	await visit.call("puzzle_explore")
	assert_bool(sh.input().trigger(&"ui_back")).is_true()
	await sh.frames(2)
	assert_str(String(sh.ui().top_screen_id())).is_equal("pause")
	await visit.call("puzzle_pause")
	sh.services.game.set_overlay(GameState.Overlay.PAUSED, false)
	await sh.frames(2)
	assert_bool(sh.services.game.leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await sh.idle(2)


func _wait(cond: Callable, max_ms: int = 15000) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await get_tree().process_frame
	return true


## @test-id IT-LO-06
func test_ui_tour_no_raw_keys() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var p := FakePlatform.new()
	p.preferred_locale = "ko"
	var sh: ShellFixture = await _open({"platform": p, "module_sources": [ResModuleSource.new(Puzzle.FIXTURE_ROOT)]})
	var seen: Dictionary = {}
	var hits: Array = []
	for loc: String in ["ko", "en"]:
		assert_bool(sh.services.settings.set_locale(loc).ok).is_true()
		var visit := func(screen: String) -> void:
			await sh.frames(1)
			var texts: Array[Dictionary] = _texts(sh)
			assert_int(texts.size()).override_failure_message("%s/%s has no visible text" % [loc, screen]).is_greater(0)
			hits.append_array(_raw_key_hits(texts, "%s/%s" % [loc, screen]))
			seen["%s/%s" % [loc, screen]] = texts.size()
		await _tour(sh, visit, true)
	assert_array(hits).override_failure_message(str(hits)).is_empty()
	assert_int(seen.size()).is_equal(2 * (15 + PUZZLE_STATES))   # P1 화면·상태 13가지 + 첫 실행 2단계(P4) + 퍼즐 5상태 × ko·en


## @test-id IT-LO-08
## 의사 로케일 xx(1.4배·악센트, 실제 TranslationServer — register_pseudo_locale + set_locale("xx"))로 Phase 1 실제 화면 13 상태를
## 1920×1080·1280×720 실제 창에서 연다(UX-A03 기하 검사의 P1 범위): ① 보이는 Label·Button이 화면 밖으로 넘치지 않음
## ② 버튼끼리 겹치지 않음 ③ 버튼 크기 ≥ 64×64 논리 px(UX-R05). 넘침 = 글자가 길어져 컨트롤이 커지며 화면·이웃을 밀어내는 것.
## 판정 기준이 UX-A03 전부는 아니다(글자 수 상한 UX-A07·줄 수·기준 그림·화면 19종은 P3·P4 — 그 화면이 생길 때 같은 순회에 더한다).
func test_pseudo_locale_xx_no_overflow() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var sh: ShellFixture = await _open()
	assert_bool(sh.services.localization.register_pseudo_locale().ok).is_true()
	assert_bool(sh.services.localization.set_locale("xx").ok).is_true()
	var problems: Array = []
	for size: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		get_window().size = size
		await sh.frames(12)   # 창 크기 → UIManager 배율 재계산(100 ms 디바운스)
		sh.ui().recompute_scale()
		await sh.frames(2)
		var visit := func(screen: String) -> void:
			await sh.frames(2)
			problems.append_array(_geometry_problems(sh, "%dx%d/%s" % [size.x, size.y, screen]))
		await _tour(sh, visit)
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


func _geometry_problems(sh: ShellFixture, where: String) -> Array:
	var out: Array = []
	var view: Rect2 = sh.ui().get_viewport().get_visible_rect().grow(1.0)
	# 판정 단위 = 맨 위 화면(모달이면 모달 — 그 아래 화면은 자기 차례에 따로 쟀다) + 콘텐츠(시험 씬 UI) + 토스트
	var roots: Array[Node] = [sh.content_root()]
	if sh.ui().get_top_screen() != null:
		roots.append(sh.ui().get_top_screen())
	var toast_host: Node = (sh.main.call(&"overlay_root") as Node).get_node_or_null(^"ToastHost")
	if toast_host != null:
		roots.append(toast_host)
	for root: Node in roots:
		var controls: Array[Control] = []
		_controls(root, controls)
		var buttons: Array[Control] = []
		for c: Control in controls:
			if not (c is Label or c is Button):
				continue
			var r: Rect2 = c.get_global_rect()
			if not view.encloses(r):
				out.append("%s: %s %s outside %s" % [where, c.name, r, view])
			if c is Button:
				buttons.append(c)
				if r.size.x < 63.5 or r.size.y < 63.5:
					out.append("%s: button %s smaller than 64 (%s)" % [where, c.name, r.size])
		for i: int in range(buttons.size()):
			for j: int in range(i + 1, buttons.size()):
				var a: Rect2 = buttons[i].get_global_rect().grow(-1.0)
				var b: Rect2 = buttons[j].get_global_rect().grow(-1.0)
				if a.intersects(b):
					out.append("%s: buttons %s and %s overlap" % [where, buttons[i].name, buttons[j].name])
	return out


func _controls(n: Node, out: Array[Control]) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Control:
		out.append(n as Control)
	for c: Node in n.get_children():
		_controls(c, out)


# 메인 메뉴 배경 섬이 글자·단추와 겹치지 않는다(수정 라운드 F-08 — Queen 스크린샷 1280×720 main_menu_ko). 실제 창 두 크기 × ko·en.
# 계획 표 밖 회귀(ID 없음). headless 1280×720은 tests/integration/app/test_main_menu_layout.gd가 같은 도우미로 잰다.
func test_main_menu_backdrop_clear_of_text() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var sh: ShellFixture = await _open()
	var problems: Array[String] = []
	for size: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		get_window().size = size
		await sh.frames(12)
		sh.ui().recompute_scale()
		await sh.frames(2)
		for loc: String in ["ko", "en"]:
			assert_bool(sh.services.settings.set_locale(loc).ok).is_true()
			await sh.frames(3)
			var view: Rect2 = sh.ui().get_viewport().get_visible_rect()
			var backdrop: Node = sh.scenes().get_current_content()
			problems.append_array(Overlap.overlaps(backdrop, sh.ui().get_top_screen(), "%dx%d %s" % [size.x, size.y, loc]))
			if not view.encloses(Overlap.island_rect(backdrop)):
				problems.append("%dx%d %s: island leaves the screen" % [size.x, size.y, loc])
	sh.services.settings.set_locale("ko")
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
