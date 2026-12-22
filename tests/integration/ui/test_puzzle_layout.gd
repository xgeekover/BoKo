extends GdUnitTestSuite
## 퍼즐 화면 배치 headless(P3-V, C6): **UX-A08** `test_puzzle_board_not_covered`(UI_UX_SPEC §11.2 · §4.2~§4.6 · REQ-UI-021 · D-055 OD-13 나란히)
##   + 계획 ID 없는 화면 확인(제어 바 상태 표 §6.1 · 단축키 · 오버레이 자리 · 실행 연결).
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1, VR-4 · P5-I — 4월드)**: 원형 입력 = **등록된 모든 월드의 스테이지**(P4 = 실제 W1 12 · P5 = 출시 4개 44 —
##   res://modules 열거, W4 함수 영역·변수 띠·잠긴 시작 블록이 처음 실제 퍼즐로)(실제 모듈 루트 res://modules → 셸 부팅의
##   모듈 등록 → WorldRegistry.list_stages — 공개 경로, 실제 모듈 문장 ko·en + 그 en의 의사 로케일 xx) × 화면 상태 8(준비·실행·한 단계·실패(위/아래
##   가장자리·3회째)·힌트(그 스테이지의 실제 힌트 2단계 키)·경고·둘러보기·성공 배너 — 칸은 그 보드 안, 화면 공개 API) × C-11 조합 +
##   **보상 미리보기 자리**: 상단 바 RewardPreview(보이면 BoardFrame과 겹치지 않고 상단 바 안 — 지금은 자리 없음, P4-R N-R04 "미션 패널에서 봄") ·
##   미션 패널 보상 줄(퍼즐 📜 실제 누름 → mission_panel 다시 보기 모달 × 창 Compact 1280×720·Regular 1920×1080 × 언어 3 × 글자 크기 2 — 보상 줄이
##   카드·화면 안, 닫으면 퍼즐 화면이 맨 위이고 BoardFrame 위에 남는 것 0. 모달은 열려 있는 동안 보드를 덮는 것이 설계 — WF-07 "배경 50% 어둡게").
##   미션 패널의 다른 요소(카드 틀·단추)가 화면 밖이면 UX-A08 판정 밖 → 보고 줄 `UX_A08_MISSION_PANEL_LINE`(숨기지 않음 — 모달 배치 = UX-A03·P4-R 몫).
##   계획 ID 없는 보조 `test_puzzle_board_not_covered_sample_8x8` = 예전 변형 입력(BoardFixtures 8×8 견본 — W1 보드 한도 8×8 · 구름 발판, 견본 이름
##   카탈로그 p3v_sample)을 그대로 남겨 W1 보드(최대 7×6)로는 볼 수 없는 경계를 계속 본다(판정 축소 없음).
## 조합(**P7-R — REQ-TEST-026 v0.7.29 계약**, Queen D-127 Q-PA7-5): 창 = PERFORMANCE_PLAN §9 해상도 15(MATRIX_WINDOWS) × UI 배율(자동 · 수동 1.25 · 1.5 —
##   실제 = max(자동, 수동), D-036) → **같은 논리 화면(크기 · 실제 배율)은 한 번만**(logical_matrix — 45 → 23, 뺀 조합과 대표를 결과 줄
##   UX_A08_LOGICAL_SKIP에 함께) × 언어(ko·en·xx) × 글자 크기(normal·large). 월드마다 진행 줄 UX_A08_PROGRESS(UTC 시각 · 지난 초).
##   예전 조합(Queen D-056 C-11 — 창 7 WINDOWS: 1280×720 + 종횡비마다 2)은 계획 ID 없는 다른 시험이 run_matrix로 그대로 쓴다.
##   headless 창은 1280×720 고정이라 논리 화면은 §4.2 식(창 ÷ (기준 배율 × UI 배율))으로 계산해 화면 노드 크기로 준다(사각형 계산 — U-UX-12).
## **D-059 ①(Queen — 좁은 예외)**: 의사 로케일 xx × Compact(논리 너비 < 1760)의 **제어 바(상태·경고 칩 포함) 넘침 줄만** 실패가 아니라
##   "사람 확인 요청 — xx 길이 스트레스" 보고 줄(개수와 함께 출력)로 센다. xx의 Regular, ko·en 모든 조합, 다른 모든 요소는 그대로 실패 —
##   예외가 그 밖을 숨기지 못하는지 test_xx_exemption_is_narrow가 확인한다(일부러 만든 ko 넘침은 실패).
## **(P8-J — BUG-0112)** ⑥ 퍼즐 화면에서 누를 수 있는 것은 모두 64×64 이상(편집기 보조 48), 보드 위 누를 것끼리 간격 ≥ 12 — 모든 스테이지에서(press_size_problems).
##   세션에 엔진을 붙여 구름 발판의 박자 칩 · 구슬도 나온다(stage_session). 결과 줄 UX_A08_BOARD_TARGETS = 보드 위에서 실제로 잰 것
## 판정: ① BoardFrame ∩ (TopBar ∪ ControlBar ∪ ProgramArea ∪ Palette ∪ 편집기) = ∅ ② 모두 논리 화면 안 ③ BoardFrame = §4.2 식의 칸, 3D 그림
##   (BoardTexture)은 BoardFrame 사각형 그대로 ④ 오버레이 표시(실패 패널·힌트 카드·칩·카메라 단추·말풍선·배너)는 모두 BoardFrame 안, 서로 겹치지 않음
##   ⑤ 상단 바·제어 바의 보이는 자식은 그 바 사각형 안(바가 3D를 덮지 않는다).
## **실물**: 셸(App.boot·UIManager·실제 테마(글자 크기 교체 포함)·글꼴·Core 카탈로그·의사 로케일 xx)·CodingEditorScreen·BoardFrame·BoardOverlay·
##   PuzzleStage(실제 BoardPresenter·카메라 — 투영)·ExecutionDebugger.explain(실패·경고 설명) · (UX-A08) 실제 W1 모듈(ResModuleSource("res://modules") —
##   StageDefinition·BoardSimulation(실제 MechanicRegistry)·★3 기준 해답 프로그램·모듈 문장)·실제 mission_panel 모달. **대역**: TestServices(ShellFixture
##   기본)·RecordingRig(리그) · 보조 시험의 BoardFixtures 견본 스테이지.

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
## (P7-R — REQ-TEST-026 v0.7.29 계약) PERFORMANCE_PLAN §9 해상도 매트릭스 15(표 순서 그대로 — 16:9 6 · 16:10 4 · 21:9 2 · 32:9 · 4:3 · 5:4).
## UX-A08(headless)은 같은 논리 화면을 한 번만(logical_matrix), UX-A03(창)은 15 모두
const MATRIX_WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080),
		Vector2i(2560, 1440), Vector2i(3840, 2160), Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1920, 1200), Vector2i(2560, 1600),
		Vector2i(2560, 1080), Vector2i(3440, 1440), Vector2i(3840, 1080), Vector2i(1600, 1200), Vector2i(1280, 1024)]
