extends GdUnitTestSuite
## (P5-E2 — 계획 ID 없음 · Queen D-095 Q-P5-4 "W1 힌트 2·3단계 데이터가 있는데 화면에 안 그려짐"의 수정 확인) **실제 W1 adventure_island 12 스테이지**
## 힌트 데이터로 퍼즐 화면이 2·3단계 보조 표시를 그리는가(UI_UX_SPEC §6.10 "2·3단계 보조 표시 계약"):
##   ① 💡(제어 바 — 실제 누름) → 1단계: 빛남·유령 없음 · [더 큰 힌트](실제 누름) → 2단계: **highlight_blocks의 팔레트 타일만** 빛남(그려지는 값 Part.glow) ·
##      → 3단계: 빛남 지움(지금 단계만 — Q-S12) · "따라 넣기" 띠 = 첫 성공 기준 해답 main 앞 reveal_solution_prefix개(이 시험이 스테이지 원본에서 직접
##      셈 — 제품 함수와 다른 길) · 머리에 해답 값이 글로 보임 · 차례인 유령 실제 클릭 → **프로그램 main에 그 블록(해답 값)이 실제로 들어감** ·
##      ↶ 실제 클릭 한 번 → 들어가기 전 main · [✕](실제 누름) → 띠·빛남 지움.
##   ② s12(유령 4 — W1 최대) 3단계: 화면 배치 문제 0 · 보드 비가림(UX-A08 판정 몸통 cover_problems 그대로) · 띠는 프로그램 영역 안 — Compact 1280×720 ·
##      Regular 1920×1080. 키보드 길: Tab 사슬 = 팔레트 → 띠 → 프로그램(진짜 Tab 키) · 띠에서 Enter(진짜 키) = 차례인 유령 넣기 · Esc(진짜 키) = 힌트
##      카드 닫기와 함께 띠·빛남 지움.
## **실물**: 셸 전부(App.boot·UIManager·InputManager·테마·Core 카탈로그) · 실제 W1 모듈(ResModuleSource("res://modules") — StageDefinition·기준 해답·
##   모듈 문장) · StageSession(실제 BoardSimulation) · CodingEditorScreen·BlockEditor·PaletteView·GhostStrip·BoardOverlay·HintCard · PuzzleStage.
## **대역**: TestServices(ShellFixture 기본 — InMemory 저장·FakeClock) · RecordingRig(리그). 세션은 StageManager를 지나지 않는다(그리기 시험 — 평가
##   사슬은 test_solve_together.gd가 실제로 돈다).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const W1_ROOT: String = "res://modules"
const W1_ID: StringName = &"adventure_island"
const W1_STAGES: int = 12

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		_sh.ui().window_size_override = Vector2i.ZERO
		_sh.ui().recompute_scale()
		var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
		await _sh.close()
		assert_array(errs).override_failure_message(str(errs)).is_empty()
		_sh = null


func _open_shell() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new(W1_ROOT)]})


## 실제 스테이지 → 세션: 아이가 처음 여는 프로그램(시작 프로그램 — 없으면 빈 프로그램) + 실제 BoardSimulation
func _session(st: StageDefinition) -> StageSession:
	var pm: ProgramModel = ProgramModel.empty()
	if not st.starter_program.is_empty():
		var pr: Result = ProgramModel.from_dict(st.starter_program)
		if pr.ok:
			pm = pr.value
	var sim: Result = BoardSimulation.from_stage(st, _sh.services.mechanics)
	var world: ProgramWorldPort = sim.value if sim.ok else ScriptedWorld.new()
	return StageSession.new(st, _sh.services.worlds.get_stage_world_id(st.stage_id), pm, world, null, 1)


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(2)


