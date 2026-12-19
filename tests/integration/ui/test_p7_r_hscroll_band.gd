extends GdUnitTestSuite
## (P7-R — BUG-0096 회귀, Queen D-140) 편집기 프로그램 칸 ◀ ▶ 띠(ProgramAreaView.scroll_band)가 한 프레임 안에서 끝없이 켜졌다 꺼졌다 하지 않는다.
## 조건: 내용 최소 가로가 (칸 폭 − 세로 막대 폭)과 칸 폭 사이 · 내용 높이가 띠 켬 · 끔 두 칸 높이 사이(둘 다 스스로 맞는 두 상태가 있는 곳).
## 실제 셸(ShellFixture + res://modules) · 실제 퍼즐 화면 · 화면 노드 크기 = 논리 화면(UX-A08과 같은 길 — test_puzzle_layout.gd 도우미).
## 결함 코드에서는 메시지 큐가 넘쳐 엔진이 죽는다 → 감시(Layout.watch_band_storm)가 32번째 뒤집힘에서 고리를 끊고 실패 줄을 남긴다(시험이 결과 없이 사라지지 않게).
## 판정: 걸음마다 ① 한 프레임 안 띠 판단(_update_hscroll) 횟수 ≤ MAX_UPDATES_PER_FRAME ② 감시 걸림 0 ③ 띠가 한 값으로 멈춤(마지막 프레임들 그대로)
## ④ 그 값이 맞음(띠를 끈 칸에서 내용이 보이는 폭보다 넓을 때만 켬) ⑤ 내용이 가려지지 않음(끄면 내용 ≤ 보이는 폭 · 켜면 ▶로 끝까지 감) ⑥ 엔진이 살아 있음.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")

const STAGE: StringName = &"robo_factory.s02"       # 최소 재현 스테이지(메모 PHASE7_NOTES_R 6절) — en 준비 상태 내용 최소 389 × 712, Compact 칸 폭 400
const SETTLE_FRAMES: int = 8
const TAIL_FRAMES: int = 4                           # 마지막 이 프레임 동안 띠가 그대로여야 멈춘 것
const MAX_UPDATES_PER_FRAME: int = 4                 # 정상 = 입력이 바뀐 뒤 판단 1 + 띠가 바뀌어 칸이 줄거나 늘어 1(+ 여유). 결함 = 수천
const EPS: float = 0.5
const ADD_BLOCK: StringName = &"move_forward"

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		await _sh.close()
		_sh = null


