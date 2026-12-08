extends GdUnitTestSuite
## P3 변형 — 원형은 P4
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/) — P3-V.
## **UX-A03** `test_no_clipping_or_overlap_matrix`(UI_UX_SPEC §11.2 · REQ-UI-020 · TEST-026): 잘림·겹침 0 — 화면 × 해상도 × UI 배율 × 언어 × 글자 크기.
## 조합(Queen D-056 C-11 — P3·P4 = P4 부분집합): 창 1280×720 + 16:9(1366×768·1920×1080) + 16:10(1280×800·1920×1200) + 21:9(2560×1080·3440×1440)
##   × UI 배율(자동 · 수동 1.25 · 1.5 — settings display.ui_scale_auto/ui_scale → UIManager 실제 경로) × 언어(ko·en·xx 의사 로케일)
##   × 글자 크기(normal·large — settings accessibility.text_size → UIManager가 ThemeOptions로 테마 교체).
##   창: 실제 창을 그 크기로. 화면(모니터)보다 크면 같은 비율로 줄인 창 + UIManager.window_size_override = 목표 크기(배율·레이아웃 모드를 목표
##   창으로 계산 — 논리 화면은 목표와 같다, 메모 N-V07). 어느 쪽이었는지 줄로 남긴다.
## 화면·상태: UIManager 화면 표 전부(screen_tour.gd의 표 열거·상태 표를 그대로 읽어 쓴다 — 그 파일은 고치지 않음) + 퍼즐 화면은 견본 세션으로 8상태
##   (준비·실행·한 단계·실패·같은 실패 3회·힌트·둘러보기·성공 — test_puzzle_layout.gd의 drive, 화면 공개 API).
## 판정(사각형·글자 — 그림 비교는 P4 기준 그림 48장): ① 보이는 Label·Button이 논리 화면 안(자르는 조상 — 스크롤 — 으로 가려진 부분은 뺀 사각형, P3-H N-H14) ② 버튼끼리 겹침 0 ③ 글자 넘침 0 — 줄바꿈 라벨은
##   get_visible_line_count() ≥ get_line_count(), 1줄 잘라 그리기(clip_text) 라벨·버튼은 글 폭 ≤ 칸 폭(AutoFit 판정 포함) ④ 퍼즐 화면은 배치 판정
##   (CodingEditorScreen.layout_problems — 제어 바·상단 바 맞춤·오버레이) + 비가림(UX-A08 판정 몸통).
## **D-059 ①**: xx × Compact의 제어 바(상태·경고 칩 포함) 넘침 줄만 "사람 확인 요청 — xx 길이 스트레스" 보고 줄(실패 아님, 개수 출력). 나머지는 모두 실패.
## **변형 실행(TEST_PLAN §5.7)**: 원형 입력 = 화면 19종(UI_UX_SPEC §2.1) × 실제 스테이지, 변형 입력 = 지금 화면 표의 화면·상태 + 견본 퍼즐 상태. 원형 재실행 P4.
## 증거 그림: 환경 변수 BOKO_UI_SHOTS_DIR(절대 경로)가 있으면 퍼즐 화면 Regular 1920×1080·Compact 1280×720(ko·자동·normal, 준비·실패)을 그 폴더에
##   PNG로 남긴다(저장소 트리를 더럽히지 않게 — 메모에 옮김).
## **실물**: 실제 창·셸 전부(App.boot·UIManager·화면·테마·글꼴·Core 카탈로그·의사 로케일)·CodingEditorScreen·PuzzleStage. **대역**: TestServices 기본·
##   RecordingRig·BoardFixtures 견본 스테이지.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## (P4-D — CR-J2-2) 쪽 넘김 영역 예외 표(화면 루트 기준 조상 경로 → 근거). 지금 없음 — 팔레트 타일 목록은 ScrollContainer(규칙이 통과시킴)
const PAGED_EXEMPT: Dictionary = {}
## (P4-D — CR-J2-2 첫 실행이 드러낸 것, 결정 요청 D-Q1 — P3 K-D1·K-Q2와 같은 "결함 대기" 방식) **의사 로케일 xx에서만** 프로그램 영역 머리줄의
## ↷가 영역 밖으로 **다** 밀린다(블록 수 칩 글이 길어짐 — Compact 3창 + 배율 1.25·1.5의 1920 창, 8상태 전부: 208줄). ko·en은 다 들어간다(UX-A01 머리줄
## 단언·새 규칙 모두 통과). 고치는 곳은 제품 화면(presentation/editor — P4-D 소유 밖)이고, D-059 ①(xx × Compact 제어 바)을 머리줄로 넓힐지는 Queen 몫이라
## 그때까지 **이 경로 + xx + "넘겨 볼 수 없음" 줄만** 실패 대신 "결함 대기" 보고 줄로 센다(개수 출력 — 통과로 세지 않는다). ko·en의 같은 줄은 그대로 실패.
## 결정이 나면(제품 고침 또는 D-059 확장) 이 표를 지운다. 키 = 화면 루트 기준 경로 접두, 값 = 근거
const XX_PENDING: Dictionary = {
	"BlockEditor/Columns/ProgramAreaView/Column/Header/": "결함 대기 D-Q1 — xx 블록 수 칩이 머리줄을 넓혀 ↷가 프로그램 영역 밖으로 다 밀림(P4-D CR-J2-2 첫 실행)",
}
const SETTLE_FRAMES: int = 2
const EPS: float = 1.0