func _key(code: Key, shift: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await _sh.frames(3)


## 그 단계 힌트 원본(없으면 {})
static func _hint(st: StageDefinition, level: int) -> Dictionary:
	for h: Variant in (st.to_dict().get("hints", []) as Array):
		if h is Dictionary and int((h as Dictionary).get("level", 0)) == level:
			return h as Dictionary
	return {}


## 기대 유령(독립 셈 — 제품 GhostStrip.prefix_of를 쓰지 않는다): 첫 성공 기준 해답 main 앞 n개 {block_id, steps(없으면 −1)}.
## W1 해답은 모두 평평한 main(감싸는 블록 없음 — DATA_MODEL §7.8 v0.7.11 "W1 데이터는 모두 평평한 순서")이라 앞 n개 = main 앞 n개
static func _expected(st: StageDefinition, n: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if not bool(e.get("success", false)):
			continue
		var main: Array = ((sol.get("program", {}) as Dictionary).get("main", []) as Array)
		for i: int in range(mini(n, main.size())):
			var d: Dictionary = main[i]
			var p: Dictionary = d.get("params", {}) as Dictionary if d.get("params", null) is Dictionary else {}
			out.append({"block_id": String(d.get("block_id", "")), "steps": int(p.get("steps", -1))})
		break
	return out


static func _texts(c: Node) -> Array[String]:
	var out: Array[String] = []
	if c is Label:
		out.append((c as Label).text)
	for k: Node in c.get_children():
		out.append_array(_texts(k))
	return out


static func _lit(pv: PaletteView) -> Array[String]:
	var out: Array[String] = []
	for t: BlockView.Part in pv.glowing_tiles():
		if not out.has(String(t.block_id)):
			out.append(String(t.block_id))
	out.sort()
	return out


static func _main_view(pm: ProgramModel) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n: ProgramNode in pm.get_main():
		out.append({"block_id": String(n.block_id), "steps": int(n.params.get("steps", -1)) if n.params.has("steps") else -1})
	return out


# ------------------------------------------------------------------ ① 12 스테이지 — 2단계 빛남 · 3단계 유령(실제 데이터)

func test_w1_level2_glow_and_level3_ghosts_follow_stage_data() -> void:
	await _open_shell()
	var stages: Array[StageDefinition] = _sh.services.worlds.list_stages(W1_ID)
	assert_int(stages.size()).is_equal(W1_STAGES)
	var problems: Array[String] = []
	var ghosts_seen: int = 0
	var glow_seen: int = 0
	for st: StageDefinition in stages:
		var sid: String = String(st.stage_id)
		var h2: Dictionary = _hint(st, 2)
		var h3: Dictionary = _hint(st, 3)
		var want_glow: Array[String] = []
		for b: Variant in (h2.get("highlight_blocks", []) as Array):
			want_glow.append(String(b))
		want_glow.sort()
		var n: int = int(h3.get("reveal_solution_prefix", 0))
		var want: Array[Dictionary] = _expected(st, n)
		if want_glow.is_empty() or n <= 0 or want.size() != n:
			problems.append("%s: W1 data has no level-2 highlight_blocks or level-3 prefix (%s, n=%d)" % [sid, str(want_glow), n])
			continue
		var screen: CodingEditorScreen = L.open_screen(_sh, _session(st))
		await _sh.frames(3)
		var pv: PaletteView = screen.editor.palette_view
		var strip: GhostStrip = screen.editor.ghost_strip() as GhostStrip
		var overlay: BoardOverlay = screen.board_frame.get_overlay()
		# 1단계(💡 실제 누름)
		await _click(screen.control_bar.hint_button)
		if overlay.hint_card.get_level() != 1 or not _lit(pv).is_empty() or strip.visible:
			problems.append("%s L1: level %d lit %s strip %s" % [sid, overlay.hint_card.get_level(), str(_lit(pv)), strip.visible])
		# 2단계([더 큰 힌트] 실제 누름) — highlight_blocks 타일만
		await _click(overlay.hint_card.more_button)
		if overlay.hint_card.get_level() != 2 or _lit(pv) != want_glow or strip.visible:
			problems.append("%s L2: level %d lit %s want %s strip %s" % [sid, overlay.hint_card.get_level(), str(_lit(pv)), str(want_glow), strip.visible])
		else:
			glow_seen += 1
		# 3단계 — 빛남 지움 · 유령 n개(해답 값이 글로)
		await _click(overlay.hint_card.more_button)
		var lvl3_ok: bool = overlay.hint_card.get_level() == 3 and _lit(pv).is_empty() and strip.is_visible_in_tree() and strip.slot_count() == n
		if not lvl3_ok:
			problems.append("%s L3: level %d lit %s strip %s slots %d want %d" % [sid, overlay.hint_card.get_level(), str(_lit(pv)),
					strip.is_visible_in_tree(), strip.slot_count(), n])
			_sh.ui().pop()
			await _sh.frames(2)
			continue
		for i: int in range(n):
			var g: Dictionary = screen.editor.ghosts()[i]
			var w: Dictionary = want[i]
			var shown: Array[String] = _texts(strip.slot(i))
			if String(g["block_id"]) != String(w["block_id"]) or (int(w["steps"]) >= 0 and not shown.has(str(int(w["steps"])))):
				problems.append("%s ghost %d: %s (%s) want %s" % [sid, i, str(g), str(shown), str(w)])
			ghosts_seen += 1
		if strip.turn() != 0:
			problems.append("%s: turn %d (want 0)" % [sid, strip.turn()])
		# 차례인 유령 실제 클릭 → main 끝(삽입 커서)에 그 블록이 해답 값으로 · ↶ 한 번 = 이전
		var pm: ProgramModel = screen.editor.get_program()
		var before: Array[Dictionary] = _main_view(pm)
		await _click(strip.slot(0))
		var after: Array[Dictionary] = _main_view(pm)
		var expect_after: Array[Dictionary] = before.duplicate(true)
		expect_after.append(want[0])
		if after != expect_after:
			problems.append("%s: ghost click gave main %s, want %s" % [sid, str(after), str(expect_after)])
		if strip.slot_state(0) != &"done" or (n > 1 and strip.turn() != 1):
			problems.append("%s: after the click ghost0 %s turn %d" % [sid, strip.slot_state(0), strip.turn()])
		await _click(screen.editor.program_area.undo_button)
		if _main_view(pm) != before:
			problems.append("%s: one ↶ gave %s, want %s" % [sid, str(_main_view(pm)), str(before)])
		if strip.turn() != 0:
			problems.append("%s: after ↶ the ghost is not the turn again (%d)" % [sid, strip.turn()])
		# [✕] 실제 누름 = 띠·빛남 지움(보조 표시 수명 = 카드가 열린 동안)
		await _click(overlay.hint_card.close_button)
		if overlay.hint_card.visible or strip.visible or not _lit(pv).is_empty():
			problems.append("%s: closing the hint card left card %s strip %s lit %s" % [sid, overlay.hint_card.visible, strip.visible, str(_lit(pv))])
		_sh.ui().pop()
		await _sh.frames(2)
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
	assert_int(glow_seen).is_equal(W1_STAGES)
	print("P5E2_W1_HINT_AIDS stages=%d glow=%d ghosts=%d" % [stages.size(), glow_seen, ghosts_seen])


# ------------------------------------------------------------------ (P5-I2 RB-05 H2) 화면 상한 ⌊par/2⌋ — 검증기를 지나지 않은 견본

## 실제 W1 s12 사본의 3단계 reveal_solution_prefix를 **기준 해답 main 전체**로 바꾼 견본(StageDefinition.from_dict — 모듈 검증기의 상한 검사를
## 지나지 않는 세션: 실제 데이터는 검증기 상한 안이라 화면 상한이 쓰인 적이 없다). 화면은 그래도 유령을 ⌊par.blocks / 2⌋개로 자른다
## (REQ-PROG-018 — 정답 전체를 보이지 않음). 기대 = 이 시험이 스테이지 원본에서 셈(par · main 길이).
func test_ghosts_are_capped_at_half_par_even_without_the_validator() -> void:
	await _open_shell()
	var real: StageDefinition = _sh.services.worlds.get_stage(&"adventure_island.s12")
	assert_object(real).is_not_null()
	var d: Dictionary = real.to_dict()
	var main_len: int = 0
	for sol: Variant in (d.get("reference_solutions", []) as Array):
		var sd: Dictionary = sol as Dictionary
		if bool((sd.get("expect", {}) as Dictionary).get("success", false)):
			main_len = ((sd.get("program", {}) as Dictionary).get("main", []) as Array).size()
			break
	var par: int = int((d.get("par", {}) as Dictionary).get("blocks", 0))
	var cap: int = floori(float(par) / 2.0)
	assert_int(main_len).override_failure_message("main %d · par %d" % [main_len, par]).is_greater(cap)
	var patched: int = 0
	for h: Variant in (d.get("hints", []) as Array):
		if h is Dictionary and int((h as Dictionary).get("level", 0)) == 3:
			(h as Dictionary)["reveal_solution_prefix"] = main_len
			patched += 1
	assert_int(patched).is_equal(1)
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.error) if not r.ok else "").is_true()
	var st: StageDefinition = r.value
	assert_int(st.par_blocks()).is_equal(par)
	var screen: CodingEditorScreen = L.open_screen(_sh, _session(st))
	await _sh.frames(3)
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var strip: GhostStrip = screen.editor.ghost_strip() as GhostStrip
	for i: int in range(3):
		await _click(screen.control_bar.hint_button)
	assert_int(overlay.hint_card.get_level()).is_equal(3)
	assert_bool(strip.is_visible_in_tree()).is_true()
	assert_int(strip.slot_count()).override_failure_message("ghosts %d · prefix %d · par %d → cap %d" % [strip.slot_count(), main_len, par, cap]) \
			.is_equal(cap)
	assert_int(screen.editor.ghosts().size()).is_equal(cap)
	_sh.ui().pop()
	await _sh.frames(2)


