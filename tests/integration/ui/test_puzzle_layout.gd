extends GdUnitTestSuite
## P3 변형 — 원형은 P4
## 퍼즐 화면 배치 headless(P3-V, C6): **UX-A08** `test_puzzle_board_not_covered`(UI_UX_SPEC §11.2 · §4.2~§4.6 · REQ-UI-021 · D-055 OD-13 나란히)
##   + 계획 ID 없는 화면 확인(제어 바 상태 표 §6.1 · 단축키 · 오버레이 자리 · 실행 연결).
## **변형 실행(TEST_PLAN §5.7 — PHASE3_PLAN 부록 A ⓥ)**: 원형 입력 = 모든 스테이지·화면 상태(P4 월드 모듈의 실제 스테이지·보상·미션 화면),
##   변형 입력 = 시험 안 견본 스테이지(BoardFixtures 8×8 — 목표·구름 발판·힌트 3단계, 견본 이름 카탈로그 p3v_sample) + 화면 공개 API로 만든
##   상태(준비·실행·한 단계·실패(위/아래 가장자리·3회째)·힌트·경고·둘러보기·성공 배너). 원형 재실행 = P4(W1 스테이지로, 실제 실행 흐름).
## 조합(Queen D-056 C-11 — P3·P4 = P4 부분집합): 창 = 1280×720 + 16:9 두 개(1366×768·1920×1080) + 16:10 두 개(1280×800·1920×1200) +
##   21:9 두 개(2560×1080·3440×1440) × UI 배율(자동 · 수동 1.25 · 1.5 — 실제 = max(자동, 수동), D-036) × 언어(ko·en·xx) × 글자 크기(normal·large).
##   headless 창은 1280×720 고정이라 논리 화면은 §4.2 식(창 ÷ (기준 배율 × UI 배율))으로 계산해 화면 노드 크기로 준다(사각형 계산 — U-UX-12).
## **D-059 ①(Queen — 좁은 예외)**: 의사 로케일 xx × Compact(논리 너비 < 1760)의 **제어 바(상태·경고 칩 포함) 넘침 줄만** 실패가 아니라
##   "사람 확인 요청 — xx 길이 스트레스" 보고 줄(개수와 함께 출력)로 센다. xx의 Regular, ko·en 모든 조합, 다른 모든 요소는 그대로 실패 —
##   예외가 그 밖을 숨기지 못하는지 test_xx_exemption_is_narrow가 확인한다(일부러 만든 ko 넘침은 실패).
## 판정: ① BoardFrame ∩ (TopBar ∪ ControlBar ∪ ProgramArea ∪ Palette ∪ 편집기) = ∅ ② 모두 논리 화면 안 ③ BoardFrame = §4.2 식의 칸, 3D 그림
##   (BoardTexture)은 BoardFrame 사각형 그대로 ④ 오버레이 표시(실패 패널·힌트 카드·칩·카메라 단추·말풍선·배너)는 모두 BoardFrame 안, 서로 겹치지 않음
##   ⑤ 상단 바·제어 바의 보이는 자식은 그 바 사각형 안(바가 3D를 덮지 않는다).
## **실물**: 셸(App.boot·UIManager·실제 테마(글자 크기 교체 포함)·글꼴·Core 카탈로그·의사 로케일 xx)·CodingEditorScreen·BoardFrame·BoardOverlay·
##   PuzzleStage(실제 BoardPresenter·카메라 — 투영)·ExecutionDebugger.explain(실패·경고 설명). **대역**: TestServices(ShellFixture 기본)·
##   RecordingRig(리그)·BoardFixtures 견본 스테이지·BlockEditor(P3-F — 이 단계 병렬, 이 worktree에서는 스텁).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SAMPLE_NS: String = "p3v_sample"
const SAMPLE_ROWS: PackedStringArray = [
	". . . . . . . G",
	". # . . _ . . .",
	". . . . c(3,2,0) . # .",
	". ~ ~ . . . . .",
	". . . . # . . .",
	"E→ . . . . . _ .",
	". . # . . . . .",
	". . . . . . . .",
]
## UX-A03·A08 조합의 창 목록(C-11 — 종횡비마다 2 + 1280×720)
const WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(1280, 800),
		Vector2i(1920, 1200), Vector2i(2560, 1080), Vector2i(3440, 1440)]