const UI_SCALES: Array[float] = [0.0, 1.25, 1.5]            # 0 = 자동
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const STATES: Array[String] = ["ready", "running", "step", "failed", "failed_again", "hint", "explore", "success"]
const EPS: float = 0.5
const XX_STRESS_NOTE: String = "사람 확인 요청 — xx 길이 스트레스(D-059)"
## (P4-I2 — 원형) 실제 W1 모듈 루트 · 월드 · 스테이지 수(GAME_DESIGN W1 12 — PLAN 부록 B-1 원형 입력)
const W1_ROOT: String = "res://modules"
const W1_ID: StringName = &"adventure_island"
const W1_STAGE_COUNT: int = 12
## 미션 패널(📜 다시 보기) 보상 줄 확인 창 — Compact · Regular(UIManager.window_size_override — D-036 배율)
const MISSION_WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const Keys = preload("res://tests/integration/ui/test_puzzle_translation_keys.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")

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
	var session := StageSession.new(st, &"p3v_sample", prog, world, null, 1)
	session.attach_engine(null, BoardFixtures.core_mechanics(), null, null)      # 아래 stage_session과 같은 까닭(구름 리듬 → 박자 칩)
	return session


## 화면을 열고 3D(PuzzleStage — SceneManager가 하는 것처럼 get_3d_host() 안에) 붙인다.
## (P4-FP RB-03 — Q-R1 되돌림, Queen D-086) 안내는 본 기록만으로 뜬다 — 이 도우미로 여는 화면 시험은 "그 블록·안내를 이미 본 아이"라 화면을 열기 전에
## 제품이 안내를 닫을 때 남기는 같은 기록(ProgressionService.mark_seen)을 남긴다(안내 자체는 P4 코치 시험이 본다)
static func open_screen(sh: ShellFixture, session: StageSession) -> CodingEditorScreen:
	mark_guides_seen(sh, session)
	var screen := sh.ui().push(&"coding_editor", {"session": session}) as CodingEditorScreen
	var stage := (load("res://presentation/puzzle/puzzle_stage.tscn") as PackedScene).instantiate() as PuzzleStage
	stage.setup(sh.services, {"session": session, "rig": RecordingRig.new()})
	screen.get_3d_host().add_child(stage)
	stage.get_camera_rig().skip_intro()        # 시작 소개(1.2 s)를 건너뛰어 보드 전체 시점으로(재는 값이 소개 중 시점에 흔들리지 않게)
	return screen


## 그 세션의 안내를 이미 본 아이: 팔레트 블록 전부 · "tutorial:<stage_id>" · 한 단계 첫 말풍선(저장 ui_state — 저장이 없으면 아무것도 안 함)
static func mark_guides_seen(sh: ShellFixture, session: StageSession) -> void:
	var prog: ProgressionService = sh.services.progression
	if prog == null or session == null or session.stage == null:
		return
	var pal: PaletteSpec = session.get_palette()
	if pal != null:
		for b: StringName in pal.blocks:
			prog.mark_seen(&"block", b)
	prog.mark_seen(&"tip", TutorialDirector.seen_id(session.stage.stage_id))
	prog.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)


## §4.2: 창 W×H · UI 배율 수동 값(0 = 자동) → 논리 화면. 실제 배율 = max(자동, 수동)(D-036)
static func logical_size(window: Vector2i, manual: float) -> Vector2:
	var win := Vector2(window)
	var base: float = minf(win.x / UIManager.BASE_SIZE.x, win.y / UIManager.BASE_SIZE.y)
	var s: float = maxf(UIManager.auto_scale_for(win), manual)
	return win / (base * s)


## 조합 이름(결과 줄 · 문제 줄의 머리) — 예 "2560x1440@auto" · "1920x1080@1.25"
static func combo_tag(win: Vector2i, manual: float) -> String:
	return "%dx%d@%s" % [win.x, win.y, ("auto" if manual == 0.0 else str(manual))]


## (P7-R — TEST_PLAN §6.2 REQ-TEST-026 v0.7.29 "같은 논리 화면 크기는 한 번만") 창 × UI 배율 → 논리 화면이 같은 조합을 뺀다. headless 몸통(run_combos)은
## 화면 노드 크기 = 논리 화면만 주고 재므로, 논리 크기와 실제 배율 max(자동, 수동)이 같으면 같은 배치다(실제 창 크기는 쓰지 않는다).
## 열쇠 = 논리 크기(0.01 px 반올림) + 실제 배율(0.001). 대표 = 창 목록 · 배율 차례로 먼저 나온 조합.
## → {"runs": [{win, manual, logical, scale, tag}], "skipped": [{win, manual, logical, scale, tag, same_as(대표 tag)}]}
static func logical_matrix(windows: Array[Vector2i] = MATRIX_WINDOWS, scales: Array[float] = UI_SCALES) -> Dictionary:
	var runs: Array[Dictionary] = []
	var skipped: Array[Dictionary] = []
	var first: Dictionary = {}                   # 열쇠 → 대표 tag
	for win: Vector2i in windows:
		for manual: float in scales:
			var logical: Vector2 = logical_size(win, manual)
			var s: float = maxf(UIManager.auto_scale_for(Vector2(win)), manual)
			var key: String = "%d:%d:%d" % [roundi(logical.x * 100.0), roundi(logical.y * 100.0), roundi(s * 1000.0)]
			var c: Dictionary = {"win": win, "manual": manual, "logical": logical, "scale": s, "tag": combo_tag(win, manual)}
			if first.has(key):
				c["same_as"] = first[key]
				skipped.append(c)
			else:
				first[key] = c["tag"]
				runs.append(c)
	return {"runs": runs, "skipped": skipped}


## 결과 줄(판정 아님): 돈 조합 · 뺀 조합과 그 대표(TEST_PLAN §6.2 REQ-TEST-026 — "뺀 해상도와 대표 해상도를 결과 줄에 함께")
static func print_logical_matrix(test_id: String, m: Dictionary, windows: int, scales: int) -> void:
	var runs: Array = m["runs"]
	var skipped: Array = m["skipped"]
	print("%s_LOGICAL runs=%d skipped=%d of %d (windows %d x UI scales %d)" % [test_id, runs.size(), skipped.size(), windows * scales, windows, scales])
	for c: Variant in runs:
		var d: Dictionary = c
		print("%s_LOGICAL_RUN %s logical=%s scale=%.3f" % [test_id, d["tag"], _wh(d["logical"] as Vector2), float(d["scale"])])
	for c: Variant in skipped:
		var d: Dictionary = c
		print("%s_LOGICAL_SKIP %s = %s logical=%s scale=%.3f" % [test_id, d["tag"], d["same_as"], _wh(d["logical"] as Vector2), float(d["scale"])])


static func _wh(v: Vector2) -> String:
	return "%sx%s" % [String.num(v.x, 2), String.num(v.y, 2)]


## 화면 상태를 만들 칸·힌트(견본 8×8 — 예전 값 그대로. UX-A03 창 시험·머리줄 시험이 인수 없이 부른다)
static func sample_ctx() -> Dictionary:
	return {"path": [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5)], "actor": Vector2i(3, 5), "warn": Vector2i(4, 5),
			"step": Vector2i(2, 5), "fail_top": Vector2i(4, 1), "fail_bottom": Vector2i(6, 7), "hint_fail": Vector2i(6, 5),
			"hint_key": SAMPLE_NS + ".stage.hint.2", "hint_cells": [Vector2i(4, 2)], "hint_max": 3}