## @test-id BUG-0096
## ① 최소 재현 5걸음(델타 줄이기 — 메모 6절): ko 1280×1024 성공 → en → 1280×960 성공 → 1280×1024 준비. 결함 코드 = 마지막 걸음에서 띠가 끝없이 뒤집힘
## ② 값 조건을 직접 만든 경우: 같은 화면 en 준비에서 칸 높이를 재어 (띠 끈 칸 높이 − 내용 높이) = 2 · 38 · 74 px(모두 띠 높이 + 간격 76 안)가 되게 화면 높이를
## 맞추고, 띠가 켜진 상태(낮은 화면)와 꺼진 상태(높은 화면) 양쪽에서 들어간다. 앞조건(내용 최소 가로가 세로 막대 폭 띠 안)을 먼저 확인한다 — 스테이지가
## 바뀌어 조건 밖이 되면 시험이 조용히 통과하지 않고 실패한다
func test_scroll_band_settles_in_the_two_state_zone() -> void:
	var screen: CodingEditorScreen = await _open()
	var pav: ProgramAreaView = _pav(screen)
	var storm: Dictionary = Layout.watch_band_storm(screen)
	var problems: Array[String] = []
	var ctx: Dictionary = _ctx(screen)
	# ① 최소 재현
	var steps: Array = [["ko", Vector2(1280, 1024), "success"], ["en", Vector2(1280, 960), "success"], ["en", Vector2(1280, 1024), "ready"]]
	for st: Array in steps:
		_sh.services.localization.set_locale(String(st[0]))
		await _sh.frames(1)
		var where: String = "repro %s %s %s" % [st[0], st[1], st[2]]
		problems.append_array(await _move(screen, pav, storm, st[1] as Vector2, String(st[2]), ctx, where))
	problems.append_array(Layout.take_band_storm(storm, "repro end"))
	var repro_max: int = int(storm["max"])
	# ② 값 조건을 직접 — 새 셸 · 새 화면(①에서 감시가 고리를 끊었으면 그 화면은 띠 판단이 멈춰 있다 — ②가 따로 판별하게)
	await _sh.close()
	_sh = null
	screen = await _open()
	pav = _pav(screen)
	storm = Layout.watch_band_storm(screen)
	ctx = _ctx(screen)
	_sh.services.localization.set_locale("en")
	problems.append_array(await _move(screen, pav, storm, Vector2(1280, 1024), "ready", ctx, "zone base en 1280x1024"))
	var g: Dictionary = _geometry(pav)
	var wc: float = (g["content"] as Vector2).x
	var hc: float = (g["content"] as Vector2).y
	assert_bool(wc > float(g["w"]) - float(g["vw"]) + EPS and wc < float(g["w"]) - EPS) \
			.override_failure_message("precondition: content min width %.1f not inside (%.1f, %.1f) — pick another stage/size" % [wc, float(g["w"]) - float(g["vw"]), g["w"]]).is_true()
	var col_fixed: float = float(g["col_h"]) - float(g["h_off"])      # 칸 높이를 뺀 열 높이(머리줄 + 간격 — 띠 끈 꼴)
	var band_step: float = float(g["band_step"])
	assert_float(band_step).is_greater(40.0)
	for margin: float in [2.0, 38.0, band_step - 2.0]:
		for start: String in ["band_on", "band_off"]:
			var pre_h_off: float = hc - 40.0 if start == "band_on" else hc + 200.0
			var pre_h: float = _screen_h_for(screen, pav, pre_h_off + col_fixed)
			problems.append_array(await _move(screen, pav, storm, Vector2(1280.0, pre_h), "ready", ctx, "zone start=%s" % start))
			var want_on: bool = start == "band_on"
			if pav.scroll_band.visible != want_on:
				problems.append("zone start=%s: could not reach the start state (band %s)" % [start, pav.scroll_band.visible])
			var target_h: float = _screen_h_for(screen, pav, hc + margin + col_fixed)
			problems.append_array(await _move(screen, pav, storm, Vector2(1280.0, target_h), "ready", ctx, "zone margin=%.0f from %s" % [margin, start]))
			var g2: Dictionary = _geometry(pav)
			var m: float = float(g2["h_off"]) - (g2["content"] as Vector2).y
			if absf(m - margin) > 1.0:
				problems.append("zone margin=%.0f from %s: built margin %.1f (col %.1f)" % [margin, start, m, g2["col_h"]])
	problems.append_array(Layout.take_band_storm(storm, "end"))
	print("BUG_0096_BAND repro_max_flips_per_frame=%d zone_max_flips_per_frame=%d zone_trips=%d zone_updates_total=%d"
			% [repro_max, int(storm["max"]), int(storm["trips"]), pav.hscroll_update_count()])
	assert_bool(is_instance_valid(screen) and screen.is_inside_tree()).is_true()      # ⑥ 엔진 · 화면이 살아 있다
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