const UI_SCALES: Array[float] = [0.0, 1.25, 1.5]            # 0 = 자동
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const STATES: Array[String] = ["ready", "running", "step", "failed", "failed_again", "hint", "explore", "success"]
const EPS: float = 0.5
const XX_STRESS_NOTE: String = "사람 확인 요청 — xx 길이 스트레스(D-059)"

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = null


func after_test() -> void:
	if _sh != null:
		_sh.ui().apply_text_size("normal")
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


# ================================================================== 공유 도우미(창 시험 UX-A03도 preload로 쓴다 — 공개 API만)

## 견본 스테이지 문장(ko·en·xx) — 모듈 카탈로그처럼 출처 p3v_sample로 등록(LocalizationManager.register_catalog — 공개 API)
static func sample_messages(locale: String) -> Dictionary:
	var ko := {
		SAMPLE_NS + ".stage.board.title": "구름 다리 건너기",
		SAMPLE_NS + ".stage.board.briefing": "구름이 있을 때 건너서 깃발까지 가자!",
		SAMPLE_NS + ".stage.hint.1": "보코는 지금 어느 쪽을 보고 있을까?",
		SAMPLE_NS + ".stage.hint.2": "구름이 생길 때까지 한 박자 기다려 봐.",
		SAMPLE_NS + ".stage.hint.3": "앞으로 두 칸, 기다리기, 그리고 앞으로!",
	}
	var en := {
		SAMPLE_NS + ".stage.board.title": "Cross the Cloud Bridge",
		SAMPLE_NS + ".stage.board.briefing": "Cross while the cloud is there and reach the flag!",
		SAMPLE_NS + ".stage.hint.1": "Which way is Boko facing right now?",
		SAMPLE_NS + ".stage.hint.2": "Wait one beat until the cloud appears.",
		SAMPLE_NS + ".stage.hint.3": "Two steps forward, wait, then go!",
	}
	if locale == "ko":
		return ko
	if locale == "xx":
		return PseudoLocale.build(en)
	return en


static func register_sample_catalogs(services: AppServices) -> void:
	for loc: String in ["ko", "en", "xx"]:
		services.localization.register_catalog(StringName(SAMPLE_NS), loc, sample_messages(loc))


## 견본 스테이지(8×8 — 목표 2·구름 발판·힌트 3단계·보석) → StageSession(공개 생성자)
static func sample_session() -> StageSession:
	var goals: Array = [{"type": "reach"}, {"type": "collect_all", "entity_type": "gem"}]
	var extra: Dictionary = {"stage_id": SAMPLE_NS + ".s01",
			"entities": [{"id": "gem_1", "type": "gem", "cell": [3, 0]}, {"id": "gem_2", "type": "gem", "cell": [6, 4]}]}
	var d: Dictionary = BoardFixtures.stage_dict(SAMPLE_ROWS, goals, extra)
	d["hints"] = [
		{"level": 1, "text_key": SAMPLE_NS + ".stage.hint.1"},
		{"level": 2, "text_key": SAMPLE_NS + ".stage.hint.2", "highlight_cells": [[4, 2]]},
		{"level": 3, "text_key": SAMPLE_NS + ".stage.hint.3"},
	]
	var r: Result = StageDefinition.from_dict(d)
	assert(r.ok, "sample stage must be valid")
	var st: StageDefinition = r.value
	var sim: Result = BoardSimulation.from_stage(st, BoardFixtures.core_mechanics())
	var world: ProgramWorldPort = sim.value if sim.ok else ScriptedWorld.new()
	var prog: ProgramModel = ProgramBuilder.program(ProgramBuilder.main([ProgramBuilder.move(2), ProgramBuilder.wait(), ProgramBuilder.move(1)]))
	return StageSession.new(st, &"p3v_sample", prog, world, null, 1)


