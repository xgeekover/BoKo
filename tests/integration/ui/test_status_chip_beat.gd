extends GdUnitTestSuite
## BUG-0106 — 한 단계 상태 칩의 둘째 줄("방금 일어난 일" · 다음 박자 예고 — UI_UX_SPEC §6.4 · §6.15).
## ⓐ 좁은 화면(논리 1280)에서 줄 끝이 잘려 "다음 박자: 구름이 사라"만 보였다 — 경고에서 정작 읽어야 할 낱말이 없었다
## ⓑ "구름이 생겨"가 이미 있고 그대로 있을 구름에도, "사라져"가 이미 없고 그대로 없을 구름에도 나왔다(다음 박자 상태만 보고 지금과 견주지 않음)
## 고친 규칙: **바뀔 때만** 말한다 — 생김 = 지금 없고 다음 박자에 있음(사라지는 구름이 함께 있으면 말하지 않음) · 없음 = 지금 있는 구름이 모두 사라져 다음 박자에
## 하나도 없음. 그대로면 박자 이야기 대신 방금 일어난 일을 보인다.
## **실물**: 셸(App.boot · UIManager 배율 · 테마 · 실제 번역) · W1 s10(구름 둘) · 실행 엔진 · 제어 바. 기대값은 이 시험이 스테이지 원본의 박자에서 센다.
## **대역**: TestServices(FakeClock · InMemory 저장) · 입력 저장 = 네 월드를 끝낸 저장에서 s10 기록만 뺀 것.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Main = preload("res://tools/development/auto_playcheck/p4_main.gd")
const B := preload("res://tests/support/program_builder.gd")
const S10: StringName = &"adventure_island.s10"
const APPEAR: String = "core.ui.rhythm.next_appear"
const VANISH: String = "core.ui.rhythm.next_vanish"
const COMBOS: Array = [["ko", "normal"], ["ko", "large"], ["en", "normal"], ["en", "large"]]
const SPARE: float = 6.0                    # 바를 이만큼 좁혀도 들어가야 한다 — 화면 배율에 따라 글자 폭이 조금(3 % 안쪽) 달라진다

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.services().settings.set_value(&"accessibility", &"text_size", "normal")
	_p.services().settings.set_locale("ko")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open_s10(program: Dictionary) -> void:
	var d: SaveData = P4Main.worlds_done_data(1700000000, 4)
	d.stages.erase(String(S10))
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(d.to_dict(), "  "))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(S10)
	assert_bool(await _p.enter_stage(S10, program)).is_true()
	await _p.sh.frames(4)


func _detail() -> LocText:
	return _p.screen.control_bar.find_child("StatusDetail", true, false) as LocText


func _step() -> bool:
	_p.screen.control_bar.step_pressed.emit()
	var c: ExecutionController = _p.screen.get_controller()
	var t0: int = Time.get_ticks_msec()
	while c.get_state() != ExecutionController.State.PAUSED:
		if Time.get_ticks_msec() - t0 > 8000 or [ExecutionController.State.ENDING, ExecutionController.State.FAILED, ExecutionController.State.SUCCEEDED].has(c.get_state()):
			return false
		await get_tree().process_frame
	await _p.sh.frames(3)
	return true


## 그 글이 지금 칸 안에 다 들어가나 → 문제 글("" = 들어감)
func _cut(l: Label) -> String:
	var w: float = AutoFit.text_width(l, l.text, l.get_theme_font_size(&"font_size"))
	return "" if w <= l.size.x + 0.5 else "'%s' is %.0f px in a %.0f px line" % [l.text, w, l.size.x]


