extends GdUnitTestSuite
## UX 자동 검사 **UX-A10** `test_board_fits_board_view`(UI_UX_SPEC §11.2 · §4.7 맞춤 규칙 · REQ-CHAR-014 · PROC-123 — P3-V, headless C6).
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1, VR-4 · D-060 · D-062)**: 원형 입력 = **실제 W1 adventure_island 12 스테이지**(실제 모듈 루트 res://modules →
##   셸 부팅의 모듈 등록 → WorldRegistry.list_stages — 공개 경로, 실제 BoardSimulation) × 해상도 17, 카메라 프리셋 = 각 스테이지
##   presentation.camera_preset(W1 = iso_default 10 · iso_low 2(s06·s11 — 점프 언덕)). D-060 ④ "iso_low — P4 W1 스테이지 설계 때 재검토"의
##   재측정 값 = 보고 줄 `UX_A10_ISO_LOW`(모드별 가운데 칸 최소 너비·깊이와 해상도 — 판정 아님, 하한은 그대로). **P5 전 월드(P5-I — PHASE3_PLAN
##   "P4(W1)·P5(전 월드)")**: 같은 함수가 등록된 모든 월드(res://modules 열거 — 출시 4개 44 스테이지)를 본다 — 판정 규칙 그대로(≤ 8×8 칸 크기 ·
##   모든 보드 꼭짓점), W2~W4 복도형(10×3·12×3 등)·7×9는 칸 크기 보고 줄(D-060 ③). 기대 판정 수는 스테이지 데이터의 보드 크기로 따로 센다.
##   계획 ID 없는 보조 `test_board_fit_sample_boundaries` = 예전 변형 입력(견본 보드 7)을 그대로 남겨 W1 보드(최대 7×6)로는 볼 수 없는 경계(8×8 한도 ·
##   D-062 탐침 hills_8x8 음성 시험 · iso_low 8×8 · 10×10~16×16 보고 줄)를 계속 본다(판정 축소 없음).
## 판정(Queen **D-060** — 정본 §4.7 "칸 ≥ 40 px"은 추정이었고 실측이 반박 → 실측 기준, 정본 반영은 단계 6):
##   ① 보드 8꼭짓점(BoardView 상자) + 맞춤 상자(여백 1칸 + 보코 키 — §4.7) 8꼭짓점이 모두 BoardFrame 사각형 안 — **모든 보드·모든 해상도**.
##   ② 보드 ≤ 8×8(W1 콘텐츠 한도): 가운데 칸(칸 (w/2, h/2) 윗면)의 투영 너비(x 변)와 깊이(z 변)가 **Regular ≥ 40 · Compact ≥ 32** 논리 px.
##      먼 줄의 가장 짧은 칸 변은 보고 줄(판정 아님).
##   ③ 10×10~16×16: 칸 크기는 보고 줄만("칸 크기 보고 — 12×12 콘텐츠는 P5 스테이지 설계 때 재검토"). ①은 그대로 판정.
##   ④ ≤ 8×8이라도 iso_low(피치 40° — 깊이가 너비의 약 0.7배)는 칸 크기 보고 줄만("iso_low 깊이 — P4 W1 스테이지 설계 때 재검토", Queen 승인).
##   하한은 낮추지 않는다(Queen: 카메라 다시 맞춤(P3-G)이 고칠 것 — 판정은 병합 뒤 main 실행). 이 가지에서는 8×8 iso_default의 Compact 가운데 칸
##   깊이(1280×720 — 31.0 · 높이 섞임 29.9 px)만 실패할 수 있다(메모 N-V09).
##   카메라 프리셋 = 스테이지 presentation.camera_preset(§4.7 — 작은 보드 iso_default·top_down·iso_low, 10×10 이상 wide).
## **D-062(Queen — P3-H 단계 4)**: 카메라 가운데 맞춤(P3-G N-G23) 뒤 남은 한 줄 = `hills_8x8`(높이 0~3 · iso_default)의 Compact 1280×720 가운데 칸
##   깊이 31.9 < 32. 카메라는 이미 여백 6 % 한도까지 채운다(88 %) → 카메라 결함이 아니라 **콘텐츠 한계**. 기준 32 px·다른 판정은 그대로 두고 이 보드를
##   "Compact 읽기 한계 탐침"(PROBE)으로 둔다: **판정기가 이 보드의 Compact 칸 크기 미달을 잡아내야 한다**(음성 시험 — 못 잡으면 실패) · 탐침의
##   꼭짓점·Regular 판정은 그대로 실패 · 콘텐츠로 쓰는 견본(w1_8x8·maze_8x8)은 계속 통과해야 한다. 정본 요청(단계 6): GAME_DESIGN §4.2.1 W1 설계 규칙
##   "8×8 + 높이 차 ≥ 3인 iso_default 보드는 Compact 칸 깊이 기준 미달 → top_down·더 작은 보드·높이 차 줄이기"(P4에서 실제 W1 스테이지로 다시 잰다).
## 보조 시험의 견본 스테이지(BoardFixtures — 8×8 iso_default(W1 견본) · 8×8 높이 0~3 iso_low · 8×8 top_down · 10×10 wide · 12×12 wide(높이 0~3) ·
##   16×16 wide(BENCH-01 최악)). 해상도 17 = UI_UX_SPEC §4.5 표 14 + 1280×720·1920×1080 + PERFORMANCE_PLAN §9 32:9 3840×1080 — UI 배율 자동.
## 렌더 없이(headless) 실제 카메라 투영: CodingEditorScreen의 BoardFrame(SubViewport 크기 = 논리 크기 × 캔버스 배율 × render_scale, SV-1 상한) 안
##   실제 PuzzleStage(BoardPresenter·BoardView·CameraController 보드 프리셋 맞춤)의 Camera3D.unproject_position → BoardFrame 비율.
## **실물**: 셸·CodingEditorScreen·BoardFrame·PuzzleStage·BoardView·CameraController·BoardSimulation · (UX-A10) 실제 W1 모듈 스테이지(ResModuleSource).
##   **대역**: TestServices·RecordingRig · 보조 시험의 BoardFixtures 견본.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
## D-060 칸 크기 하한(가운데 칸 너비·깊이, 논리 px) — 보드 ≤ JUDGED_MAX_SIDE만 판정
const CELL_MIN: Dictionary = {"regular": 40.0, "compact": 32.0}
const JUDGED_MAX_SIDE: int = 8
const REPORT_LABEL: String = "칸 크기 보고 — 12×12 콘텐츠는 P5 스테이지 설계 때 재검토"
const ISO_LOW_LABEL: String = "iso_low 깊이 — P4 W1 스테이지 설계 때 재검토"
const REPORT_ONLY_PRESETS: Array[StringName] = [&"iso_low"]
## D-062 Compact 읽기 한계 탐침(콘텐츠 견본이 아님) — 판정기가 Compact 칸 크기 미달을 잡아내야 한다
const PROBES: Array[String] = ["hills_8x8"]
const PROBE_LABEL: String = "Compact 읽기 한계 탐침(D-062)"
const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1760, 990), Vector2i(1920, 1080), Vector2i(2560, 1440),
	Vector2i(3840, 2160), Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1680, 1050), Vector2i(1920, 1200), Vector2i(2560, 1600),
	Vector2i(2560, 1080), Vector2i(3440, 1440), Vector2i(3840, 1080), Vector2i(1600, 1200), Vector2i(1280, 1024),
]
const EPS: float = 0.5
## (P4-I2 — 원형) 실제 W1 모듈 루트 · 월드 · 스테이지 수
const W1_ROOT: String = "res://modules"
const W1_ID: StringName = &"adventure_island"
const W1_STAGE_COUNT: int = 12

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 견본 스테이지 [이름, 행, 높이 행(없으면 []), 카메라 프리셋]
static func cases() -> Array:
	return [
		["w1_8x8", Layout.SAMPLE_ROWS, [], "iso_default"],
		["hills_8x8", _rows(8, 8), _heights(8, 8, 3), "iso_default"],
		["low_8x8", _rows(8, 8), _heights(8, 8, 3), "iso_low"],
		["maze_8x8", _rows(8, 8), [], "top_down"],
		["wide_10x10", _rows(10, 10), _heights(10, 10, 2), "wide"],
		["content_12x12", _rows(12, 12), _heights(12, 12, 3), "wide"],
		["bench_16x16", _rows(16, 16), _heights(16, 16, 3), "wide"],
	]


