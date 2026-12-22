extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/) — P3-V.
## **UX-A03** `test_no_clipping_or_overlap_matrix`(UI_UX_SPEC §11.2 · REQ-UI-020 · TEST-026): 잘림·겹침 0 — 화면 × 해상도 × UI 배율 × 언어 × 글자 크기.
## 조합(**P7-R — REQ-TEST-026 v0.7.29 계약**, Queen D-127 Q-PA7-5): 창 = PERFORMANCE_PLAN §9 해상도 15(Layout.MATRIX_WINDOWS — 중복 제거 없음) +
##   **전체 화면 두 크기**(FULLSCREEN_SIZES 1280×720 · 1920×1080 — 실제 전체 화면 모드에서) × UI 배율(자동 · 수동 1.25 · 1.5 — settings
##   display.ui_scale_auto/ui_scale → UIManager 실제 경로) × 언어(ko·en·xx 의사 로케일) × 글자 크기(normal·large — settings accessibility.text_size →
##   UIManager가 ThemeOptions로 테마 교체) = 멈춤마다 (15 + 2) × 18 = 306. (예전 C-11 창 7 × 18 = 126)
##   창: 실제 창을 그 크기로. 화면(모니터)보다 크면 같은 비율로 줄인 창 + UIManager.window_size_override = 목표 크기(배율·레이아웃 모드를 목표
##   창으로 계산 — 논리 화면은 목표와 같다, 메모 N-V07). 어느 쪽이었는지 줄로 남긴다(UX_A03_WINDOWS).
##   전체 화면: 순회를 두 번 한다 — ① 창 15(셸 하나) ② 새 셸(같은 새 저장 → 같은 멈춤)을 띄워 전체 화면으로 한 번 들어간 채 두 크기(모니터가 그 크기면
##   덮어쓰기 없음 "fs_real", 아니면 window_size_override = 그 크기 "fs_scaled"). 전환을 멈춤마다 하지 않는다(macOS 전체 화면 전환 연출 · 흔들림).
##   (P7-R) 조합마다 보이는 화면 크기 = 그 조합의 논리 화면(§4.2 식, 0.5 % 안)인지 본다 — 창 · 모니터 조건이 어긋나 다른 화면을 잰 경우를 실패로 남긴다.
##   (P7-T2 — Q-I2-3 · Queen D-155) **건너뜀(창 조건)**: 목표 창이 모니터에 안 들어가 같은 비율로 줄인 창이 **제품 최소 창**(App.MIN_WINDOW_SIZE 1280×720)
##   아래로 계산되면(1920×1080 모니터 — 쓸 수 있는 영역 1920×972 실측: 1600×1200 → 1242×931 · 1280×1024 → 1165×932 · 3840×1080 → 1920×540) 창 관리자가 그 창을
##   최소 크기로 키워 비율이 바뀐다 → 그 목표의 논리 화면을 이 모니터에서 만들 수 없다. 그 창의 조합(18)은 재지 않고 "건너뜀(창 조건)"으로 세며
##   까닭을 결과 줄 UX_A03_WINDOW_SKIP에 남긴다. 판정은 그대로다 — 잰 조합의 덮개 · 잘림 · 겹침 · 보이는 화면 확인은 바뀌지 않고, 계산이 최소 이상인데
##   창이 목표와 다르면 지금처럼 "창 조건 어긋남" 실패다. 제품 최소 창 1280×720 자신을 건너뛰면(모니터가 그것도 못 보임) 실패. 게이트 모니터(단일 2560×1440 —
##   run_windowed_gate.sh 1b)에서는 건너뜀 0이 정상이다.
##   멈춤마다 진행 줄 UX_A03_PROGRESS(UTC 시각 · 지난 초).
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
## (P7-R — REQ-TEST-026 v0.7.29) 전체 화면 두 크기(PERFORMANCE_PLAN §9 "창 모드 {창, 전체 화면}" 축 — Q-PA7-5: 1280×720 · 1920×1080만)
const FULLSCREEN_SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
## 전체 화면 전환이 끝났다고 보는 조건: 모드가 바뀌고 창 크기가 이만큼 그대로(macOS 전환 연출) · 벽시계 상한
const MODE_STABLE_MS: int = 600
const MODE_WAIT_MS: int = 15000
## 보이는 화면 크기 ↔ 목표 논리 화면 허용 차(비율 — 줄인 창의 floor 반올림 몫)
const VIEW_TOL: float = 0.005
## (P7-T2) 제품 최소 창 크기 = App.MIN_WINDOW_SIZE(창 관리자가 창을 이보다 작게 두지 않는다 — 건너뜀(창 조건)의 기준)
const AppScript = preload("res://presentation/app/app.gd")
## (P7-T2) 줄인 창을 계산할 때 쓸 수 있는 높이에서 뺄 몫(창 제목 막대 — set_window와 같은 값)
const TITLE_BAR: int = 40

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
	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		await _set_mode(DisplayServer.WINDOW_MODE_WINDOWED)            # (P7-R) 전체 화면 중에 실패해 끝났어도 창으로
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
	return await set_window(_sh, get_window(), target, SETTLE_FRAMES)


