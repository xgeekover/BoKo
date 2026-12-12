extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-6 기존 결함 = P5-I CD-I-1, 계획 ID 없음) 퍼즐 📜 → 미션 패널 다시 보기의 **보상 줄이 카드·화면 안** —
## 판정 몸통 = UX-A08(`tests/integration/ui/test_puzzle_layout.gd` mission_panel_problems — 그대로 부른다, 약하게 하지 않음)을 P5-I가 막힌 스테이지
## (목표 칩이 여럿·긴 W2 s06 · W3 s03·s05·s07·s09·s10 · W4 s11)만 골라 빠르게 — 창 1280×720·1920×1080 × ko·en·xx × 보통·큰 글자.
## 실제 셸 + 실제 4월드 모듈 + 실제 📜 누름(단추 신호) → 실제 미션 패널. 4월드 44 스테이지 전부는 UX-A08 본 시험 몫.
## 고치기 전(main fb063e7)에는 이 조건에서 보상 줄이 카드 아래로 밀렸다(RewardBox y = 695 · 카드 끝 696 · 화면 720 밖 — W3 s07).
## 더 보는 것(그려진 값): 보상·배우는 것은 넘기는 몸통 밖(늘 보임) · 차례 = 할 일 → 보상 → 배우는 것 → 단추(WF-07 그대로).
## **실물**: 셸 전부 · UIManager(배율·글자 크기) · MissionPanel · CodingEditorScreen · 실제 4월드. **대역**: TestServices.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const STAGES: Array[StringName] = [&"robo_factory.s06", &"mystery_forest.s03", &"mystery_forest.s05", &"mystery_forest.s07",
		&"mystery_forest.s09", &"mystery_forest.s10", &"space_adventure.s11"]

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh == null:
		return
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.ui().recompute_scale()
	_sh.ui().apply_text_size("normal")
	_sh.services.localization.set_locale("ko")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func test_mission_review_reward_row_stays_in_the_card_on_long_goal_stages() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var problems: Array = []
	Layout.register_module_pseudo(_sh, "res://modules", problems)
	var checks: Array[int] = [0]
	for sid: StringName in STAGES:
		var st: StageDefinition = _sh.services.worlds.get_stage(sid)
		assert_object(st).override_failure_message("stage %s is not registered" % sid).is_not_null()
		var screen: CodingEditorScreen = Layout.open_screen(_sh, Layout.stage_session(_sh, st))
		await _sh.frames(3)
		screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for text_size: String in Layout.TEXT_SIZES:
			_sh.ui().apply_text_size(text_size)
			for win: Vector2i in Layout.MISSION_WINDOWS:
				_sh.ui().window_size_override = win
				_sh.ui().recompute_scale()
				await _sh.frames(3)
				for lang: String in Layout.LANGS:
					_sh.services.localization.set_locale(lang)
					await _sh.frames(2)
					var where: String = "%s@%dx%d/%s/%s/mission_review" % [sid, win.x, win.y, lang, text_size]
					var mp: Dictionary = await Layout.mission_panel_problems(_sh, screen, sid, where, lang, checks)
					problems.append_array(mp["fail"] as Array)
		_sh.ui().window_size_override = Vector2i.ZERO
		_sh.ui().recompute_scale()
		_sh.ui().apply_text_size("normal")
		_sh.services.localization.set_locale("ko")
		_sh.ui().pop()
		await _sh.frames(2)
	assert_int(checks[0]).is_equal(STAGES.size() * Layout.MISSION_WINDOWS.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size())
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()


## 구조(그려진 차례): 보상·배우는 것은 넘기는 몸통(Body) 밖 · 몸통 다음 · 단추 줄 앞(할 일 → 보상 → 배우는 것 → 단추)
func test_reward_and_learn_sit_outside_the_scrolling_body_in_order() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	var st: StageDefinition = _sh.services.worlds.get_stage(&"mystery_forest.s07")
	var screen: CodingEditorScreen = Layout.open_screen(_sh, Layout.stage_session(_sh, st))
	await _sh.frames(3)
	screen.top_bar.mission_button.pressed.emit()
	await _sh.frames(3)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("mission_panel")
	var panel: Control = _sh.ui().get_top_screen()
	var body: ScrollContainer = panel.find_child("Body", true, false) as ScrollContainer
	var reward: Control = panel.find_child("Reward", true, false) as Control
	var learn: Control = panel.find_child("Learn", true, false) as Control
	var todo: Control = panel.find_child("Todo", true, false) as Control
	var buttons: Control = panel.find_child("Buttons", true, false) as Control
	assert_object(body).is_not_null()
	assert_bool(body.is_ancestor_of(todo)).is_true()
	assert_bool(body.is_ancestor_of(reward)).override_failure_message("reward row is inside the scrolling body").is_false()
	if learn != null:
		assert_bool(body.is_ancestor_of(learn)).is_false()
		assert_bool(reward.get_global_rect().position.y < learn.get_global_rect().position.y).is_true()
	assert_bool(body.get_global_rect().end.y <= reward.get_global_rect().position.y + 1.0).is_true()
	if buttons != null:
		assert_bool(reward.get_global_rect().end.y <= buttons.get_global_rect().position.y + 1.0).is_true()