## (P4-I2 — 원형) 실제 스테이지의 칸·힌트: 보드 크기(BoardView — 실제 보드) 안의 같은 꼴 자리(실행 길 = 맨 아래 줄 왼쪽부터 4칸까지 ·
## 처음 실패 = 맨 위 줄 가운데(패널 아래 가장자리) · 3회째 = 맨 아래 줄 오른쪽(패널 위) · 힌트 = 그 스테이지 hints의 2단계 키·강조 칸(없으면 가운데))
static func stage_ctx(board: Vector2i, st: StageDefinition) -> Dictionary:
	var w: int = maxi(1, board.x)
	var h: int = maxi(1, board.y)
	var row: int = h - 1
	var path: Array = []
	for x: int in range(mini(4, w)):
		path.append(Vector2i(x, row))
	var hints: Array = st.to_dict().get("hints", []) as Array
	var key: String = ""
	var cells: Array = []
	for hd: Variant in hints:
		var d: Dictionary = hd if typeof(hd) == TYPE_DICTIONARY else {}
		if int(d.get("level", 0)) == 2:
			key = String(d.get("text_key", ""))
			for c: Variant in (d.get("highlight_cells", []) as Array):
				var a: Array = c if typeof(c) == TYPE_ARRAY else []
				if a.size() >= 2:
					cells.append(Vector2i(int(a[0]), int(a[1])))
	if cells.is_empty():
		cells.append(Vector2i(w / 2, h / 2))
	return {"path": path, "actor": path[path.size() - 1], "warn": Vector2i(mini(4, w - 1), row), "step": Vector2i(mini(2, w - 1), row),
			"fail_top": Vector2i(w / 2, 0), "fail_bottom": Vector2i(maxi(0, w - 2), row), "hint_fail": Vector2i(maxi(0, w - 2), maxi(0, h - 2)),
			"hint_key": key, "hint_cells": cells, "hint_max": maxi(1, hints.size())}


static func _cells(v: Variant) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Variant in (v as Array):
		out.append(c as Vector2i)
	return out


## 상태를 화면 공개 API로 만든다(칸·힌트 = ctx — 비면 견본 8×8 값). 실행 흐름 자체는 ES·IT 시험·screen_tour가 본다
static func drive(screen: CodingEditorScreen, state: String, ctx: Dictionary = {}) -> void:
	var cx: Dictionary = sample_ctx() if ctx.is_empty() else ctx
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
			overlay.show_path(_cells(cx["path"]))
			overlay.set_actor_cell(cx["actor"] as Vector2i)
			overlay.show_warning(dbg.explain(_warning(cx["warn"] as Vector2i)))
		"step":
			bar.show_state(ControlBar.UiState.STEP_MODE, false)
			bar.set_counter(3)
			bar.set_detail("core.ui.event.item_collected")
			var info := StepInfo.new()
			info.tick = 4
			info.actor = {"cell": cx["step"] as Vector2i, "inventory": {"gem": 2, "key": 1}, "resources": {"fuel": 3}}
			overlay.show_step_info(info)
		"failed", "failed_again":
			bar.show_state(ControlBar.UiState.FAILED, false)
			bar.set_warning_count(2)
			# 처음 실패 = 위쪽 칸(패널은 아래 가장자리) · 같은 실패 3회째 = 아래쪽 칸(패널은 위 — 카메라 줄 아래, 힌트 1단계 미리 보기)
			var again: bool = state == "failed_again"
			overlay.reset_failure_streak()
			for i: int in range(3 if again else 1):
				overlay.show_failure(dbg.explain(_failure((cx["fail_bottom"] if again else cx["fail_top"]) as Vector2i)))
		"hint":
			bar.show_state(ControlBar.UiState.STOPPED, false)
			overlay.show_failure(dbg.explain(_failure(cx["hint_fail"] as Vector2i)))
			overlay.show_hint(2, int(cx["hint_max"]), String(cx["hint_key"]), _cells(cx["hint_cells"]))
		"explore":
			bar.show_state(ControlBar.UiState.EXPLORED, false)
			overlay.show_banner("core.ui.banner.explore")
		"success":
			bar.show_state(ControlBar.UiState.ENDING, false, true)
			screen.show_success_line()                              # (P8-J) 그 스테이지의 성공 말풍선 — 말이 없는 견본 8×8은 예전 배너


static func _failure(cell: Vector2i) -> FailureInfo:
	var f := FailureInfo.new()
	f.code = FailureCodes.FELL_VOID
	f.terminal = true
	f.message_key = FailureCodes.message_key(f.code)
	f.hint_key = FailureCodes.hint_key(f.code)
	f.cell = cell
	return f


static func _warning(cell: Vector2i = Vector2i(4, 5)) -> FailureInfo:
	var f := FailureInfo.new()
	f.code = FailureCodes.BLOCKED
	f.terminal = false
	f.message_key = "core.warn.blocked.wall"
	f.cell = cell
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
	out.append_array(press_size_problems(screen, where))
	return out


## (P8-J — BUG-0112) **퍼즐 화면에서 누를 수 있는 것은 모두 누를 만큼 크다**(UX-R05 — 64, 편집기 보조 48. 판정 = UX-A01과 같은 도구 ui_check.gd). UX-A01은 화면 순회가
## 여는 스테이지(W1 s01)만 재므로 **어떤 스테이지에만 나오는 것**(구름 발판의 박자 칩 등)을 못 보고, 이 시험은 자리 · 겹침만 봤다 — 그래서 94×44 칩이 둘 다 통과했다.
## 넘기는 영역에 일부만 보이는 것은 넘긴 뒤 크기로 잰다. 보드 위(BoardOverlay)의 누를 것끼리는 간격 · 겹침(UX-R06)도 본다 — 실패 패널 · 칩 · 카메라 단추가 상태마다 자리를 바꾼다
static func press_size_problems(screen: CodingEditorScreen, where: String) -> PackedStringArray:
	var out: PackedStringArray = UiCheck.min_size_problems(UiCheck.hit_controls(screen), screen, where, {}, true)
	out.append_array(UiCheck.spacing_problems(UiCheck.hit_controls(screen.board_frame), screen, where, {}))
	return out


## D-059 ①: 이 줄이 "xx · Compact · 제어 바" 보고 줄인가(그 밖은 모두 실패로 남는다)
static func is_xx_compact_bar_line(line: String, lang: String, mode: String) -> bool:
	return lang == "xx" and mode == "compact" and (line.contains(": ControlBar/") or line.contains(": ControlBar:"))


## (P8-J) xx · Compact에서 프로그램 영역 머리줄 · 넘김 띠가 영역보다 넓어 끝 단추가 잘리는 줄인가(W4 변수 띠가 있는 s05 ~ s08 — 이 판정이 생기며 처음 보인 것). D-059 ①과 같은
## 까닭(의사 로케일 길이 · 좁은 화면)이라 보고 줄로 센다. 좁게: xx · Compact · 그 두 줄의 **크기** 줄만 — ko · en은 실패
static func is_xx_compact_header_line(line: String, lang: String, mode: String) -> bool:
	return lang == "xx" and mode == "compact" and line.contains(" hit area ") \
			and (line.contains(": BlockEditor/Columns/ProgramAreaView/Column/Header/") or line.contains(": BlockEditor/Columns/ProgramAreaView/Column/ScrollBand/"))


