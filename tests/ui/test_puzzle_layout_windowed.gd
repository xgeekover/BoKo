extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/) — P3-V.
## **UX-A03** `test_no_clipping_or_overlap_matrix`(UI_UX_SPEC §11.2 · REQ-UI-020 · TEST-026): 잘림·겹침 0 — 화면 × 해상도 × UI 배율 × 언어 × 글자 크기.
## 조합(Queen D-056 C-11 — P3·P4 = P4 부분집합): 창 1280×720 + 16:9(1366×768·1920×1080) + 16:10(1280×800·1920×1200) + 21:9(2560×1080·3440×1440)
##   × UI 배율(자동 · 수동 1.25 · 1.5 — settings display.ui_scale_auto/ui_scale → UIManager 실제 경로) × 언어(ko·en·xx 의사 로케일)
##   × 글자 크기(normal·large — settings accessibility.text_size → UIManager가 ThemeOptions로 테마 교체).
##   창: 실제 창을 그 크기로. 화면(모니터)보다 크면 같은 비율로 줄인 창 + UIManager.window_size_override = 목표 크기(배율·레이아웃 모드를 목표
##   창으로 계산 — 논리 화면은 목표와 같다, 메모 N-V07). 어느 쪽이었는지 줄로 남긴다.
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1 VR-4)**: 화면·상태 = screen_tour.gd의 멈춤 전부 — ① **실제 W1 흐름**(실제 W1 모듈 `res://modules` + 견본 W2 잠김
##   카드, 공개 흐름 요청만: 월드맵 · 오프닝 컷신 자막 · 탐험 HUD · NPC 대화 · 미션 패널 제안·진행 중·다시 보기 · 허브·퍼즐 일시정지 · 스테이지 선택 ·
##   새 블록 카드 · **실제 W1 스테이지 s01** 퍼즐(튜토리얼·준비·한 단계·실행·실패·같은 실패 3회·힌트·둘러보기·성공 — 실제 컨트롤러·평가 사슬) · 그 성공의
##   보상) ② UIManager 화면 표 자동 열거(인수 없이 — 뒤에 생기는 화면도 자동). **상태 먼저**: 멈춤마다 그 안에서 조합 126을 돈다(실제 흐름 상태를 조합마다
##   다시 만들지 않는다 — 실행 중 멈춤만 조합마다 아직 걷는지 보고 다시 만든다, ScreenTour.ensure). P3 변형의 견본 8×8 세션·화면 공개 API로 그린 상태는 지웠다.
## 판정(사각형·글자 — 그림 비교는 P4 기준 그림 48장): ① 보이는 Label·Button이 논리 화면 안(자르는 조상 — 스크롤 — 으로 가려진 부분은 뺀 사각형, P3-H N-H14) ② 버튼끼리 겹침 0 ③ 글자 넘침 0 — 줄바꿈 라벨은
##   get_visible_line_count() ≥ get_line_count(), 1줄 잘라 그리기(clip_text) 라벨·버튼은 글 폭 ≤ 칸 폭(AutoFit 판정 포함) ④ 퍼즐 화면은 배치 판정
##   (CodingEditorScreen.layout_problems — 제어 바·상단 바 맞춤·오버레이) + 비가림(UX-A08 판정 몸통).
## **D-059 ①**: xx × Compact의 제어 바(상태·경고 칩 포함) 넘침 줄만 "사람 확인 요청 — xx 길이 스트레스" 보고 줄(실패 아님, 개수 출력). 나머지는 모두 실패.
## 증거 그림: 환경 변수 BOKO_UI_SHOTS_DIR(절대 경로)가 있으면 퍼즐 화면 Regular 1920×1080·Compact 1280×720(ko·자동·normal, 준비·실패)을 그 폴더에
##   PNG로 남긴다(저장소 트리를 더럽히지 않게 — 메모에 옮김).
## **실물**: 실제 창·셸 전부(App.boot·SceneManager·UIManager·화면·테마·글꼴·Core 카탈로그·의사 로케일)·실제 W1 모듈·허브·HookHost·오프닝 스크립트·
##   CodingEditorScreen·PuzzleStage·ExecutionController·평가 사슬·보상. **대역**: TestServices 기본(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink)·
##   견본 W2(잠김 카드 하나).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## (P4-D — CR-J2-2) 쪽 넘김 영역 예외 표(화면 루트 기준 조상 경로 → 근거). 지금 없음 — 팔레트 타일 목록은 ScrollContainer(규칙이 통과시킴)
const PAGED_EXEMPT: Dictionary = {}
## (P4-R — Queen D-079 D-Q1 고침) P4-D가 둔 결함 대기 표 `XX_PENDING`(의사 로케일 xx에서만 프로그램 영역 머리줄 ↷가 영역 밖으로 다 밀림 —
## 블록 수 칩 글이 1.4배 길어져 머리줄을 넓힘, 208줄)을 **제품을 고친 커밋에서 지웠다**: 머리줄 폭 상한(ProgramAreaView.fit_header)을 넘으면
## 칩이 🧩 + 숫자 꼴로 줄어든다(BlockCounter.set_max_width). 이제 그 줄은 언어와 상관없이 모두 실패다(결함 대기 0 — 게이트 조건).
## 배치 계산 몫은 headless에서도 같은 규칙으로 본다: tests/integration/ui/test_puzzle_header_fit.gd(창 7 × 배율 3 × ko·en·xx × 글자 크기 2).
const SETTLE_FRAMES: int = 2
const EPS: float = 1.0

var _sh: ShellFixture = null
var _report_lines: Array = []
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


## (Queen D-069) GdUnit 명령줄 도구는 시작할 때와 suite마다 창을 **최소화**한다(GdUnitCmdTool · GdUnitTestSuiteAfterStage) — 최소화된 창은 그리지 않는다
## (`window_can_draw()` = false). P2 그리기 suite처럼 시험마다 창을 되살리고 앞으로 가져온다. 전에는 잠긴 화면(최소화가 먹지 않음)에서만 돌아 통과했다
## (P4-D) 되살리기·앞으로 = 창 그리기 지킴이(아래 _draw)
func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())