static func _rows(w: int, h: int) -> PackedStringArray:
	var out := PackedStringArray()
	for z: int in range(h):
		var cells: PackedStringArray = PackedStringArray()
		for x: int in range(w):
			if z == h - 1 and x == 0:
				cells.append("N↑")
			elif z == 0 and x == w - 1:
				cells.append("G")
			elif (x * 7 + z * 3) % 11 == 0:
				cells.append("#")
			else:
				cells.append(".")
		out.append(" ".join(cells))
	return out


## 높이 0~top이 섞인 행(언덕 — 큰 높이 차가 맞춤 상자를 키운다)
static func _heights(w: int, h: int, top: int) -> Array:
	var out: Array = []
	for z: int in range(h):
		var line: String = ""
		for x: int in range(w):
			line += str(mini(top, (x + z) / 4))
		out.append(line)
	return out


static func session_for(rows: PackedStringArray, heights: Array, preset: String) -> StageSession:
	var extra: Dictionary = {"stage_id": "p3v_sample.fit"}
	if not heights.is_empty():
		extra["heights"] = heights
	var d: Dictionary = BoardFixtures.stage_dict(rows, [{"type": "reach"}], extra)
	d["presentation"] = {"camera_preset": preset}
	var r: Result = StageDefinition.from_dict(d)
	assert(r.ok, "fit stage must be valid")
	var st: StageDefinition = r.value
	var sim: Result = BoardSimulation.from_stage(st, BoardFixtures.core_mechanics())
	return StageSession.new(st, &"p3v_sample", ProgramModel.empty(), sim.value if sim.ok else ScriptedWorld.new(), null, 1)