## 문제 줄 → {fail: [...], report: [...]}
static func split_problems(lines: PackedStringArray, lang: String, mode: String) -> Dictionary:
	var fail: Array = []
	var report: Array = []
	for l: String in lines:
		if is_xx_compact_bar_line(l, lang, mode) or is_xx_compact_header_line(l, lang, mode):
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


## 조합 순회(창 × 배율 × 언어 × 글자 크기 — 중복 제거 없음, C-11 창 7이 기본) — visit(where, screen, lang) 를 상태마다. ctx = drive의 칸·힌트(비면 견본 8×8)
static func run_matrix(sh: ShellFixture, screen: CodingEditorScreen, states: Array[String], visit: Callable,
		windows: Array[Vector2i] = WINDOWS, ctx: Dictionary = {}) -> int:
	var combos: Array[Dictionary] = []
	for win: Vector2i in windows:
		for manual: float in UI_SCALES:
			combos.append({"win": win, "manual": manual, "logical": logical_size(win, manual)})
	return await run_combos(sh, screen, states, visit, combos, ctx)


## (P7-R) 조합 순회 몸통 — 글자 크기 × 언어 × 조합({win, manual, logical} — logical_matrix의 runs 또는 run_matrix가 만든 전부) × 상태.
## 화면 노드 크기 = 그 조합의 논리 화면. 문제 줄 머리 = "<창>@<배율>/<언어>/<글자>/<상태>"(예전과 같은 꼴)
static func run_combos(sh: ShellFixture, screen: CodingEditorScreen, states: Array[String], visit: Callable,
		combos: Array[Dictionary], ctx: Dictionary = {}) -> int:
	var n: int = 0
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for text_size: String in TEXT_SIZES:
		sh.ui().apply_text_size(text_size)
		for lang: String in LANGS:
			sh.services.localization.set_locale(lang)
			await sh.frames(1)
			for c: Dictionary in combos:
				var win: Vector2i = c["win"]
				var manual: float = c["manual"]
				screen.position = Vector2.ZERO
				screen.size = c["logical"] as Vector2
				for st: String in states:
					drive(screen, st, ctx)
					await sh.frames(2)
					var tag: String = "%s/%s/%s/%s" % [combo_tag(win, manual), lang, text_size, st]
					await visit.call(tag, screen, lang)
					n += 1
	sh.services.localization.set_locale("ko")
	sh.ui().apply_text_size("normal")
	return n


## (P7-R — BUG-0096 회귀 감시, 메모 PHASE7_NOTES_R 6 · 10절) 편집기 ◀ ▶ 띠(ProgramAreaView.scroll_band)가 **한 프레임에 BAND_STORM번** 번갈아 켜지면(정상 = 0~2)
## 판정 실패 줄을 하나 남기고 그 화면의 띠 갱신 연결(넘김 칸 resized · 내용 minimum_size_changed → _queue_hscroll)을 끊는다. 끊지 않으면 지연 호출이 한
## 프레임 안에서 끝없이 쌓여 메시지 큐가 넘치고 엔진이 강제 종료한다(signal 11 — 이 시험 · 뒤 시험이 결과 없이 사라진다). 띠를 고치는 것이 아니다(실패 줄이
## 남아 시험은 실패한다). BUG-0096을 고친 뒤(needs_hscroll이 띠를 끈 칸 크기로만 판단)에는 번갈아 켜짐이 없어 아무 일도 하지 않는다 — 다시 걸리면 회귀.
## 결과 = take_band_storm(where)로 꺼내는 실패 줄 · st["max"] 한 프레임 최대
const BAND_STORM: int = 32
static func watch_band_storm(screen: CodingEditorScreen) -> Dictionary:
	var st: Dictionary = {"frame": -1, "n": 0, "max": 0, "trips": 0, "pending": ""}
	var pav: Control = screen.find_child("ProgramAreaView", true, false) as Control
	var band: Control = pav.get("scroll_band") as Control if pav != null else null
	var sc: ScrollContainer = pav.get_node_or_null("Column/Scroll") as ScrollContainer if pav != null else null
	var content: Control = sc.get_node_or_null("Content") as Control if sc != null else null
	if band == null or content == null:
		st["pending"] = "no ProgramAreaView scroll band to watch (ProgramAreaView/Column/Scroll/Content)"
		return st
	band.visibility_changed.connect(func() -> void:
		var f: int = Engine.get_process_frames()
		if f != int(st["frame"]):
			st["frame"] = f
			st["n"] = 0
		st["n"] = int(st["n"]) + 1
		st["max"] = maxi(int(st["max"]), int(st["n"]))
		if int(st["n"]) == BAND_STORM:
			st["trips"] = int(st["trips"]) + 1
			st["pending"] = ("editor scroll band toggled %d times in one frame (endless deferred _update_hscroll — message queue overflow crash) scroll=%s v_bar=%s content_min=%s"
					% [BAND_STORM, sc.size, sc.get_v_scroll_bar().visible, content.get_combined_minimum_size()])
			_cut_band_link(sc, &"resized", pav)
			_cut_band_link(content, &"minimum_size_changed", pav))
	return st


static func _cut_band_link(src: Object, sig: StringName, pav: Object) -> void:
	for con: Dictionary in src.get_signal_connection_list(sig):
		var cb: Callable = con["callable"]
		if cb.get_object() == pav and cb.get_method() == &"_queue_hscroll":
			src.disconnect(sig, cb)


## watch_band_storm이 잡은 것을 실패 줄로 꺼낸다(where = 바로 앞 크기 · 상태 바꿈의 조합 머리)
static func take_band_storm(st: Dictionary, where: String) -> Array:
	if String(st["pending"]).is_empty():
		return []
	var line: String = "%s: %s" % [where, String(st["pending"])]
	st["pending"] = ""
	return [line]


# ------------------------------------------------------------------ (P4-I2 — 원형) 실제 W1 스테이지

## 실제 W1 셸(ShellFixture + 모듈 루트 res://modules — 셸 부팅이 모듈을 등록하고 모듈 문장 ko·en을 번역에 올린다) + 의사 로케일 xx(Core) +
## 모듈 문장 xx(그 모듈 en → PseudoLocale.build — Core xx와 같은 방법, 공개 register_catalog). 읽지 못한 모듈 문장 = problems
static func register_module_pseudo(sh: ShellFixture, root: String, problems: Array) -> void:
	var mods: Dictionary = Keys.load_modules(root, problems)
	for id: Variant in mods.keys():
		var en: Dictionary = (mods[id] as Dictionary).get("en", {})
		var r: Result = sh.services.localization.register_catalog(StringName(String(id)), "xx", PseudoLocale.build(en))
		if not r.ok:
			problems.append("%s xx catalog rejected: %s" % [id, String(r.error.code) if r.error != null else "?"])


