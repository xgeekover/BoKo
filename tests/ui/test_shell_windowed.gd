extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/).
## IT-SL-04(창 닫기 요청 → 동기 저장) · IT-LO-06(화면 순회 — 키 모양 글자 0) · **IT-LO-08**(수정 라운드 F-10 — Queen D-046 Q-E6: Phase 1
## **실제 화면**을 실제 테마·의사 로케일 xx로 1920×1080·1280×720 실제 창에서 잰 기하 검사. 계획 ID를 P1-C 대체 배치(와이어프레임 상자)에서
## 이 함수로 옮겼고, 대체 배치는 test_localization_flow.gd의 ID 없는 보조 검사로 남았다) · 메인 메뉴 배경 섬 ↔ 글자 겹침(F-08, ID 없음).
## **실물**: 실제 창·셸 전부(App.boot·SceneManager·UIManager·화면·테마·글꼴)·GodotTranslationAdapter·CoreDataLoader·FileSaveStorage(IT-SL-04)·
##   GodotPlatformAdapter·InstanceLock(IT-SL-04 — 종료 처리기만 기록용)·실제 W1 모듈(IT-LO-06·08 — 허브·HookHost·오프닝 스크립트·퍼즐·평가 사슬·보상).
##   **대역**: TestServices의 FakeClock·MemoryLogSink(+ IT-LO-06·08은 FakePlatform·InMemorySaveStorage — 기본 저장 = 첫 실행을 마친 저장) · 견본 W2
##   (tests/fixtures/modules/p4_w2 — 월드맵 잠김 카드 하나).
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1 VR-4)** — IT-LO-06·08 = P1 화면·상태 15(P1 13 + 첫 실행 언어·별명) **+ P4 새 화면 순회**(tests/integration/ui/
##   screen_tour.gd ① W1 흐름 — 실제 W1 모듈 `res://modules`(adventure_island)로 공개 흐름 요청만: 월드맵(W1 카드 · W2 잠김 카드) · 오프닝 컷신 자막 ·
##   탐험 HUD(첫 진입 · 진행 중 미션) · NPC 대화(루미 소개 · 바우) · 미션 패널(제안 · 진행 중 · 다시 보기) · 일시정지(허브 · 퍼즐) · 스테이지 선택
##   (게시판 · 별 뒤) · 새 블록 카드 · 퍼즐(실제 W1 s01 — 튜토리얼·준비·한 단계·실행·실패·같은 실패 3회·힌트·둘러보기·성공) · 그 성공의 보상).
##   P3 변형의 견본 모듈(engine_lab) 퍼즐 5상태는 실제 W1 퍼즐 멈춤으로 바꿨다. IT-LO-06 = ko·en 각 멈춤 · IT-LO-08 = xx × 두 창 각 멈춤.
##   **(P7-R — REQ-TEST-026 v0.7.29 · Queen Q-PA7-8, VR-4 원형 마감) ② 화면 표 부분까지**: screen_tour.walk 두 부분(인수 없이 — UX-A03이 도는 같은 멈춤:
##   UIManager 화면 표 자동 열거 + states_of 상태 — P5 끝 화면 · P6 보코 상태 탭 넷 · 배움 노트 탭 다섯 · 보호자 공간 · 쉬어 가기 · 설정 탭 여덟 · 토스트 등).
##   세션 없는 퍼즐 화면(coding_editor:default) 하나만 건너뛴다(UX-A03과 같은 까닭 — 놀이에 없는 상태, 실제 퍼즐 상태는 ①이 잰다).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## P1 순회(_tour)의 화면·상태 수 — P1 13 + 첫 실행 2단계(P4-U)
const P1_STOPS: int = 15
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
## (P7-R) IT-LO-08 창 크기마다 "real" | "scaled"(Windowed.set_window — 모니터보다 크면 줄인 창 + 덮어쓰기)
var _modes: Dictionary = {}


func before_test() -> void:
	_re.compile(KEY_RE)
	_draw = await WindowDrawGuard.restore(get_tree())


func after_test() -> void:
	for sh: Variant in _shells:
		await (sh as ShellFixture).close()
		assert_array((sh as ShellFixture).mem_log.unconsumed_errors()).is_empty()
	_shells.clear()
	_modes.clear()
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


## P1 화면을 차례로 열며 visit(이름)을 부른다 — 열고 닫는 길은 UIManager·GameManager 공개 API(+ 첫 실행 두 단계 — P4-U)
func _tour(sh: ShellFixture, visit: Callable) -> void:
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
	sh.services.game.back_to_main_menu()
	await sh.idle(2)


## @test-id IT-LO-06
## 화면 순회 ko·en — 보이는 글자(UIRoot·OverlayRoot·콘텐츠)에 키 모양 문자열 0: P1 화면·상태 15 + **P4 새 화면**(실제 W1 흐름 멈춤 전부) +
## **(P7-R) 화면 표 멈춤 전부**(UIManager 화면 표 · 모달 표 자동 열거 — 세션 없는 퍼즐 화면 하나 빼고) — 멈춤마다 ko·en
func test_ui_tour_no_raw_keys() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var p := FakePlatform.new()
	p.preferred_locale = "ko"
	var sh: ShellFixture = await _open({"platform": p, "module_sources": ScreenTour.module_sources()})
	var seen: Dictionary = {}
	var hits: Array = []
	var look := func(screen: String, loc: String) -> void:
		await sh.frames(1)
		var texts: Array[Dictionary] = _texts(sh)
		assert_int(texts.size()).override_failure_message("%s/%s has no visible text" % [loc, screen]).is_greater(0)
		hits.append_array(_raw_key_hits(texts, "%s/%s" % [loc, screen]))
		seen["%s/%s" % [loc, screen]] = texts.size()
	for loc: String in ["ko", "en"]:
		assert_bool(sh.services.settings.set_locale(loc).ok).is_true()
		await _tour(sh, look.bind(loc))
	# P4 새 화면(원형 — 실제 W1 흐름) + (P7-R) 화면 표: 상태를 한 번 만들고 그 안에서 ko·en
	var tour := ScreenTour.new()
	var skipped: PackedStringArray = PackedStringArray()
	var at_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [String(stop["id"]), String(stop["state"])]
		if _session_less_puzzle(stop):
			skipped.append(key)
			return
		for loc: String in ["ko", "en"]:
			assert_bool(sh.services.settings.set_locale(loc).ok).is_true()
			await sh.frames(2)
			await ScreenTour.ensure(stop)
			await look.call(key, loc)
	await tour.walk(sh, at_stop)
	sh.services.settings.set_locale("ko")
	print("IT_LO_06_STOPS p1=%d tour=%d skipped=%s seen=%d" % [P1_STOPS, tour.visited.size(), str(skipped), seen.size()])
	_assert_tour(tour, skipped)
	assert_array(hits).override_failure_message(str(hits)).is_empty()
	assert_int(seen.size()).is_equal(2 * (P1_STOPS + tour.visited.size() - skipped.size()))   # (P1 화면·상태 15 + W1 멈춤 + 화면 표 멈춤) × ko·en


## @test-id IT-LO-08
## 의사 로케일 xx(1.4배·악센트, 실제 TranslationServer — register_pseudo_locale + set_locale("xx"))로 1920×1080·1280×720 실제 창에서 연다:
## **P1 화면 15 상태**(P1 13 + 첫 실행 2 — P1 기준: ① 보이는 Label·Button이 화면 밖으로 넘치지 않음 ② 버튼끼리 겹치지 않음 ③ 버튼 크기 ≥ 64×64
## 논리 px(UX-R05). 넘침 = 글자가 길어져 컨트롤이 커지며 화면·이웃을 밀어내는 것) + **P4 새 화면**(원형 P4-I2 — 실제 W1 흐름 멈춤 전부, TEST_PLAN §3.8
## "화면이 생기는 Phase에 같은 순회로 더한다") + **(P7-R) 화면 표 멈춤 전부**(UX-A03이 도는 표 — 세션 없는 퍼즐 화면 하나 빼고): **UX-A03 기하 검사
## 몸통**(test_puzzle_layout_windowed.gd clip_problems — 보이는 사각형이 화면 안 · 버튼 겹침 0 · 글자 넘침 0 · 넘겨 볼 수 없는 영역에 다 가려진 누를 것 0,
## 퍼즐 화면은 배치 판정·비가림 + D-059 ① 보고 갈래) + 히트 영역 ≥ 64(UX-A01 몸통 ui_check.min_size_problems — 편집기 보조 48). ①~③과 같은 뜻을
## 스크롤·편집기 보조 대상까지 바르게 잰다(P1 몸통은 자르는 조상을 모른다). 판정 기준이 UX-A03 전부는 아니다(글자 수 상한 UX-A07·기준 그림 — 그 시험 몫).
## 창: 모니터에 안 들어가면 같은 비율로 줄인 창 + 덮어쓰기(UX-A03과 같은 Windowed.set_window — 결과 줄 IT_LO_08_WINDOWS)
func test_pseudo_locale_xx_no_overflow(timeout := 600000) -> void:   # 실측 111 s × 5(기본 한도 300 s — D-182)
	if WindowDrawGuard.stop(self, _draw):
		return
	var sh: ShellFixture = await _open({"module_sources": ScreenTour.module_sources()})
	assert_bool(sh.services.localization.register_pseudo_locale().ok).is_true()
	assert_bool(sh.services.localization.set_locale("xx").ok).is_true()
	var problems: Array = []
	var reports: Array = []
	var sizes: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720)]
	for size: Vector2i in sizes:
		await _resize(sh, size)
		var visit := func(screen: String) -> void:
			await sh.frames(2)
			problems.append_array(_geometry_problems(sh, "%dx%d/%s" % [size.x, size.y, screen]))
		await _tour(sh, visit)
	# P4 새 화면(원형 — 실제 W1 흐름) + (P7-R) 화면 표: 상태를 한 번 만들고 그 안에서 두 창
	var tour := ScreenTour.new()
	var skipped: PackedStringArray = PackedStringArray()
	var measured: Array[int] = [0]
	var at_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [String(stop["id"]), String(stop["state"])]
		if _session_less_puzzle(stop):
			skipped.append(key)
			return
		for size: Vector2i in sizes:
			await _resize(sh, size)
			await ScreenTour.ensure(stop)
			await sh.frames(2)
			var where: String = "%dx%d/%s" % [size.x, size.y, key]
			problems.append_array(_p4_geometry_problems(sh, ScreenTour.root_of(stop), where, reports))
			measured[0] += 1
	await tour.walk(sh, at_stop)
	sh.ui().window_size_override = Vector2i.ZERO
	print("IT_LO_08_WINDOWS %s" % str(_modes))
	print("IT_LO_08_STOPS p1=%d tour=%d skipped=%s measured=%d" % [P1_STOPS, tour.visited.size(), str(skipped), measured[0]])
	print("IT_LO_08_REPORT 사람 확인 요청 — xx 길이 스트레스(D-059): %d lines" % reports.size())
	for l: Variant in reports.slice(0, 12):
		print("IT_LO_08_REPORT_LINE %s" % String(l))
	_assert_tour(tour, skipped)
	assert_int(measured[0]).is_equal(sizes.size() * (tour.visited.size() - skipped.size()))
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 60)))]).is_empty()


