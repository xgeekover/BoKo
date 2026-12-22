extends GdUnitTestSuite
## (P5-E2 — 계획 ID 없음) **함께 풀기**(UI_UX_SPEC §6.10 · DATA_MODEL §7.8 SolveTogether · 사용자 OD-26 — D-093 "힌트를 차례로 권함, 정답 공개 아님"):
##   실제 셸 + 실제 평가 사슬(StageManager → StageOutcomeService → ProgressionService.record_attempt → 저장)로 **진짜 실패 실행**(실행 단추 실제 클릭)을
##   돌리고 화면에 그려진 값 · 실제 목적지 · 키보드 길을 본다.
##   ① 실패 횟수 = **저장 시도 기록**(Q-S5): 실패 2번 → 저장을 쓰고 셸을 닫았다가(앱 종료) **같은 저장소로 다시 부팅**(앱 재시작) → 1번 더 실패(합 3) =
##      권유가 그려진다(NPC 이름 글 · 얼굴 몸 색 · 권유 한 줄 · 「같이 풀기」·「혼자 할래」) · 힌트는 열리지 않았다(자동으로 열지 않음). 재시작 전 2번에는 없다.
##   ② 「같이 풀기」(실제 클릭) = 1단계가 열리고 힌트 카드 머리 = 그 NPC(이름 · 몸 색), 그 뒤 실패마다 💡 = 「다음 힌트」(실제 클릭 → 다음 단계 — 2단계
##      팔레트 빛남 · 3단계 유령), 마지막 단계 뒤 실패 = 마지막 줄 + ▶| 강조 · 💡 없음. 프로그램은 아이 것 그대로(정답 공개 없음), 유령 ≤ ⌊par/2⌋.
##   ③ 키보드: Tab 사슬에 「같이 풀기」·「혼자 할래」 · Esc(진짜 키) = 혼자 할래(일시정지가 아니다) → 🤝 칩 · 칩에서 Enter(진짜 키) = 같이 풀기.
##      권유는 세션에 한 번 — 답하지 않고 다시 실패하면 칩.
##   ④ 데이터 구동(R-8): solve_together가 없는 실제 W1 s01은 실패 4번에도 권유·칩 0 · 이미 성공한 스테이지(첫 성공 뒤)는 실패 3번에도 권유 0.
## 입력 견본: 실제 W1 모듈을 InMemoryModuleSource로 옮기고 s01에 `solve_together: {npc_id: adventure_island.npc_lumi}` 한 필드만 더한 사본
##   (ModuleFixturePatcher — 파일 복사 없음). 그 밖 W1 데이터(힌트 3 · 기준 해답 · NPC 루미 · 문장)는 실제 그대로.
## **실물**: 셸 전부 · ModuleService 부팅 검증 · StageManager·평가 사슬·ProgressionService·SaveManager · CodingEditorScreen·BoardOverlay·FailurePanel·
##   HintCard·PaletteView·GhostStrip · PuzzleStage · ExecutionController. **대역**: TestServices(InMemorySaveStorage·FakeClock) · InMemoryModuleSource.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const W1_DIR: String = "res://modules/adventure_island"
const S01: StringName = &"adventure_island.s01"
const NPC: String = "adventure_island.npc_lumi"
const NPC_NAME_KEY: String = "adventure_island.npc.npc_lumi.name"
const NPC_COLOR: Color = Color("#7FA7FF")

var _p: P4Shell = null


func after_test() -> void:
	await _close()


func _close() -> void:
	if _p == null:
		return
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## W1 사본 — s01에만 solve_together(together = false면 실제 W1 그대로 — 사본 자체가 판정을 바꾸지 않는지 대조)
static func _source(together: bool) -> InMemoryModuleSource:
	var patches: Array = []
	if together:
		patches.append({"op": "add", "file": "stages/s01.json", "path": "/solve_together", "value": {"npc_id": NPC}})
	return ModuleFixturePatcher.patched(W1_DIR, patches)


func _open(src: InMemoryModuleSource, storage: SaveStoragePort = null, clock: ClockPort = null) -> void:
	_p = P4Shell.new()
	var o: Dictionary = {"module_sources": [src]}
	if storage != null:
		o["save_storage"] = storage
	if clock != null:
		o["clock"] = clock
	await _p.open(self, o)
	_p.set_speed(3.0)


## 섬에 들어온·안내를 본 아이 → 시험 씬 → s01 퍼즐(program = 기준 해답 solution_id)
func _enter(solution_id: String) -> bool:
	_p.services().progression.mark_world_entered(&"adventure_island")
	_p.mark_stage_guides_seen(S01)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _p.idle()
	return await _p.enter_stage(S01, _solution(solution_id))