## (P7-R — IT-LO-08도 쓴다) 목표 창 크기 → 실제 창. 모니터에 안 들어가면 같은 비율로 줄인 창 + window_size_override = 목표(논리 화면 = 목표).
## 들어간다고 보고 크기를 줬는데 창 관리자가 줄였으면(실제 창 ≠ 목표) 그 자리에서 덮어쓰기로 바꾼다 — 줄어든 창의 다른 논리 화면을 "목표"로 재지 않게.
## 돌려주는 값 = "real"(실제 창 = 목표) | "scaled"(덮어쓰기)
static func set_window(sh: ShellFixture, win: Window, target: Vector2i, settle: int = 2) -> String:
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var fit: bool = fits_screen(target, usable)
	var ui: UIManager = sh.ui()
	if fit:
		ui.window_size_override = Vector2i.ZERO
		win.size = target
	else:
		win.size = shrunk_window(target, usable)
		ui.window_size_override = target
	await sh.frames(8)
	if fit and win.size != target:
		ui.window_size_override = target
	ui.recompute_scale()
	await sh.frames(settle)
	return "real" if fit and win.size == target else "scaled"


## (P7-T2) 목표 창이 모니터(쓸 수 있는 영역 − 제목 막대)에 그대로 들어가는가 — set_window · window_condition 공용(같은 계산)
static func fits_screen(target: Vector2i, usable: Rect2i) -> bool:
	return target.x <= usable.size.x and target.y <= usable.size.y - TITLE_BAR


## (P7-T2) 안 들어갈 때 같은 비율로 줄인 창 크기(floor) — set_window · window_condition 공용(같은 계산)
static func shrunk_window(target: Vector2i, usable: Rect2i) -> Vector2i:
	var k: float = minf(float(usable.size.x) / float(target.x), float(usable.size.y - TITLE_BAR) / float(target.y))
	return Vector2i(floori(float(target.x) * k), floori(float(target.y) * k))


## (P7-T2 — Q-I2-3 · D-155) 건너뜀(창 조건) 판단: 목표가 모니터에 안 들어가고 줄인 창이 제품 최소 창(App.MIN_WINDOW_SIZE) 아래로 계산되면 그 까닭(영문 한 줄),
## 아니면 빈 문자열(잴 수 있음 — set_window로 그대로). 창을 바꾸지 않는다(읽기만)
static func window_condition(target: Vector2i) -> String:
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if fits_screen(target, usable):
		return ""
	var shrunk: Vector2i = shrunk_window(target, usable)
	var least: Vector2i = AppScript.MIN_WINDOW_SIZE
	if shrunk.x >= least.x and shrunk.y >= least.y:
		return ""
	return "window %dx%d does not fit the usable screen %dx%d (screen %d) and its same-ratio window %dx%d is below the product minimum %dx%d — the window manager would enlarge it and change the ratio (창 조건 — 건너뜀)" \
			% [target.x, target.y, usable.size.x, usable.size.y, DisplayServer.window_get_current_screen(), shrunk.x, shrunk.y, least.x, least.y]


## (P7-R) 창 모드 바꾸기(제품 GodotPlatformAdapter.apply_display와 같은 DisplayServer.window_set_mode) → 모드가 바뀌고 창 크기가 MODE_STABLE_MS 동안
## 그대로일 때까지(벽시계 상한 MODE_WAIT_MS). 돌려주는 값 = 그 모드가 되었나
func _set_mode(mode: DisplayServer.WindowMode) -> bool:
	DisplayServer.window_set_mode(mode)
	var t0: int = Time.get_ticks_msec()
	var last: Vector2i = Vector2i(-1, -1)
	var since: int = t0
	while Time.get_ticks_msec() - t0 < MODE_WAIT_MS:
		await get_tree().process_frame
		var now: int = Time.get_ticks_msec()
		var sz: Vector2i = get_window().size
		if sz != last or DisplayServer.window_get_mode() != mode:
			last = sz
			since = now
		elif now - since >= MODE_STABLE_MS:
			return true
	return DisplayServer.window_get_mode() == mode