## 실제 스테이지 → StageSession(공개 생성자 — StageManager.open_stage와 같은 재료: 실제 BoardSimulation·월드 ID·★3 기준 해답 프로그램(없으면 시작
## 프로그램, 그것도 없으면 빈 프로그램)). 잠금 판정(StageManager)은 지나지 않는다 — 배치 시험이라 진행 저장을 꾸미지 않는다(VR-2).
## (P8-J — BUG-0112) 엔진도 제품처럼 붙인다(attach_engine): 구름 발판의 리듬은 메커닉 표에서 온다(cloud_params) — 붙이지 않은 세션은 "구름 없음"이라
## 박자 칩 · 구슬이 배치 시험에 한 번도 나오지 않았다(그래서 작은 칩을 놓쳤다)
static func stage_session(sh: ShellFixture, st: StageDefinition) -> StageSession:
	var program: Dictionary = st.starter_program
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == 3:
			program = sol.get("program", {}) as Dictionary
			break
	var pm: ProgramModel = ProgramModel.empty()
	if not program.is_empty():
		var pr: Result = ProgramModel.from_dict(program)
		if pr.ok:
			pm = pr.value
	var sim: Result = BoardSimulation.from_stage(st, sh.services.mechanics)
	var world: ProgramWorldPort = sim.value if sim.ok else ScriptedWorld.new()
	var session := StageSession.new(st, sh.services.worlds.get_stage_world_id(st.stage_id), pm, world, null, 1)
	session.attach_engine(sh.services.blocks, sh.services.mechanics, sh.services.clock, sh.services.logger)
	return session


## 상단 바 보상 미리보기(RewardPreview — UI_UX_SPEC §4.3 Regular 192, Compact 숨김): 보이면 BoardFrame과 겹치지 않고 상단 바 안. 보이면 shown[0] += 1
static func reward_preview_problems(screen: CodingEditorScreen, where: String, shown: Array[int]) -> PackedStringArray:
	var out := PackedStringArray()
	var slot: Control = screen.top_bar.reward_slot
	if slot == null or not slot.is_visible_in_tree():
		return out
	shown[0] += 1
	var r: Rect2 = rect_in(screen, slot)
	var board: Rect2 = rect_in(screen, screen.board_frame)
	if overlaps(board, r):
		out.append("%s: RewardPreview %s covers BoardFrame %s" % [where, r, board])
	if not rect_in(screen, screen.top_bar).grow(EPS).encloses(r):
		out.append("%s: RewardPreview %s leaves TopBar %s" % [where, r, rect_in(screen, screen.top_bar)])
	return out


## 퍼즐 📜(실제 누름) → mission_panel 다시 보기 모달. **UX-A08 판정(fail)** = 보상 미리보기 자리: 그 스테이지 다시 보기 · 보상 줄(첫 성공 미리보기 🪙·✨ +
## 최고 별)이 보이고 카드·화면 안 → 닫기(✕ 실제 누름) → 퍼즐 화면이 맨 위로 돌아오고 BoardFrame 위에 남는 것 0(cover_problems — xx·Compact 제어 바
## 줄은 D-059 ① 보고 갈래 그대로). **UX-A08 판정 밖(report — 숨기지 않고 보고 줄)** = 미션 패널의 다른 요소(카드 틀·단추)가 화면 밖: UX-A08 정의는
## "BoardFrame과 퍼즐 요소(ProgramArea·Palette·TopBar·ControlBar)가 모두 화면 안"이라 모달 자체의 배치는 UX-A03(창)·P4-R 배치 시험 몫이다.
## → {fail: Array, report: Array, xx: Array}, checks[0] += 1(모달을 열었을 때)
static func mission_panel_problems(sh: ShellFixture, screen: CodingEditorScreen, stage_id: StringName, where: String, lang: String,
		checks: Array[int]) -> Dictionary:
	var fail: Array = []
	var report: Array = []
	var xx: Array = []
	var out: Dictionary = {"fail": fail, "report": report, "xx": xx}
	var ui: UIManager = sh.ui()
	if screen.top_bar.mission_button.disabled:
		fail.append("%s: 📜 mission button is disabled (mission_panel is in the screen table)" % where)
		return out
	screen.top_bar.mission_button.pressed.emit()
	await sh.frames(3)
	if ui.top_screen_id() != &"mission_panel":
		fail.append("%s: 📜 did not open mission_panel (top = %s)" % [where, ui.top_screen_id()])
		return out
	checks[0] += 1
	var panel: Control = ui.get_top_screen()
	var shown: Dictionary = panel.call(&"get_shown")
	if String(shown.get("mode", "")) != "review" or String(shown.get("stage_id", "")) != String(stage_id):
		fail.append("%s: mission panel shows %s/%s, expected review/%s" % [where, shown.get("mode", ""), shown.get("stage_id", ""), stage_id])
	if (shown.get("preview", {}) as Dictionary).is_empty():
		fail.append("%s: mission panel has no first-clear reward preview for an unplayed stage" % where)
	var view: Rect2 = ui.get_viewport().get_visible_rect().grow(EPS)
	var card: Control = panel.find_child("Card", true, false) as Control
	var box: Control = panel.find_child("RewardBox", true, false) as Control
	if card == null or box == null or not box.is_visible_in_tree():
		fail.append("%s: mission panel reward row is missing or hidden" % where)
	else:
		var cr: Rect2 = card.get_global_rect()
		for c: Control in [box] + visible_descendants(box):
			if not cr.grow(EPS).encloses(c.get_global_rect()):
				fail.append("%s: mission reward %s %s leaves the card %s" % [where, c.name, c.get_global_rect(), cr])
			if not view.encloses(c.get_global_rect()):
				fail.append("%s: mission reward %s %s leaves the screen %s" % [where, c.name, c.get_global_rect(), view])
		if not view.encloses(cr):
			report.append("%s: mission panel card %s leaves the screen %s" % [where, cr, view])
		for b: Node in panel.find_children("*", "BaseButton", true, false):
			var bc: Control = b as Control
			if bc.is_visible_in_tree() and not view.encloses(bc.get_global_rect()):
				report.append("%s: mission panel button %s %s leaves the screen %s" % [where, bc.name, bc.get_global_rect(), view])
	var close: Button = panel.find_child("Close", true, false) as Button
	if close == null:
		fail.append("%s: mission panel has no close button" % where)
		ui.close_modal(&"mission_panel")
	else:
		close.pressed.emit()
	await sh.frames(3)
	if ui.top_screen_id() != &"coding_editor":
		fail.append("%s: after closing the mission panel the top is %s, not the puzzle" % [where, ui.top_screen_id()])
	var parts: Dictionary = split_problems(cover_problems(screen, where + "/after_mission"), lang, screen.get_layout_mode())
	fail.append_array(parts["fail"] as Array)
	xx.append_array(parts["report"] as Array)
	return out


# ================================================================== 계획 시험