## 3D 점 → BoardFrame 논리 좌표(SubViewport 픽셀을 사각형 비율로)
static func to_frame(cam: Camera3D, frame: BoardFrame, world: Vector3) -> Vector2:
	var vp := Vector2(frame.get_board_viewport().size)
	return cam.unproject_position(world) / vp * frame.size


## 한 스테이지 · 한 해상도: {problems, reports, centre: Vector2(너비, 깊이), min_edge}
static func measure(stage: PuzzleStage, frame: BoardFrame, mode: String, where: String) -> Dictionary:
	var problems: Array = []
	var reports: Array = []
	var rig: CameraController = stage.get_camera_rig()
	var cam: Camera3D = rig.get_camera()
	var view: BoardView = stage.get_presenter().get_board_view()
	var rect := Rect2(Vector2.ZERO, frame.size).grow(EPS)
	# ① 꼭짓점
	var box: AABB = view.get_board_aabb()
	var pts: Array[Vector3] = []
	for i: int in range(8):
		pts.append(view.to_global(box.get_endpoint(i)))
	var parent: Node3D = rig.get_parent_node_3d()
	for c: Vector3 in rig.board_fit_corners():
		pts.append(parent.to_global(c) if parent != null else c)
	for p: Vector3 in pts:
		if cam.is_position_behind(p):
			problems.append("%s: corner %s is behind the board camera" % [where, p])
			continue
		var q: Vector2 = to_frame(cam, frame, p)
		if not rect.has_point(q):
			problems.append("%s: corner %s → %s outside BoardFrame %s" % [where, p, q, frame.size])
	# ② 가운데 칸 너비·깊이 + 먼 줄의 가장 짧은 변
	var size: Vector2i = view.get_board_size()
	var half: float = BoardView.CELL_SIZE * 0.5
	var mid: Vector3 = view.cell_top(Vector2i(size.x / 2, size.y / 2))
	var cw: float = to_frame(cam, frame, view.to_global(mid + Vector3(-half, 0, 0))).distance_to(to_frame(cam, frame, view.to_global(mid + Vector3(half, 0, 0))))
	var cd: float = to_frame(cam, frame, view.to_global(mid + Vector3(0, 0, -half))).distance_to(to_frame(cam, frame, view.to_global(mid + Vector3(0, 0, half))))
	var min_edge: float = INF
	for z: int in range(size.y):
		for x: int in range(size.x):
			var c3: Vector3 = view.cell_top(Vector2i(x, z))
			var q4: Array[Vector2] = []
			for d: Vector3 in [Vector3(-half, 0, -half), Vector3(half, 0, -half), Vector3(half, 0, half), Vector3(-half, 0, half)]:
				q4.append(to_frame(cam, frame, view.to_global(c3 + d)))
			for k: int in range(4):
				min_edge = minf(min_edge, q4[k].distance_to(q4[(k + 1) % 4]))
	var need: float = float(CELL_MIN[mode])
	var line: String = "%s: centre cell %.1f × %.1f px, smallest far-row edge %.1f px" % [where, cw, cd, min_edge]
	var small: bool = size.x <= JUDGED_MAX_SIDE and size.y <= JUDGED_MAX_SIDE
	if small and REPORT_ONLY_PRESETS.has(rig.get_board_preset()):
		reports.append("%s: %s" % [ISO_LOW_LABEL, line])
	elif small:
		if cw < need or cd < need:
			problems.append("%s < %d (%s — D-060)" % [line, int(need), mode])
		reports.append(line)
	else:
		reports.append("%s: %s" % [REPORT_LABEL, line])
	return {"problems": problems, "reports": reports, "centre": Vector2(cw, cd), "min_edge": min_edge}