# (P7-R — BUG-0096 결함 파일 "추정 — 확인 필요" 확인, 계획 ID 없는 보조) **창 크기를 바꾸지 않고** 놀이 동작만으로 같은 자리에 들어가는가:
# en · 논리 1280×1024에 화면을 둔 채 프로그램에 블록을 하나 더하고(팔레트 누름과 같은 tap_target + insert_node) · 빼고(지우기) · ↶ · ↷. 블록 줄 하나(64 + 간격 12)가
# 띠 높이 + 간격(76)과 같아 줄 수가 바뀔 때 내용 높이가 두 칸 높이 사이를 지난다. 판정은 BUG-0096 시험과 같은 걸음 확인(_settle)
func test_adding_and_removing_blocks_alone_keeps_the_band_still() -> void:
	var screen: CodingEditorScreen = await _open()
	var pav: ProgramAreaView = _pav(screen)
	var storm: Dictionary = Layout.watch_band_storm(screen)
	var ctx: Dictionary = _ctx(screen)
	_sh.services.localization.set_locale("en")
	var problems: Array[String] = await _move(screen, pav, storm, Vector2(1280, 1024), "ready", ctx, "play base en 1280x1024")
	var pm: ProgramModel = screen.editor.get_program()
	var trace: PackedStringArray = PackedStringArray()
	for round_i: int in range(3):
		for act: String in ["add", "add", "add", "remove", "undo", "redo", "remove", "remove"]:
			var main: Array[ProgramNode] = pm.get_main()
			var r: Variant = null
			match act:
				"add":                                   # 팔레트 타일 누름과 같은 자리(tap_target) · 같은 연산(insert_node)
					r = pm.apply(EditOp.insert_node({"block_id": String(ADD_BLOCK), "params": {}}, pm.tap_target(ADD_BLOCK, "")))
				"remove":                                # 마지막 블록 지우기
					if main.is_empty():
						problems.append("round %d remove: program already empty" % round_i)
						continue
					r = pm.apply(EditOp.remove_node(main[main.size() - 1].node_id))
				"undo":
					r = pm.undo()
				"redo":
					r = pm.redo()
			var ok: bool = (r as Result).ok if r is Result else bool(r)
			if not ok:
				problems.append("round %d %s refused" % [round_i, act])
				continue
			var where: String = "play round %d %s (main %d)" % [round_i, act, pm.get_main().size()]
			problems.append_array(await _settle(pav, storm, where))
			var g: Dictionary = _geometry(pav)
			trace.append("%s%d:%s:%.0f/%.0f" % [act, pm.get_main().size(), "on" if pav.scroll_band.visible else "off", (g["content"] as Vector2).y, float(g["h_off"])])
	print("BUG_0096_PLAY max_flips_per_frame=%d trips=%d steps=%s" % [int(storm["max"]), int(storm["trips"]), " ".join(trace)])
	problems.append_array(Layout.take_band_storm(storm, "play end"))
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open() -> CodingEditorScreen:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(Layout.W1_ROOT)]})
	var st: StageDefinition = _sh.services.worlds.get_stage(STAGE)
	assert_object(st).override_failure_message("stage %s" % STAGE).is_not_null()
	var screen: CodingEditorScreen = Layout.open_screen(_sh, Layout.stage_session(_sh, st))
	await _sh.frames(3)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	return screen


func _ctx(screen: CodingEditorScreen) -> Dictionary:
	var pstage: PuzzleStage = screen.get_3d_host().get_child(0) as PuzzleStage
	return Layout.stage_ctx(pstage.get_presenter().get_board_view().get_board_size(), _sh.services.worlds.get_stage(STAGE))


func _pav(screen: CodingEditorScreen) -> ProgramAreaView:
	return screen.find_child("ProgramAreaView", true, false) as ProgramAreaView


## 지금 칸 모습: w = 넘김 칸 폭 · vw = 세로 막대 폭 · h_off = 띠를 끈 칸 높이 · band_step = 띠 높이 + 열 간격 · content = 내용 최소 크기
func _geometry(pav: ProgramAreaView) -> Dictionary:
	var sc: ScrollContainer = pav.get_scroll()
	var col: VBoxContainer = sc.get_parent() as VBoxContainer
	var band: Control = pav.scroll_band
	var step: float = maxf(band.get_combined_minimum_size().y, band.size.y) + float(col.get_theme_constant(&"separation"))
	return {"w": sc.size.x, "vw": sc.get_v_scroll_bar().get_combined_minimum_size().x, "col_h": col.size.y, "band_step": step,
			"h_off": sc.size.y + (step if band.visible else 0.0), "content": pav.content().get_combined_minimum_size(),
			"v_bar": sc.get_v_scroll_bar().visible, "h_bar": sc.get_h_scroll_bar().visible}


## 열 높이가 want가 되는 화면 높이 = want + (지금 화면 높이 − 지금 열 높이). 화면을 움직이지 않는다(옮김은 _move 한 번 — 그 프레임들을 잰다).
## 화면 → 열 높이가 1:1이 아니면 _move 뒤 "built margin" 확인이 실패로 알린다
func _screen_h_for(screen: CodingEditorScreen, pav: ProgramAreaView, want_col_h: float) -> float:
	var col: Control = pav.get_scroll().get_parent() as Control
	return roundf(want_col_h + screen.size.y - col.size.y)