## @test-id UX-A08
## 퍼즐 비가림: BoardFrame ∩ (ProgramArea ∪ Palette ∪ TopBar ∪ ControlBar) = ∅, 모두 화면 안 — **등록된 모든 월드의 모든 스테이지**(P5-I — 실제
## res://modules 열거: 출시 4개 44 스테이지, W4 함수 영역·변수 띠 포함) × (P7-R — REQ-TEST-026) PERFORMANCE_PLAN §9 15해상도 × UI 배율 3에서 **논리 화면이
## 다른 조합만**(logical_matrix 23 — 뺀 22는 UX_A08_LOGICAL_SKIP 줄에 대표와 함께) × 언어 3 × 글자 크기 2 × 화면 상태 8 + 보상 미리보기 자리(상단 바
## RewardPreview · 📜 미션 패널 보상 줄). 월드마다 진행 줄 UX_A08_PROGRESS(UTC 시각 · 시험 시작부터 초 · 그 월드 초 — 시간 튐 구간을 좁힌다, 조사 E-4 ②).
## 시간 한도 = `timeout` 인수(TEST_PLAN §4.1 실측 × 5 — P7-R 실측 301.9 s(논리 화면 23 · 44 스테이지 · 방문 48,576) × 5 = 1,510 → 1,600 s, 메모
## PHASE7_NOTES_R 3절. 그 앞 1,500 s = C-11 창 7 · P5-I 실측 336 s). 편집기 ◀ ▶ 띠 번갈아 켜짐(BUG-0096 — 고침)은 watch_band_storm이 실패 줄로 잡는다(강제 종료 막기)
func test_puzzle_board_not_covered(timeout: int = 1600000) -> void:
	var t0: int = Time.get_ticks_msec()
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(W1_ROOT)]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	register_module_pseudo(_sh, W1_ROOT, problems)
	assert_int(_sh.services.worlds.list_stages(W1_ID).size()).override_failure_message("W1 %s stages" % W1_ID).is_equal(W1_STAGE_COUNT)
	var worlds: Array[StringName] = []
	var per_world: Dictionary = {}
	var total_stages: int = 0
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		worlds.append(w.module_id)
		per_world[String(w.module_id)] = _sh.services.worlds.list_stages(w.module_id).size()
		total_stages += int(per_world[String(w.module_id)])
	for rid: String in TestModuleRoots.release_worlds():
		assert_bool(per_world.has(rid)).override_failure_message("release world %s not registered: %s" % [rid, str(per_world)]).is_true()
	# (P7-R) §9 15해상도 × UI 배율 3 → 논리 화면이 다른 조합만 — 결과 줄을 먼저(시간 한도에 걸려도 남게)
	var matrix: Dictionary = logical_matrix(MATRIX_WINDOWS, UI_SCALES)
	var combos: Array[Dictionary] = []
	combos.assign(matrix["runs"] as Array)
	assert_int(combos.size() + (matrix["skipped"] as Array).size()).is_equal(MATRIX_WINDOWS.size() * UI_SCALES.size())
	print_logical_matrix("UX_A08", matrix, MATRIX_WINDOWS.size(), UI_SCALES.size())
	var reports: Array = []
	var shown: Array[int] = [0]
	var mission_checks: Array[int] = [0]
	var mission_reports: Array = []                 # UX-A08 판정 밖 — 미션 패널 카드 틀·단추가 화면 밖(UX-A03·P4-R 배치 몫, 보고 줄)
	var n: int = 0
	var done_stages: int = 0
	var storm_max: Array[int] = [0]                 # (P7-R) 편집기 ◀ ▶ 띠 한 프레임 최대 번갈아 켜짐 · 끊은 횟수(watch_band_storm)
	var storm_trips: Array[int] = [0]
	var on_board: Dictionary = {}                   # (P8-J BUG-0112) 보드 위에서 한 번이라도 재 본 누를 것 — 안 나온 것은 재지 않은 것이다
	var per_stage: int = combos.size() * LANGS.size() * TEXT_SIZES.size() * STATES.size()
	for wi: int in range(worlds.size()):
		var world: StringName = worlds[wi]
		var stages: Array[StageDefinition] = _sh.services.worlds.list_stages(world)
		var tw: int = Time.get_ticks_msec()
		_progress("begin", world, wi, worlds.size(), stages.size(), done_stages, total_stages, n, t0, tw)
		for st: StageDefinition in stages:
			var screen: CodingEditorScreen = open_screen(_sh, stage_session(_sh, st))
			await _sh.frames(3)
			assert_object(screen).is_not_null()
			assert_bool(screen.board_frame.get_overlay().marks.has_projector()).is_true()
			var pstage: PuzzleStage = screen.get_3d_host().get_child(0) as PuzzleStage
			var ctx: Dictionary = stage_ctx(pstage.get_presenter().get_board_view().get_board_size(), st)
			if String(ctx["hint_key"]).is_empty():
				problems.append("%s: no level-2 hint to show" % st.stage_id)
			var sid: String = String(st.stage_id) if String(st.stage_id).get_slice(".", 0) != String(W1_ID) else String(st.stage_id).get_slice(".", 1)   # W1 = 옛 꼴 s01 · 그 밖 = stage_id 전체(월드 구별)
			var storm: Dictionary = watch_band_storm(screen)
			var visit := func(where: String, s: CodingEditorScreen, lang: String) -> void:
				var tag: String = "%s@%s" % [sid, where]
				problems.append_array(take_band_storm(storm, tag))
				var parts: Dictionary = split_problems(cover_problems(s, tag), lang, s.get_layout_mode())
				problems.append_array(parts["fail"] as Array)
				reports.append_array(parts["report"] as Array)
				problems.append_array(Array(reward_preview_problems(s, tag, shown)))
				for c: Control in UiCheck.hit_controls(s.board_frame):
					on_board[String(c.name)] = int(on_board.get(String(c.name), 0)) + 1
			var visited: int = await run_combos(_sh, screen, STATES, visit, combos, ctx)
			n += visited
			# 보상 미리보기 자리 — 미션 패널(실제 📜 · 화면을 셸 크기로 되돌려 UIManager 배율로)
			screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			drive(screen, "ready", ctx)
			for text_size: String in TEXT_SIZES:
				_sh.ui().apply_text_size(text_size)
				for win: Vector2i in MISSION_WINDOWS:
					_sh.ui().window_size_override = win
					_sh.ui().recompute_scale()
					await _sh.frames(3)
					for lang: String in LANGS:
						_sh.services.localization.set_locale(lang)
						await _sh.frames(2)
						var where: String = "%s@%dx%d/%s/%s/mission_review" % [sid, win.x, win.y, lang, text_size]
						var mp: Dictionary = await mission_panel_problems(_sh, screen, st.stage_id, where, lang, mission_checks)
						problems.append_array(mp["fail"] as Array)
						mission_reports.append_array(mp["report"] as Array)
						reports.append_array(mp["xx"] as Array)
			_sh.ui().window_size_override = Vector2i.ZERO
			_sh.ui().recompute_scale()
			_sh.ui().apply_text_size("normal")
			_sh.services.localization.set_locale("ko")
			await _sh.frames(2)
			problems.append_array(take_band_storm(storm, "%s@mission_review" % sid))
			storm_max[0] = maxi(storm_max[0], int(storm["max"]))
			storm_trips[0] += int(storm["trips"])
			_sh.ui().pop()
			await _sh.frames(2)
			done_stages += 1
		_progress("end", world, wi, worlds.size(), stages.size(), done_stages, total_stages, n, t0, tw)
	assert_int(done_stages).is_equal(total_stages)
	assert_int(n).is_equal(total_stages * per_stage)
	assert_int(mission_checks[0]).is_equal(total_stages * MISSION_WINDOWS.size() * LANGS.size() * TEXT_SIZES.size())
	print("UX_A08_WORLDS worlds=%s stages=%d logical_screens=%d visits=%d mission_reviews=%d elapsed_s=%.1f (timeout %d ms)"
			% [str(per_world), total_stages, combos.size(), n, mission_checks[0], (Time.get_ticks_msec() - t0) / 1000.0, timeout])
	print("UX_A08_REWARD_PREVIEW top_bar visible=%d/%d (0 = 상단 바 보상 미리보기 자리 없음 — 미션 패널에서 봄, P4-R N-R04) · mission panel reward row checked=%d"
			% [shown[0], n, mission_checks[0]])
	print("UX_A08_BAND_STORM max_toggles_per_frame=%d trips=%d (limit %d — trips > 0 = 실패 줄, 메모 PHASE7_NOTES_R 6절)" % [storm_max[0], storm_trips[0], BAND_STORM])
	print("UX_A08_BOARD_TARGETS measured=%s" % str(on_board))
	assert_int(int(on_board.get("RhythmChip", 0))).override_failure_message("the beat chip was never on screen — nothing here measured it").is_greater(0)
	print_reports("UX_A08", reports)
	print("UX_A08_MISSION_PANEL_REPORT 사람 확인 요청 — UX-A08 판정 밖(모달 배치 = UX-A03·P4-R 몫): %d lines" % mission_reports.size())
	for ml: Variant in mission_reports:
		print("UX_A08_MISSION_PANEL_LINE %s" % String(ml))
	report_problems(problems)
	assert_array(problems).override_failure_message(summary(problems)).is_empty()