## 한 줄 묶음 측정: entries = [[이름, StageSession, 기대 카메라 프리셋(String)], …] × RESOLUTIONS. 탐침(PROBES)의 Compact 칸 크기 미달 줄은
## probe_caught로, 그 밖 문제는 problems로. iso_low(보고만 — D-060 ④)는 모드별 가운데 칸 최솟값을 iso_low에 모은다.
## → {problems, reports, probe_caught, judged, measured, modes, iso_low: {이름: {모드: {w, w_at, d, d_at, board}}}}
func measure_entries(entries: Array) -> Dictionary:
	var problems: Array = []
	var reports: Array = []
	var probe_caught: Array = []                                   # 탐침의 Compact 칸 크기 미달 줄(D-062 — 기대하는 것)
	var judged: int = 0
	var measured: int = 0
	var modes: Dictionary = {}
	var iso_low: Dictionary = {}
	for c: Array in entries:
		var name_: String = String(c[0])
		var screen: CodingEditorScreen = Layout.open_screen(_sh, c[1] as StageSession)
		await _sh.frames(2)
		var stage: PuzzleStage = screen.get_3d_host().get_child(0) as PuzzleStage
		stage.get_camera_rig().skip_intro()
		assert_str(String(stage.get_camera_rig().get_board_preset())).override_failure_message("%s camera preset" % name_).is_equal(String(c[2]))
		var board: Vector2i = stage.get_presenter().get_board_view().get_board_size()
		var small: bool = board.x <= JUDGED_MAX_SIDE and board.y <= JUDGED_MAX_SIDE
		var report_only: bool = REPORT_ONLY_PRESETS.has(StringName(String(c[2])))
		screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
		for res: Vector2i in RESOLUTIONS:
			var logical: Vector2 = Layout.logical_size(res, 0.0)
			screen.position = Vector2.ZERO
			screen.size = logical
			var frame: BoardFrame = screen.board_frame
			frame.canvas_scale_override = float(res.x) / logical.x          # 물리 ÷ 논리(창을 흉내 — headless 창은 고정)
			frame.update_render_size()                                        # 디바운스 없이(SubViewport 크기 → 카메라 다시 맞춤)
			await _sh.frames(1)
			var mode: String = screen.get_layout_mode()
			modes[mode] = true
			var where: String = "%s@%dx%d(%s %dx%d)" % [name_, res.x, res.y, mode, int(frame.size.x), int(frame.size.y)]
			var m: Dictionary = measure(stage, frame, mode, where)
			if PROBES.has(name_):
				for line: Variant in m["problems"] as Array:
					if is_compact_cell_line(String(line)):
						probe_caught.append(line)                          # 탐침 — 잡혀야 하는 줄
					else:
						problems.append(line)                              # 탐침이라도 꼭짓점·Regular 미달은 실패
			else:
				problems.append_array(m["problems"] as Array)
			reports.append_array(m["reports"] as Array)
			if small and report_only:
				var per: Dictionary = iso_low.get(name_, {})
				var cur: Dictionary = per.get(mode, {"w": INF, "w_at": "", "d": INF, "d_at": "", "board": board})
				var centre: Vector2 = m["centre"]
				if centre.x < float(cur["w"]):
					cur["w"] = centre.x
					cur["w_at"] = "%dx%d" % [res.x, res.y]
				if centre.y < float(cur["d"]):
					cur["d"] = centre.y
					cur["d_at"] = "%dx%d" % [res.x, res.y]
				per[mode] = cur
				iso_low[name_] = per
			if small and not report_only:
				judged += 1
			measured += 1
		_sh.ui().pop()
		await _sh.frames(2)
	return {"problems": problems, "reports": reports, "probe_caught": probe_caught, "judged": judged, "measured": measured, "modes": modes,
			"iso_low": iso_low}