func _solution(solution_id: String) -> Dictionary:
	for sol: Dictionary in _p.services().worlds.get_stage(S01).reference_solutions():
		if String(sol.get("solution_id", "")) == solution_id:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


## 실행 단추 실제 클릭 → 실패(FAILED)까지
func _fail_run() -> bool:
	await _click(_p.screen.control_bar.run_button)
	return await _p.wait_state(ExecutionController.State.FAILED)


func _attempts() -> int:
	return _p.services().save.get_progress_view().get_stage_attempts(S01)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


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
		await _p.sh.frames(1)
	await _p.sh.frames(3)


func _key(code: Key, shift: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await _p.sh.frames(3)


## 그려진 권유 줄 확인(문제 줄 — 빈 = 통과): NPC 이름 글 · 얼굴 색 · 권유 문장 · 두 단추 보임 · 💡 숨김
func _offer_problems() -> Array[String]:
	var out: Array[String] = []
	var fp: FailurePanel = _overlay().failure_panel
	if not fp.visible or fp.get_together_state() != &"offer":
		out.append("offer not shown (panel %s, state %s)" % [fp.visible, fp.get_together_state()])
		return out
	if fp.together_name_label().text != tr(NPC_NAME_KEY) or fp.together_name_label().text.is_empty():
		out.append("npc name %s != %s" % [fp.together_name_label().text, tr(NPC_NAME_KEY)])
	if not fp.together_face().color.is_equal_approx(NPC_COLOR):
		out.append("npc face color %s != %s" % [fp.together_face().color, NPC_COLOR])
	if fp.together_line_label().text != tr("core.ui.banner.together_offer"):
		out.append("offer line %s" % fp.together_line_label().text)
	if not fp.accept_button.is_visible_in_tree() or not fp.decline_button.is_visible_in_tree():
		out.append("accept/decline hidden")
	if fp.hint_button.visible:
		out.append("💡 shown next to the offer")
	return out


# ------------------------------------------------------------------ ① 저장 시도 기록 — 앱 재시작 뒤 이어진다

func test_offer_counts_saved_attempts_across_app_restart() -> void:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	await _open(_source(true), storage, clock)
	assert_bool(await _enter("fail_short")).is_true()
	for i: int in range(2):
		assert_bool(await _fail_run()).override_failure_message("run %d did not fail (%s)" % [i + 1, _p.state_name()]).is_true()
		assert_int(_attempts()).is_equal(i + 1)
		assert_str(String(_overlay().failure_panel.get_together_state())).override_failure_message("offered after %d failures" % (i + 1)).is_equal("")
	assert_int(_p.services().save.flush()).is_equal(OK)
	await _close()
	# 앱을 다시 켬 — 같은 저장소(디스크)
	await _open(_source(true), storage, clock)
	assert_int(_attempts()).override_failure_message("attempts did not survive the restart").is_equal(2)
	assert_bool(await _enter("fail_short")).is_true()
	assert_str(String(_overlay().failure_panel.get_together_state())).is_equal("")
	assert_bool(await _fail_run()).is_true()
	assert_int(_attempts()).is_equal(3)
	var lines: Array[String] = _offer_problems()
	assert_array(lines).override_failure_message("\n".join(lines)).is_empty()
	assert_bool(_overlay().hint_card.visible).override_failure_message("the offer opened a hint by itself").is_false()
	assert_int(_p.session().get_hint_level()).is_equal(0)
	# 권유가 든 실패 패널도 보드 사각형 안 · 겹침 없음 · 상한 규칙(머리말·단추 줄 늘 보임) — ko·en
	for lang: String in ["ko", "en"]:
		_p.services().localization.set_locale(lang)
		await _p.sh.frames(3)
		var lp: PackedStringArray = _overlay().layout_problems()
		assert_array(Array(lp)).override_failure_message("%s: %s" % [lang, str(lp)]).is_empty()
		assert_str(_overlay().failure_panel.together_line_label().text).is_equal(tr("core.ui.banner.together_offer"))
	_p.services().localization.set_locale("ko")
	await _p.sh.frames(2)


# ------------------------------------------------------------------ ② 같이 풀기 = 힌트를 차례로(정답 아님)

func test_accept_opens_hints_in_order_with_the_npc_and_never_the_answer() -> void:
	await _open(_source(true))
	assert_bool(await _enter("fail_short")).is_true()
	var child_main: Array = _p.session().get_program().to_dict().get("main", []) as Array
	for i: int in range(3):
		assert_bool(await _fail_run()).is_true()
	var lines: Array[String] = _offer_problems()
	assert_array(lines).override_failure_message("\n".join(lines)).is_empty()
	var overlay: BoardOverlay = _overlay()
	await _click(overlay.failure_panel.accept_button)
	# 1단계가 열림 · 머리 = 루미(이름 글 · 몸 색 얼굴) · 기본 안내 얼굴은 숨김
	assert_bool(overlay.hint_card.visible).is_true()
	assert_int(overlay.hint_card.get_level()).is_equal(1)
	assert_int(_p.session().get_hint_level()).is_equal(1)
	assert_str(overlay.hint_card.presenter_label().text).is_equal(tr(NPC_NAME_KEY))
	assert_bool(overlay.hint_card.presenter_badge().is_visible_in_tree()).is_true()
	assert_bool(overlay.hint_card.presenter_badge().color.is_equal_approx(NPC_COLOR)).is_true()
	assert_bool(overlay.together_chip.visible).is_false()
	await _p.sh.frames(2)
	assert_array(Array(overlay.layout_problems())).override_failure_message(str(overlay.layout_problems())).is_empty()
	# 다음 실패 — 💡 = 「다음 힌트」 → 2단계(빛남), 3단계(유령)
	var max_level: int = (_p.services().worlds.get_stage(S01).to_dict().get("hints", []) as Array).size()
	for want: int in [2, 3]:
		await _click(overlay.hint_card.close_button)
		assert_bool(await _fail_run()).is_true()
		var fp: FailurePanel = overlay.failure_panel
		assert_str(String(fp.get_together_state())).override_failure_message("re-offered at level %d" % want).is_equal("")
		assert_bool(fp.hint_button.is_visible_in_tree()).is_true()
		assert_str(fp.hint_button.text).is_equal("core.ui.together.next_hint")
		await _click(fp.hint_button)
		assert_int(overlay.hint_card.get_level()).is_equal(want)
		assert_str(overlay.hint_card.presenter_label().text).is_equal(tr(NPC_NAME_KEY))
	assert_int(max_level).is_equal(3)
	var strip: GhostStrip = _p.screen.editor.ghost_strip() as GhostStrip
	assert_bool(strip.is_visible_in_tree()).is_true()
	assert_int(strip.slot_count()).is_less_equal(floori(float(_p.session().stage.par_blocks()) / 2.0))
	assert_int(strip.slot_count()).is_less(_p.session().stage.par_blocks())
	# 마지막 단계 뒤 실패 = 마지막 줄 + ▶| 강조 · 💡 없음
	await _click(overlay.hint_card.close_button)
	assert_bool(await _fail_run()).is_true()
	var fp2: FailurePanel = overlay.failure_panel
	assert_str(String(fp2.get_together_state())).is_equal("last")
	assert_str(fp2.together_line_label().text).is_equal(tr("core.ui.banner.together_last"))
	assert_bool(fp2.hint_button.visible).is_false()
	assert_bool(fp2.step_button.is_visible_in_tree()).is_true()
	assert_str(String(fp2.step_button.theme_type_variation)).is_equal("SelectedButton")
	# 정답 공개 없음: 아이 프로그램은 손대지 않았다(같이 풀기·다음 힌트는 프로그램을 바꾸지 않는다)
	assert_array(_p.session().get_program().to_dict().get("main", []) as Array).is_equal(child_main)


# ------------------------------------------------------------------ ③ 키보드 · 거절 · 칩

func test_keyboard_decline_with_esc_then_chip_enter_accepts() -> void:
	await _open(_source(true))
	assert_bool(await _enter("fail_short")).is_true()
	for i: int in range(3):
		assert_bool(await _fail_run()).is_true()
	assert_array(_offer_problems()).is_empty()
	var names: Array[String] = []
	for c: Control in _p.screen.focus_chain():
		names.append(String(c.name))
	var ia: int = names.find("TogetherAccept")
	assert_int(ia).override_failure_message(str(names)).is_greater(names.find("Run"))
	assert_int(names.find("TogetherDecline")).override_failure_message(str(names)).is_equal(ia + 1)
	# Esc = 혼자 할래(일시정지 메뉴가 아니다) → 🤝 칩
	await _key(KEY_ESCAPE)
	var overlay: BoardOverlay = _overlay()
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("Esc opened %s" % _p.sh.ui().top_screen_id()).is_equal("coding_editor")
	assert_str(String(overlay.failure_panel.get_together_state())).is_equal("")
	assert_bool(overlay.together_chip.is_visible_in_tree()).is_true()
	assert_bool(overlay.hint_card.visible).is_false()
	assert_array(Array(overlay.layout_problems())).override_failure_message(str(overlay.layout_problems())).is_empty()
	# 세션에 한 번: 다시 실패해도 권유는 다시 없고 칩이 남는다
	assert_bool(await _fail_run()).is_true()
	assert_str(String(overlay.failure_panel.get_together_state())).is_equal("")
	assert_bool(overlay.together_chip.is_visible_in_tree()).is_true()
	# 칩 = Tab 사슬의 정지점 · Enter(진짜 키) = 같이 풀기
	names.clear()
	for c: Control in _p.screen.focus_chain():
		names.append(String(c.name))
	assert_bool(names.has("TogetherChip")).override_failure_message(str(names)).is_true()
	overlay.together_chip.grab_focus()
	await _p.sh.frames(1)
	await _key(KEY_ENTER)
	assert_bool(overlay.hint_card.visible).is_true()
	assert_int(overlay.hint_card.get_level()).is_equal(1)
	assert_str(overlay.hint_card.presenter_label().text).is_equal(tr(NPC_NAME_KEY))
	assert_bool(overlay.together_chip.visible).is_false()


## (P5-I2 RB-05 T2) 권유에 **답하지 않고**(같이 풀기·혼자 할래 어느 것도 누르지 않고) 실행 단추로 다시 실패 = 권유는 다시 없고 🤝 칩이 그려진다.
## 거절 갈래(위 시험)는 decline이 칩을 따로 켜서 "지나침 → 칩" 줄(_after_terminal_failure의 offered 갈래)을 지우는 변이가 지나갔다
func test_ignoring_the_offer_then_failing_again_shows_the_chip() -> void:
	await _open(_source(true))
	assert_bool(await _enter("fail_short")).is_true()
	for i: int in range(3):
		assert_bool(await _fail_run()).is_true()
	assert_array(_offer_problems()).is_empty()
	var overlay: BoardOverlay = _overlay()
	assert_bool(overlay.together_chip.visible).override_failure_message("chip before any answer").is_false()
	# 답 없이 다시 실행(실행 단추 실제 클릭) → 실패
	assert_bool(await _fail_run()).is_true()
	assert_int(_attempts()).is_equal(4)
	assert_str(String(overlay.failure_panel.get_together_state())).override_failure_message("the offer came back").is_equal("")
	assert_bool(overlay.together_chip.is_visible_in_tree()).override_failure_message("no 🤝 chip after ignoring the offer").is_true()
	assert_bool(overlay.hint_card.visible).override_failure_message("hints opened by themselves").is_false()
	assert_array(Array(overlay.layout_problems())).override_failure_message(str(overlay.layout_problems())).is_empty()


## 권유 「같이 풀기」를 Tab → Enter로(마우스 없이)
func test_keyboard_tab_to_accept_and_enter() -> void:
	await _open(_source(true))
	assert_bool(await _enter("fail_short")).is_true()
	for i: int in range(3):
		assert_bool(await _fail_run()).is_true()
	var fp: FailurePanel = _overlay().failure_panel
	_p.screen.control_bar.run_button.grab_focus()
	await _p.sh.frames(1)
	var guard: int = 0
	while get_viewport().gui_get_focus_owner() != fp.accept_button and guard < 30:
		await _key(KEY_TAB)
		guard += 1
	assert_object(get_viewport().gui_get_focus_owner()).override_failure_message("Tab never reached 「같이 풀기」").is_same(fp.accept_button)
	await _key(KEY_ENTER)
	assert_int(_overlay().hint_card.get_level()).is_equal(1)
	assert_str(_overlay().hint_card.presenter_label().text).is_equal(tr(NPC_NAME_KEY))


# ------------------------------------------------------------------ ④ 데이터 구동 · 첫 성공 뒤 없음

func test_no_offer_without_solve_together_data() -> void:
	await _open(_source(false))                             # 실제 W1 그대로(solve_together 없음)
	assert_bool(await _enter("fail_short")).is_true()
	for i: int in range(4):
		assert_bool(await _fail_run()).is_true()
		assert_str(String(_overlay().failure_panel.get_together_state())).is_equal("")
		assert_bool(_overlay().together_chip.visible).is_false()
	assert_int(_attempts()).is_equal(4)
	assert_str(_overlay().hint_card.presenter_key()).is_equal("")


func test_no_offer_after_the_first_success() -> void:
	await _open(_source(true))
	assert_bool(await _enter("par")).is_true()
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	assert_bool(await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")).is_true()
	var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)     # (BUG-0127) 열리자마자의 Esc는 먹는다
	await _key(KEY_ESCAPE)                                  # 보상 모달만 닫고 퍼즐로(R08)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("coding_editor")
	assert_bool(_p.services().save.get_progress_view().is_stage_completed(S01)).is_true()
	Puzzle.set_program(_p.session(), _solution("fail_short"))
	await _p.sh.frames(2)
	for i: int in range(3):
		assert_bool(await _fail_run()).is_true()
		assert_str(String(_overlay().failure_panel.get_together_state())).is_equal("")
	assert_int(_p.screen.together_failures()).is_equal(0)