## (P7-R — 조사 E-4 ②) 월드마다 진행 줄: UTC 시각 · 시험 시작부터 초 · 그 월드 초 — 다음 시간 튐이 어느 월드 구간인지 로그로 가린다(판정 아님)
static func _progress(phase: String, world: StringName, i: int, count: int, stages: int, done: int, total: int, visits: int, t0: int, tw: int) -> void:
	var now: int = Time.get_ticks_msec()
	print("UX_A08_PROGRESS %s world=%s (%d/%d) stages=%d done=%d/%d visits=%d at=%sZ elapsed_s=%.1f world_s=%.1f"
			% [phase, world, i + 1, count, stages, done, total, visits, Time.get_datetime_string_from_system(true), (now - t0) / 1000.0, (now - tw) / 1000.0])


# ================================================================== 계획 ID 없는 확인(화면 동작)

# (P4-I2 — 보조, 예전 UX-A08 변형 입력 그대로) 견본 8×8(W1 보드 한도 · 구름 발판 · 목표 2 · 힌트 3단계) × UX-A08과 같은 조합(P7-R — §9 15해상도의
# 논리 화면 23, 예전 C-11 창 7의 논리 화면 14를 모두 포함) × 화면 상태 8 — 실제 W1 보드(최대 7×6)로는 볼 수 없는 한도 크기 보드의 비가림을 계속 본다
func test_puzzle_board_not_covered_sample_8x8() -> void:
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
	var storm: Dictionary = watch_band_storm(screen)   # (P7-R) 편집기 ◀ ▶ 띠 번갈아 켜짐(메모 6절) — 실패 줄 + 강제 종료 막기
	var visit := func(where: String, s: CodingEditorScreen, lang: String) -> void:
		problems.append_array(take_band_storm(storm, where))
		var parts: Dictionary = split_problems(cover_problems(s, where), lang, s.get_layout_mode())
		problems.append_array(parts["fail"] as Array)
		reports.append_array(parts["report"] as Array)
	var combos: Array[Dictionary] = []
	combos.assign(logical_matrix(MATRIX_WINDOWS, UI_SCALES)["runs"] as Array)
	var n: int = await run_combos(_sh, screen, STATES, visit, combos)
	await _sh.frames(2)
	problems.append_array(take_band_storm(storm, "after_matrix"))
	assert_int(n).is_equal(combos.size() * LANGS.size() * TEXT_SIZES.size() * STATES.size())
	print("UX_A08_SAMPLE_BAND_STORM max_toggles_per_frame=%d trips=%d (limit %d)" % [int(storm["max"]), int(storm["trips"]), BAND_STORM])
	print_reports("UX_A08_SAMPLE", reports)
	report_problems(problems)
	assert_array(problems).override_failure_message(summary(problems)).is_empty()


## @test-id BUG-0112
## 구름 스테이지(W1 s10)의 박자 칩(누르고 Tab으로 닿는다 — §6.15)은 모든 논리 화면 × 글자 크기 × 화면 상태에서 64×64 이상이고, 커진 만큼 구름(구슬 · ⏳) · 보코가 서는 칸 ·
## 다른 표시를 가리지 않는다. 그리고 칩이 예전 크기로 돌아가면 **이 파일의 판정(cover_problems)이 스스로 잡는다**(고치기 전에는 칩이 배치 시험에 나오지도, 재지지도 않았다)
func test_the_beat_chip_is_big_enough_and_covers_nothing() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(W1_ROOT)]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var st: StageDefinition = _sh.services.worlds.get_stage(&"adventure_island.s10")
	var screen: CodingEditorScreen = open_screen(_sh, stage_session(_sh, st))
	await _sh.frames(3)
	var ov: BoardOverlay = screen.board_frame.get_overlay()
	var chip: Control = ov.rhythm_chip
	assert_bool(chip.is_visible_in_tree()).override_failure_message("the beat chip is not on screen in this suite").is_true()
	var d: Dictionary = st.to_dict()
	var rows: Array = (d["board"] as Dictionary)["tiles"]
	var cells: Array[Vector2i] = []                                      # 보코가 설 수 있는 칸 전부 = 땅 · 깃발 · 구름(스테이지 원본)
	for y: int in range(rows.size()):
		for x: int in range(String(rows[y]).length()):
			if String(rows[y])[x] != "_":
				cells.append(Vector2i(x, y))
	for e: Dictionary in (d["entities"] as Array):
		cells.append(Vector2i(int((e["cell"] as Array)[0]), int((e["cell"] as Array)[1])))
	assert_int(cells.size()).is_equal(7)
	var ctx: Dictionary = stage_ctx((screen.get_3d_host().get_child(0) as PuzzleStage).get_presenter().get_board_view().get_board_size(), st)
	var problems: Array = []
	var seen: Array[int] = [0]
	var visit := func(where: String, s: CodingEditorScreen, _lang: String) -> void:
		if not chip.visible:
			return                                                        # 실패 패널 · 성공 말풍선이 아래를 덮는 동안은 칩을 숨긴다
		seen[0] += 1
		if chip.size.x < 64.0 or chip.size.y < 64.0:
			problems.append("%s: beat chip %s" % [where, chip.size])
		problems.append_array(Array(press_size_problems(s, where)))
		var r := Rect2(chip.position, chip.size)
		for cell: Vector2i in cells:
			var px: float = ov.marks.cell_px(cell)
			var at: Vector2 = ov.marks.cell_point(cell) as Vector2
			if r.intersects(Rect2(at - Vector2(px * 0.5, px), Vector2(px, px * 1.5))):
				problems.append("%s: beat chip %s covers cell %s" % [where, r, cell])
	var combos: Array[Dictionary] = []
	combos.assign(logical_matrix(MATRIX_WINDOWS, UI_SCALES)["runs"] as Array)
	var n: int = await run_combos(_sh, screen, STATES, visit, combos, ctx)
	assert_int(seen[0]).override_failure_message("the chip was hidden in most states (%d of %d)" % [seen[0], n]).is_greater(n / 2)
	assert_array(problems).override_failure_message(summary(problems)).is_empty()
	drive(screen, "ready", ctx)
	chip.custom_minimum_size = Vector2.ZERO                               # 고치기 전 크기 — 판정이 잡아야 한다
	ov.set_rhythm(true, 0)
	await _sh.frames(2)
	assert_array(Array(cover_problems(screen, "old"))).override_failure_message("the layout judge does not notice a %s chip" % chip.size) \
			.contains(["old: BoardFrame/BoardOverlay/RhythmChip hit area %.1fx%.1f < 64x64" % [chip.size.x, chip.size.y]])