## iso_low 보고 줄(D-060 ④ — P4 W1 점프 스테이지 재측정 값): 모드별 가운데 칸 최소 너비·깊이와 그 해상도, D-060 ② 하한과의 거리(판정 아님)
static func iso_low_lines(iso_low: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var names: Array = iso_low.keys()
	names.sort()
	for n: Variant in names:
		var per: Dictionary = iso_low[n]
		for mode: String in ["regular", "compact"]:
			if not per.has(mode):
				continue
			var v: Dictionary = per[mode]
			var need: float = float(CELL_MIN[mode])
			var b: Vector2i = v["board"]
			out.append("%s: %s %dx%d %s — min centre width %.1f px @%s · min centre depth %.1f px @%s (D-060 ② %s ≥ %d: %s — 보고 줄, 판정 아님)" % [
					ISO_LOW_LABEL, String(n), b.x, b.y, mode, float(v["w"]), String(v["w_at"]), float(v["d"]), String(v["d_at"]), mode,
					int(need), "meets" if float(v["w"]) >= need and float(v["d"]) >= need else "below"])
	return out


## (P4-I2 — 원형 · P5-I — 전 월드) 등록된 모든 월드의 스테이지(셸 부팅이 등록한 모듈 — WorldRegistry 공개 경로, 월드 차례 → stage_list 차례) →
## [이름(stage_id), StageSession, 카메라 프리셋, 보드 크기] — 실제 BoardSimulation(셸 MechanicRegistry) · 프리셋 = 스테이지 presentation.camera_preset
## (없으면 기본 iso_default — §4.7)
func world_entries() -> Array:
	var out: Array = []
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			var sim: Result = BoardSimulation.from_stage(st, _sh.services.mechanics)
			assert_bool(sim.ok).override_failure_message("%s board" % st.stage_id).is_true()
			var session := StageSession.new(st, w.module_id, ProgramModel.empty(), sim.value if sim.ok else ScriptedWorld.new(), null, 1)
			var sz: Array = (st.to_dict().get("board", {}) as Dictionary).get("size", [0, 0]) as Array
			out.append([String(st.stage_id), session, String(st.presentation().get("camera_preset", "iso_default")),
					Vector2i(int(sz[0]), int(sz[1]))])
	return out


## @test-id UX-A10
## 보드 맞춤: **등록된 모든 월드의 모든 스테이지**(P5-I 원형 — 실제 res://modules 열거: 출시 4개 44 스테이지, G-3 리허설이면 +1 월드) × 해상도 17 —
## 꼭짓점은 모두 BoardFrame 안(모든 보드), ≤ 8×8 iso_default·top_down은 가운데 칸 너비·깊이 ≥ 40(Regular)·32(Compact)(D-060 ②),
## iso_low는 보고(D-060 ④ — UX_A10_ISO_LOW 줄), 한 변이라도 8 초과(W2~W4 복도형 10×3·12×3 · 7×9 등)는 칸 크기 보고 줄(D-060 ③ — 판정 아님, 꼭짓점은 판정)
func test_board_fits_board_view() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(W1_ROOT)]})
	var entries: Array = world_entries()
	var w1_n: int = _sh.services.worlds.list_stages(W1_ID).size()
	assert_int(w1_n).override_failure_message("W1 %s has %d stages" % [W1_ID, w1_n]).is_equal(W1_STAGE_COUNT)
	var release: PackedStringArray = TestModuleRoots.release_worlds()
	assert_array(Array(release)).override_failure_message("content_rules.json release_worlds is empty").is_not_empty()
	var worlds_seen: Dictionary = {}
	var expect_judged: int = 0
	var presets: Dictionary = {}
	var large: Array[String] = []
	for e: Array in entries:
		worlds_seen[String(e[0]).get_slice(".", 0)] = true
		presets[String(e[2])] = int(presets.get(String(e[2]), 0)) + 1
		var b: Vector2i = e[3]
		var small: bool = b.x <= JUDGED_MAX_SIDE and b.y <= JUDGED_MAX_SIDE
		if not small:
			large.append("%s %dx%d" % [String(e[0]), b.x, b.y])
		if small and not REPORT_ONLY_PRESETS.has(StringName(String(e[2]))):
			expect_judged += RESOLUTIONS.size()
	for rid: String in release:
		assert_bool(worlds_seen.has(rid)).override_failure_message("release world %s has no stage in UX-A10" % rid).is_true()
	var r: Dictionary = await measure_entries(entries)
	assert_int(int(r["measured"])).is_equal(entries.size() * RESOLUTIONS.size())
	assert_int(int(r["judged"])).override_failure_message("judged %d, expected %d (board size read from the stage data)" % [int(r["judged"]),
			expect_judged]).is_equal(expect_judged)
	assert_bool((r["modes"] as Dictionary).has("regular") and (r["modes"] as Dictionary).has("compact")).is_true()
	print("UX_A10_WORLDS worlds=%s stages=%d resolutions=%d measured=%d judged=%d presets=%s over_8=%s" % [str(worlds_seen.keys()), entries.size(),
			RESOLUTIONS.size(), int(r["measured"]), int(r["judged"]), str(presets), str(large)])
	for line: String in r["reports"]:
		print("UX_A10_REPORT %s" % line)
	for l2: String in iso_low_lines(r["iso_low"] as Dictionary):
		print("UX_A10_ISO_LOW %s" % l2)
	var problems: Array = r["problems"]
	assert_array(r["probe_caught"] as Array).is_empty()                # W1에는 탐침이 없다(탐침은 아래 보조 시험의 견본)
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()