## @test-id BUG-0106
func test_beat_line_is_true_and_fully_readable_on_a_small_screen() -> void:
	var program: Array = []
	for i: int in range(10):
		program.append(B.wait())
	await _open_s10(B.main(program))
	var params: Array[Dictionary] = []
	for e: Variant in (_p.screen._session.stage.to_dict()["entities"] as Array):
		if String((e as Dictionary)["type"]) == "timed_platform":
			params.append((e as Dictionary)["params"])
	assert_int(params.size()).is_equal(2)
	assert_str(_p.screen.get_layout_mode()).is_equal("compact")
	var seen: Dictionary = {}
	var steps: int = 0
	while steps < 8 and await _step():
		steps += 1
		var tick: int = _p.screen._session.get_debugger().get_step_info().tick
		assert_int(tick).is_equal(steps)
		var now: int = 0
		var next: int = 0
		for p: Dictionary in params:                 # 주기 안 자리 < 있는 박자 수 = 구름 있음
			now += 1 if posmod(tick + int(p["phase"]), int(p["period"])) < int(p["solid_ticks"]) else 0
			next += 1 if posmod(tick + 1 + int(p["phase"]), int(p["period"])) < int(p["solid_ticks"]) else 0
		var want: String = APPEAR if now == 0 and next > 0 else (VANISH if now > 0 and next == 0 else "core.ui.event.actor_waited")
		assert_str(_detail().get_key()).override_failure_message("beat %d (clouds now %d, next %d): the chip says %s" % [tick, now, next, _detail().get_key()]) \
				.is_equal(want)
		seen[want] = true
		for combo: Array in COMBOS:
			_p.services().settings.set_locale(combo[0])
			_p.services().settings.set_value(&"accessibility", &"text_size", combo[1])
			await _p.sh.frames(4)
			assert_str(_detail().text).is_equal(tr(_detail().get_key()))
			assert_str(_cut(_detail())).override_failure_message("beat %d %s: %s" % [tick, str(combo), _cut(_detail())]).is_empty()
	assert_int(steps).is_equal(8)
	assert_array(seen.keys()).contains([APPEAR, VANISH, "core.ui.event.actor_waited"])


## 같은 칸에 나오는 다른 줄도 모두(사건 16종 · 반복 바퀴 · 함수 안) — 한 단계로 멈춤 · 진행 중 두 상태, ko · en, 보통 · 큰 글자
func test_every_detail_line_fits_the_compact_chip() -> void:
	var sv: AppServices = TestServices.build({"real_catalogs": true})
	sv.localization.load_core_catalogs()
	var lines: Array = [[APPEAR, {}], [VANISH, {}], ["core.ui.step.in_function", {}], ["core.ui.step.iteration", {"n": 10, "total": 10}]]
	for t: StringName in SimulationEventTypes.ALL:
		lines.append(["core.ui.event." + String(t), {}])
	assert_int(lines.size()).is_equal(4 + 16)
	var problems: Array[String] = []
	for combo: Array in COMBOS:
		sv.localization.set_locale(combo[0])
		var holder: Control = Control.new()
		holder.theme = ThemeFactory.build(ThemeOptions.for_text_size(combo[1]))
		add_child(holder)
		var bar := ControlBar.new()
		holder.add_child(bar)
		bar.apply_layout("compact", 1280.0 - SPARE)
		for state: ControlBar.UiState in [ControlBar.UiState.STEP_MODE, ControlBar.UiState.STEP_BUSY]:
			bar.show_state(state)
			bar.set_counter(12)
			for line: Array in lines:
				bar.set_detail(String(line[0]), line[1])
				await get_tree().process_frame
				await get_tree().process_frame
				var l: Label = bar.find_child("StatusDetail", true, false) as Label
				assert_str(l.text).override_failure_message(String(line[0])).is_not_equal(String(line[0]))
				if not _cut(l).is_empty():
					problems.append("%s %s: %s" % [str(combo), String(line[0]), _cut(l)])
		holder.queue_free()
	(sv.translation as GodotTranslationAdapter).clear()
	sv.dispose()
	TranslationServer.set_locale("ko")
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


## 구름 여럿의 박자가 다를 때도 거짓말을 하지 않는다: 하나라도 남으면 "구름 없음"이라고 하지 않고, 생김과 사라짐이 겹치면 어느 쪽도 말하지 않는다
func test_beat_line_with_clouds_out_of_step() -> void:
	for c: Array in [[[false], [true], APPEAR], [[true], [false], VANISH], [[true], [true], ""], [[false], [false], ""],
			[[true, true], [false, true], ""], [[true, false], [false, false], VANISH], [[false, true], [true, true], APPEAR], [[true, false], [false, true], ""]]:
		var info := StepInfo.new()
		for i: int in range((c[0] as Array).size()):
			info.tick_cloud["c%d" % i] = (c[0] as Array)[i]
			info.next_tick_cloud["c%d" % i] = (c[1] as Array)[i]
		assert_str(CodingEditorScreen.rhythm_key(info)).override_failure_message(str(c)).is_equal(String(c[2]))