## 화면을 열고 3D(PuzzleStage — SceneManager가 하는 것처럼 get_3d_host() 안에) 붙인다
static func open_screen(sh: ShellFixture, session: StageSession) -> CodingEditorScreen:
	var screen := sh.ui().push(&"coding_editor", {"session": session}) as CodingEditorScreen
	var stage := (load("res://presentation/puzzle/puzzle_stage.tscn") as PackedScene).instantiate() as PuzzleStage
	stage.setup(sh.services, {"session": session, "rig": RecordingRig.new()})
	screen.get_3d_host().add_child(stage)
	stage.get_camera_rig().skip_intro()        # 시작 소개(1.2 s)를 건너뛰어 보드 전체 시점으로(재는 값이 소개 중 시점에 흔들리지 않게)
	return screen


## §4.2: 창 W×H · UI 배율 수동 값(0 = 자동) → 논리 화면. 실제 배율 = max(자동, 수동)(D-036)
static func logical_size(window: Vector2i, manual: float) -> Vector2:
	var win := Vector2(window)
	var base: float = minf(win.x / UIManager.BASE_SIZE.x, win.y / UIManager.BASE_SIZE.y)
	var s: float = maxf(UIManager.auto_scale_for(win), manual)
	return win / (base * s)


## 상태를 화면 공개 API로 만든다(변형 — 실제 실행 흐름은 P3-H·P4)
static func drive(screen: CodingEditorScreen, state: String) -> void:
	var bar: ControlBar = screen.control_bar
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	overlay.clear()
	overlay.hide_hint()
	bar.set_warning_count(0)
	bar.set_detail("")
	var dbg := ExecutionDebugger.new()
	match state:
		"ready":
			bar.show_state(ControlBar.UiState.READY, false)
		"running":
			bar.show_state(ControlBar.UiState.RUNNING, false)
			bar.set_counter(12)
			var path: Array[Vector2i] = [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5)]
			overlay.show_path(path)
			overlay.set_actor_cell(Vector2i(3, 5))
			overlay.show_warning(dbg.explain(_warning()))
		"step":
			bar.show_state(ControlBar.UiState.STEP_MODE, false)
			bar.set_counter(3)
			bar.set_detail("core.ui.event.item_collected")
			var info := StepInfo.new()
			info.tick = 4
			info.actor = {"cell": Vector2i(2, 5), "inventory": {"gem": 2, "key": 1}, "resources": {"fuel": 3}}
			overlay.show_step_info(info)
		"failed", "failed_again":
			bar.show_state(ControlBar.UiState.FAILED, false)
			bar.set_warning_count(2)
			# 처음 실패 = 위쪽 칸(패널은 아래 가장자리) · 같은 실패 3회째 = 아래쪽 칸(패널은 위 — 카메라 줄 아래, 힌트 1단계 미리 보기)
			var again: bool = state == "failed_again"
			overlay.reset_failure_streak()
			for i: int in range(3 if again else 1):
				overlay.show_failure(dbg.explain(_failure(Vector2i(6, 7) if again else Vector2i(4, 1))))
		"hint":
			bar.show_state(ControlBar.UiState.STOPPED, false)
			overlay.show_failure(dbg.explain(_failure(Vector2i(6, 5))))
			overlay.show_hint(2, 3, SAMPLE_NS + ".stage.hint.2", [Vector2i(4, 2)])
		"explore":
			bar.show_state(ControlBar.UiState.EXPLORED, false)
			overlay.show_banner("core.ui.banner.explore")
		"success":
			bar.show_state(ControlBar.UiState.ENDING, false, true)
			overlay.show_banner("core.ui.success.header")


static func _failure(cell: Vector2i) -> FailureInfo:
	var f := FailureInfo.new()
	f.code = FailureCodes.FELL_VOID
	f.terminal = true
	f.message_key = FailureCodes.message_key(f.code)
	f.hint_key = FailureCodes.hint_key(f.code)
	f.cell = cell
	return f


static func _warning() -> FailureInfo:
	var f := FailureInfo.new()
	f.code = FailureCodes.BLOCKED
	f.terminal = false
	f.message_key = "core.warn.blocked.wall"
	f.cell = Vector2i(4, 5)
	return f