# (계획 ID 없음 — P4-I2 보조, 예전 UX-A10 변형 입력 그대로) 견본 보드 7 × 해상도 17: W1 보드(최대 7×6)로는 볼 수 없는 경계 — 8×8 한도 · 높이 0~3 탐침
# hills_8x8(D-062 음성 시험 — 판정기가 Compact 칸 크기 미달을 잡아야 한다) · iso_low 8×8 · top_down 8×8 · 10×10~16×16 보고 줄(D-060 ③ — P5 재검토)
func test_board_fit_sample_boundaries() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	var entries: Array = []
	for c: Array in cases():
		entries.append([String(c[0]), session_for(c[1] as PackedStringArray, c[2] as Array, String(c[3])), String(c[3])])
	var r: Dictionary = await measure_entries(entries)
	assert_int(int(r["measured"])).is_equal(cases().size() * RESOLUTIONS.size())
	assert_int(int(r["judged"])).is_equal(3 * RESOLUTIONS.size())
	assert_bool((r["modes"] as Dictionary).has("regular") and (r["modes"] as Dictionary).has("compact")).is_true()
	for line: String in r["reports"]:
		print("UX_A10_SAMPLE_REPORT %s" % line)
	for r2: Variant in r["probe_caught"]:
		print("UX_A10_PROBE %s: %s" % [PROBE_LABEL, String(r2)])
	var problems: Array = r["problems"]
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()
	assert_array(r["probe_caught"] as Array).override_failure_message("%s: the judge did not catch the Compact cell-size limit of %s" % [PROBE_LABEL,
			str(PROBES)]).is_not_empty()


## 가운데 칸 크기 판정 줄 중 Compact 미달인가(D-062 탐침 갈래 — measure()가 쓰는 꼴 "… < 32 (compact — D-060)")
static func is_compact_cell_line(line: String) -> bool:
	return line.contains(": centre cell ") and line.contains("(compact — D-060)")
