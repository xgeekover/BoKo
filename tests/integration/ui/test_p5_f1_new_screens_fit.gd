extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-5 "같은 꼴의 다른 새 화면", 계획 ID 없음) 0.2.0 새 화면 줄이 끝 화면과 같은 조건(UI 배율 3 × 글자 크기 2 ×
## ko·en·xx — headless 1280×720)에서 화면 안에 들어가는가 — **실제 흐름으로 연 상태**(빈 인수 `{}` 아님):
##   ① 보상 화면 월드 완료 한 줄(「이야기」 — 실제 s01 ★3 실행 뒤) ② 월드맵 🎬 고르기 칸(처음 이야기 · 끝 이야기 — 실제 🎬 클릭)
##   ③ 함께 풀기 권유(실제 실패 3번 — 실패 패널 권유 줄·두 단추) ④ 🤝 칩(Esc = 혼자 할래 뒤)
## 판정 몸통 = 창 모드 UX-A03 clip_problems(tests/ui/test_puzzle_layout_windowed.gd — 보이는 Label·Button 화면 안 · 버튼 겹침 · 글자 넘침).
## 퍼즐 화면 상태(③④)는 그 줄의 뿌리(실패 패널 · 칩)만 잰다 — 제어 바 xx 넘침은 D-059 ① 보고 줄(그 판정은 창 모드 몫 그대로).
## 입력 견본: 실제 W1 데이터 + world.json completion(이야기·finale)만 바꾼 메모리 사본(world_complete_support.gd) · s01 solve_together 한 필드 사본.
## **실물**: 셸 전부 · 평가 사슬 · RewardScreen · WorldMapScreen · CodingEditorScreen · FailurePanel · BoardOverlay. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Story := preload("res://tests/integration/ui/world_complete_support.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const NPC: String = "adventure_island.npc_lumi"
const OUTSIDE := Vector2(24.0, 24.0)
const UI_SCALES: Array[float] = [0.0, 1.25, 1.5]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const LANGS: Array[String] = ["ko", "en", "xx"]

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	var settings: SettingsService = _p.services().settings
	settings.set_value(&"display", &"ui_scale_auto", true)
	settings.set_value(&"accessibility", &"text_size", "normal")
	settings.set_value(&"accessibility", &"reduce_motion", false)
	_p.services().localization.set_locale("ko")
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open(src: InMemoryModuleSource) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"module_sources": [src]})
	_p.set_speed(3.0)
	assert_bool(_p.services().localization.register_pseudo_locale().ok).is_true()


func _click(c: Control) -> void:
	await _click_at(c.get_global_rect().get_center())


func _click_at(at: Vector2) -> void:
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


## 조합 18(배율 × 글자 크기 × 언어)마다 roots_fn()이 준 뿌리들을 잰다 — 문제 줄 목록
func _measure(label: String, roots_fn: Callable) -> Array:
	var settings: SettingsService = _p.services().settings
	settings.set_value(&"accessibility", &"reduce_motion", true)
	var ui: UIManager = _p.sh.ui()
	var out: Array = []
	for manual: float in UI_SCALES:
		settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
		if manual > 0.0:
			settings.set_value(&"display", &"ui_scale", manual)
		for text_size: String in TEXT_SIZES:
			settings.set_value(&"accessibility", &"text_size", text_size)
			for lang: String in LANGS:
				_p.services().localization.set_locale(lang)
				await _p.sh.frames(4)
				var view: Rect2 = ui.get_viewport().get_visible_rect()
				var where: String = "%s:%s/%s/%s" % [label, "auto" if manual == 0.0 else str(manual), lang, text_size]
				for r: Variant in (roots_fn.call() as Array):
					if r == null or not is_instance_valid(r) or not (r as Control).is_visible_in_tree():
						out.append("%s: root not shown" % where)
						continue
					out.append_array(Array(Windowed.clip_problems(r as Node, view, where)))
	settings.set_value(&"display", &"ui_scale_auto", true)
	settings.set_value(&"accessibility", &"text_size", "normal")
	_p.services().localization.set_locale("ko")
	await _p.sh.frames(3)
	return out


## ①② 실제 s01 ★3 → 보상(월드 완료 한 줄) 잼 → 메인 메뉴 → 월드맵 🎬 실제 클릭 → 고르기 칸 잼
func test_world_complete_reward_line_and_story_picker_fit() -> void:
	await _open(Story.source({"cutscene": "opening", "finale": true}))
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, _p.reference_program(S01))).is_true()
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	assert_bool(await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")).is_true()
	var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)
	if reward.is_animating():
		await _click_at(OUTSIDE)
	await _p.wait_until(func() -> bool: return not reward.is_animating())
	var story: Node = reward.find_child("WorldStory", true, false)
	assert_object(story).override_failure_message("the reward has no world story line").is_not_null()
	var problems: Array = await _measure("reward", func() -> Array: return [reward])
	assert_bool(_p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await _p.idle()
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	await _click(map.get_replay_button())
	assert_bool(map.is_story_picker_open()).is_true()
	problems.append_array(await _measure("story_picker", func() -> Array: return [map.get_story_panel(), map.get_replay_button()]))
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()


## ③④ 실제 실패 3번 → 함께 풀기 권유(실패 패널) 잼 → Esc(혼자 할래) → 🤝 칩 잼
func test_solve_together_offer_and_chip_fit() -> void:
	await _open(ModuleFixturePatcher.patched("res://modules/adventure_island",
			[{"op": "add", "file": "stages/s01.json", "path": "/solve_together", "value": {"npc_id": NPC}}]))
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	var fail_prog: Dictionary = {}
	for sol: Dictionary in _p.services().worlds.get_stage(S01).reference_solutions():
		if String(sol.get("solution_id", "")) == "fail_short":
			fail_prog = (sol.get("program", {}) as Dictionary).duplicate(true)
	assert_bool(await _p.enter_stage(S01, fail_prog)).is_true()
	for i: int in range(3):
		await _click(_p.screen.control_bar.run_button)
		assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	var overlay: BoardOverlay = _p.screen.board_frame.get_overlay()
	assert_str(String(overlay.failure_panel.get_together_state())).is_equal("offer")
	var problems: Array = await _measure("together_offer", func() -> Array: return [overlay.failure_panel])
	assert_str(String(overlay.failure_panel.get_together_state())).is_equal("offer")
	await _click(overlay.failure_panel.decline_button)
	assert_bool(overlay.together_chip.is_visible_in_tree()).is_true()
	problems.append_array(await _measure("together_chip", func() -> Array: return [overlay.together_chip]))
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()