## 화면 루트 기준 사각형
static func rect_in(screen: Control, c: Control) -> Rect2:
	return Rect2(c.get_global_rect().position - screen.get_global_rect().position, c.get_global_rect().size)


static func overlaps(a: Rect2, b: Rect2) -> bool:
	return a.grow(-EPS).intersects(b.grow(-EPS))


## UX-A08 판정 몸통 — 문제 줄(빈 = 통과)
static func cover_problems(screen: CodingEditorScreen, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var lay: Dictionary = screen.get_layout()
	var view: Rect2 = Rect2(Vector2.ZERO, screen.size).grow(EPS)
	var board: Rect2 = rect_in(screen, screen.board_frame)
	var others: Dictionary = {
		"TopBar": rect_in(screen, screen.top_bar), "ControlBar": rect_in(screen, screen.control_bar),
		"BlockEditor": rect_in(screen, screen.editor), "ProgramArea": lay["program"], "Palette": lay["palette"],
	}
	if not board.is_equal_approx(lay["board"] as Rect2):
		out.append("%s: BoardFrame %s != layout %s" % [where, board, lay["board"]])
	if not view.encloses(board):
		out.append("%s: BoardFrame %s outside the screen %s" % [where, board, view])
	for n: String in others.keys():
		var r: Rect2 = others[n]
		if overlaps(board, r):
			out.append("%s: BoardFrame %s is covered by %s %s" % [where, board, n, r])
		if not view.encloses(r):
			out.append("%s: %s %s outside the screen %s" % [where, n, r, view])
	if overlaps(lay["program"] as Rect2, lay["palette"] as Rect2):
		out.append("%s: ProgramArea and Palette overlap" % where)
	var tex: Control = screen.board_frame.get_node(^"BoardTexture") as Control
	if not rect_in(screen, tex).grow(-EPS).intersects(board) or not board.grow(EPS).encloses(rect_in(screen, tex)):
		out.append("%s: 3D texture %s is not inside BoardFrame %s" % [where, rect_in(screen, tex), board])
	for p: String in screen.board_frame.get_overlay().layout_problems():
		out.append("%s: overlay %s" % [where, p])
	# (P3-J — R-β B5) 실패 패널 높이 상한(WF-08 Regular 200 · Compact 176, U-UX-19) — 머리말·단추가 그보다 크면(큰 글자·xx) 그만큼만
	var fp: FailurePanel = screen.board_frame.get_overlay().failure_panel
	if fp.visible:
		var cap: float = maxf(float(BoardOverlay.FAILURE_MAX_H[screen.get_layout_mode()]), fp.fixed_height() + fp.min_body_height())
		if fp.size.y > cap + EPS:
			out.append("%s: failure panel %.0f px tall > cap %.0f" % [where, fp.size.y, cap])
	for bar: Control in [screen.top_bar, screen.control_bar]:
		var br: Rect2 = rect_in(screen, bar).grow(EPS)
		for c: Control in visible_descendants(bar):
			if not br.encloses(rect_in(screen, c)):
				out.append("%s: %s/%s %s leaves its bar %s" % [where, bar.name, c.name, rect_in(screen, c), br])
	return out


## D-059 ①: 이 줄이 "xx · Compact · 제어 바" 보고 줄인가(그 밖은 모두 실패로 남는다)
static func is_xx_compact_bar_line(line: String, lang: String, mode: String) -> bool:
	return lang == "xx" and mode == "compact" and (line.contains(": ControlBar/") or line.contains(": ControlBar:"))


## 문제 줄 → {fail: [...], report: [...]}
static func split_problems(lines: PackedStringArray, lang: String, mode: String) -> Dictionary:
	var fail: Array = []
	var report: Array = []
	for l: String in lines:
		if is_xx_compact_bar_line(l, lang, mode):
			report.append(l)
		else:
			fail.append(l)
	return {"fail": fail, "report": report}


## 보고 줄 출력(판정 아님 — 개수와 앞 몇 줄)
static func print_reports(test_id: String, reports: Array) -> void:
	print("%s_REPORT %s: %d lines" % [test_id, XX_STRESS_NOTE, reports.size()])
	for l: Variant in reports.slice(0, 12):
		print("%s_REPORT_LINE %s" % [test_id, String(l)])


## 실패 줄 요약(앞 40줄 + 전체 수). 환경 변수 BOKO_UI_DEBUG가 있으면 전부 출력(진단)
static func summary(problems: Array) -> String:
	return "%d problems (first 40):\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 40)))]


static func report_problems(problems: Array) -> void:
	if OS.has_environment("BOKO_UI_DEBUG") and not problems.is_empty():
		print("UI_PROBLEMS_BEGIN\n%s\nUI_PROBLEMS_END" % "\n".join(PackedStringArray(problems)))


static func visible_descendants(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c: Node in n.get_children():
			if c is CanvasItem and not (c as CanvasItem).is_visible_in_tree():
				continue
			if c is Control:
				out.append(c as Control)
			stack.append(c)
	return out


## 조합 순회(창 × 배율 × 언어 × 글자 크기) — visit(where, screen, lang) 를 상태마다
static func run_matrix(sh: ShellFixture, screen: CodingEditorScreen, states: Array[String], visit: Callable,
		windows: Array[Vector2i] = WINDOWS) -> int:
	var n: int = 0
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for text_size: String in TEXT_SIZES:
		sh.ui().apply_text_size(text_size)
		for lang: String in LANGS:
			sh.services.localization.set_locale(lang)
			await sh.frames(1)
			for win: Vector2i in windows:
				for manual: float in UI_SCALES:
					var logical: Vector2 = logical_size(win, manual)
					screen.position = Vector2.ZERO
					screen.size = logical
					for st: String in states:
						drive(screen, st)
						await sh.frames(2)
						var tag: String = "%dx%d@%s/%s/%s/%s" % [win.x, win.y, ("auto" if manual == 0.0 else str(manual)), lang, text_size, st]
						await visit.call(tag, screen, lang)
						n += 1
	sh.services.localization.set_locale("ko")
	sh.ui().apply_text_size("normal")
	return n


# ================================================================== 계획 시험

## @test-id UX-A08
## 퍼즐 비가림: BoardFrame ∩ (ProgramArea ∪ Palette ∪ TopBar ∪ ControlBar) = ∅, 모두 화면 안 — UX-A03과 같은 조합(C-11) × 화면 상태 8
func test_puzzle_board_not_covered() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(3)
	assert_object(screen).is_not_null()
	assert_bool(screen.board_frame.get_overlay().marks.has_projector()).is_true()
	var problems: Array = []
	var reports: Array = []
	var visit := func(where: String, s: CodingEditorScreen, lang: String) -> void:
		var parts: Dictionary = split_problems(cover_problems(s, where), lang, s.get_layout_mode())
		problems.append_array(parts["fail"] as Array)
		reports.append_array(parts["report"] as Array)
	var n: int = await run_matrix(_sh, screen, STATES, visit)
	assert_int(n).is_equal(WINDOWS.size() * UI_SCALES.size() * LANGS.size() * TEXT_SIZES.size() * STATES.size())
	print_reports("UX_A08", reports)
	report_problems(problems)
	assert_array(problems).override_failure_message(summary(problems)).is_empty()


# ================================================================== 계획 ID 없는 확인(화면 동작)

# §4.3·§4.4 정본 수치 그대로(1920×1080 Regular · 1280×720 Compact) + 두 모드 경계(1760×900)
func test_layout_matches_spec_tables() -> void:
	var r: Dictionary = CodingEditorScreen.compute_layout(Vector2(1920, 1080))
	assert_str(String(r["mode"])).is_equal("regular")
	assert_that(r["board"]).is_equal(Rect2(16, 104, 1008, 848))
	assert_that(r["program"]).is_equal(Rect2(1040, 104, 576, 848))
	assert_that(r["palette"]).is_equal(Rect2(1632, 104, 272, 848))
	assert_that(r["control_bar"]).is_equal(Rect2(0, 968, 1920, 112))
	var c: Dictionary = CodingEditorScreen.compute_layout(Vector2(1280, 720))
	assert_str(String(c["mode"])).is_equal("compact")
	assert_that(c["board"]).is_equal(Rect2(12, 84, 608, 536))
	assert_that(c["program"]).is_equal(Rect2(632, 84, 424, 536))
	assert_that(c["palette"]).is_equal(Rect2(1068, 84, 200, 536))
	assert_that(c["control_bar"]).is_equal(Rect2(0, 632, 1280, 88))
	# §4.5 표의 다른 해상도(BoardFrame 너비·Program·Palette)
	assert_that((CodingEditorScreen.compute_layout(Vector2(2560, 1080))["board"] as Rect2).size).is_equal(Vector2(1456, 848))
	assert_that((CodingEditorScreen.compute_layout(Vector2(1366, 768))["board"] as Rect2).size).is_equal(Vector2(654, 584))
	assert_str(String(CodingEditorScreen.compute_layout(Vector2(1760, 900))["mode"])).is_equal("regular")
	assert_str(String(CodingEditorScreen.compute_layout(Vector2(1759, 900))["mode"])).is_equal("compact")
	assert_str(String(CodingEditorScreen.compute_layout(Vector2(1760, 899))["mode"])).is_equal("compact")


# D-059 ① 예외가 좁은지: xx·Compact·제어 바 줄만 보고 줄 — ko·en, Regular, 다른 요소는 그대로 실패. 실제로 일부러 만든 ko 제어 바 넘침(좁은 화면)도 실패로 남는다
func test_xx_exemption_is_narrow() -> void:
	var bar_line := "1280x720@auto/xx/large/failed: ControlBar/Hint [P: (1300, 644)] leaves its bar"
	var chip_line := "1280x720/xx/normal: ControlBar: a label does not fit or the status chip is too narrow (compact)"
	assert_bool(is_xx_compact_bar_line(bar_line, "xx", "compact")).is_true()
	assert_bool(is_xx_compact_bar_line(chip_line, "xx", "compact")).is_true()
	assert_bool(is_xx_compact_bar_line(bar_line, "ko", "compact")).is_false()
	assert_bool(is_xx_compact_bar_line(bar_line, "en", "compact")).is_false()
	assert_bool(is_xx_compact_bar_line(bar_line, "xx", "regular")).is_false()
	assert_bool(is_xx_compact_bar_line("w: TopBar/Guide leaves its bar", "xx", "compact")).is_false()
	assert_bool(is_xx_compact_bar_line("w: overlay FailurePanel leaves the board frame", "xx", "compact")).is_false()
	assert_bool(is_xx_compact_bar_line("w: BoardFrame is covered by ControlBar", "xx", "compact")).is_false()
	# 실제 화면: ko로 제어 바가 넘치게(논리 너비 1000 — 지원 밖 크기로 일부러) 만들면 실패 줄이 남는다
	_sh = ShellFixture.new()
	await _sh.open(self)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(2)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.size = Vector2(1000, 720)
	drive(screen, "failed")
	await _sh.frames(2)
	var lines: PackedStringArray = cover_problems(screen, "1000x720/ko/failed")
	lines.append_array(screen.layout_problems())
	var parts: Dictionary = split_problems(lines, "ko", screen.get_layout_mode())
	assert_array(parts["fail"] as Array).is_not_empty()
	assert_array(parts["report"] as Array).is_empty()
	var as_xx: Dictionary = split_problems(lines, "xx", screen.get_layout_mode())
	assert_array(as_xx["report"] as Array).is_not_empty()


# §6.1 제어 바 상태 표(행마다 버튼 활성·글·의도)
func test_control_bar_state_table() -> void:
	var m: Dictionary = ControlBar.model_for(ControlBar.UiState.READY)
	assert_bool(m["run_enabled"]).is_true()
	assert_bool(m["stop_enabled"]).is_false()
	assert_bool(m["reset_enabled"]).is_false()                 # IDLE의 처음 자리로는 화면에서 비활성
	assert_bool(m["edit_locked"]).is_false()
	m = ControlBar.model_for(ControlBar.UiState.READY, true)    # 빈 프로그램 — 실행·한 단계 비활성 + 안내
	assert_bool(m["run_enabled"]).is_false()
	assert_bool(m["step_enabled"]).is_false()
	assert_str(String(m["status_key"])).is_equal("core.ui.status.need_blocks")
	m = ControlBar.model_for(ControlBar.UiState.RUNNING)
	assert_bool(m["run_enabled"]).is_false()
	assert_bool(m["run_pressed_look"]).is_true()
	assert_bool(m["step_enabled"] and m["stop_enabled"] and m["reset_enabled"] and m["edit_locked"]).is_true()
	m = ControlBar.model_for(ControlBar.UiState.STEP_MODE)
	assert_str(String(m["run_intent"])).is_equal("continue")
	assert_bool(m["step_enabled"]).is_true()
	m = ControlBar.model_for(ControlBar.UiState.STEP_BUSY)
	assert_bool(m["step_enabled"]).is_false()
	assert_bool(m["step_pressed_look"]).is_true()
	assert_bool(m["run_enabled"]).is_true()
	m = ControlBar.model_for(ControlBar.UiState.ENDING, false, true)
	assert_bool(m["run_enabled"] or m["step_enabled"]).is_false()
	assert_str(String(m["stop_intent"])).is_equal("skip")
	assert_str(String(m["status_key"])).is_equal("core.ui.status.success")
	for s: ControlBar.UiState in [ControlBar.UiState.STOPPED, ControlBar.UiState.FAILED]:
		m = ControlBar.model_for(s)
		assert_str(String(m["run_intent"])).is_equal("restart")
		assert_bool(m["stop_enabled"]).is_false()
		assert_bool(m["reset_enabled"] and m["step_enabled"]).is_true()
		assert_bool(m["edit_locked"]).is_false()
	m = ControlBar.model_for(ControlBar.UiState.EXPLORED)
	assert_str(String(m["run_intent"])).is_equal("run")
	assert_bool(m["reset_enabled"]).is_true()
	assert_str(String(m["status_key"])).is_equal("core.ui.status.exploring")
	assert_bool(ControlBar.model_for(ControlBar.UiState.CLOSED)["visible"]).is_false()
	# 컨트롤러 상태 → 화면 상태(WAITING은 진행 모드와 같게)
	assert_int(ControlBar.ui_state_of(ExecutionController.State.WAITING_PRESENTATION, false)).is_equal(ControlBar.UiState.RUNNING)
	assert_int(ControlBar.ui_state_of(ExecutionController.State.WAITING_PRESENTATION, true)).is_equal(ControlBar.UiState.STEP_BUSY)
	assert_int(ControlBar.ui_state_of(ExecutionController.State.PAUSED)).is_equal(ControlBar.UiState.STEP_MODE)
	assert_int(ControlBar.ui_state_of(ExecutionController.State.CLOSED)).is_equal(ControlBar.UiState.CLOSED)


# 실제 셸에서 화면: 주 행동 = RunButton 하나, 제어 바 단축키(program_* — F5~F8·F1)는 화면이 맨 위일 때만, 모달 아래에서는 꺼짐.
# 버튼 툴팁에 단축키(§6.1), 단축키가 비활성 버튼은 누르지 않는다.
func test_shortcuts_follow_ui_top_and_state() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(3)
	var bar: ControlBar = screen.control_bar
	for a: StringName in ControlBar.ACTIONS.values():
		assert_bool(InputMap.has_action(a)).override_failure_message("InputMap has no %s (project.godot — ADR-0026)" % a).is_true()
	assert_bool(bar.are_shortcuts_active()).is_true()
	assert_object(bar.run_button.shortcut).is_not_null()
	var got: Array[StringName] = []
	bar.run_pressed.connect(func(intent: StringName) -> void: got.append(intent))
	bar.show_state(ControlBar.UiState.READY, false)
	# 실제 키 이벤트(InputMap의 program_run 첫 이벤트 = F5 — 단축키 입력은 키 이벤트로만 온다)
	var ev := (InputMap.action_get_events(&"program_run")[0] as InputEventKey).duplicate() as InputEventKey
	ev.pressed = true
	Input.parse_input_event(ev)
	await _sh.frames(2)
	assert_array(got).contains_exactly([&"run"])
	# 실행 중: 실행 버튼은 비활성 — F5가 아무것도 하지 않는다
	bar.show_state(ControlBar.UiState.RUNNING, false)
	Input.parse_input_event(ev)
	await _sh.frames(2)
	assert_array(got).has_size(1)
	# 모달(일시정지 메뉴)이 위에 오면 단축키를 뗀다
	_sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	await _sh.frames(2)
	assert_bool(bar.are_shortcuts_active()).is_false()
	assert_object(bar.run_button.shortcut).is_null()
	assert_int(screen.board_frame.get_update_mode()).is_equal(SubViewport.UPDATE_DISABLED)   # 모달 아래 = SV-2 멈춤
	_sh.ui().close_modal()
	await _sh.frames(2)
	assert_bool(bar.are_shortcuts_active()).is_true()


# 속도 토글 0.5 → 1 → 2 → 0.5(§6.5) + 설정 저장 · 움직임 줄이기 설정을 제어 바·오버레이가 따른다
func test_speed_toggle_and_reduce_motion() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(2)
	var bar: ControlBar = screen.control_bar
	assert_float(bar.get_speed()).is_equal(1.0)
	var seen: Array[float] = []
	for i: int in range(3):
		bar.speed_button.pressed.emit()
		seen.append(bar.get_speed())
	assert_array(seen).is_equal([2.0, 0.5, 1.0])
	assert_float(float(_sh.services.settings.get_settings().get_value("gameplay", "execution_speed"))).is_equal(1.0)
	bar.speed_button.pressed.emit()
	assert_float(float(_sh.services.settings.get_settings().get_value("gameplay", "execution_speed"))).is_equal(2.0)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	await _sh.frames(1)
	# 움직임 줄이기: 실행 버튼 흔들림 대신 깜빡임(위치가 그대로)
	var x0: float = bar.run_button.position.x
	bar.shake_run()
	await _sh.frames(3)
	assert_float(bar.run_button.position.x).is_equal(x0)
	bar.glow_hint(true)
	assert_float(bar.hint_button.scale.x).is_equal(1.0)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	bar.glow_hint(false)


# 같은 실패 2회 = 짧은 한 줄(core.ui.fail.repeat) + 힌트·한 단계 강조, 3회 = 힌트 1단계 미리 보기 · 다른 실패는 1부터(§6.8)
func test_failure_panel_repeat_and_fold() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(3)
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var dbg := ExecutionDebugger.new()
	overlay.show_failure(dbg.explain(_failure(Vector2i(4, 1))))
	assert_int(overlay.get_failure_repeat()).is_equal(1)
	assert_bool(overlay.failure_panel.is_repeat_line_shown()).is_false()
	overlay.show_failure(dbg.explain(_failure(Vector2i(4, 1))))
	assert_int(overlay.get_failure_repeat()).is_equal(2)
	assert_bool(overlay.failure_panel.is_repeat_line_shown()).is_true()
	assert_str(String(overlay.failure_panel.hint_button.theme_type_variation)).is_equal("SelectedButton")
	overlay.show_failure(dbg.explain(_failure(Vector2i(4, 1))))
	assert_bool(overlay.failure_panel.is_hint_preview_shown()).is_true()
	overlay.show_failure(dbg.explain(_failure(Vector2i(5, 1))))      # 다른 칸 = 새로
	assert_int(overlay.get_failure_repeat()).is_equal(1)
	# ✓ 고쳐 볼게 → 칩, 칩 → 다시 펼침, 힌트 카드가 열리면 접힘
	overlay.failure_panel.fold_button.pressed.emit()
	assert_bool(overlay.failure_panel.visible).is_false()
	assert_bool(overlay.failure_chip.visible).is_true()
	overlay.failure_chip.pressed.emit()
	assert_bool(overlay.failure_panel.visible).is_true()
	overlay.show_hint(1, 3, SAMPLE_NS + ".stage.hint.1")
	assert_bool(overlay.failure_panel.visible).is_false()
	assert_bool(overlay.hint_card.visible).is_true()
	await _sh.frames(2)
	assert_array(Array(overlay.layout_problems())).is_empty()