## (P7-R) 전체 화면 안에서 목표 크기: 창(= 모니터)이 그 크기면 덮어쓰기 없음, 아니면 window_size_override = 목표 → "fs_real <창>" | "fs_scaled <창>"
func _set_fullscreen_size(target: Vector2i) -> String:
	var ui: UIManager = _sh.ui()
	var real: bool = get_window().size == target
	ui.window_size_override = Vector2i.ZERO if real else target
	await _sh.frames(4)
	ui.recompute_scale()
	await _sh.frames(SETTLE_FRAMES)
	return "%s %dx%d" % ["fs_real" if real else "fs_scaled", get_window().size.x, get_window().size.y]


## (P7-R) 보이는 화면 크기가 그 조합의 논리 화면인가(빈 = 맞음) — 창 · 모니터 조건이 어긋나 다른 화면을 잰 것을 실패로 남긴다
static func view_problem(view: Rect2, target: Vector2i, manual: float, where: String) -> String:
	var want: Vector2 = Layout.logical_size(target, manual)
	if absf(view.size.x - want.x) > want.x * VIEW_TOL or absf(view.size.y - want.y) > want.y * VIEW_TOL:
		return "%s: the visible screen %s is not the logical screen %s of this combo (window %s · mode %d — 창 조건 어긋남)" \
				% [where, view.size, want, DisplayServer.window_get_size(), DisplayServer.window_get_mode()]
	return ""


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
## 잘림·겹침 0: 멈춤 전부(실제 W1 흐름 + 화면 표) × (P7-R — REQ-TEST-026) PERFORMANCE_PLAN §9 창 15 + 전체 화면 두 크기 × UI 배율 3 × 언어 3 × 글자 크기 2
## (멈춤마다 306). 순회 ① 창 15(셸 하나) · ② 새 셸 + 전체 화면 한 번 → 두 크기. 시간 한도 = `timeout` 인수 — **4,500 s**(D-182 — P8 게이트 zybq 실측 826.4 s × 5 = 4,132. 이전 3,300 s = D-163 ② — P7 게이트 hvvs
## 실측 644.6 s × 5 = 3,223 → 3,300, TEST_PLAN §4.1 — W1 단계 한도 6,000 s와 같은 커밋 P8-T. 이전 3,000 s = P7-R 추정)
func test_no_clipping_or_overlap_matrix(timeout := 4500000) -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var t0: int = Time.get_ticks_msec()
	_sh = await ScreenTour.open_shell(self)
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	assert_bool(DisplayServer.window_can_draw()).override_failure_message("the window cannot draw (screen locked?) — 창 실행 대기").is_true()
	var problems: Array = []
	var per_stop: Dictionary = {}                                  # "<화면>:<상태>" → 잰 조합 수
	var windows_mode: Dictionary = {}
	var skipped: PackedStringArray = PackedStringArray()
	var n_stops: Array[int] = [0]
	# (P7-T2) 건너뜀(창 조건): 멈춤 → 건너뛴 조합 수 · 창 → {까닭(마지막), 멈춤 수}
	var per_window: int = Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size()
	var window_skipped: Dictionary = {}
	var window_skips: Dictionary = {}
	var storms: Dictionary = {}                                    # (P7-R) 퍼즐 화면 인스턴스 → Layout.watch_band_storm(편집기 ◀ ▶ 띠 번갈아 켜짐 — 강제 종료 막기, 메모 6절)
	var watch := func(stop: Dictionary) -> void:
		var r: Node = ScreenTour.root_of(stop)
		if r is CodingEditorScreen and not storms.has(r.get_instance_id()):
			storms[r.get_instance_id()] = Layout.watch_band_storm(r as CodingEditorScreen)
	# 조합 몸통: 지금 창(크기 = size_tag의 목표)에서 UI 배율 × 글자 크기 × 언어
	var combo := func(stop: Dictionary, key: String, size_tag: String, target: Vector2i, shots: bool) -> void:
		var ui: UIManager = _sh.ui()
		var settings: SettingsService = _sh.services.settings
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
					var where: String = "%s@%s/%s/%s/%s" % [size_tag, "auto" if manual == 0.0 else str(manual), lang, text_size, key]
					var root: Node = ScreenTour.root_of(stop)
					per_stop[key] = int(per_stop.get(key, 0)) + 1
					var vp: String = view_problem(view, target, manual, where)
					if vp != "":
						problems.append(vp)
					if root == null:
						problems.append("%s: the state has no screen node" % where)
						continue
					if root is CodingEditorScreen:
						if storms.has(root.get_instance_id()):
							problems.append_array(Layout.take_band_storm(storms[root.get_instance_id()] as Dictionary, where))
						problems.append_array(_puzzle_problems(root as CodingEditorScreen, view, where, lang))
						if shots and manual == 0.0 and lang == "ko" and text_size == "normal" and ["ready", "failed"].has(String(stop["state"])) \
								and (target == Vector2i(1920, 1080) or target == Vector2i(1280, 720)):
							await _shot("puzzle_%s_%dx%d_%s" % [(root as CodingEditorScreen).get_layout_mode(), target.x, target.y, String(stop["state"])])
					else:
						problems.append_array(Array(clip_problems(root, view, where)))
	# ① 창 15(§9 — 중복 제거 없음)
	var tour := ScreenTour.new()
	var at_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [String(stop["id"]), String(stop["state"])]
		if stop["id"] == &"coding_editor" and not ScreenTour.PUZZLE_WANT.has(String(stop["state"])):
			skipped.append(key)                                     # (P3 그대로) 퍼즐 화면은 실제 세션 상태로만 잰다 — 세션 없는 퍼즐 화면(표 자동 열거)은 놀이에 없는 상태
			return
		watch.call(stop)
		for win: Vector2i in Layout.MATRIX_WINDOWS:
			var tag: String = "%dx%d" % [win.x, win.y]
			var why: String = window_condition(win)
			if why != "":
				windows_mode[tag] = "skipped(window condition)"
				var seen: Dictionary = window_skips.get(tag, {"stops": 0}) as Dictionary
				window_skips[tag] = {"reason": why, "stops": int(seen["stops"]) + 1}
				window_skipped[key] = int(window_skipped.get(key, 0)) + per_window
				continue
			windows_mode[tag] = await _set_window(win)
			await combo.call(stop, key, tag, win, true)
		n_stops[0] += 1
		_progress("window", key, n_stops[0], t0)
	await _prepare(_sh)
	await tour.walk(_sh, at_stop)
	_sh.services.localization.set_locale("ko")
	_tour_problems(tour, skipped, problems, "window")
	var window_keys: Array = per_stop.keys()
	# ② 전체 화면 두 크기 — 새 셸(같은 새 저장 → 같은 멈춤)을 전체 화면으로 한 번 들어간 채 순회
	var first: ShellFixture = _sh
	await _reset_settings(first)
	first.ui().window_size_override = Vector2i.ZERO
	await first.close()
	assert_array(first.mem_log.unconsumed_errors()).override_failure_message(str(first.mem_log.unconsumed_errors())).is_empty()
	_sh = await ScreenTour.open_shell(self)
	var fs_ok: bool = await _set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	windows_mode["fullscreen"] = "%s %dx%d" % ["ok" if fs_ok else "NOT FULLSCREEN", get_window().size.x, get_window().size.y]
	if not fs_ok:
		problems.append("fullscreen: the window did not enter fullscreen mode in %d ms (mode %d, size %s)" % [MODE_WAIT_MS, DisplayServer.window_get_mode(), get_window().size])
	var fs_tour := ScreenTour.new()
	var fs_skipped: PackedStringArray = PackedStringArray()
	var n_fs: Array[int] = [0]
	var at_fs_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [String(stop["id"]), String(stop["state"])]
		if stop["id"] == &"coding_editor" and not ScreenTour.PUZZLE_WANT.has(String(stop["state"])):
			fs_skipped.append(key)
			return
		watch.call(stop)
		for fs: Vector2i in FULLSCREEN_SIZES:
			windows_mode["fs%dx%d" % [fs.x, fs.y]] = await _set_fullscreen_size(fs)
			await combo.call(stop, key, "fs%dx%d" % [fs.x, fs.y], fs, false)
		n_fs[0] += 1
		_progress("fullscreen", key, n_fs[0], t0)
	await _prepare(_sh)
	await fs_tour.walk(_sh, at_fs_stop)
	_sh.services.localization.set_locale("ko")
	_sh.ui().window_size_override = Vector2i.ZERO
	await _set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_tour_problems(fs_tour, fs_skipped, problems, "fullscreen")
	var combos: int = (Layout.MATRIX_WINDOWS.size() + FULLSCREEN_SIZES.size()) * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size()
	var skipped_combos: int = 0
	for k2: Variant in window_skipped.keys():
		skipped_combos += int(window_skipped[k2])
	print("UX_A03_WINDOWS %s" % str(windows_mode))
	for tag2: Variant in window_skips.keys():
		var s: Dictionary = window_skips[tag2] as Dictionary
		print("UX_A03_WINDOW_SKIP %s combos_per_stop=%d stops=%d reason=%s" % [String(tag2), per_window, int(s["stops"]), String(s["reason"])])
	print("UX_A03_STOPS %d combos_per_stop=%d (windows %d + fullscreen %d) skipped=%s visited=%s fullscreen_visited=%d skipped_window_combos=%d (windows %s — 창 조건) elapsed_s=%.1f (timeout %d ms)"
			% [per_stop.size(), combos, Layout.MATRIX_WINDOWS.size(), FULLSCREEN_SIZES.size(), str(skipped), str(tour.visited), fs_tour.visited.size(),
			skipped_combos, str(window_skips.keys()), (Time.get_ticks_msec() - t0) / 1000.0, timeout])
	Layout.print_reports("UX_A03", _report_lines)
	Layout.report_problems(problems)
	assert_array(Array(skipped)).is_equal(["coding_editor:default"])                    # 건너뛴 것은 세션 없는 퍼즐 화면 하나뿐
	assert_array(Array(fs_skipped)).is_equal(["coding_editor:default"])
	assert_int(per_stop.size()).is_equal(tour.visited.size() - skipped.size())
	assert_array(per_stop.keys()).contains_exactly_in_any_order(window_keys)          # 전체 화면 순회가 같은 멈춤을 지났다(새 멈춤 · 빠진 멈춤 없음)
	assert_int(fs_tour.visited.size()).is_equal(tour.visited.size())
	for k: Variant in per_stop.keys():
		# (P7-T2) 잰 조합 + 건너뜀(창 조건) = 멈춤마다 306 — 건너뜀은 window_condition이 정한 창의 18조합 단위로만
		assert_int(int(per_stop[k]) + int(window_skipped.get(k, 0))).override_failure_message("%s measured in %d combos + %d skipped (window condition)"
				% [k, int(per_stop[k]), int(window_skipped.get(k, 0))]).is_equal(combos)
	var least: Vector2i = AppScript.MIN_WINDOW_SIZE
	assert_bool(window_skips.has("%dx%d" % [least.x, least.y])).override_failure_message(
			"the product minimum window %dx%d itself was skipped — this monitor cannot show it (창 실행 대기 — 모니터): %s" % [least.x, least.y, str(window_skips)]).is_false()
	assert_bool(per_stop.has("main_menu:default")).is_true()
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()