## 실제 창 크기 → UIManager 배율 재계산(100 ms 디바운스). (P7-R) 모니터에 안 들어가면 같은 비율로 줄인 창 + 덮어쓰기(UX-A03과 같은 길) — 어느 쪽이었는지 _modes
func _resize(sh: ShellFixture, size: Vector2i) -> void:
	_modes["%dx%d" % [size.x, size.y]] = await Windowed.set_window(sh, get_window(), size, 2)
	await sh.frames(10)


## (P7-R) 세션 없는 퍼즐 화면(화면 표 자동 열거의 coding_editor:default) — UX-A03과 같이 건너뛴다(놀이에 없는 상태 · 실제 퍼즐 상태는 W1 흐름이 잰다)
static func _session_less_puzzle(stop: Dictionary) -> bool:
	return stop["id"] == &"coding_editor" and not ScreenTour.PUZZLE_WANT.has(String(stop["state"]))


## (P7-R) 두 부분 순회 확인: 열지 못한 상태 0 · 화면 표의 모든 화면 · 모달을 지남 · W1 흐름 멈춤 전부 · 건너뛴 것은 세션 없는 퍼즐 화면 하나
func _assert_tour(tour: ScreenTour, skipped: PackedStringArray) -> void:
	assert_array(Array(tour.open_failures)).override_failure_message("states that did not open: %s" % str(tour.open_failures)).is_empty()
	assert_array(Array(tour.w1_missing())).override_failure_message("W1 flow states not reached: %s" % str(tour.w1_missing())).is_empty()
	assert_array(Array(tour.not_visited())).override_failure_message("screen table ids not visited: %s" % str(tour.not_visited())).is_empty()
	assert_array(Array(skipped)).is_equal(["coding_editor:default"])


## P4 새 화면 멈춤의 기하 문제(UX-A03 몸통 + UX-A01 크기 몸통). 퍼즐 화면의 D-059 ① 줄은 reports로(실패 아님 — UX-A03과 같은 갈래)
func _p4_geometry_problems(sh: ShellFixture, root: Node, where: String, reports: Array) -> Array:
	if root == null:
		return ["%s: the state has no screen node" % where]
	var view: Rect2 = sh.ui().get_viewport().get_visible_rect()
	var out: Array = []
	if root is CodingEditorScreen:
		var parts: Dictionary = Windowed.puzzle_problems(root as CodingEditorScreen, view, where, "xx")
		out.append_array(parts["fail"] as Array)
		reports.append_array(parts["report"] as Array)
	else:
		out.append_array(Array(Windowed.clip_problems(root, view, where)))
	out.append_array(Array(UiCheck.min_size_problems(UiCheck.hit_controls(root), root, where, {})))
	return out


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
			problems.append_array(Overlap.rig_problems(backdrop, sh.ui().get_top_screen(), "%dx%d %s" % [size.x, size.y, loc], 0.15))   # (P8-G — BUG-0104) 섬 위 보코
	sh.services.settings.set_locale("ko")
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