# ------------------------------------------------------------------ ② s12 3단계 — 배치 · 비가림 · 키보드 길

func test_s12_level3_fits_and_keyboard_path() -> void:
	await _open_shell()
	var st: StageDefinition = _sh.services.worlds.get_stage(&"adventure_island.s12")
	assert_object(st).is_not_null()
	var n: int = int(_hint(st, 3).get("reveal_solution_prefix", 0))
	assert_int(n).is_equal(4)
	var want: Array[Dictionary] = _expected(st, n)
	var screen: CodingEditorScreen = L.open_screen(_sh, _session(st))
	await _sh.frames(3)
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var strip: GhostStrip = screen.editor.ghost_strip() as GhostStrip
	for i: int in range(3):
		await _click(screen.control_bar.hint_button)
	assert_int(overlay.hint_card.get_level()).is_equal(3)
	assert_bool(strip.is_visible_in_tree()).is_true()
	# 배치: Compact(셸 기본 1280×720) · Regular 1920×1080
	for win: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		_sh.ui().window_size_override = win
		_sh.ui().recompute_scale()
		await _sh.frames(4)
		var tag: String = "s12 L3 %dx%d %s" % [win.x, win.y, screen.get_layout_mode()]
		var lines: PackedStringArray = screen.layout_problems()
		lines.append_array(L.cover_problems(screen, tag))
		assert_array(Array(lines)).override_failure_message("%s: %s" % [tag, str(lines)]).is_empty()
		var area: Rect2 = screen.editor.program_area.get_global_rect().grow(0.5)
		assert_bool(area.encloses(strip.get_global_rect())).override_failure_message("%s: strip %s outside the program area %s"
				% [tag, strip.get_global_rect(), area]).is_true()
		var turn: Control = strip.slot(strip.turn())
		assert_bool(area.encloses(turn.get_global_rect())).override_failure_message("%s: the turn ghost is not visible" % tag).is_true()
		assert_float(turn.size.y).override_failure_message("%s: ghost hit height" % tag).is_greater_equal(float(UiTokens.TARGET_MIN))
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.ui().recompute_scale()
	await _sh.frames(3)
	# 키보드: Tab 사슬 팔레트 → 띠 → 프로그램
	var names: Array[String] = []
	for c: Control in screen.focus_chain():
		names.append(String(c.name))
	var ip: int = names.find("PaletteView")
	assert_int(names.find("GhostStrip")).override_failure_message(str(names)).is_equal(ip + 1)
	assert_int(names.find("ProgramAreaView")).override_failure_message(str(names)).is_equal(ip + 2)
	screen.editor.palette_view.grab_focus()
	await _sh.frames(1)
	await _key(KEY_TAB)
	var owner_c: Control = get_viewport().gui_get_focus_owner()
	assert_object(owner_c).override_failure_message("Tab from the palette → %s" % (owner_c.name if owner_c != null else "none")).is_same(strip)
	var pm: ProgramModel = screen.editor.get_program()
	var before: int = pm.get_main().size()
	await _key(KEY_ENTER)
	assert_int(pm.get_main().size()).is_equal(before + 1)
	var last: ProgramNode = pm.get_main()[pm.get_main().size() - 1]
	assert_str(String(last.block_id)).is_equal(String(want[0]["block_id"]))
	assert_int(strip.turn()).is_equal(1)
	await _key(KEY_TAB, true)                               # Shift+Tab = 팔레트로
	assert_object(get_viewport().gui_get_focus_owner()).is_same(screen.editor.palette_view)
	# Esc = 힌트 카드 닫기 — 띠·빛남도 함께(맨 위 덮개부터, 일시정지는 다음 Esc)
	await _key(KEY_ESCAPE)
	assert_bool(overlay.hint_card.visible).is_false()
	assert_bool(strip.visible).is_false()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("coding_editor")
	_sh.ui().pop()
	await _sh.frames(2)