## 한 걸음: 크기 · 상태를 바꾸고 SETTLE_FRAMES 프레임을 한 프레임씩 재어 ①~⑤를 본다
func _move(screen: CodingEditorScreen, pav: ProgramAreaView, storm: Dictionary, size: Vector2, state: String, ctx: Dictionary, where: String) -> Array[String]:
	screen.position = Vector2.ZERO
	screen.size = size
	Layout.drive(screen, state, ctx)
	return await _settle(pav, storm, where)


## 바꾼 뒤(크기 · 상태 · 프로그램) SETTLE_FRAMES 프레임을 한 프레임씩 재어 ①~⑤를 본다
func _settle(pav: ProgramAreaView, storm: Dictionary, where: String) -> Array[String]:
	var out: Array[String] = []
	var worst: int = 0
	var seen: Array[bool] = []
	for i: int in range(SETTLE_FRAMES):
		var before: int = pav.hscroll_update_count()
		await _sh.frames(1)
		worst = maxi(worst, pav.hscroll_update_count() - before)
		seen.append(pav.scroll_band.visible)
	out.append_array(Layout.take_band_storm(storm, where))
	if worst > MAX_UPDATES_PER_FRAME:
		out.append("%s: %d band decisions in one frame (limit %d)" % [where, worst, MAX_UPDATES_PER_FRAME])
	var tail: Array[bool] = seen.slice(seen.size() - TAIL_FRAMES)
	if tail.has(true) and tail.has(false):
		out.append("%s: band still flipping in the last %d frames %s" % [where, TAIL_FRAMES, str(tail)])
	var g: Dictionary = _geometry(pav)
	var wc: float = (g["content"] as Vector2).x
	var hc: float = (g["content"] as Vector2).y
	var w: float = float(g["w"])
	var vw: float = float(g["vw"])
	var expect_on: bool = wc > w + EPS or (hc > float(g["h_off"]) + EPS and wc > w - vw + EPS)
	if pav.scroll_band.visible != expect_on:
		out.append("%s: band %s, expected %s (content %s · scroll w %.1f · v-bar %.1f · h_off %.1f)" % [where, pav.scroll_band.visible, expect_on, g["content"], w, vw, g["h_off"]])
	var sc: ScrollContainer = pav.get_scroll()
	var seen_w: float = w - (vw if sc.get_v_scroll_bar().visible else 0.0)
	print("BUG_0096_STEP %s band=%s worst_updates=%d content=%s scroll=%s h_off=%.1f v_bar=%s h_bar=%s"
			% [where, pav.scroll_band.visible, worst, g["content"], sc.size, g["h_off"], g["v_bar"], g["h_bar"]])
	if not pav.scroll_band.visible and wc > seen_w + EPS:
		out.append("%s: band hidden but content %.1f is wider than the visible width %.1f (last column under the v-bar)" % [where, wc, seen_w])
	if pav.scroll_band.visible:
		sc.scroll_horizontal = 0
		await _sh.frames(1)
		var dims: String = "start ◀dim=%s ▶dim=%s" % [pav.scroll_left.dim, pav.scroll_right.dim]
		for i: int in range(20):
			if pav.scroll_h(1) == 0:
				break
		await _sh.frames(1)
		print("BUG_0096_REACH %s %s → end scroll=%d ◀dim=%s ▶dim=%s h_bar max=%.1f page=%.1f" % [where, dims, sc.scroll_horizontal, pav.scroll_left.dim,
				pav.scroll_right.dim, sc.get_h_scroll_bar().max_value, sc.get_h_scroll_bar().page])
		if float(sc.scroll_horizontal) + seen_w < wc - 1.0:
			out.append("%s: ▶ stops at %d — content end %.1f not reachable (visible %.1f · h-bar %s)" % [where, sc.scroll_horizontal, wc, seen_w, sc.get_h_scroll_bar().visible])
		sc.scroll_horizontal = 0
	return out