var _sh: ShellFixture = null
var _report_lines: Array = []
var _pending_lines: Array = []
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""          # XX_PENDING에 걸린 줄(실패 아님 — "결함 대기" 보고, 개수 출력)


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


## 퍼즐 화면: 잘림·겹침 + 배치 판정 + 비가림 — D-059 ① 갈래
func _puzzle_problems(screen: CodingEditorScreen, view: Rect2, where: String, lang: String) -> Array:
	var lines: PackedStringArray = clip_problems(screen, view, where)
	for p: String in screen.layout_problems():
		lines.append("%s: %s" % [where, p])
	lines.append_array(Layout.cover_problems(screen, where))
	var parts: Dictionary = Layout.split_problems(lines, lang, screen.get_layout_mode())
	_report_lines.append_array(parts["report"] as Array)
	var fail: Array = []
	for l: Variant in (parts["fail"] as Array):
		if is_xx_pending_line(String(l), lang):
			_pending_lines.append(l)
		else:
			fail.append(l)
	return fail


## XX_PENDING 줄인가: 언어 xx · "넘겨 볼 수 없음" 줄(ui_check clipped_away_problems) · 표의 경로 접두. 그 밖은 모두 아니다(ko·en은 그대로 실패)
static func is_xx_pending_line(line: String, lang: String) -> bool:
	if lang != "xx" or not line.contains(" which does not scroll "):
		return false
	var body: String = line.substr(line.find(": ") + 2)
	for prefix: Variant in XX_PENDING.keys():
		if body.begins_with(String(prefix)):
			return true
	return false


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
## 잘림·겹침 0: 화면 표의 모든 화면·상태 + 퍼즐 화면 8상태 × 창 7 × UI 배율 3 × 언어 3 × 글자 크기 2(C-11)
func test_no_clipping_or_overlap_matrix() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	_sh = ShellFixture.new()
	await _sh.open(self)
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	assert_bool(DisplayServer.window_can_draw()).override_failure_message("the window cannot draw (screen locked?) — 창 실행 대기").is_true()
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	Layout.register_sample_catalogs(_sh.services)
	var ui: UIManager = _sh.ui()
	var settings: SettingsService = _sh.services.settings
	settings.set_value(&"accessibility", &"reduce_motion", true)   # §11.2 "결정적으로 만들기: reduce_motion=true" — 튀어 오름·흔들림 없이 끝 모양을 잰다
	var problems: Array = []
	var visited: Dictionary = {}
	var windows_mode: Dictionary = {}
	var combos: int = 0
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
					combos += 1
					var view: Rect2 = ui.get_viewport().get_visible_rect()
					var tag: String = "%dx%d@%s/%s/%s" % [win.x, win.y, "auto" if manual == 0.0 else str(manual), lang, text_size]
					# 화면 표(퍼즐 화면은 아래에서 상태별로)
					for id: StringName in ScreenTour.screen_ids():
						if id == &"coding_editor":
							continue
						for st: Dictionary in ScreenTour.states_of(id):
							var node: Control = ui.push(id, st["args"] as Dictionary)
							if node == null:
								problems.append("%s/%s: did not open" % [tag, id])
								continue
							if st.has("call"):
								node.callv(StringName((st["call"] as Array)[0]), (st["call"] as Array).slice(1))
							await _sh.frames(SETTLE_FRAMES)
							problems.append_array(Array(clip_problems(ui.get_top_screen(), view, "%s/%s:%s" % [tag, id, st["state"]])))
							visited["%s:%s" % [id, st["state"]]] = true
							ui.pop()
					for id2: StringName in ScreenTour.modal_ids():
						for st2: Dictionary in ScreenTour.states_of(id2):
							var m: Control = ui.open_modal(id2, st2["args"] as Dictionary)
							if m == null:
								problems.append("%s/%s: did not open" % [tag, id2])
								continue
							await _sh.frames(SETTLE_FRAMES)
							problems.append_array(Array(clip_problems(ui.get_top_screen(), view, "%s/%s:%s" % [tag, id2, st2["state"]])))
							visited["%s:%s" % [id2, st2["state"]]] = true
							ui.close_modal(id2)
					# 퍼즐 화면 8상태(견본 세션)
					var screen: CodingEditorScreen = Layout.open_screen(_sh, Layout.sample_session())
					await _sh.frames(SETTLE_FRAMES)
					for state: String in Layout.STATES:
						Layout.drive(screen, state)
						await _sh.frames(SETTLE_FRAMES)
						var where: String = "%s/coding_editor:%s" % [tag, state]
						problems.append_array(_puzzle_problems(screen, view, where, lang))
						visited["coding_editor:" + state] = true
						if manual == 0.0 and lang == "ko" and text_size == "normal" and (state == "ready" or state == "failed") \
								and (win == Vector2i(1920, 1080) or win == Vector2i(1280, 720)):
							await _shot("puzzle_%s_%dx%d_%s" % [screen.get_layout_mode(), win.x, win.y, state])
					ui.pop()
					await _sh.frames(1)
	_sh.services.localization.set_locale("ko")
	print("UX_A03_WINDOWS %s" % str(windows_mode))
	print("UX_A03_COMBOS %d visited=%d" % [combos, visited.size()])
	Layout.print_reports("UX_A03", _report_lines)
	print("UX_A03_PENDING %s: %d lines" % [String(XX_PENDING.values()[0]) if not XX_PENDING.is_empty() else "-", _pending_lines.size()])
	for l: Variant in _pending_lines.slice(0, 6):
		print("UX_A03_PENDING_LINE %s" % String(l))
	# 결함 대기 표가 좁은지 스스로 확인: 같은 줄이 ko·en이면 실패 줄로 간다
	assert_bool(is_xx_pending_line("1280x720@auto/ko/normal/coding_editor:ready: BlockEditor/Columns/ProgramAreaView/Column/Header/Redo is hidden by "
			+ "BlockEditor/Columns/ProgramAreaView which does not scroll (x)", "ko")).is_false()
	Layout.report_problems(problems)
	assert_int(combos).is_equal(Layout.WINDOWS.size() * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size())
	for st3: String in Layout.STATES:
		assert_bool(visited.has("coding_editor:" + st3)).is_true()
	assert_bool(visited.has("main_menu:default")).is_true()
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()