## 순회 준비: 의사 로케일 · 움직임 줄이기(§11.2 "결정적으로 만들기: reduce_motion=true" — 튀어 오름·흔들림 없이 끝 모양을 잰다)
func _prepare(sh: ShellFixture) -> void:
	assert_bool(sh.services.localization.register_pseudo_locale().ok).is_true()
	sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	await sh.frames(1)


func _reset_settings(sh: ShellFixture) -> void:
	sh.services.settings.set_value(&"display", &"ui_scale_auto", true)
	sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
	sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	await sh.frames(1)


## 순회 확인(열지 못한 상태 · 표에서 빠진 화면 · W1 흐름 멈춤 · 퍼즐 상태) → 문제 줄(pass = "window" | "fullscreen")
func _tour_problems(tour: ScreenTour, skipped: PackedStringArray, problems: Array, pass_name: String) -> void:
	for f: String in tour.open_failures:
		problems.append("%s: state did not open: %s" % [pass_name, f])
	for f: String in tour.not_visited():
		problems.append("%s: screen table id not visited: %s" % [pass_name, f])
	for f: String in tour.w1_missing():
		problems.append("%s: W1 flow state not reached: %s" % [pass_name, f])
	for f: String in tour.puzzle_state_problems():
		problems.append("%s: %s" % [pass_name, f])
	if skipped.size() != 1:
		problems.append("%s: skipped stops %s (expected coding_editor:default only)" % [pass_name, str(skipped)])


## (P7-R) 멈춤마다 진행 줄(판정 아님): 순회 · 멈춤 · UTC 시각 · 시험 시작부터 초
static func _progress(pass_name: String, key: String, i: int, t0: int) -> void:
	print("UX_A03_PROGRESS %s stop=%s n=%d at=%sZ elapsed_s=%.1f" % [pass_name, key, i, Time.get_datetime_string_from_system(true),
			(Time.get_ticks_msec() - t0) / 1000.0])