# (P7-R — REQ-TEST-026 v0.7.29 "같은 논리 화면은 한 번만") 중복 제거가 **같은 논리 화면만** 뺀다: §9 15 × 배율 3 = 45 → 돈 조합의 논리 화면은 서로 다르고,
# 45개의 논리 화면(따로 센 집합) 하나하나가 돈 조합에 꼭 한 번 있고, 뺀 조합은 대표와 논리 크기 · 실제 배율이 같다. 예전 C-11 창 7의 논리 화면도 모두 남는다
# (판정 범위가 예전보다 줄지 않음). TEST_PLAN 예(2560×1440 · 3840×2160 = 1920×1080 · 2560×1600 = 1920×1200) · D-036 max 규칙(1280×720 세 배율 같음) ·
# 0.6 px 차이(1366×768@1.5 = 논리 1280.625×720)는 남는다(반올림이 거칠지 않음)
func test_logical_matrix_keeps_every_distinct_screen_once() -> void:
	var m: Dictionary = logical_matrix(MATRIX_WINDOWS, UI_SCALES)
	var runs: Array = m["runs"]
	var skipped: Array = m["skipped"]
	assert_int(MATRIX_WINDOWS.size()).is_equal(15)
	assert_int(runs.size() + skipped.size()).is_equal(45)
	var key := func(v: Vector2) -> String: return "%d:%d" % [roundi(v.x * 100.0), roundi(v.y * 100.0)]
	var all_screens: Dictionary = {}
	for win: Vector2i in MATRIX_WINDOWS:
		for manual: float in UI_SCALES:
			all_screens[key.call(logical_size(win, manual))] = true
	var run_screens: Dictionary = {}
	var by_tag: Dictionary = {}
	for c: Variant in runs:
		var d: Dictionary = c
		var k: String = key.call(d["logical"] as Vector2)
		assert_bool(run_screens.has(k)).override_failure_message("logical screen %s runs twice (%s)" % [k, d["tag"]]).is_false()
		run_screens[k] = true
		by_tag[d["tag"]] = d
	assert_array(run_screens.keys()).contains_exactly_in_any_order(all_screens.keys())
	for c: Variant in skipped:
		var d: Dictionary = c
		assert_bool(by_tag.has(d["same_as"])).override_failure_message("%s points at %s which did not run" % [d["tag"], d["same_as"]]).is_true()
		var rep: Dictionary = by_tag.get(d["same_as"], {})
		assert_bool((rep.get("logical", Vector2.ZERO) as Vector2).is_equal_approx(d["logical"] as Vector2)).override_failure_message(
				"%s logical %s != %s %s" % [d["tag"], d["logical"], d["same_as"], rep.get("logical")]).is_true()
		assert_float(float(rep.get("scale", 0.0))).is_equal_approx(float(d["scale"]), 0.001)
	for win: Vector2i in WINDOWS:          # 예전 C-11 창 7의 논리 화면이 모두 남는다
		for manual: float in UI_SCALES:
			assert_bool(run_screens.has(key.call(logical_size(win, manual)))).override_failure_message(
					"old C-11 screen %s lost" % combo_tag(win, manual)).is_true()
	var same_as: Dictionary = {}
	for c: Variant in skipped:
		same_as[(c as Dictionary)["tag"]] = (c as Dictionary)["same_as"]
	assert_str(String(same_as.get("2560x1440@auto", ""))).is_equal("1920x1080@auto")
	assert_str(String(same_as.get("3840x2160@auto", ""))).is_equal("1920x1080@auto")
	assert_str(String(same_as.get("2560x1600@auto", ""))).is_equal("1920x1200@auto")
	assert_str(String(same_as.get("1280x720@1.25", ""))).is_equal("1280x720@auto")
	assert_str(String(same_as.get("1280x720@1.5", ""))).is_equal("1280x720@auto")
	assert_bool(by_tag.has("1366x768@1.5")).override_failure_message("1366x768@1.5 (logical 1280.625x720) must run").is_true()
	assert_bool(by_tag.has("3840x1080@auto") and by_tag.has("1280x1024@auto") and by_tag.has("1600x1200@1.5")).is_true()
	assert_int(runs.size()).is_equal(23)       # §4.2 식으로 손 계산한 값(메모 PHASE7_NOTES_R 2절 표)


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
	var fold: String = "w: BlockEditor/Columns/ProgramAreaView/Column/Header/Fold hit area 4.0x64.0 < 64x64"
	assert_bool(is_xx_compact_header_line(fold, "xx", "compact")).is_true()
	for other: Array in [[fold, "ko", "compact"], [fold, "en", "compact"], [fold, "xx", "regular"],
			["w: BoardFrame/BoardOverlay/RhythmChip hit area 94.0x44.0 < 64x64", "xx", "compact"],
			["w: BlockEditor/Columns/PaletteView/Up hit area 40.0x64.0 < 64x64", "xx", "compact"]]:
		assert_bool(is_xx_compact_header_line(String(other[0]), String(other[1]), String(other[2]))).override_failure_message(str(other)).is_false()
	# 실제 화면: ko로 제어 바가 넘치게(논리 너비 1000 — 지원 밖 크기로 일부러) 만들면 실패 줄이 남는다.
	# 줄 모으기 = 실제 판정 몸통과 같은 꼴(test_puzzle_layout_windowed.puzzle_problems — 배치 판정 줄에 "자리: " 머리). (P6-F1 BUG-0073) 제어 바가
	# 줄임표 단계로 바 안에 머물게 된 뒤로 1000 px의 넘침은 "단추가 바 밖"이 아니라 "글이 칸에 안 맞음"(ControlBar: … does not fit) 줄로 남는다 —
	# 그 제어 바 줄이 ko에서는 실패, xx에서는 보고 줄인지 본다(예외가 ko 넘침을 가리지 않음)
	_sh = ShellFixture.new()
	await _sh.open(self)
	var screen: CodingEditorScreen = open_screen(_sh, sample_session())
	await _sh.frames(2)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.size = Vector2(1000, 720)
	drive(screen, "failed")
	await _sh.frames(2)
	var where: String = "1000x720/ko/failed"
	var lines: PackedStringArray = cover_problems(screen, where)
	for p: String in screen.layout_problems():
		lines.append("%s: %s" % [where, p])
	var bar_lines: Array = Array(lines).filter(func(l: String) -> bool: return l.contains(": ControlBar/") or l.contains(": ControlBar:"))
	assert_array(bar_lines).override_failure_message("the 1000 px screen made no control bar line: %s" % str(lines)).is_not_empty()
	var parts: Dictionary = split_problems(lines, "ko", screen.get_layout_mode())
	assert_array(parts["fail"] as Array).contains(bar_lines)
	assert_array(parts["report"] as Array).is_empty()
	var as_xx: Dictionary = split_problems(lines, "xx", screen.get_layout_mode())
	assert_array(as_xx["report"] as Array).contains_exactly_in_any_order(bar_lines)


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