func after_test() -> void:
	if _sh != null:
		_sh.services.settings.set_value(&"display", &"ui_scale_auto", true)
		_sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
		_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
		_sh.ui().window_size_override = Vector2i.ZERO
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()
	get_window().size = Vector2i(1920, 1080)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)   # 도구가 둔 상태로 되돌림(P2 suite와 같음)


## 목표 창 크기를 실제 창으로(화면에 안 들어가면 같은 비율로 줄이고 window_size_override) — 돌려주는 값 = "real" | "scaled"
func _set_window(target: Vector2i) -> String:
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var fit: bool = target.x <= usable.size.x and target.y <= usable.size.y - 40
	var ui: UIManager = _sh.ui()
	if fit:
		ui.window_size_override = Vector2i.ZERO
		get_window().size = target
	else:
		var k: float = minf(float(usable.size.x) / float(target.x), float(usable.size.y - 40) / float(target.y))
		get_window().size = Vector2i(floori(float(target.x) * k), floori(float(target.y) * k))
		ui.window_size_override = target
	await _sh.frames(8)
	ui.recompute_scale()
	await _sh.frames(SETTLE_FRAMES)
	return "real" if fit and get_window().size == target else "scaled"


## 화면 하나(맨 위 노드)의 잘림·겹침 문제 줄.
## (P4-D — CR-J2-2) 스크롤로 가려진 내용은 판정 밖이지만, **넘겨 볼 수 없는** 영역에 다 가려진 누를 것은 실패(ui_check.gd `clipped_away_problems` —
## 변이 J01처럼 단추가 영역 밖으로 다 밀리면 "보이는 사각형이 빔"이라 아래 걸음에서 빠지던 사각지대). 쪽 넘김 영역 예외 표 = PAGED_EXEMPT
static func clip_problems(root: Node, view: Rect2, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	out.append_array(UiCheck.clipped_away_problems(root, where, PAGED_EXEMPT))
	var buttons: Array[Control] = []
	for c: Control in Layout.visible_descendants(root):
		if not (c is Label or c is Button):
			continue
		if String(c.get(&"text")).strip_edges().is_empty() and not (c is Button and (c as Button).icon != null):
			continue
		var r: Rect2 = visible_rect(c, root)
		if r.size.x <= EPS or r.size.y <= EPS:
			continue                                              # 스크롤로 가려진 내용(팔레트 아래 타일 등) — 보이지 않으니 화면 판정 밖(N-H14)
		var label: String = String(root.get_path_to(c))          # 화면 기준 경로(예: ControlBar/Hint — D-059 갈래가 이 경로로 가른다)
		if not view.grow(EPS).encloses(r):
			out.append("%s: %s %s outside the screen %s" % [where, label, r, view])
		if c is Button:
			buttons.append(c)
		var p: String = text_overflow(c)
		if p != "":
			out.append("%s: %s %s" % [where, label, p])
	for i: int in range(buttons.size()):
		for j: int in range(i + 1, buttons.size()):
			if buttons[i].is_ancestor_of(buttons[j]) or buttons[j].is_ancestor_of(buttons[i]):
				continue
			if visible_rect(buttons[i], root).grow(-EPS).intersects(visible_rect(buttons[j], root).grow(-EPS)):
				out.append("%s: buttons %s and %s overlap" % [where, String(root.get_path_to(buttons[i])), String(root.get_path_to(buttons[j]))])
	return out


## 보이는 사각형 = 컨트롤 사각형 ∩ 자르는 조상(clip_contents — ScrollContainer 등, 화면 루트까지)의 사각형(P3-H N-H14 — P3-F CR-F4와 같은 규칙).
## 스크롤로 밖에 나간 내용은 "화면 밖"이 아니라 가려진 것이다. 자르는 조상 자신은 따로 판정된다(목록에 있음)
static func visible_rect(c: Control, root: Node) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var n: Node = c.get_parent()
	while n != null and n != root.get_parent():
		if n is Control and (n as Control).clip_contents:
			r = r.intersection((n as Control).get_global_rect())
			if r.size.x <= 0.0 or r.size.y <= 0.0:
				return Rect2()
		n = n.get_parent()
	return r


## 글자 넘침(빈 = 없음): AutoFit이 판정한 컨트롤은 그 판정, 줄바꿈 라벨은 보이는 줄 < 전체 줄, 1줄 잘라 그리기는 글 폭 > 칸 폭
static func text_overflow(c: Control) -> String:
	if c.has_meta(AutoFit.META_OK) and not AutoFit.is_fit(c):
		return "text does not fit even at 85 %% (%s)" % AutoFit.shown_text(c)
	if bool(c.get_meta(&"ellipsis_by_design", false)):
		return ""     # Compact 미션 줄 말줄임 = 정본 그림(WF-06 §3) — 전문은 미션 패널
	if c is Label:
		var l: Label = c
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			if l.get_visible_line_count() < l.get_line_count():
				return "shows %d of %d lines" % [l.get_visible_line_count(), l.get_line_count()]
		elif l.clip_text:
			var w: float = AutoFit.text_width(l, AutoFit.shown_text(l), l.get_theme_font_size(&"font_size"))
			if w > l.size.x + EPS:
				return "clipped text %.0f > %.0f px" % [w, l.size.x]
	elif c is Button and (c as Button).clip_text:
		var b: Button = c
		var need: float = AutoFit.needed_width(b, b.get_theme_font_size(&"font_size"))
		if need > b.size.x + EPS:
			return "button text needs %.0f > %.0f px" % [need, b.size.x]
	return ""


## 퍼즐 화면: 잘림·겹침 + 배치 판정 + 비가림 — D-059 ① 갈래 → {fail: [...], report: [...]}(IT-LO-08도 같은 몸통을 쓴다)
static func puzzle_problems(screen: CodingEditorScreen, view: Rect2, where: String, lang: String) -> Dictionary:
	var lines: PackedStringArray = clip_problems(screen, view, where)
	for p: String in screen.layout_problems():
		lines.append("%s: %s" % [where, p])
	lines.append_array(Layout.cover_problems(screen, where))
	return Layout.split_problems(lines, lang, screen.get_layout_mode())


func _puzzle_problems(screen: CodingEditorScreen, view: Rect2, where: String, lang: String) -> Array:
	var parts: Dictionary = puzzle_problems(screen, view, where, lang)
	_report_lines.append_array(parts["report"] as Array)
	return parts["fail"] as Array


func _shot(where: String) -> void:
	var dir: String = OS.get_environment("BOKO_UI_SHOTS_DIR")
	if dir.is_empty():
		return
	await get_tree().create_timer(0.5).timeout          # 패널 열림(200 ms)·SubViewport 갱신이 끝난 뒤
	await WindowDrawGuard.post_draw(get_tree())                          # (P4-D) 그리기 기다림에 시간 상한
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		DirAccess.make_dir_recursive_absolute(dir)
		img.save_png(dir.path_join(where + ".png"))


## @test-id UX-A03
## 잘림·겹침 0: 멈춤 전부(실제 W1 흐름 + 화면 표) × 창 7 × UI 배율 3 × 언어 3 × 글자 크기 2(C-11 — 멈춤마다 126)
func test_no_clipping_or_overlap_matrix(timeout := 1800000) -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	_sh = await ScreenTour.open_shell(self)
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	assert_bool(DisplayServer.window_can_draw()).override_failure_message("the window cannot draw (screen locked?) — 창 실행 대기").is_true()
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var ui: UIManager = _sh.ui()
	var settings: SettingsService = _sh.services.settings
	settings.set_value(&"accessibility", &"reduce_motion", true)   # §11.2 "결정적으로 만들기: reduce_motion=true" — 튀어 오름·흔들림 없이 끝 모양을 잰다
	var problems: Array = []
	var per_stop: Dictionary = {}                                  # "<화면>:<상태>" → 잰 조합 수
	var windows_mode: Dictionary = {}
	var tour := ScreenTour.new()
	var skipped: PackedStringArray = PackedStringArray()
	var at_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [String(stop["id"]), String(stop["state"])]
		if stop["id"] == &"coding_editor" and not ScreenTour.PUZZLE_WANT.has(String(stop["state"])):
			skipped.append(key)                                     # (P3 그대로) 퍼즐 화면은 실제 세션 상태로만 잰다 — 세션 없는 퍼즐 화면(표 자동 열거)은 놀이에 없는 상태
			return
		for win: Vector2i in Layout.WINDOWS:
			windows_mode["%dx%d" % [win.x, win.y]] = await _set_window(win)
			for manual: float in Layout.UI_SCALES:
				settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
				if manual > 0.0:
					settings.set_value(&"display", &"ui_scale", manual)
				await _sh.frames(1)
				for text_size: String in Layout.TEXT_SIZES:
					settings.set_value(&"accessibility", &"text_size", text_size)
					for lang: String in Layout.LANGS:
						_sh.services.localization.set_locale(lang)
						await _sh.frames(1)
						await ScreenTour.ensure(stop)
						await _sh.frames(SETTLE_FRAMES)
						var view: Rect2 = ui.get_viewport().get_visible_rect()
						var where: String = "%dx%d@%s/%s/%s/%s" % [win.x, win.y, "auto" if manual == 0.0 else str(manual), lang, text_size, key]
						var root: Node = ScreenTour.root_of(stop)
						per_stop[key] = int(per_stop.get(key, 0)) + 1
						if root == null:
							problems.append("%s: the state has no screen node" % where)
							continue
						if root is CodingEditorScreen:
							problems.append_array(_puzzle_problems(root as CodingEditorScreen, view, where, lang))
							if manual == 0.0 and lang == "ko" and text_size == "normal" and ["ready", "failed"].has(String(stop["state"])) \
									and (win == Vector2i(1920, 1080) or win == Vector2i(1280, 720)):
								await _shot("puzzle_%s_%dx%d_%s" % [(root as CodingEditorScreen).get_layout_mode(), win.x, win.y, String(stop["state"])])
						else:
							problems.append_array(Array(clip_problems(root, view, where)))
	await tour.walk(_sh, at_stop)
	_sh.services.localization.set_locale("ko")
	var combos: int = Layout.WINDOWS.size() * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size()
	print("UX_A03_WINDOWS %s" % str(windows_mode))
	print("UX_A03_STOPS %d combos_per_stop=%d skipped=%s visited=%s" % [per_stop.size(), combos, str(skipped), str(tour.visited)])
	Layout.print_reports("UX_A03", _report_lines)
	Layout.report_problems(problems)
	assert_array(Array(tour.open_failures)).override_failure_message("states that did not open: %s" % str(tour.open_failures)).is_empty()
	assert_array(Array(tour.not_visited())).override_failure_message("screen table ids not visited: %s" % str(tour.not_visited())).is_empty()
	assert_array(Array(tour.w1_missing())).override_failure_message("W1 flow states not reached: %s" % str(tour.w1_missing())).is_empty()
	assert_array(Array(tour.puzzle_state_problems())).is_empty()
	assert_array(Array(skipped)).is_equal(["coding_editor:default"])                    # 건너뛴 것은 세션 없는 퍼즐 화면 하나뿐
	assert_int(per_stop.size()).is_equal(tour.visited.size() - skipped.size())
	for k: Variant in per_stop.keys():
		assert_int(int(per_stop[k])).override_failure_message("%s measured in %d combos" % [k, int(per_stop[k])]).is_equal(combos)
	assert_bool(per_stop.has("main_menu:default")).is_true()
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()
